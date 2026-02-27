class ProfilesController < ApplicationController
  def show
  end

  def edit
  end

  def update
    User.transaction do
      current_user.update!(profile_params)
      current_user.budget&.update!(total_limit: current_user.spending_limit)
    end
    redirect_to profile_path, notice: "Profile updated."
  rescue ActiveRecord::RecordInvalid
    render :edit, status: :unprocessable_entity
  end

  def destroy
    user = current_user
    reset_session
    user.destroy
    redirect_to login_path, notice: "Your account has been deleted."
  end

  private

  def profile_params
    params.require(:user).permit(
      :name,
      :email,
      :upi_id,
      :monthly_income,
      :spending_limit,
      :avatar,
      :password,
      :password_confirmation
    )
  end
end
