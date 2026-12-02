class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    @url = edit_password_url(user.generate_token_for(:password_reset))
    mail to: user.email_address, subject: "Definir palavra-passe"
  end

  # Convite enviado quando um novo colaborador é adicionado à equipa.
  def invite(user)
    @user = user
    @business = Business.current
    @url = edit_password_url(user.generate_token_for(:password_reset))
    mail to: user.email_address, subject: "Convite para a equipa da #{@business.name}"
  end
end
