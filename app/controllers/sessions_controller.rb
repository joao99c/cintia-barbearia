class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[new create]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: t("sessions.rate_limited") }

  layout "auth"

  def new
    redirect_to admin_root_path if authenticated?
  end

  def create
    user = User.active.authenticate_by(params.permit(:email_address, :password).to_h.symbolize_keys)
    if user
      start_new_session_for(user)
      redirect_to after_authentication_url, notice: t(".welcome", name: user.first_name)
    else
      redirect_to new_session_path, alert: t(".invalid")
    end
  end

  def destroy
    terminate_session
    redirect_to new_session_path, notice: t(".signed_out")
  end
end
