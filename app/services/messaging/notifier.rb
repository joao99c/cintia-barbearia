# Fachada (Facade) para todas as mensagens enviadas ao cliente sobre uma marcação.
# Decide o canal (SMS / email) e delega:
#   - SMS  -> Messaging::SmsProviders (Strategy + Factory)
#   - Email -> BookingMailer
module Messaging
  class Notifier
    include Rails.application.routes.url_helpers

    def initialize(booking, business: Business.current)
      @booking = booking
      @business = business
    end

    def verification_code(code, channel:)
      if channel == "sms"
        sms(:verification_code, code: code, minutes: VerificationCode::TTL.in_minutes.to_i)
      else
        BookingMailer.with(booking: @booking, code: code).verification_code.deliver_later
      end
    end

    def confirmed
      sms(:confirmed, when: when_label, service: @booking.service.name, url: manage_url)
      BookingMailer.with(booking: @booking).confirmed.deliver_later if @booking.client.email.present?
    end

    def cancelled
      sms(:cancelled, when: when_label)
      BookingMailer.with(booking: @booking).cancelled.deliver_later if @booking.client.email.present?
    end

    def reminder
      sms(:reminder, time: I18n.l(@booking.starts_at.in_time_zone(@business.zone), format: :hour), url: manage_url)
    end

    private

    # Textos em config/locales/messages.pt-PT.yml (messaging.sms.*).
    def sms(key, **values)
      body = I18n.t("messaging.sms.#{key}", business: @business.name, **values)
      SmsProviders.build.deliver(to: @booking.client.phone, body: body)
    end

    def when_label
      I18n.l(@booking.starts_at.in_time_zone(@business.zone), format: :short)
    end

    def manage_url
      manage_booking_url(@booking.token, **ActionMailer::Base.default_url_options)
    end
  end
end
