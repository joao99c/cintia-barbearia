# Caso de uso: mudar o estado de uma marcação (confirmar, concluir, falta, cancelar)
# e avisar quem precisa de saber (Observer: BookingEvents).
module Bookings
  class Transition < ApplicationCommand
    EVENTS = {
      "confirmed" => :confirmed,
      "cancelled" => :cancelled,
      "completed" => :completed,
      "no_show" => :no_show
    }.freeze

    def initialize(booking:, to:, by: :staff)
      @booking = booking
      @to = to.to_s
      @by = by
    end

    def call
      return failure("Não é possível passar de “#{@booking.status_label}” para este estado.") unless @booking.can_transition_to?(@to)
      return failure("Já não é possível cancelar online. Contacte a barbearia.") if client_cancelling_too_late?

      @booking.transition_to!(@to)
      @booking.client.mark_phone_verified! if @to == "confirmed" && @booking.from_online?
      BookingEvents.publish(EVENTS.fetch(@to), @booking) if EVENTS.key?(@to)
      success(@booking)
    end

    private

    def client_cancelling_too_late?
      @by == :client && @to == "cancelled" && !@booking.cancellable_by_client?
    end
  end
end
