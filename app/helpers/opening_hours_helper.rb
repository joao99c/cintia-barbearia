# Textos do horário de abertura: "Terça a sábado", "Domingo e segunda", "9h às 21h", "Fechado".
module OpeningHoursHelper
  def opening_days_label(group)
    names = group.wdays.map { |wday| t("opening_hours.day_names")[wday] }
    label =
      case names.size
      when 1 then names.first
      when 2 then names.to_sentence
      else t("opening_hours.day_range", from: names.first, to: names.last)
      end
    label.upcase_first
  end

  def opening_time_label(group)
    return t("opening_hours.closed") unless group.open?

    t("opening_hours.hours", opens: opening_time(group.opens), closes: opening_time(group.closes))
  end

  # 540 → "9h", 570 → "9h30"
  def opening_time(minutes)
    hours, mins = minutes.divmod(60)
    return t("opening_hours.time.hours", hours: hours) if mins.zero?

    t("opening_hours.time.hours_minutes", hours: hours, minutes: format("%02d", mins))
  end
end
