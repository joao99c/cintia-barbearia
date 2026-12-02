module Admin
  class BookingsController < BaseController
    before_action :set_booking, only: %i[show edit update destroy transition]

    def index
      @status = params[:status].presence_in(Booking::STATUSES)
      @from = (Date.iso8601(params[:from].to_s) rescue business.today)
      scope = visible_bookings.includes(:client, :service, :user).where("starts_at >= ?", business.zone.local(@from.year, @from.month, @from.day))
      scope = @status ? scope.where(status: @status) : scope.where.not(status: "expired")
      @bookings = scope.chronological.limit(100)
    end

    def show; end

    # Marcação feita pela barbearia (telefone, ao balcão): fica logo confirmada.
    def new
      @services = Service.active.ordered.includes(:service_category)
      @service = Service.find_by(id: params[:service_id]) || @services.first
      @staff = visible_staff.where(id: @service&.staff&.select(:id))
      @user = @staff.find_by(id: params[:user_id]) || @staff.first
      @date = (Date.iso8601(params[:date].to_s) rescue business.today)
      @slots = @service && @user ? Availability::Query.new(service: @service, user: @user, date: @date).slots : []
    end

    def create
      service = Service.find(params[:service_id])
      user = visible_staff.find(params[:user_id])
      result = Bookings::Reserve.call(
        service: service, user: user, starts_at: business.zone.iso8601(params[:starts_at].to_s),
        client_attributes: params.permit(:name, :phone, :email).to_h.symbolize_keys,
        source: "staff", notes: params[:notes]
      )

      if result.success?
        redirect_to admin_booking_path(result.value), notice: "Marcação criada."
      else
        redirect_to new_admin_booking_path(service_id: service.id, user_id: user.id, date: params[:date]), alert: result.error
      end
    rescue ArgumentError
      redirect_to new_admin_booking_path, alert: "Escolha uma hora."
    end

    def edit; end

    def update
      if @booking.update(params.require(:booking).permit(:notes))
        redirect_to admin_booking_path(@booking), notice: "Notas guardadas."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def transition
      result = Bookings::Transition.call(booking: @booking, to: params[:to], by: :staff)
      redirect_back_or_to admin_booking_path(@booking), **(result.success? ? { notice: "Estado atualizado: #{@booking.status_label}." } : { alert: result.error })
    end

    def destroy
      transition_result = Bookings::Transition.call(booking: @booking, to: "cancelled", by: :staff)
      redirect_to admin_bookings_path, **(transition_result.success? ? { notice: "Marcação cancelada." } : { alert: transition_result.error })
    end

    private

    def set_booking
      @booking = visible_bookings.includes(:client, :service, :user).find(params[:id])
    end
  end
end
