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
        sms("#{@business.name}: o seu código é #{code}. Válido durante 10 minutos.")
      else
        BookingMailer.with(booking: @booking, code: code).verification_code.deliver_later
      end
    end

    def confirmed
      sms("#{@business.name}: marcação confirmada para #{when_label} (#{@booking.service.name}). Gerir: #{manage_url}")
      BookingMailer.with(booking: @booking).confirmed.deliver_later if @booking.client.email.present?
    end

    def cancelled
      sms("#{@business.name}: a sua marcação de #{when_label} foi cancelada.")
      BookingMailer.with(booking: @booking).cancelled.deliver_later if @booking.client.email.present?
    end

    def reminder
      sms("#{@business.name}: lembrete da sua marcação amanhã às #{@booking.starts_at.in_time_zone(@business.zone).strftime('%H:%M')}. Gerir: #{manage_url}")
    end

    private

    def sms(text)
      SmsProviders.build.deliver(to: @booking.client.phone, body: text)
    end

    def when_label
      I18n.l(@booking.starts_at.in_time_zone(@business.zone), format: :short)
    end

    def manage_url
      manage_booking_url(@booking.token, **ActionMailer::Base.default_url_options)
    end
  end
end
