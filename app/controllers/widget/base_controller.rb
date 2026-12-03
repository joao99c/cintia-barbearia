# Base for the public booking widget (no login).
# Every response lives inside <turbo-frame id="booking">, so the same
# flow works embedded in the website (dialog) or on its own page (/book).
module Widget
  class BaseController < ApplicationController
    allow_unauthenticated_access
    layout -> { turbo_frame_request? ? false : "widget" }

    private

    def find_booking!
      @booking = Booking.includes(:service, :user, :client).find_by!(token: params[:token])
    end
  end
end
