require "google/apis/calendar_v3"

# Padrão Adapter (GoF): traduz a API do Google Calendar para a interface simples
# que a aplicação usa (busy_intervals / upsert_event / delete_event).
module Calendars
  class GoogleGateway
    BUSY_CACHE_TTL = 2.minutes
    # Um só pedido ao Google cobre os dias que o widget mostra (Availability::OpenDays),
    # em vez de um pedido por dia escolhido.
    BUSY_WINDOW = Availability::OpenDays::DEFAULT_COUNT.days
    # O cliente espera pela resposta do Google ao escolher o dia: nunca mais do que isto.
    OPEN_TIMEOUT = 3
    READ_TIMEOUT = 5
    Api = Google::Apis::CalendarV3

    def initialize(connection)
      @connection = connection
    end

    # Horas ocupadas no calendário pessoal (ex.: "dentista às 11h") — só início/fim, sem detalhes.
    def busy_intervals(range)
      window = window_for(range)
      busy_in(window)
        .map { |from, to| Availability::Interval.new(Time.zone.at(from), Time.zone.at(to)) }
        .select { |interval| interval.starts_at < range.ends_at && interval.ends_at > range.starts_at }
    rescue Google::Apis::Error, Signet::AuthorizationError, Timeout::Error => error # timeouts chegam como Google::Apis::TransmissionError
      # Se o Google falhar, a agenda continua a funcionar com os dados da app.
      Rails.logger.warn("[GoogleCalendar] freebusy falhou (#{@connection.user_id}): #{error.message}")
      []
    end

    def upsert_event(booking)
      event = build_event(booking)
      result =
        if booking.calendar_event_id.present?
          service.update_event(@connection.calendar_id, booking.calendar_event_id, event)
        else
          service.insert_event(@connection.calendar_id, event)
        end
      result.id
    end

    def delete_event(event_id)
      service.delete_event(@connection.calendar_id, event_id) if event_id.present?
    rescue Google::Apis::ClientError => error
      raise unless error.status_code.in?([ 404, 410 ])
    end

    private

    # Janela fixa a partir de hoje, para que todos os dias do widget partilhem a mesma
    # entrada em cache. Um intervalo fora da janela é pedido tal como vem.
    def window_for(range)
      starts_at = Business.current.zone.now.beginning_of_day
      window = Availability::Interval.new(starts_at, starts_at + BUSY_WINDOW)
      window.cover?(range) ? window : range
    end

    # Guarda só números (segundos), para a cache não depender de classes da aplicação.
    def busy_in(window)
      Rails.cache.fetch([ "gcal-busy", @connection.id, window.starts_at.to_i, window.ends_at.to_i ], expires_in: BUSY_CACHE_TTL) do
        request = Api::FreeBusyRequest.new(
          time_min: window.starts_at.iso8601, time_max: window.ends_at.iso8601,
          items: [ Api::FreeBusyRequestItem.new(id: @connection.calendar_id) ]
        )
        calendar = service.query_freebusy(request).calendars[@connection.calendar_id]
        Array(calendar&.busy).map { |period| [ period.start.to_time.to_i, period.end.to_time.to_i ] }
      end
    end

    def service
      @service ||= Api::CalendarService.new.tap do |api|
        api.authorization = GoogleOAuth.authorized_client(@connection)
        api.client_options.open_timeout_sec = OPEN_TIMEOUT
        api.client_options.read_timeout_sec = READ_TIMEOUT
        api.client_options.send_timeout_sec = READ_TIMEOUT
        api.request_options.retries = 0
      end
    end

    def build_event(booking)
      zone = Business.current.time_zone
      Api::Event.new(
        summary: I18n.t("calendars.event.summary", service: booking.service.name, client: booking.client.first_name),
        description: I18n.t("calendars.event.description", token: booking.token, phone: booking.client.phone_display),
        start: Api::EventDateTime.new(date_time: booking.starts_at.iso8601, time_zone: zone),
        end: Api::EventDateTime.new(date_time: booking.ends_at.iso8601, time_zone: zone),
        extended_properties: Api::Event::ExtendedProperties.new(private: { "booking_id" => booking.id.to_s })
      )
    end
  end
end
