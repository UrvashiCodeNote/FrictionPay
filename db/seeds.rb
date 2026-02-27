admin = User.find_or_initialize_by(email: "admin@frictionpay.app")
admin.name = "Admin User"
admin.role = "admin"
admin.monthly_income = 100_000
admin.spending_limit = 60_000
admin.password = "Admin@123"
admin.password_confirmation = "Admin@123"
admin.save!

user = User.find_or_initialize_by(email: "demo@frictionpay.app")
user.name = "Demo User"
user.role = "user"
user.monthly_income = 50_000
user.spending_limit = 50_000
user.password = "Demo@1234"
user.password_confirmation = "Demo@1234"
user.save!

budget = user.budget || user.build_budget
budget.update!(
  total_limit: user.spending_limit,
  current_spent: 21_450,
  interval_step: 500,
  cycle_start_date: Date.current.beginning_of_month,
  overspend_alert_sent: false
)

if user.expense_transactions.none?
  user.expense_transactions.create!([
    { merchant: "Starbucks Coffee", amount: 450, occurred_at: Time.current - 2.hours },
    { merchant: "Uber India", amount: 280, occurred_at: Time.current - 1.day },
    { merchant: "Netflix Subscription", amount: 649, occurred_at: Time.current - 3.days }
  ])
end

if user.notifications.none?
  user.notifications.create!([
    { message: "You crossed 20000 spending milestone.", notification_type: "milestone", threshold_bucket: 40, read: false },
    { message: "You crossed 21000 spending milestone.", notification_type: "milestone", threshold_bucket: 42, read: false }
  ])
end
