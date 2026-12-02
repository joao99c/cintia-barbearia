# Base do widget público de marcação (sem login).
# Todas as respostas vivem dentro de <turbo-frame id="booking">, por isso o mesmo
# fluxo funciona embutido no website (janela/modal) ou numa página própria (/marcar).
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
