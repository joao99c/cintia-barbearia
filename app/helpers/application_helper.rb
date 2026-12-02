module ApplicationHelper
  # 1400 -> "14 €", 250 -> "2,50 €"
  def format_price(cents)
    number_to_currency(cents.to_i / 100.0)
  end

  # 75 -> "1 h 15 min"
  def format_duration(minutes)
    hours, mins = minutes.to_i.divmod(60)
    [ (t("duration.hours", count: hours) if hours.positive?), (t("duration.minutes", count: mins) if mins.positive?) ].compact.join(" ")
  end

  def time_label(time) = l(time.in_time_zone(business.zone), format: :hour)

  # 2 -> "Terça-feira"
  def weekday_name(wday) = t("date.day_names")[wday].upcase_first

  # "Hoje", "Amanhã" ou "Sábado, 12 de dezembro"
  def day_label(date)
    case (date - business.today).to_i
    when 0 then t("relative_days.today")
    when 1 then t("relative_days.tomorrow")
    else l(date, format: :weekday_day_month).upcase_first
    end
  end

  # "Cíntia Silva Barbearia" -> "CÍNTIA SILVA"
  def business_wordmark = business.name.sub(/\s*barbearia\s*/i, " ").strip.upcase

  def booking_status_tone(status)
    { "pending" => :warning, "confirmed" => :info, "completed" => :success,
      "no_show" => :danger, "cancelled" => :neutral, "expired" => :neutral }.fetch(status.to_s, :neutral)
  end
end
