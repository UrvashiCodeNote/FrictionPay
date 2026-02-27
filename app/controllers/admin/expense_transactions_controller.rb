class Admin::ExpenseTransactionsController < Admin::BaseController
  before_action :set_transaction, only: %i[show edit update destroy]

  def index
    @expense_transactions, @pagination = paginate(
      ExpenseTransaction.includes(:user).order(occurred_at: :desc),
      per_page: 12
    )
  end

  def show
  end

  def new
    @expense_transaction = ExpenseTransaction.new(occurred_at: Time.current)
  end

  def create
    @expense_transaction = ExpenseTransaction.new(expense_transaction_params)
    if @expense_transaction.save
      refresh_budget_for(@expense_transaction.user)
      redirect_to admin_expense_transaction_path(@expense_transaction), notice: "Transaction created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    original_user = @expense_transaction.user
    if @expense_transaction.update(expense_transaction_params)
      refresh_budget_for(original_user)
      refresh_budget_for(@expense_transaction.user)
      redirect_to admin_expense_transaction_path(@expense_transaction), notice: "Transaction updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    user = @expense_transaction.user
    @expense_transaction.destroy
    refresh_budget_for(user)
    redirect_to admin_expense_transactions_path, notice: "Transaction deleted."
  end

  private

  def set_transaction
    @expense_transaction = ExpenseTransaction.find(params[:id])
  end

  def expense_transaction_params
    params.require(:expense_transaction).permit(:user_id, :amount, :merchant, :source_app, :occurred_at)
  end

  def refresh_budget_for(user)
    return if user.blank?

    budget = user.budget || user.create_budget!(
      total_limit: user.spending_limit,
      current_spent: 0,
      interval_step: 500,
      cycle_start_date: Date.current.beginning_of_month,
      overspend_alert_sent: false
    )
    budget.update!(current_spent: user.expense_transactions.sum(:amount))
  end
end
