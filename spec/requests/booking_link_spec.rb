require "rails_helper"

# The client's booking link (/b/:token), sent by SMS and email.
RSpec.describe "Client booking link" do
  let(:booking) { bookings(:confirmed) }

  it "downloads the booking as a calendar event" do
    get booking_ics_path(booking.token)

    expect(response.media_type).to eq "text/calendar"
    expect(response.headers["Content-Disposition"]).to include("attachment", ".ics")
    expect(response.body).to include(
      "BEGIN:VEVENT", "UID:#{booking.token}@barbershop",
      "DTSTART:#{booking.starts_at.utc.strftime('%Y%m%dT%H%M%SZ')}",
      "DTEND:#{booking.ends_at.utc.strftime('%Y%m%dT%H%M%SZ')}"
    )
  end

  it "escapes commas and semicolons in the event texts" do
    businesses(:shop).update!(address: "Rua A, 1; Braga")

    get booking_ics_path(booking.token)

    expect(response.body).to include('LOCATION:Rua A\, 1\; Braga')
  end
end
