require "rails_helper"

# Core of the free-time calculation (plain Ruby: opening hours and busy times as Time).
RSpec.describe Availability::Calculator do
  min = 60
  day = Time.utc(2026, 12, 8) # Tuesday

  def at(hour, minute = 0) = Time.utc(2026, 12, 8, hour, minute)

  def interval(from, to) = Availability::Interval.new(from, to)

  def slots(opening: [ interval(at(9), at(12)) ], busy: [], duration: 30 * 60, step: 15 * 60, not_before: Time.utc(2026, 12, 8), buffer: 0)
    described_class.new(opening:, busy:, duration:, step:, not_before:, buffer:).slots.map { |time| time.strftime("%H:%M") }
  end

  it "on a free day offers every 15-minute time that fits" do
    expect(slots(opening: [ interval(at(9), at(10)) ])).to eq %w[09:00 09:15 09:30]
  end

  it "the service must end before closing" do
    expect(slots(opening: [ interval(at(9), at(10)) ], duration: 45 * min)).to eq %w[09:00 09:15]
  end

  it "a booking blocks overlapping times but not adjacent ones" do
    result = slots(busy: [ interval(at(10), at(10, 30)) ])
    expect(result).not_to include("09:45", "10:00", "10:15")
    expect(result).to include("09:30", "10:30")
  end

  it "the buffer between clients pushes neighbouring times away" do
    result = slots(busy: [ interval(at(10), at(10, 30)) ], buffer: 15 * min)
    expect(result).not_to include("09:30", "10:30")
    expect(result).to include("09:15", "10:45")
  end

  it "the minimum notice hides times that are too soon" do
    expect(slots(not_before: at(10, 5)).first).to eq "10:15"
  end

  it "respects the lunch break" do
    expect(slots(opening: [ interval(at(9), at(10)), interval(at(14), at(15)) ], duration: 60 * min)).to eq %w[09:00 14:00]
  end

  it "a full-day absence leaves no times" do
    expect(slots(busy: [ interval(day, day + 1.day) ])).to be_empty
  end

  it "rejects invalid durations" do
    expect { slots(duration: 0) }.to raise_error(ArgumentError)
  end
end
