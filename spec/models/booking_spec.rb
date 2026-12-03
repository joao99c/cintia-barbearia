require "rails_helper"

RSpec.describe Booking do
  describe "database constraint (bookings_no_overlap)" do
    def create_in_savepoint(&) = Booking.transaction(requires_new: true, &)

    it "prevents two overlapping active bookings for the same member" do
      expect { create_in_savepoint { book(:haircut, at: "2026-12-02 10:15") } }.to raise_error(ActiveRecord::ExclusionViolation)
    end

    it "also counts pending ones" do
      expect { create_in_savepoint { book(:haircut, at: "2026-12-02 11:00", with: users(:rui)) } }
        .to raise_error(ActiveRecord::ExclusionViolation)
    end

    it "allows another member at the same time" do
      expect(book(:haircut, at: "2026-12-02 10:00", with: users(:rui), client: clients(:blocked))).to be_persisted
    end

    it "ignores cancelled ones (the cancelled fixture is at the same time as the confirmed one)" do
      expect(bookings(:cancelled).starts_at).to eq bookings(:confirmed).starts_at
    end

    it "allows booking right after another booking" do
      expect(book(:haircut, at: "2026-12-02 10:30")).to be_persisted
    end
  end

  describe "state machine" do
    it "pending can be confirmed, cancelled or expire" do
      expect(bookings(:pending).allowed_transitions).to eq %w[confirmed cancelled expired]
    end

    it "confirming records the time" do
      booking = bookings(:pending)
      booking.transition_to!("confirmed")
      expect(booking.reload).to have_attributes(status: "confirmed", confirmed_at: Time.current)
    end

    it "rejects invalid transitions" do
      expect { bookings(:cancelled).transition_to!("confirmed") }.to raise_error(Booking::InvalidTransition)
    end
  end

  describe ".expire_stale_holds!" do
    it "expires pending holds past their deadline" do
      travel_to lisbon("2026-12-01 09:06")
      Booking.expire_stale_holds!
      expect(bookings(:pending).reload).to be_expired
    end

    it "leaves holds still within their deadline" do
      Booking.expire_stale_holds!
      expect(bookings(:pending).reload).to be_pending
    end
  end

  describe ".occupying" do
    it "includes confirmed ones and pending ones within the deadline" do
      expect(Booking.occupying).to contain_exactly(bookings(:confirmed), bookings(:pending))
    end

    it "stops including the pending one once the deadline passes" do
      travel_to lisbon("2026-12-01 09:06")
      expect(Booking.occupying).to contain_exactly(bookings(:confirmed))
    end
  end

  describe "#cancellable_by_client?" do
    it "can cancel more than 24 hours ahead (tomorrow at 10:00 = 25 h)" do
      expect(bookings(:confirmed)).to be_cancellable_by_client
    end

    it "cannot with less than 24 hours (tomorrow at 08:00 = 23 h)" do
      expect(book(:haircut, at: "2026-12-02 08:00", with: users(:rui))).not_to be_cancellable_by_client
    end

    it "cannot once cancelled" do
      expect(bookings(:cancelled)).not_to be_cancellable_by_client
    end
  end
end
