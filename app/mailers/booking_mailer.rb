class BookingMailer < ApplicationMailer
  before_action :load_booking

  def verification_code
    @code = params[:code]
    mail to: @booking.client.email, subject: "#{@business.name}: o seu código é #{@code}"
  end

  def confirmed
    mail to: @booking.client.email, subject: "#{@business.name}: marcação confirmada"
  end

  def cancelled
    mail to: @booking.client.email, subject: "#{@business.name}: marcação cancelada"
  end

  private

  def load_booking
    @booking = params[:booking]
    @business = Business.current
    @starts_at = @booking.starts_at.in_time_zone(@business.zone)
  end
end
