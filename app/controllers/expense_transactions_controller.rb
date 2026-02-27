class ExpenseTransactionsController < ApplicationController
  def create
    return redirect_to(root_path, alert: "Link your UPI ID in Profile before tracking online expenses.") if current_user.upi_id.blank?

    amount_value = transaction_params[:amount].presence || params[:quick_amount]
    amount = amount_value.to_d
    if amount <= 0
      return redirect_to root_path, alert: "Enter a valid payment amount."
    end

    budget = budget_manager.ensure_budget!
    projected_spent = budget.current_spent.to_d + amount
    if projected_spent > budget.total_limit.to_d && params[:confirm_overspend] != "1"
      return redirect_to root_path, alert: "Overspending alert: this payment crosses your budget. Tap pay again to confirm."
    end

    budget_manager.add_transaction!(
      amount: amount,
      merchant: transaction_params[:merchant],
      source_app: transaction_params[:source_app]
    )
    redirect_to root_path, notice: "Transaction added."
  rescue ActiveRecord::RecordInvalid => e
    redirect_to root_path, alert: e.record.errors.full_messages.to_sentence
  end

  def sync_upi
    return redirect_to(root_path, alert: "Link your UPI ID in Profile before tracking online expenses.") if current_user.upi_id.blank?

    parsed = UpiSmsParser.new(
      message_text: params[:upi_message],
      preferred_source_app: params[:preferred_source_app]
    ).parse!

    budget_manager.add_transaction!(
      amount: parsed[:amount],
      merchant: parsed[:merchant],
      source_app: parsed[:source_app]
    )

    redirect_to root_path, notice: "UPI expense synced: #{parsed[:merchant]} (₹#{parsed[:amount].to_i})."
  rescue UpiSmsParser::ParseError => e
    redirect_to root_path, alert: e.message
  rescue ActiveRecord::RecordInvalid => e
    redirect_to root_path, alert: e.record.errors.full_messages.to_sentence
  end

  private

  def transaction_params
    params.require(:expense_transaction).permit(:amount, :merchant, :source_app)
  end
end
