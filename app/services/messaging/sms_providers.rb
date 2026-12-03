require "net/http"

# Sending SMS with interchangeable providers.
#
# - Strategy (GoF): every provider responds to #deliver(to:, body:).
# - Factory Method: SmsProviders.build picks the class from SMS_PROVIDER.
# - Adapter: each class translates the provider's API into that common interface.
#
# To switch provider (e.g. Intel Telecom), create a new adapter
# and register it in PROVIDERS. The rest of the app doesn't change.
module Messaging
  module SmsProviders
    class DeliveryError < StandardError; end

    def self.build(name = ENV.fetch("SMS_PROVIDER", "log"))
      PROVIDERS.fetch(name.to_s) { raise ArgumentError, "Fornecedor de SMS desconhecido: #{name}" }.new
    end

    # Common interface (Template Method: #deliver validates and logs; #transmit is the variable step).
    class Base
      MAX_LENGTH = 320

      def deliver(to:, body:)
        raise DeliveryError, "Invalid number" unless PhoneNumber.new(to).valid?

        transmit(to: to, body: body.to_s.first(MAX_LENGTH))
        Rails.logger.info("[SMS:#{self.class.name.demodulize}] sent to #{to.to_s[0..-5]}****")
        true
      end

      private

      def transmit(to:, body:) = raise(NotImplementedError)

      def sender_name = ENV.fetch("SMS_SENDER_NAME", "Barbearia").first(11)
    end

    # Development: sends nothing, writes to the log (including the code).
    class Log < Base
      private

      def transmit(to:, body:)
        Rails.logger.info("\n========== SMS to #{to} ==========\n#{body}\n====================================")
      end
    end

    # Tests: keeps messages in a list instead of sending them
    # (like ActionMailer::Base.deliveries). See spec/support/sms.rb.
    class Test < Base
      def self.deliveries = @deliveries ||= []

      private

      def transmit(to:, body:)
        self.class.deliveries << { to: to, body: body }
      end
    end

    # Twilio Programmable Messaging (REST API, no gem).
    class Twilio < Base
      private

      def transmit(to:, body:)
        sid = ENV.fetch("TWILIO_ACCOUNT_SID")
        uri = URI("https://api.twilio.com/2010-04-01/Accounts/#{sid}/Messages.json")
        request = Net::HTTP::Post.new(uri)
        request.basic_auth(sid, ENV.fetch("TWILIO_AUTH_TOKEN"))
        request.set_form_data("To" => to, "From" => ENV.fetch("TWILIO_FROM", sender_name), "Body" => body)

        response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 10) { |http| http.request(request) }
        raise DeliveryError, "Twilio #{response.code}: #{response.body.to_s.first(200)}" unless response.is_a?(Net::HTTPSuccess)
      end
    end

    PROVIDERS = { "log" => Log, "test" => Test, "twilio" => Twilio }.freeze
  end
end
