# Observer pattern (GoF): when something happens to a booking, subscribers
# are notified without the code that changes the booking knowing about them.
#
#   BookingEvents.publish(:confirmed, booking)
#
# To react to a new event, add the subscriber class to the list.
# Names are strings so they stay valid when code reloads in development.
module BookingEvents
  SUBSCRIBERS = {
    confirmed: %w[Subscribers::CalendarSync Subscribers::ClientMessages],
    cancelled: %w[Subscribers::CalendarSync Subscribers::ClientMessages],
    completed: [],
    no_show: []
  }.freeze

  def self.publish(event, booking)
    SUBSCRIBERS.fetch(event, []).each do |subscriber|
      subscriber.constantize.new.call(event, booking)
    rescue StandardError => error
      # A failing subscriber never blocks the booking.
      Rails.logger.error("[BookingEvents] #{subscriber} failed on #{event}: #{error.class}: #{error.message}")
    end
  end
end
