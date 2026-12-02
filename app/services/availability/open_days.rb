# Dias que aparecem no seletor de datas do widget. Barato: usa só os horários
# semanais e encerramentos, sem calcular horas (isso é feito ao escolher o dia).
module Availability
  class OpenDays
    Day = Struct.new(:date, :open)
    DEFAULT_COUNT = 21

    # staff: equipa já carregada pelo chamador (evita repetir a query).
    def initialize(service:, user: nil, staff: nil, business: Business.current, count: DEFAULT_COUNT)
      @service = service
      @user = user
      @staff = staff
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

    def staff = @user ? [ @user ] : (@staff || @service.staff_for_availability)

    def working_wdays
      @working_wdays ||= staff.flat_map { |member| member.working_hours.map(&:wday) }.uniq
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
