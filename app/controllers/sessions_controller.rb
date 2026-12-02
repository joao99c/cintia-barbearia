class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[new create]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: "Demasiadas tentativas. Aguarde uns minutos." }

  layout "auth"

  def new
    redirect_to admin_root_path if authenticated?
  end

  def create
    user = User.active.authenticate_by(params.permit(:email_address, :password).to_h.symbolize_keys)
    if user
      start_new_session_for(user)
      redirect_to after_authentication_url, notice: "Olá, #{user.first_name}!"
    else
      redirect_to new_session_path, alert: "Email ou palavra-passe incorretos."
    end
  end

  def destroy
    terminate_session
    redirect_to new_session_path, notice: "Sessão terminada."
  end
end
