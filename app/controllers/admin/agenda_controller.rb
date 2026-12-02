# Agenda do dia, com uma coluna por colaborador (lista no telemóvel).
module Admin
  class AgendaController < BaseController
    def show
      @date = (Date.iso8601(params[:date].to_s) rescue business.today)
      @staff = visible_staff
      bookings = visible_bookings.occupying.or(visible_bookings.where(status: %w[completed no_show]))
                                 .on_day(@date, business.zone).includes(:client, :service).chronological
      @bookings_by_user = bookings.group_by(&:user_id)
      @time_offs = TimeOff.overlapping(day_start, day_start + 1.day).group_by(&:user_id)
    end

    private

    def day_start = business.zone.local(@date.year, @date.month, @date.day)
  end
end
