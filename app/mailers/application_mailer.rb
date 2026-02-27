class ApplicationMailer < ActionMailer::Base
  default from: "no-reply@frictionpay.local"
  layout "mailer"
end
