# Form object do horário semanal: traduz o formulário (7 dias × 2 intervalos)
# para registos WorkingHour e vice-versa.
class WeeklySchedule
  include ActiveModel::Model

  Shift = Struct.new(:starts, :ends) do
    def present? = starts.present? && ends.present?
  end
  Day = Struct.new(:wday, :open, :shifts)

  attr_reader :days

  def self.from(user)
    grouped = user.working_hours.group_by(&:wday)
    new(OpeningHours::WEEK_ORDER.map do |wday|
      hours = grouped.fetch(wday, [])
      shifts = hours.map { |hour| Shift.new(hour.starts_label, hour.ends_label) }
      shifts << Shift.new(nil, nil) while shifts.size < 2
      Day.new(wday, hours.any?, shifts.first(2))
    end)
  end

  def self.from_params(params)
    new(OpeningHours::WEEK_ORDER.map do |wday|
      day = params.fetch(wday.to_s, {})
      shifts = (0..1).map { |i| Shift.new(day.dig(:shifts, i.to_s, :starts).presence, day.dig(:shifts, i.to_s, :ends).presence) }
      Day.new(wday, day[:open] == "1", shifts)
    end)
  end

  def initialize(days)
    @days = days
  end

  validate :shifts_are_ordered

  def save_for(user)
    WorkingHour.transaction do
      user.working_hours.delete_all
      days.select(&:open).each do |day|
        day.shifts.select(&:present?).each do |shift|
          user.working_hours.create!(wday: day.wday, starts_minute: WorkingHour.minutes_from(shift.starts), ends_minute: WorkingHour.minutes_from(shift.ends))
        end
      end
    end
    true
  end

  private

  def shifts_are_ordered
    days.select(&:open).each do |day|
      day_name = I18n.t("date.day_names")[day.wday]
      valid = day.shifts.select(&:present?)
      errors.add(:base, "#{day_name.capitalize}: indique pelo menos um horário.") if valid.empty?
      valid.each do |shift|
        next if WorkingHour.minutes_from(shift.ends) > WorkingHour.minutes_from(shift.starts)

        errors.add(:base, "#{day_name.capitalize}: a hora de fim tem de ser depois da de início.")
      end
    end
  end
end
