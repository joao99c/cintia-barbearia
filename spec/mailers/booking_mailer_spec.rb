require "rails_helper"

RSpec.describe BookingMailer do
  let(:booking) { bookings(:confirmed) }
  let(:business) { businesses(:shop) }

  it "sends the verification code" do
    mail = described_class.with(booking: booking, code: "123456").verification_code

    expect(mail.to).to eq [ booking.client.email ]
    expect(mail.subject).to eq I18n.t("booking_mailer.verification_code.subject", business: business.name, code: "123456")
    expect(mail.body.encoded).to include("123456")
  end

  it "confirms the booking with a link to manage it" do
    mail = described_class.with(booking: booking).confirmed

    expect(mail.subject).to eq I18n.t("booking_mailer.confirmed.subject", business: business.name)
    expect(mail.body.encoded).to include(booking.service.name, "/b/#{booking.token}")
  end

  it "tells the client the booking was cancelled" do
    mail = described_class.with(booking: booking).cancelled

    expect(mail.to).to eq [ booking.client.email ]
    expect(mail.subject).to eq I18n.t("booking_mailer.cancelled.subject", business: business.name)
  end
end
