class Admin::DashboardController < Admin::BaseController
  def index
    @users_count = User.count
    @budgets_count = Budget.count
    @transactions_count = ExpenseTransaction.count
    @notifications_count = Notification.count
    @overspending_users_count = Budget.where("current_spent > total_limit").count
    @today_transactions_count = ExpenseTransaction.where("occurred_at >= ?", Time.current.beginning_of_day).count
    @total_spent = Budget.sum(:current_spent)
    @total_limit = Budget.sum(:total_limit)

    @recent_users = User.order(created_at: :desc).limit(5)
    @recent_transactions = ExpenseTransaction.includes(:user).order(occurred_at: :desc).limit(6)
    @recent_alerts = Notification.includes(:user).order(created_at: :desc).limit(6)
  end
end
