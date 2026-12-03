require "rails_helper"

RSpec.describe Bookings::Transition do
  it "staff mark a confirmed booking as completed" do
    result = described_class.call(booking: bookings(:confirmed), to: "completed")
    expect(result).to be_success
    expect(bookings(:confirmed).reload).to be_completed
  end

  it "rejects transitions that make no sense (cancelled → confirmed)" do
    result = described_class.call(booking: bookings(:cancelled), to: "confirmed")
    expect(result).to be_failure
  end

  it "cancelling notifies the client" do
    expect { described_class.call(booking: bookings(:confirmed), to: "cancelled") }
      .to have_enqueued_job(BookingMessageJob).with(bookings(:confirmed).id, "cancelled")
  end

  it "the client cannot cancel online with less than 24 hours" do
    booking = book(:haircut, at: "2026-12-02 08:00", with: users(:rui))
    result = described_class.call(booking: booking, to: "cancelled", by: :client)
    expect(result.error).to eq I18n.t("commands.bookings.transition.too_late")
  end

  it "staff can cancel even at the last minute" do
    booking = book(:haircut, at: "2026-12-02 08:00", with: users(:rui))
    expect(described_class.call(booking: booking, to: "cancelled", by: :staff)).to be_success
  end
end
