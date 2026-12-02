# Dias que aparecem no seletor de datas do widget. Barato: usa só os horários
# semanais e encerramentos, sem calcular horas (isso é feito ao escolher o dia).
module Availability
  class OpenDays
    Day = Struct.new(:date, :open)
    DEFAULT_COUNT = 21

    def initialize(service:, user: nil, business: Business.current, count: DEFAULT_COUNT)
      @service = service
      @user = user
      @business = business
      @count = count
    end

    def days
      dates = (@business.today..[ @business.today + (@count - 1).days, @business.last_bookable_date ].min).to_a
      dates.map { |date| Day.new(date, working_wdays.include?(date.wday) && !closed?(date)) }
    end

    def first_open_date
      days.find(&:open)&.date || @business.today
    end

    private

    def staff = @user ? [ @user ] : @service.staff.to_a

    def working_wdays
      @working_wdays ||= WorkingHour.where(user: staff).distinct.pluck(:wday)
    end

    def closures
      @closures ||= TimeOff.closure.where(user_id: nil).upcoming.to_a
    end

    def closed?(date)
      day_start = @business.zone.local(date.year, date.month, date.day)
      closures.any? { |closure| closure.starts_at <= day_start && closure.ends_at >= day_start + 1.day }
    end
  end
end
