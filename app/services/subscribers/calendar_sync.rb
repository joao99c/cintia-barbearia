# Mantém o Google Calendar do colaborador igual à agenda da app.
module Subscribers
  class CalendarSync
    def call(event, booking)
      action = event == :cancelled ? "delete" : "upsert"
      CalendarSyncJob.perform_later(booking.id, action)
    end
  end
end
