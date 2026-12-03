require "rails_helper"

RSpec.describe Verification::Check do
  let(:reservation) { reserve_online }
  let(:booking) { reservation.first }
  let(:code) { reservation.last }

  def check(value) = described_class.call(booking: booking, code: value)

  def wrong_code = format("%06d", (code.to_i + 1) % 1_000_000)

  it "the right code confirms the booking" do
    expect(check(code)).to be_success
    expect(booking.reload).to be_confirmed
  end

  it "confirming marks the client's phone as verified" do
    check(code)
    expect(booking.client.reload.phone_verified_at).to eq Time.current
  end

  it "accepts the code with spaces (pasted from the SMS)" do
    expect(check(code.chars.each_slice(3).map(&:join).join(" "))).to be_success
  end

  it "a wrong code does not confirm and counts the attempt" do
    result = check(wrong_code)
    expect(result.error).to eq I18n.t("commands.verification.check.wrong_code")
    expect(booking.reload).to be_pending
    expect(booking.verification_codes.sole.attempts).to eq 1
  end

  it "after 5 wrong attempts, not even the right code works" do
    5.times { check(wrong_code) }
    expect(check(code).error).to eq I18n.t("commands.verification.check.no_codes")
  end

  it "the code stops working after 10 minutes" do
    Business.current.update!(hold_minutes: 15)
    booking
    travel 11.minutes
    expect(check(code).error).to eq I18n.t("commands.verification.check.no_codes")
  end

  it "if the temporary hold expired, asks to pick the time again" do
    booking
    travel 11.minutes
    expect(check(code).error).to eq I18n.t("commands.verification.check.expired_hold")
  end

  it "the same code cannot confirm another booking twice (it is spent)" do
    check(code)
    expect(booking.verification_codes.sole.consumed_at).to be_present
  end
end
