class BudgetManager
  HEALTH_STATES = [
    { key: :green, label: "Healthy", badge: "Secure", css: "emerald", min: 0, max: 60 },
    { key: :yellow, label: "Caution", badge: "Watch", css: "amber", min: 60, max: 85 },
    { key: :red, label: "At Risk", badge: "Alert", css: "rose", min: 85, max: 100 },
    { key: :critical, label: "Overspent", badge: "Critical", css: "red", min: 100, max: Float::INFINITY }
  ].freeze

  def initialize(user)
    @user = user
    @budget = user.budget || user.build_budget(
      total_limit: user.spending_limit,
      current_spent: 0,
      interval_step: 500,
      cycle_start_date: Date.current.beginning_of_month
    )
  end

  attr_reader :user, :budget

  def ensure_budget!
    budget.save! if budget.new_record?
    budget
  end

  def update_budget!(monthly_income:, spending_limit:)
    User.transaction do
      user.update!(monthly_income: monthly_income, spending_limit: spending_limit)
      ensure_budget!
      budget.update!(
        total_limit: spending_limit,
        interval_step: budget.interval_step.presence || 500,
        cycle_start_date: budget.cycle_start_date.presence || Date.current.beginning_of_month
      )
    end
  end

  def add_transaction!(amount:, merchant:, source_app: "GPay")
    User.transaction do
      ensure_budget!
      budget.lock!
      previous_spent = budget.current_spent

      transaction = user.expense_transactions.create!(
        amount: amount,
        merchant: merchant,
        source_app: source_app,
        occurred_at: Time.current
      )

      budget.update!(current_spent: previous_spent + amount)
      create_milestone_notifications(previous_spent, budget.current_spent)
      create_near_limit_notification_if_needed
      create_overspending_notification_if_needed
      create_impulse_notification_if_needed(transaction)
      create_recurring_subscription_notification_if_needed(transaction)
    end
  end

  def health_summary
    ensure_budget!
    percentage = spent_percentage
    state = HEALTH_STATES.find { |entry| percentage >= entry[:min] && percentage < entry[:max] } || HEALTH_STATES.last

    {
      state: state[:key],
      label: state[:label],
      badge: state[:badge],
      css: state[:css],
      percentage: percentage.round(1),
      message: health_message_for(state[:key], percentage)
    }
  end

  def burn_rate_summary
    ensure_budget!
    days_passed = [ (Date.current - budget.cycle_start_date).to_i + 1, 1 ].max
    cycle_end_date = budget.cycle_start_date.end_of_month
    cycle_days_remaining = [ (cycle_end_date - Date.current).to_i, 0 ].max
    spent = budget.current_spent.to_f
    total = budget.total_limit.to_f
    average_daily = spent.positive? ? spent / days_passed : 0.0
    remaining_budget = [ total - spent, 0.0 ].max
    projected_remaining_days = average_daily.positive? ? (remaining_budget / average_daily) : 0.0

    {
      spent: budget.current_spent,
      total_limit: budget.total_limit,
      remaining: budget.total_limit - budget.current_spent,
      days_passed: days_passed,
      cycle_days_remaining: cycle_days_remaining,
      projected_remaining_days: projected_remaining_days.floor,
      percentage: spent_percentage.round(1)
    }
  end

  private

  def spent_percentage
    return 0 if budget.total_limit.to_f <= 0

    (budget.current_spent.to_f / budget.total_limit.to_f) * 100
  end

  def create_milestone_notifications(previous_spent, new_spent)
    step = budget.interval_step.to_f
    return if step <= 0

    previous_bucket = (previous_spent.to_f / step).floor
    new_bucket = (new_spent.to_f / step).floor
    return if new_bucket <= previous_bucket

    (previous_bucket + 1).upto(new_bucket) do |bucket|
      spent_at_bucket = bucket * step
      balance_left = [ budget.total_limit.to_f - spent_at_bucket, 0 ].max
      user.notifications.find_or_create_by!(
        notification_type: "milestone",
        threshold_bucket: bucket
      ) do |notification|
        notification.message = "Reminder: you spent #{spent_at_bucket.to_i}. Balance left #{balance_left.to_i}."
      end
    end
  end

  def create_overspending_notification_if_needed
    return unless budget.current_spent > budget.total_limit
    return if budget.overspend_alert_sent

    user.notifications.find_or_create_by!(
      notification_type: "overspending",
      threshold_bucket: nil
    ) do |notification|
      notification.message = "Limit crossed. You are overspending."
    end

    budget.update!(overspend_alert_sent: true)
  end

  def create_near_limit_notification_if_needed
    return if budget.current_spent >= budget.total_limit
    return unless spent_percentage >= 85

    cycle_key = budget.cycle_start_date.strftime("%Y%m").to_i
    user.notifications.find_or_create_by!(
      notification_type: "near_limit",
      threshold_bucket: cycle_key
    ) do |notification|
      notification.message = "You are close to overspending. Keep an eye on upcoming payments."
    end
  end

  def create_impulse_notification_if_needed(transaction)
    amount = transaction.amount.to_f
    threshold = [ budget.total_limit.to_f * 0.05, 1_000 ].max
    return unless amount >= threshold

    user.notifications.find_or_create_by!(
      notification_type: "impulse",
      threshold_bucket: transaction.id
    ) do |notification|
      merchant_name = transaction.merchant.presence || "a payment"
      notification.message = "Impulse alert: #{merchant_name} for #{amount.round(0)} is a high spend transaction."
    end
  end

  def create_recurring_subscription_notification_if_needed(transaction)
    merchant = transaction.merchant.to_s.strip
    return if merchant.blank?

    similar_transactions = user.expense_transactions
      .where("lower(merchant) = ?", merchant.downcase)
      .where.not(id: transaction.id)
      .order(occurred_at: :desc)
      .limit(3)

    return if similar_transactions.size < 2

    matches_amount_pattern = similar_transactions.all? do |row|
      next false if row.amount.to_f <= 0
      ((row.amount.to_f - transaction.amount.to_f).abs / transaction.amount.to_f) <= 0.1
    end
    return unless matches_amount_pattern

    recent = [ transaction, *similar_transactions.first(2) ].sort_by(&:occurred_at)
    day_gaps = [ (recent[1].occurred_at.to_date - recent[0].occurred_at.to_date).to_i,
                 (recent[2].occurred_at.to_date - recent[1].occurred_at.to_date).to_i ]
    recurring_pattern = day_gaps.all? { |gap| gap.between?(24, 36) }
    return unless recurring_pattern

    cycle_key = "#{merchant.downcase}-#{Date.current.strftime('%Y%m')}".hash
    user.notifications.find_or_create_by!(
      notification_type: "recurring_subscription",
      threshold_bucket: cycle_key
    ) do |notification|
      notification.message = "Recurring subscription detected for #{merchant}."
    end
  end

  def health_message_for(state, percentage)
    case state
    when :green
      "Under budget by #{(100 - percentage).round(1)}%"
    when :yellow
      "Approaching limit at #{percentage.round(1)}%"
    when :red
      "High usage at #{percentage.round(1)}%"
    else
      "Limit crossed by #{(percentage - 100).round(1)}%"
    end
  end
end
