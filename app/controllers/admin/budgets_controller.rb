class Admin::BudgetsController < Admin::BaseController
  before_action :set_budget, only: %i[show edit update destroy]

  def index
    @budgets, @pagination = paginate(Budget.includes(:user).order(:id), per_page: 10)
  end

  def show
  end

  def new
    @budget = Budget.new(
      current_spent: 0,
      interval_step: 500,
      cycle_start_date: Date.current.beginning_of_month
    )
  end

  def create
    @budget = Budget.new(budget_params)
    if @budget.save
      redirect_to admin_budget_path(@budget), notice: "Budget created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @budget.update(budget_params)
      redirect_to admin_budget_path(@budget), notice: "Budget updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @budget.destroy
    redirect_to admin_budgets_path, notice: "Budget deleted."
  end

  private

  def set_budget
    @budget = Budget.find(params[:id])
  end

  def budget_params
    params.require(:budget).permit(:user_id, :total_limit, :current_spent, :interval_step, :cycle_start_date, :overspend_alert_sent)
  end
end
