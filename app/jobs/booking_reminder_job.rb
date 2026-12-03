# Day-before reminders. Run daily (e.g. 18:00) with Solid Queue
# (config/recurring.yml) or a cron: bin/rails runner "BookingReminderJob.perform_now"
#
# Can run several times without repeating SMS: each booking is "claimed"
# with a conditional update and only whoever claims it first sends the reminder.
class BookingReminderJob < ApplicationJob
  queue_as :default

  def perform
    business = Business.current
    tomorrow = business.today + 1.day

    Booking.confirmed.on_day(tomorrow, business.zone).where(reminder_sent_at: nil).find_each do |booking|
      claimed = Booking.where(id: booking.id, reminder_sent_at: nil).update_all(reminder_sent_at: Time.current)
      BookingMessageJob.perform_later(booking.id, "reminder") if claimed == 1
    end
  end
end
