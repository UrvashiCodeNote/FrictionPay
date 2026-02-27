class PasswordResetsController < ApplicationController
  skip_before_action :require_login
  before_action :load_user_for_reset, only: %i[edit update]

  def new
  end

  def create
    user = User.find_by(email: reset_request_params[:email].to_s.strip.downcase)

    if user
      token = user.generate_password_reset_token!
      UserMailer.password_reset(user, token).deliver_now
    end

    flash.now[:notice] = "If account exists, a reset email has been sent."
    render :new, status: :ok
  end

  def edit
    redirect_to new_password_reset_path, alert: "Invalid or expired token." unless @user
  end

  def update
    unless @user
      return redirect_to new_password_reset_path, alert: "Invalid or expired token."
    end

    if @user.reset_password!(
      token: params[:token],
      new_password: update_params[:password],
      new_password_confirmation: update_params[:password_confirmation]
    )
      redirect_to login_path, notice: "Password reset successful. Please login."
    else
      flash.now[:alert] = "Reset failed. Token may be expired or password invalid."
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def reset_request_params
    params.require(:password_reset).permit(:email)
  end

  def update_params
    params.require(:password_reset).permit(:password, :password_confirmation)
  end

  def load_user_for_reset
    email = params[:email].to_s.strip.downcase
    token = params[:token].to_s
    @user = User.find_by(email: email)
    return if @user.blank?
    return if @user.reset_password_token_digest.blank? || @user.reset_password_sent_at.blank?
    return if @user.reset_password_sent_at < 30.minutes.ago

    digest = User.hash_token(token)
    @user = nil unless ActiveSupport::SecurityUtils.secure_compare(@user.reset_password_token_digest, digest)
  end
end
