require "rails_helper"

RSpec.describe Availability::Query do
  # Tuesday 1/12 is "now" (09:00). Wednesday 2/12 has Cíntia's confirmed booking
  # at 10:00 and Rui's pending one at 11:00. Thursday 3/12 is free.
  def times(date, service: services(:haircut), user: nil)
    described_class.new(service: service, date: Date.parse(date), user: user).slots
                   .map { |slot| slot.starts_at.in_time_zone(TestClock::ZONE).strftime("%H:%M") }
  end

  it "offers 15-minute times as long as the service fits before closing" do
    result = times("2026-12-03", user: users(:cintia))
    expect(result.first(3)).to eq %w[09:00 09:15 09:30]
    expect(result.last).to eq "20:30"
  end

  it "does not offer times that overlap a confirmed booking" do
    result = times("2026-12-02", user: users(:cintia))
    expect(result).not_to include("09:45", "10:00", "10:15")
    expect(result).to include("09:30", "10:30")
  end

  it "a pending hold takes the time while within its deadline" do
    expect(times("2026-12-02", user: users(:rui))).not_to include("11:00")
  end

  it "when the pending hold expires, the time is free again" do
    travel_to lisbon("2026-12-01 09:06")
    expect(times("2026-12-02", user: users(:rui))).to include("11:00")
  end

  it "respects the minimum notice (60 minutes) on the same day" do
    expect(times("2026-12-01", user: users(:cintia)).first).to eq "10:00"
  end

  it "no times on days off (Sunday and Monday)" do
    expect(times("2026-12-06")).to be_empty
    expect(times("2026-12-07")).to be_empty
  end

  it "does not allow booking beyond the maximum days ahead" do
    expect(times((TestClock::NOW.to_date + 61).iso8601)).to be_empty
  end

  it "a member's vacation removes their times but not other people's" do
    TimeOff.create!(user: users(:cintia), kind: "vacation", starts_at: lisbon("2026-12-03 00:00"), ends_at: lisbon("2026-12-04 00:00"))
    expect(times("2026-12-03", user: users(:cintia))).to be_empty
    expect(times("2026-12-03", user: users(:rui))).not_to be_empty
  end

  it "a whole-shop closure (no member) removes everyone's times" do
    TimeOff.create!(user: nil, kind: "closure", starts_at: lisbon("2026-12-03 00:00"), ends_at: lisbon("2026-12-04 00:00"))
    expect(times("2026-12-03")).to be_empty
  end

  it "only offers members who do the service" do
    slots = described_class.new(service: services(:hot_towel_shave), date: Date.parse("2026-12-03")).slots
    expect(slots.map(&:user).uniq).to eq [ users(:cintia) ]
  end

  it "with anyone, assigns the time to whoever has fewer bookings that day" do
    book(:haircut, at: "2026-12-03 10:00")
    book(:haircut, at: "2026-12-03 11:00")
    slot = described_class.new(service: services(:haircut), date: Date.parse("2026-12-03")).slots
                          .find { |candidate| candidate.starts_at == lisbon("2026-12-03 15:00") }
    expect(slot.user).to eq users(:rui)
  end

  it "with anyone, each time appears only once" do
    slots = described_class.new(service: services(:haircut), date: Date.parse("2026-12-03")).slots
    expect(slots.map(&:starts_at)).to eq slots.map(&:starts_at).uniq
  end
end
