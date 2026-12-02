# Ligar / desligar o Google Calendar do colaborador autenticado.
module Admin
  class GoogleCalendarController < BaseController
    def show
      @connection = current_user.calendar_connection
      @configured = Calendars::GoogleOAuth.configured?
    end

    def connect
      state = SecureRandom.hex(16)
      session[:google_oauth_state] = state
      redirect_to Calendars::GoogleOAuth.authorization_url(redirect_uri: callback_admin_google_calendar_url, state: state),
                  allow_other_host: true
    end

    def callback
      expected = session.delete(:google_oauth_state)
      unless expected.present? && ActiveSupport::SecurityUtils.secure_compare(expected, params[:state].to_s) && params[:code].present?
        return redirect_to(admin_google_calendar_path, alert: "A ligação ao Google foi cancelada ou expirou.")
      end

      Calendars::GoogleOAuth.connect!(user: current_user, code: params[:code], redirect_uri: callback_admin_google_calendar_url)
      redirect_to admin_google_calendar_path, notice: "Google Calendar ligado."
    rescue Signet::AuthorizationError => error
      Rails.logger.warn("[GoogleCalendar] OAuth falhou: #{error.message}")
      redirect_to admin_google_calendar_path, alert: "Não foi possível ligar ao Google. Tente novamente."
    end

    def destroy
      current_user.calendar_connection&.destroy
      redirect_to admin_google_calendar_path, notice: "Google Calendar desligado."
    end
  end
end
