# Notifies the client (SMS and/or email) when the booking is confirmed or cancelled.
module Subscribers
  class ClientMessages
    def call(event, booking)
      BookingMessageJob.perform_later(booking.id, event.to_s)
    end
  end
end
