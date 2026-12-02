require "google/apis/calendar_v3"

# Padrão Adapter (GoF): traduz a API do Google Calendar para a interface simples
# que a aplicação usa (busy_intervals / upsert_event / delete_event).
module Calendars
  class GoogleGateway
    BUSY_CACHE_TTL = 2.minutes
    Api = Google::Apis::CalendarV3

    def initialize(connection)
      @connection = connection
    end

    # Horas ocupadas no calendário pessoal (ex.: "dentista às 11h") — só início/fim, sem detalhes.
    def busy_intervals(range)
      Rails.cache.fetch([ "gcal-busy", @connection.id, range.starts_at.to_i, range.ends_at.to_i ], expires_in: BUSY_CACHE_TTL) do
        request = Api::FreeBusyRequest.new(
          time_min: range.starts_at.iso8601, time_max: range.ends_at.iso8601,
          items: [ Api::FreeBusyRequestItem.new(id: @connection.calendar_id) ]
        )
        calendar = service.query_freebusy(request).calendars[@connection.calendar_id]
        Array(calendar&.busy).map { |period| Availability::Interval.new(period.start.to_time, period.end.to_time) }
      end
    rescue Google::Apis::Error, Signet::AuthorizationError => error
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

    def service
      @service ||= Api::CalendarService.new.tap do |api|
        api.authorization = GoogleOAuth.authorized_client(@connection)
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
