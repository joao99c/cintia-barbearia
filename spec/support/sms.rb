# Test SMS: instead of sending, Messaging::SmsProviders::Test keeps each message
# in `deliveries` (see ENV["SMS_PROVIDER"] in rails_helper).
module SmsHelpers
  def sent_sms = Messaging::SmsProviders::Test.deliveries

  # 6-digit code from the last SMS sent.
  def last_sms_code = sent_sms.last&.fetch(:body)&.[](/\b(\d{6})\b/, 1)
end

RSpec.configure do |config|
  config.include SmsHelpers
  config.before { Messaging::SmsProviders::Test.deliveries.clear }
end
