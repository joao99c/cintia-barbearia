class BookingMailer < ApplicationMailer
  before_action :load_booking

  def verification_code
    @code = params[:code]
    mail to: @booking.client.email, subject: default_i18n_subject(business: @business.name, code: @code)
  end

  def confirmed
    mail to: @booking.client.email, subject: default_i18n_subject(business: @business.name)
  end

  def cancelled
    mail to: @booking.client.email, subject: default_i18n_subject(business: @business.name)
  end

  private

  def load_booking
    @booking = params[:booking]
    @business = Business.current
    @starts_at = @booking.starts_at.in_time_zone(@business.zone)
  end
end
