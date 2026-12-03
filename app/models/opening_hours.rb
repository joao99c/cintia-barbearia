# The shop's opening hours, derived from the team's schedules:
# opens when the first member starts and closes when the last one finishes.
class OpeningHours
  WEEK_ORDER = [ 1, 2, 3, 4, 5, 6, 0 ].freeze # segunda → domingo

  Day = Struct.new(:wday, :opens, :closes) do
    def open? = opens.present?
  end

  # Consecutive days with the same hours, e.g. [Tuesday..Saturday] 9h–21h, [Sunday, Monday] closed.
  Group = Struct.new(:wdays, :opens, :closes) do
    def open? = opens.present?

    def include?(wday) = wdays.include?(wday)
  end

  def initialize(users)
    @hours = WorkingHour.where(user: users).to_a.group_by(&:wday)
  end

  def by_wday
    WEEK_ORDER.map do |wday|
      hours = @hours.fetch(wday, [])
      Day.new(wday, hours.map(&:starts_minute).min, hours.map(&:ends_minute).max)
    end
  end

  # The week is treated as a cycle, to group "Sunday and Monday" when both have the same hours.
  # Starts on the first day (from Monday) whose hours differ from the previous day.
  def grouped
    days = by_wday
    same = ->(a, b) { [ a.opens, a.closes ] == [ b.opens, b.closes ] }
    start = days.each_index.find { |i| !same.(days[i], days[i - 1]) } || 0

    days.rotate(start)
        .chunk_while { |a, b| same.(a, b) }
        .map { |run| Group.new(run.map(&:wday), run.first.opens, run.first.closes) }
  end
end
