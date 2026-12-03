class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    @url = edit_password_url(user.generate_token_for(:password_reset))
    mail to: user.email_address, subject: default_i18n_subject
  end

  # Invitation sent when a new member is added to the team.
  def invite(user)
    @user = user
    @business = Business.current
    @url = edit_password_url(user.generate_token_for(:password_reset))
    mail to: user.email_address, subject: default_i18n_subject(business: @business.name)
  end
end
