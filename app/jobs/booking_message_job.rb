# Envia ao cliente a mensagem correspondente a um evento da marcação.
class BookingMessageJob < ApplicationJob
  queue_as :default
  retry_on Messaging::SmsProviders::DeliveryError, wait: 1.minute, attempts: 3

  KINDS = %w[confirmed cancelled reminder].freeze

  def perform(booking_id, kind)
    booking = Booking.find_by(id: booking_id)
    return unless booking && KINDS.include?(kind)

    Messaging::Notifier.new(booking).public_send(kind)
  end
end
