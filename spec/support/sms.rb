# SMS de teste: em vez de enviar, Messaging::SmsProviders::Test guarda cada mensagem
# em `deliveries` (ver ENV["SMS_PROVIDER"] em rails_helper).
module SmsHelpers
  def sent_sms = Messaging::SmsProviders::Test.deliveries

  # Código de 6 dígitos do último SMS enviado.
  def last_sms_code = sent_sms.last&.fetch(:body)&.[](/\b(\d{6})\b/, 1)
end

RSpec.configure do |config|
  config.include SmsHelpers
  config.before { Messaging::SmsProviders::Test.deliveries.clear }
end
