require "rails_helper"

RSpec.describe BookingMessageJob do
  let(:booking) { bookings(:confirmed) }

  it "sends the confirmation by SMS and email" do
    expect { described_class.perform_now(booking.id, "confirmed") }
      .to have_enqueued_mail(BookingMailer, :confirmed)
    expect(sent_sms.last).to include(to: booking.client.phone)
    expect(sent_sms.last[:body]).to include(booking.service.name, "/b/#{booking.token}")
  end

  it "sends the cancellation by SMS and email" do
    expect { described_class.perform_now(booking.id, "cancelled") }
      .to have_enqueued_mail(BookingMailer, :cancelled)
    expect(sent_sms.size).to eq 1
  end

  it "sends the reminder by SMS only" do
    expect { described_class.perform_now(booking.id, "reminder") }.not_to have_enqueued_mail
    expect(sent_sms.last[:body]).to include("/b/#{booking.token}")
  end

  it "skips the email when the client has none" do
    booking.client.update!(email: nil)

    expect { described_class.perform_now(booking.id, "confirmed") }.not_to have_enqueued_mail
    expect(sent_sms.size).to eq 1
  end

  it "does nothing for an unknown message or a deleted booking" do
    described_class.perform_now(booking.id, "destroy")
    described_class.perform_now(0, "confirmed")

    expect(sent_sms).to be_empty
  end
end
