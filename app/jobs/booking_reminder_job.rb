# Lembretes da véspera. Para correr todos os dias (ex.: 18:00) com Solid Queue
# (config/recurring.yml) ou um cron: bin/rails runner "BookingReminderJob.perform_now"
class BookingReminderJob < ApplicationJob
  queue_as :default

  def perform
    business = Business.current
    tomorrow = business.today + 1.day

    Booking.confirmed.on_day(tomorrow, business.zone).find_each do |booking|
      BookingMessageJob.perform_later(booking.id, "reminder")
    end
  end
end
