class Admin::UsersController < Admin::BaseController
  before_action :set_user, only: %i[show edit update destroy]

  def index
    @users, @pagination = paginate(User.order(:id), per_page: 10)
  end

  def show
  end

  def new
    @user = User.new(monthly_income: 50_000, spending_limit: 25_000, role: "user")
  end

  def create
    @user = User.new(user_params)
    if @user.save
      create_budget_if_missing(@user)
      redirect_to admin_user_path(@user), notice: "User created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @user.update(user_params)
      create_budget_if_missing(@user)
      redirect_to admin_user_path(@user), notice: "User updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy
    redirect_to admin_users_path, notice: "User deleted."
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(
      :name, :email, :role, :monthly_income, :spending_limit, :avatar, :password, :password_confirmation
    )
  end

  def create_budget_if_missing(user)
    return if user.budget.present?

    user.create_budget!(
      total_limit: user.spending_limit,
      current_spent: 0,
      interval_step: 500,
      cycle_start_date: Date.current.beginning_of_month,
      overspend_alert_sent: false
    )
  end
end
