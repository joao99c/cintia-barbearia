require "rails_helper"

RSpec.describe "Booking widget" do
  let(:service) { services(:haircut) }

  it "shows the free times for the chosen day" do
    get widget_slots_path(service_id: service.id, staff_id: users(:cintia).id, date: "2026-12-03")
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("09:00", "20:30")
  end

  it "the times page does not regress to extra queries (optimization: 18 → 11)" do
    get widget_slots_path(service_id: service.id, date: "2026-12-03") # warms up app caches
    queries = count_queries { get widget_slots_path(service_id: service.id, date: "2026-12-03") }
    expect(queries).to be <= 12
  end

  it "reserves, asks for the code and confirms, request by request" do
    post widget_reservations_path, params: {
      service_id: service.id, staff_id: users(:cintia).id, starts_at: lisbon("2026-12-03 10:00").iso8601,
      consent: "1", client: { name: "Ana Silva", phone: "913 000 111" }
    }
    booking = Client.find_by!(phone: "+351913000111").bookings.sole
    expect(response).to redirect_to(widget_verification_path(booking.token))

    post widget_verification_path(booking.token), params: { code: last_sms_code }
    expect(response).to redirect_to(manage_booking_path(booking.token, booked: 1))
    expect(booking.reload).to be_confirmed
  end

  it "does not reserve without accepting the privacy policy" do
    expect {
      post widget_reservations_path, params: {
        service_id: service.id, staff_id: users(:cintia).id, starts_at: lisbon("2026-12-03 10:00").iso8601,
        client: { name: "Ana Silva", phone: "913 000 111" }
      }
    }.not_to change(Booking, :count)
    expect(response).to have_http_status(:unprocessable_content)
  end
end
