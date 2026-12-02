# Avisa o cliente (SMS e/ou email) quando a marcação é confirmada ou cancelada.
module Subscribers
  class ClientMessages
    def call(event, booking)
      BookingMessageJob.perform_later(booking.id, event.to_s)
    end
  end
end
