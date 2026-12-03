# Keeps the member's Google Calendar in line with the app's agenda.
module Subscribers
  class CalendarSync
    def call(event, booking)
      action = event == :cancelled ? "delete" : "upsert"
      CalendarSyncJob.perform_later(booking.id, action)
    end
  end
end
