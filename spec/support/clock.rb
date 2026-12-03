# "Now" for every spec: Tuesday, 1 December 2026, 09:00 in Lisbon.
# Fixtures (bookings, opening hours) are written around this date.
# A spec can travel to another time with travel_to; with `real_time: true` there is no travel.
module TestClock
  ZONE = ActiveSupport::TimeZone["Lisbon"]
  NOW = ZONE.local(2026, 12, 1, 9, 0)

  def lisbon(string) = TestClock::ZONE.parse(string)
end

RSpec.configure do |config|
  config.include ActiveSupport::Testing::TimeHelpers
  config.include TestClock
  config.before { |example| travel_to(TestClock::NOW) unless example.metadata[:real_time] }
  config.after { travel_back }
end
