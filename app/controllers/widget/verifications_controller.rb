# Step 5: the client enters the code they got by SMS/email.
module Widget
  class VerificationsController < BaseController
    rate_limit to: 15, within: 10.minutes, only: %i[create resend],
               with: -> { redirect_to widget_start_path, alert: t("widget.too_many_attempts") }

    before_action :find_booking!

    def new
      redirect_to manage_booking_path(@booking.token) if @booking.confirmed?
    end

    def create
      result = Verification::Check.call(booking: @booking, code: params[:code])
      if result.success?
        redirect_to manage_booking_path(@booking.token, booked: 1)
      else
        flash.now[:alert] = result.error
        render :new, status: :unprocessable_content
      end
    end

    def resend
      result = Verification::Issue.call(booking: @booking)
      flash.now[result.success? ? :notice : :alert] = result.success? ? t(".sent") : result.error
      render :new, status: (result.success? ? :ok : :unprocessable_content)
    end
  end
end
