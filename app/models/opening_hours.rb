# Horário de abertura da barbearia, derivado do horário da equipa:
# abre quando o primeiro colaborador começa e fecha quando o último termina.
class OpeningHours
  WEEK_ORDER = [ 1, 2, 3, 4, 5, 6, 0 ].freeze # segunda → domingo

  Day = Struct.new(:wday, :opens, :closes) do
    def open? = opens.present?
  end

  # Dias seguidos com o mesmo horário, ex.: [terça..sábado] 9h–21h, [domingo, segunda] fechado.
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

  # A semana é tratada como um ciclo, para juntar "domingo e segunda" quando ambos têm o mesmo horário.
  # Começa no primeiro dia (a partir de segunda) cujo horário é diferente do dia anterior.
  def grouped
    days = by_wday
    same = ->(a, b) { [ a.opens, a.closes ] == [ b.opens, b.closes ] }
    start = days.each_index.find { |i| !same.(days[i], days[i - 1]) } || 0

    days.rotate(start)
        .chunk_while { |a, b| same.(a, b) }
        .map { |run| Group.new(run.map(&:wday), run.first.opens, run.first.closes) }
  end
end
