class SessionsController < ApplicationController
  skip_before_action :require_login, only: %i[new create]

  def new
    redirect_to root_path if signed_in?
  end

  def create
    user = User.find_by(email: session_params[:email].to_s.strip.downcase)
    unless user&.authenticate(session_params[:password])
      flash.now[:alert] = "Invalid email or password."
      return render :new, status: :unprocessable_entity
    end

    session[:user_id] = user.id
    redirect_target = user.admin? ? admin_root_path : root_path
    redirect_to redirect_target, notice: "Welcome back, #{user.name.presence || user.email}."
  end

  def destroy
    reset_session
    redirect_to login_path, notice: "Logged out successfully."
  end

  private

  def session_params
    params.require(:session).permit(:email, :password)
  end
end
