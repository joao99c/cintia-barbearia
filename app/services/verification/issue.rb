# Use case: generate and send the confirmation code for an online booking.
# The same code goes by SMS and/or email, depending on the shop's settings.
module Verification
  class Issue < ApplicationCommand
    MAX_PER_HOUR = 5

    def initialize(booking:, business: Business.current)
      @booking = booking
      @business = business
    end

    def call
      destinations = channels.filter_map { |channel| [ channel, destination_for(channel) ] if destination_for(channel).present? }
      return failure(I18n.t("commands.verification.issue.no_destination")) if destinations.empty?
      return failure(I18n.t("commands.verification.issue.too_many")) if too_many_requests?(destinations)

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
      Rails.logger.error("[Verification] delivery failed: #{error.message}")
      failure(I18n.t("commands.verification.issue.delivery_failed"))
    end

    private

    def channels
      list = @business.channels_for_verification
      # If the shop asks for email but the client gave none, fall back to SMS.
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
