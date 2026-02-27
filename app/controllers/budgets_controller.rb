class BudgetsController < ApplicationController
  def update
    budget_manager.update_budget!(
      monthly_income: budget_params[:monthly_income],
      spending_limit: budget_params[:spending_limit]
    )
    redirect_to root_path, notice: "Budget updated."
  rescue ActiveRecord::RecordInvalid => e
    redirect_to root_path, alert: e.record.errors.full_messages.to_sentence
  end

  private

  def budget_params
    params.require(:user).permit(:monthly_income, :spending_limit)
  end
end
