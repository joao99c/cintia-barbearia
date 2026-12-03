class ApplicationMailer < ActionMailer::Base
  default from: -> { ENV.fetch("MAIL_FROM", "Barbershop <no-reply@example.com>") }
  layout "mailer"
end
