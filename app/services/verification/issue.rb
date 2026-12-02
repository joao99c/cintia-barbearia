# Caso de uso: gerar e enviar o código de confirmação de uma marcação online.
# O mesmo código é enviado por SMS e/ou email, conforme as definições da barbearia.
module Verification
  class Issue < ApplicationCommand
    MAX_PER_HOUR = 5

    def initialize(booking:, business: Business.current)
      @booking = booking
      @business = business
    end

    def call
      destinations = channels.filter_map { |channel| [ channel, destination_for(channel) ] if destination_for(channel).present? }
      return failure("Indique um contacto válido para receber o código.") if destinations.empty?
      return failure("Pediu demasiados códigos. Tente de novo dentro de uma hora.") if too_many_requests?(destinations)

      code = VerificationCode.generate_code
      destinations.each do |channel, destination|
        @booking.verification_codes.create!(
          channel: channel, destination: destination,
          code_digest: VerificationCode.digest(code), expires_at: VerificationCode::TTL.from_now
        )
        Messaging::Notifier.new(@booking).verification_code(code, channel: channel)
      end
      success(destinations.map(&:first))
    rescue Messaging::SmsProviders::DeliveryError => error
      Rails.logger.error("[Verification] envio falhou: #{error.message}")
      failure("Não foi possível enviar o código. Confirme o número ou tente mais tarde.")
    end

    private

    def channels
      list = @business.channels_for_verification
      # Se a barbearia pede email mas o cliente não o deu, usa o SMS.
      list = [ "sms" ] if list == [ "email" ] && @booking.client.email.blank?
      list
    end

    def destination_for(channel)
      channel == "sms" ? @booking.client.phone : @booking.client.email
    end

    def too_many_requests?(destinations)
      destinations.any? { |_, destination| VerificationCode.sent_to_since(destination, 1.hour.ago).count >= MAX_PER_HOUR }
    end
  end
end
