module Admin
  class DashboardController < BaseController
    def show
      @today = business.today
      today_scope = visible_bookings.on_day(@today, business.zone).includes(:client, :service, :user)
      @todays_bookings = today_scope.where(status: %w[confirmed pending completed no_show]).chronological
      @expected_revenue = @todays_bookings.reject { |booking| booking.no_show? }.sum(&:price_cents)
      @next_booking = visible_bookings.confirmed.upcoming.includes(:client, :service).first
      @week_count = visible_bookings.confirmed.between(Time.current, 7.days.from_now).count
    end
  end
end
