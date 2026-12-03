# "Agora" de todos os specs: terça-feira, 1 de dezembro de 2026, 09:00 em Lisboa.
# As fixtures (marcações, horários) estão escritas à volta desta data.
# Um spec pode viajar para outra hora com travel_to; com `real_time: true` não há viagem.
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
