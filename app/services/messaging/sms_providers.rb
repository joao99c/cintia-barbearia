require "net/http"

# Envio de SMS com fornecedores intercambiáveis.
#
# - Strategy (GoF): todos os fornecedores respondem a #deliver(to:, body:).
# - Factory Method: SmsProviders.build escolhe a classe a partir de SMS_PROVIDER.
# - Adapter: cada classe traduz a API do fornecedor para essa interface comum.
#
# Para trocar de fornecedor (ex.: Intel Telecom), basta criar um adaptador novo
# e registá-lo em PROVIDERS. O resto da aplicação não muda.
module Messaging
  module SmsProviders
    class DeliveryError < StandardError; end

    def self.build(name = ENV.fetch("SMS_PROVIDER", "log"))
      PROVIDERS.fetch(name.to_s) { raise ArgumentError, "Fornecedor de SMS desconhecido: #{name}" }.new
    end

    # Interface comum (Template Method: #deliver valida e regista; #transmit é o passo variável).
    class Base
      MAX_LENGTH = 320

      def deliver(to:, body:)
        raise DeliveryError, "Número inválido" unless PhoneNumber.new(to).valid?

        transmit(to: to, body: body.to_s.first(MAX_LENGTH))
        Rails.logger.info("[SMS:#{self.class.name.demodulize}] enviado para #{to.to_s[0..-5]}****")
        true
      end

      private

      def transmit(to:, body:) = raise(NotImplementedError)

      def sender_name = ENV.fetch("SMS_SENDER_NAME", "Barbearia").first(11)
    end

    # Desenvolvimento: não envia nada, escreve no log (incluindo o código).
    class Log < Base
      private

      def transmit(to:, body:)
        Rails.logger.info("\n========== SMS para #{to} ==========\n#{body}\n====================================")
      end
    end

    # Testes: guarda as mensagens numa lista em vez de as enviar
    # (como ActionMailer::Base.deliveries). Ver spec/support/sms.rb.
    class Test < Base
      def self.deliveries = @deliveries ||= []

      private

      def transmit(to:, body:)
        self.class.deliveries << { to: to, body: body }
      end
    end

    # Twilio Programmable Messaging (API REST, sem gem).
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
