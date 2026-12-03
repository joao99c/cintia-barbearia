require "rails_helper"

RSpec.describe BookingReminderJob do
  it "sends the reminder for tomorrow's confirmed bookings" do
    expect { described_class.perform_now }
      .to have_enqueued_job(BookingMessageJob).with(bookings(:confirmed).id, "reminder").exactly(:once)
  end

  it "sends no reminders for pending holds" do
    described_class.perform_now
    expect(BookingMessageJob).not_to have_been_enqueued.with(bookings(:pending).id, "reminder")
  end

  it "can run twice without repeating the SMS" do
    described_class.perform_now
    expect { described_class.perform_now }.not_to have_enqueued_job(BookingMessageJob)
    expect(bookings(:confirmed).reload.reminder_sent_at).to eq Time.current
  end
end
