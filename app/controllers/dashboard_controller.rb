class DashboardController < ApplicationController
  def show
    return redirect_to admin_root_path if current_user.admin?

    @budget = current_user.budget
    @health = budget_manager.health_summary
    @burn_rate = budget_manager.burn_rate_summary
    @transactions = current_user.expense_transactions.order(occurred_at: :desc).limit(6)
    @notifications = current_user.notifications.order(created_at: :desc).limit(6)
    @budget_form = current_user
    @transaction_form = current_user.expense_transactions.new
  end
end
