require "rails_helper"

RSpec.describe BookingReminderJob do
  it "envia o lembrete das marcações confirmadas de amanhã" do
    expect { described_class.perform_now }
      .to have_enqueued_job(BookingMessageJob).with(bookings(:confirmada).id, "reminder").exactly(:once)
  end

  it "não envia lembretes de reservas pendentes" do
    described_class.perform_now
    expect(BookingMessageJob).not_to have_been_enqueued.with(bookings(:pendente).id, "reminder")
  end

  it "pode correr duas vezes sem repetir o SMS" do
    described_class.perform_now
    expect { described_class.perform_now }.not_to have_enqueued_job(BookingMessageJob)
    expect(bookings(:confirmada).reload.reminder_sent_at).to eq Time.current
  end
end
