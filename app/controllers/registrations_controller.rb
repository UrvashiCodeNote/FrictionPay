class RegistrationsController < ApplicationController
  skip_before_action :require_login, only: %i[new create]

  def new
    @user = User.new
  end

  def create
    @user = User.new(registration_params)
    @user.role = "user"

    if @user.save
      @user.create_budget!(
        total_limit: @user.spending_limit,
        current_spent: 0,
        interval_step: 500,
        cycle_start_date: Date.current.beginning_of_month,
        overspend_alert_sent: false
      )
      session[:user_id] = @user.id
      redirect_to root_path, notice: "Account created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def registration_params
    params.require(:user).permit(
      :name,
      :email,
      :upi_id,
      :monthly_income,
      :spending_limit,
      :password,
      :password_confirmation
    )
  end
end
