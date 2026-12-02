# Passo 5: o cliente introduz o código que recebeu por SMS/email.
module Widget
  class VerificationsController < BaseController
    rate_limit to: 15, within: 10.minutes, only: %i[create resend],
               with: -> { redirect_to widget_start_path, alert: "Demasiadas tentativas. Tente mais tarde." }

    before_action :find_booking!

    def new
      redirect_to manage_booking_path(@booking.token) if @booking.confirmed?
    end

    def create
      result = Verification::Check.call(booking: @booking, code: params[:code])
      if result.success?
        redirect_to manage_booking_path(@booking.token, nova: 1)
      else
        flash.now[:alert] = result.error
        render :new, status: :unprocessable_entity
      end
    end

    def resend
      result = Verification::Issue.call(booking: @booking)
      flash.now[result.success? ? :notice : :alert] = result.success? ? "Enviámos um novo código." : result.error
      render :new, status: (result.success? ? :ok : :unprocessable_entity)
    end
  end
end
