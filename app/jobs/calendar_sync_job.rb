# Creates, updates or deletes the event in the member's Google Calendar.
# Runs in the background with retries: if Google fails, the booking is not lost.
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
