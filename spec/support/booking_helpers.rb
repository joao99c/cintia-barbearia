# Marcações à medida de cada spec (as fixtures só têm três, uma por estado fixo).
#   book(:corte, at: "2026-12-03 10:00")
#   book(:barba, at: "2026-12-03 15:00", with: users(:colaborador), status: "pending", hold_expires_at: 5.minutes.from_now)
module BookingHelpers
  def book(service, at:, with: users(:cintia), client: clients(:joana), status: "confirmed", **attributes)
    service = services(service) if service.is_a?(Symbol)
    starts_at = at.is_a?(String) ? lisbon(at) : at
    Booking.create!(
      client: client, user: with, service: service, status: status,
      starts_at: starts_at, ends_at: starts_at + service.duration, price_cents: service.price_cents,
      confirmed_at: (Time.current if status == "confirmed"), **attributes
    )
  end

  # Reserva online como no widget; devolve [booking, código enviado por SMS].
  def reserve_online(service: services(:corte), at: "2026-12-03 10:00", user: users(:cintia), phone: "913 000 111", name: "Ana Silva")
    result = Bookings::Reserve.call(service: service, user: user, starts_at: lisbon(at), client_attributes: { name: name, phone: phone })
    raise "Reserva falhou: #{result.error}" if result.failure?

    [ result.value, last_sms_code ]
  end
end

RSpec.configure do |config|
  config.include BookingHelpers
end
