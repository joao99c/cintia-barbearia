# Recuperar / definir palavra-passe (também usado no convite a novos colaboradores).
class PasswordsController < ApplicationController
  allow_unauthenticated_access
  before_action :set_user_by_token, only: %i[edit update]
  rate_limit to: 5, within: 10.minutes, only: :create, with: -> { redirect_to new_password_path, alert: "Tente mais tarde." }

  layout "auth"

  def new; end

  def create
    if (user = User.active.find_by(email_address: params[:email_address].to_s.strip.downcase))
      PasswordsMailer.reset(user).deliver_later
    end
    redirect_to new_session_path, notice: "Se o email existir, enviámos instruções para definir a palavra-passe."
  end

  def edit; end

  def update
    if @user.update(params.permit(:password, :password_confirmation))
      @user.sessions.destroy_all
      redirect_to new_session_path, notice: "Palavra-passe definida. Já pode entrar."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_user_by_token
    @user = User.find_by_token_for(:password_reset, params[:token])
    redirect_to new_password_path, alert: "O link expirou. Peça um novo." unless @user
  end
end
