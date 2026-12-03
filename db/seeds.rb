# Initial data for Cíntia Silva Barbearia.
# Idempotent: can run many times (bin/rails db:seed).
# Names, descriptions and bios are the shop's content, so they stay in Portuguese.
#
# Prices: from the current booking page (buk.pt/cintia-silva-barbearia).
# Durations and descriptions: ESTIMATES for the prototype — to confirm with Cíntia.

business = Business.first_or_create!(
  name: "Cíntia Silva Barbearia",
  tagline: "Sai daqui exatamente como imaginaste.",
  phone: "",
  email: "",
  address: "",
  instagram: "",
  time_zone: "Lisbon",
  slot_interval_minutes: 15,
  min_notice_minutes: 60,
  max_days_ahead: 60,
  cancellation_notice_hours: 24,
  hold_minutes: 10,
  buffer_minutes: 0,
  require_verification: true,
  verification_channel: "sms"
)

# ---------- Team ----------
# Development password. Change it on first login!
DEV_PASSWORD = "barbearia2026"

def seed_member(email, **attributes)
  User.find_or_initialize_by(email_address: email).tap do |member|
    member.assign_attributes(attributes)
    member.password = DEV_PASSWORD if member.new_record?
    member.save!
  end
end

cintia = seed_member(
  "cintia@example.com",
  name: "Cíntia Silva", role: "owner", color: "#0a0a0a", position: 1, bookable: true,
  bio: "Barbeira e fundadora. Riscos, contornos e barba bem desenhada são a sua assinatura.",
  photo_path: "website/portrait"
)

second_member = seed_member(
  "colaborador@example.com",
  name: "Colaborador(a) 2", role: "barber", color: "#7a1c26", position: 2, bookable: true,
  bio: "Nome e apresentação a preencher."
)

team = [ cintia, second_member ]

# Hours: 09:00–21:00, Tuesday to Saturday (Monday and Sunday off — to confirm).
team.each do |member|
  next if member.working_hours.exists?

  (2..6).each do |wday|
    member.working_hours.create!(wday: wday, starts_minute: 9 * 60, ends_minute: 21 * 60)
  end
end

# ---------- Services ----------
catalog = {
  "Cabelo" => [
    [ "Corte", 14, 30, "Corte à tesoura e/ou máquina, ajustado ao teu formato de rosto e tipo de cabelo." ],
    [ "Cortes com riscos", 15, 40, "Corte com riscos desenhados à medida, do discreto ao mais marcado." ],
    [ "Cabelo + sobrancelhas", 16, 40, "Corte completo com acerto das sobrancelhas." ],
    [ "Cabelo + tratamento facial", 20, 50, "Corte completo seguido de tratamento facial de limpeza e hidratação." ],
    [ "Carecada", 10, 20, "Cabelo rapado por igual, com acabamento limpo." ],
    [ "Carecada + tratamento facial", 15, 40, "Carecada seguida de tratamento facial." ],
    [ "Undercut (com ou sem riscos)", 10, 30, "Laterais e nuca curtas, com riscos se quiseres." ],
    [ "Contornos", 8, 15, "Acerto dos contornos entre cortes, para manter a forma." ]
  ],
  "Cabelo e barba" => [
    [ "Cabelo + barba", 20, 50, "Corte e barba alinhados um com o outro." ],
    [ "Cabelo + barba premium", 22, 60, "Corte com barba premium, com mais tempo e cuidado nos acabamentos." ],
    [ "Cabelo + barba + sobrancelhas", 22, 60, "Corte, barba e acerto das sobrancelhas." ],
    [ "Cabelo + barba premium + sobrancelhas", 24, 70, "O serviço completo: corte, barba premium e sobrancelhas." ],
    [ "Cabelo + barba + tratamento facial", 25, 75, "Corte, barba e tratamento facial para terminar." ],
    [ "Carecada + barba", 16, 40, "Cabelo rapado e barba desenhada." ],
    [ "Carecada + barba + tratamento facial", 21, 60, "Carecada, barba e tratamento facial." ]
  ],
  "Barba" => [
    [ "Barba", 8, 20, "Barba aparada e contornada." ],
    [ "Barba premium", 10, 30, "Barba com mais tempo e cuidado nos acabamentos." ],
    [ "Barba + tratamento facial", 12, 40, "Barba seguida de tratamento facial." ]
  ],
  "Estética" => [
    [ "Sobrancelhas à navalha", 2.5, 10, "Acerto das sobrancelhas à navalha." ],
    [ "Sobrancelhas com cera", 3, 15, "Depilação das sobrancelhas com cera." ],
    [ "Depilação de nariz e orelhas com cera", 6, 15, "Depilação com cera do nariz e das orelhas." ],
    [ "Tratamento facial", 10, 30, "Limpeza e hidratação do rosto." ]
  ]
}

catalog.each_with_index do |(category_name, services), category_index|
  category = ServiceCategory.find_or_create_by!(name: category_name) { |c| c.position = category_index + 1 }

  services.each_with_index do |(name, price, minutes, description), index|
    service = Service.find_or_initialize_by(name: name)
    service.assign_attributes(
      service_category: category, price: price, duration_minutes: minutes,
      description: description, position: index + 1, active: true
    )
    service.save!
    team.each { |member| ServiceAssignment.find_or_create_by!(service: service, user: member) }
  end
end

# ---------- Demo data (development only) ----------
if Rails.env.development? && Booking.none?
  demo = Client.find_or_create_by!(phone: "+351910000001") { |c| c.name = "Cliente Demo"; c.phone_verified_at = Time.current }
  haircut = Service.find_by!(name: "Corte")
  zone = business.zone
  day = business.today
  day += 1.day until (2..6).cover?(day.wday)

  [ [ cintia, 10 ], [ cintia, 15 ], [ second_member, 11 ] ].each do |member, hour|
    starts = zone.local(day.year, day.month, day.day, hour)
    Booking.create!(
      client: demo, user: member, service: haircut, starts_at: starts, ends_at: starts + haircut.duration,
      price_cents: haircut.price_cents, status: "confirmed", confirmed_at: Time.current, source: "staff"
    )
  end
end

puts "Seeds: #{Service.count} services, #{User.count} team members. Login: cintia@example.com / #{DEV_PASSWORD}"
