# Lembretes da véspera. Para correr todos os dias (ex.: 18:00) com Solid Queue
# (config/recurring.yml) ou um cron: bin/rails runner "BookingReminderJob.perform_now"
#
# Pode correr várias vezes sem enviar SMS repetidos: cada marcação é "reservada"
# com um update condicional e só quem o faz primeiro envia o lembrete.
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
