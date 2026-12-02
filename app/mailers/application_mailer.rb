class ApplicationMailer < ActionMailer::Base
  default from: -> { ENV.fetch("MAIL_FROM", "Barbearia <nao-responder@example.com>") }
  layout "mailer"
end
