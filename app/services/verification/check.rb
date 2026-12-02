# Caso de uso: validar o código introduzido pelo cliente e confirmar a marcação.
module Verification
  class Check < ApplicationCommand
    def initialize(booking:, code:)
      @booking = booking
      @code = code.to_s
    end

    def call
      return failure(I18n.t("commands.verification.check.expired_hold")) if @booking.hold_expired? || @booking.expired?
      return success(@booking) if @booking.confirmed?

      codes = @booking.verification_codes.usable.to_a
      return failure(I18n.t("commands.verification.check.no_codes")) if codes.empty?

      match = codes.find { |candidate| candidate.matches?(@code) }
      unless match
        codes.each(&:register_attempt!)
        return failure(I18n.t("commands.verification.check.wrong_code"))
      end

      match.consume!
      Bookings::Transition.call(booking: @booking, to: "confirmed", by: :client)
    end
  end
end
