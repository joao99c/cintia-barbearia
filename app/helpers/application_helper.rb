module ApplicationHelper
  # 1400 -> "14 €", 250 -> "2,50 €"
  def format_price(cents)
    number_to_currency(cents.to_i / 100.0, locale: :"pt-PT")
  end

  # 75 -> "1 h 15 min"
  def format_duration(minutes)
    hours, mins = minutes.to_i.divmod(60)
    [ ("#{hours} h" if hours.positive?), ("#{mins} min" if mins.positive?) ].compact.join(" ")
  end

  def time_label(time) = time.in_time_zone(business.zone).strftime("%H:%M")

  def weekday_name(wday) = t("date.day_names")[wday].capitalize

  # "Hoje", "Amanhã" ou "Sábado, 12 de dezembro"
  def day_label(date)
    return "Hoje" if date == business.today
    return "Amanhã" if date == business.today + 1.day

    "#{weekday_name(date.wday)}, #{l(date, format: '%-d de %B')}"
  end

  def booking_status_tone(status)
    { "pending" => :warning, "confirmed" => :info, "completed" => :success,
      "no_show" => :danger, "cancelled" => :neutral, "expired" => :neutral }.fetch(status.to_s, :neutral)
  end
end
