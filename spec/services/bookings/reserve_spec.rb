require "rails_helper"

RSpec.describe Bookings::Reserve do
  let(:client_attributes) { { name: "Ana Silva", phone: "913 000 111" } }

  def reserve(at: "2026-12-03 10:00", user: users(:cintia), service: services(:haircut), **options)
    described_class.call(service: service, user: user, starts_at: lisbon(at), client_attributes: client_attributes, **options)
  end

  context "online, with code confirmation (the shop's settings)" do
    it "holds the time as pending for 10 minutes" do
      booking = reserve.value
      expect(booking).to be_pending
      expect(booking.hold_expires_at).to eq 10.minutes.from_now
      expect(booking.price_cents).to eq 1400
    end

    it "sends a 6-digit code by SMS to the normalized number" do
      reserve
      expect(sent_sms.size).to eq 1
      expect(sent_sms.last[:to]).to eq "+351913000111"
      expect(last_sms_code).to match(/\A\d{6}\z/)
    end

    it "stores only the code's HMAC, never the code" do
      booking = reserve.value
      code = booking.verification_codes.sole
      expect(code.code_digest).not_to include(last_sms_code)
      expect(code).to be_matches(last_sms_code)
    end

    it "creates the client by phone number" do
      expect { reserve }.to change(Client, :count).by(1)
      expect(Client.find_by(phone: "+351913000111").name).to eq "Ana Silva"
    end

    it "reuses the existing client with the same phone number" do
      client_attributes[:phone] = "912 000 001"
      expect { reserve }.not_to change(Client, :count)
    end
  end

  it "without code confirmation in the settings, it is confirmed at once and sends no code" do
    Business.current.update!(require_verification: false)
    expect(reserve.value).to be_confirmed
    expect(sent_sms).to be_empty
  end

  it "a walk-in (staff) booking is confirmed at once" do
    expect(reserve(source: "staff").value).to be_confirmed
  end

  it "rejects blocked numbers" do
    client_attributes[:phone] = "912 000 002"
    result = reserve
    expect(result).to be_failure
    expect(result.error).to eq I18n.t("commands.bookings.reserve.blocked")
  end

  it "rejects a time already taken" do
    result = reserve(at: "2026-12-02 10:00")
    expect(result.error).to eq I18n.t("commands.bookings.reserve.unavailable")
  end

  it "rejects times outside opening hours" do
    expect(reserve(at: "2026-12-03 08:00")).to be_failure
  end

  it "if another request takes the time at the same instant, the database rejects it and the client is told" do
    taken = bookings(:confirmed).starts_at
    allow_any_instance_of(Availability::Query).to receive(:slots).and_return([ Availability::Query::Slot.new(taken, users(:cintia)) ])
    result = reserve(at: "2026-12-02 10:00")
    expect(result.error).to eq I18n.t("commands.bookings.reserve.just_taken")
  end

  it "if the SMS fails, cancels the hold to free the time" do
    allow_any_instance_of(Messaging::SmsProviders::Test).to receive(:transmit).and_raise(Messaging::SmsProviders::DeliveryError, "rede")
    result = reserve
    expect(result.error).to eq I18n.t("commands.verification.issue.delivery_failed")
    expect(Client.find_by!(phone: "+351913000111").bookings.sole).to be_cancelled
  end
end
