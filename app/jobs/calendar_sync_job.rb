# Cria, atualiza ou apaga o evento no Google Calendar do colaborador.
# Corre em segundo plano com novas tentativas: se o Google falhar, a marcação não se perde.
class CalendarSyncJob < ApplicationJob
  queue_as :default
  retry_on StandardError, wait: :polynomially_longer, attempts: 5

  def perform(booking_id, action)
    booking = Booking.find_by(id: booking_id)
    return unless booking

    gateway = Calendars::GatewayFactory.for(booking.user)

    if action == "delete"
      gateway.delete_event(booking.calendar_event_id)
      booking.update_column(:calendar_event_id, nil)
    else
      event_id = gateway.upsert_event(booking)
      booking.update_column(:calendar_event_id, event_id) if event_id
    end
  end
end
