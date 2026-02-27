class UserMailer < ApplicationMailer
  def password_reset(user, token)
    @user = user
    @reset_url = edit_password_reset_url(token: token, email: user.email)

    mail(to: user.email, subject: "Reset your FrictionPay password")
  end
end
