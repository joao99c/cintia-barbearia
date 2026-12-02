# Página da marcação para o cliente: ver, adicionar ao calendário, cancelar.
module Widget
  class ManageController < BaseController
    before_action :find_booking!

    def show
      @just_booked = params[:nova].present?
    end

    def destroy
      result = Bookings::Transition.call(booking: @booking, to: "cancelled", by: :client)
      flash[result.success? ? :notice : :alert] = result.success? ? t(".cancelled") : result.error
      redirect_to manage_booking_path(@booking.token)
    end

    def ics
      send_data CalendarInvite.new(@booking, business).to_ics,
                filename: "#{t(".filename")}-#{@booking.starts_at.strftime('%Y%m%d-%H%M')}.ics",
                type: "text/calendar", disposition: "attachment"
    end
  end
end
