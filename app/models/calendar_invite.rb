# .ics file so the client can add the booking to their phone's calendar.
class CalendarInvite
  def initialize(booking, business)
    @booking = booking
    @business = business
  end

  def to_ics
    [
      "BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//#{escape(@business.name)}//Marcacoes//PT", "METHOD:PUBLISH",
      "BEGIN:VEVENT",
      "UID:#{@booking.token}@barbershop",
      "DTSTAMP:#{utc(Time.current)}",
      "DTSTART:#{utc(@booking.starts_at)}",
      "DTEND:#{utc(@booking.ends_at)}",
      "SUMMARY:#{escape(I18n.t("calendars.invite.summary", service: @booking.service.name, business: @business.name))}",
      "LOCATION:#{escape(@business.address.to_s)}",
      "DESCRIPTION:#{escape(I18n.t("calendars.invite.description", name: @booking.user.first_name))}",
      "END:VEVENT", "END:VCALENDAR"
    ].join("\r\n")
  end

  private

  def utc(time) = time.utc.strftime("%Y%m%dT%H%M%SZ")

  def escape(text) = text.to_s.gsub(/[,;\\]/) { |char| "\\#{char}" }.gsub("\n", "\\n")
end
