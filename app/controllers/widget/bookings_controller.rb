# Passos do widget:
#   1. new      → escolher serviço
#   2. slots    → escolher colaborador, dia e hora
#   3. details  → nome, telemóvel, email
#   4. create   → reserva temporária + envio do código (passa para VerificationsController)
module Widget
  class BookingsController < BaseController
    rate_limit to: 8, within: 10.minutes, only: :create,
               with: -> { redirect_to widget_start_path, alert: t("widget.rate_limited") }

    before_action :load_service, only: %i[slots details create]
    before_action :load_staff, only: %i[slots details create]

    def new
      return redirect_to(widget_slots_path(service_id: params[:service_id])) if params[:service_id].present?

      @categories = ServiceCategory.for_menu
    end

    def slots
      open_days = Availability::OpenDays.new(service: @service, user: @staff, staff: @staff_options)
      @days = open_days.days
      @date = parse_date(params[:date]) || open_days.first_open_date
      @slots = Availability::Query.new(service: @service, user: @staff, date: @date, staff: @staff_options).slots
    end

    def details
      @starts_at = parse_time(params[:starts_at])
      return redirect_to(widget_slots_path(service_id: @service.id)) unless @starts_at && @staff

      @client = Client.new
    end

    def create
      @starts_at = parse_time(params[:starts_at])
      @client = Client.new(client_params)

      unless params[:consent] == "1"
        flash.now[:alert] = t(".consent_required")
        return render(:details, status: :unprocessable_content)
      end

      result = Bookings::Reserve.call(
        service: @service, user: @staff, starts_at: @starts_at,
        client_attributes: client_params.to_h.symbolize_keys, notes: params[:notes]
      )

      if result.failure?
        flash.now[:alert] = result.error
        return render(:details, status: :unprocessable_content)
      end

      booking = result.value
      if booking.confirmed?
        redirect_to manage_booking_path(booking.token, nova: 1)
      else
        redirect_to widget_verification_path(booking.token)
      end
    end

    private

    def load_service
      @service = Service.active.find(params[:service_id])
    end

    def load_staff
      # Carregada uma só vez e partilhada por OpenDays e Query.
      @staff_options = @service.staff_for_availability
      @staff = @staff_options.find { |member| member.id == params[:staff_id].to_i } if params[:staff_id].present?
    end

    def client_params
      params.fetch(:client, {}).permit(:name, :phone, :email)
    end

    def parse_date(value)
      Date.iso8601(value.to_s)
    rescue Date::Error
      nil
    end

    def parse_time(value)
      business.zone.iso8601(value.to_s)
    rescue ArgumentError
      nil
    end
  end
end
