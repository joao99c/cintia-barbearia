# Junta a base de dados ao Calculator: horários livres de um serviço num dia,
# para um colaborador específico ou para "qualquer colaborador".
module Availability
  class Query
    Slot = Struct.new(:starts_at, :user)

    # staff: equipa já carregada pelo chamador (evita repetir a query).
    def initialize(service:, date:, user: nil, staff: nil, business: Business.current, now: Time.current, except_booking: nil)
      @service = service
      @date = date
      @user = user
      @staff_options = staff
      @business = business
      @now = now
      @except_booking = except_booking
    end

    # Lista de Slot ordenada. Com "qualquer colaborador", cada hora aparece uma vez
    # e é atribuída a quem tiver menos marcações nesse dia (distribui o trabalho).
    def slots
      return [] unless bookable_date?

      per_user = staff.to_h { |member| [ member, slots_for(member) ] }
      times = per_user.values.flatten.uniq.sort
      times.filter_map do |time|
        candidates = per_user.select { |_member, member_times| member_times.include?(time) }.keys
        Slot.new(time, pick(candidates)) if candidates.any?
      end
    end

    def available?(starts_at, user)
      slots_for(user).include?(starts_at)
    end

    private

    def staff
      @staff ||= @user ? [ @user ] : (@staff_options || @service.staff_for_availability)
    end

    def bookable_date?
      @date >= @business.today && @date <= @business.last_bookable_date
    end

    def slots_for(member)
      opening = member.working_hours.select { |hour| hour.wday == @date.wday }.map { |hour| hour.interval_on(@date, zone) }
      return [] if opening.empty?

      Calculator.new(
        opening: opening,
        busy: BusySources.for(member, except_booking: @except_booking).intervals(day_range),
        duration: @service.duration_minutes * 60,
        step: @business.slot_interval_minutes * 60,
        not_before: @now + @business.min_notice_minutes * 60,
        buffer: @business.buffer_minutes * 60
      ).slots
    end

    def pick(candidates)
      return candidates.first if candidates.one?

      candidates.min_by { |member| [ daily_load[member.id].to_i, member.position ] }
    end

    def daily_load
      @daily_load ||= Booking.occupying.on_day(@date, zone).group(:user_id).count
    end

    def day_range
      start = zone.local(@date.year, @date.month, @date.day)
      Interval.new(start, start + 1.day)
    end

    def zone = @business.zone
  end
end
