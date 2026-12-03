require "rails_helper"

RSpec.describe "Widget de marcação" do
  let(:service) { services(:corte) }

  it "mostra as horas livres do dia escolhido" do
    get widget_slots_path(service_id: service.id, staff_id: users(:cintia).id, date: "2026-12-03")
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("09:00", "20:30")
  end

  it "a página das horas não volta a fazer queries a mais (otimização: 18 → 11)" do
    get widget_slots_path(service_id: service.id, date: "2026-12-03") # aquece caches da app
    queries = count_queries { get widget_slots_path(service_id: service.id, date: "2026-12-03") }
    expect(queries).to be <= 12
  end

  it "reserva, pede o código e confirma, pedido a pedido" do
    post widget_reservations_path, params: {
      service_id: service.id, staff_id: users(:cintia).id, starts_at: lisbon("2026-12-03 10:00").iso8601,
      consent: "1", client: { name: "Ana Silva", phone: "913 000 111" }
    }
    booking = Client.find_by!(phone: "+351913000111").bookings.sole
    expect(response).to redirect_to(widget_verification_path(booking.token))

    post widget_verification_path(booking.token), params: { code: last_sms_code }
    expect(response).to redirect_to(manage_booking_path(booking.token, nova: 1))
    expect(booking.reload).to be_confirmed
  end

  it "sem aceitar a política de privacidade não reserva" do
    expect {
      post widget_reservations_path, params: {
        service_id: service.id, staff_id: users(:cintia).id, starts_at: lisbon("2026-12-03 10:00").iso8601,
        client: { name: "Ana Silva", phone: "913 000 111" }
      }
    }.not_to change(Booking, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end
end
