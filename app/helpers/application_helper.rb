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

  # 2 -> the localized weekday name (Tuesday)
  def weekday_name(wday) = t("date.day_names")[wday].upcase_first

  # "Today", "Tomorrow" or "Saturday, 12 December" (localized)
  def day_label(date)
    case (date - business.today).to_i
    when 0 then t("relative_days.today")
    when 1 then t("relative_days.tomorrow")
    else l(date, format: :weekday_day_month).upcase_first
    end
  end

  # "Cíntia Silva Barbearia" -> "CÍNTIA SILVA" (drops the word for "barbershop")
  # Used on the website, the sign-in page and the backoffice.
  def business_wordmark = business.name.sub(/\s*barbearia\s*/i, " ").strip.upcase

  # Responsive photo: "website/razor" (or "website/razor.jpg") uses the
  # website/razor-{480,800,1100}.webp versions, already black and white. Without them it falls
  # back to a plain image_tag (e.g. a new photo not yet converted).
  RESPONSIVE_WIDTHS = [ 480, 800, 1100 ].freeze

  def responsive_image_tag(path, sizes:, **options)
    base = path.to_s.sub(/\.(jpe?g|png|webp)\z/i, "")
    variants = RESPONSIVE_WIDTHS.to_h { |width| [ "#{base}-#{width}.webp", "#{width}w" ] }
    return image_tag(path, **options) unless variants.keys.all? { |variant| asset_exists?(variant) }

    image_tag(variants.keys.last, srcset: variants, sizes: sizes, width: 1100, height: 1466, decoding: "async", **options)
  end

  def asset_exists?(logical_path)
    Rails.application.assets.load_path.find(logical_path).present?
  end

  def booking_status_tone(status)
    { "pending" => :warning, "confirmed" => :info, "completed" => :success,
      "no_show" => :danger, "cancelled" => :neutral, "expired" => :neutral }.fetch(status.to_s, :neutral)
  end
end
