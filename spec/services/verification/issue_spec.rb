require "rails_helper"

RSpec.describe Verification::Issue do
  let(:booking) { reserve_online.first }

  it "limits to 5 codes per hour for the same number" do
    results = Array.new(5) { described_class.call(booking: booking) } # the 1st was sent when reserving
    expect(results.first(4)).to all(be_success)
    expect(results.last.error).to eq I18n.t("commands.verification.issue.too_many")
  end

  it "with email verification, sends the code by email and not by SMS" do
    Business.current.update!(verification_channel: "email")
    booking.client.update!(email: "ana@example.com")
    sent_sms.clear
    expect { described_class.call(booking: booking) }.to have_enqueued_mail(BookingMailer, :verification_code)
    expect(sent_sms).to be_empty
  end

  it "with email verification but no client email, falls back to SMS" do
    booking # create the booking (and the 1st SMS) before clearing
    Business.current.update!(verification_channel: "email")
    sent_sms.clear
    described_class.call(booking: booking)
    expect(sent_sms.size).to eq 1
  end
end
