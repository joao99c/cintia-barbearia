require "rails_helper"

RSpec.describe Calendars::GoogleGateway do
  subject(:gateway) { described_class.new(connection) }

  let(:connection) do
    users(:cintia).create_calendar_connection!(access_token: "access", refresh_token: "refresh", expires_at: 1.hour.from_now)
  end
  let(:api) { "https://www.googleapis.com/calendar/v3" }
  let(:day) { Availability::Interval.new(lisbon("2026-12-03 00:00"), lisbon("2026-12-04 00:00")) }

  describe "#busy_intervals" do
    it "returns the personal calendar's busy times inside the requested range" do
      stub_request(:post, "#{api}/freeBusy").to_return(
        headers: { "Content-Type" => "application/json" },
        body: { calendars: { primary: { busy: [
          { start: "2026-12-03T11:00:00Z", end: "2026-12-03T12:00:00Z" },
          { start: "2026-12-05T11:00:00Z", end: "2026-12-05T12:00:00Z" }
        ] } } }.to_json
      )

      intervals = gateway.busy_intervals(day)

      expect(intervals.map { |interval| [ interval.starts_at, interval.ends_at ] })
        .to eq [ [ lisbon("2026-12-03 11:00"), lisbon("2026-12-03 12:00") ] ]
      expect(a_request(:post, "#{api}/freeBusy").with(headers: { "Authorization" => "Bearer access" })).to have_been_made.once
    end

    it "returns no busy times when Google fails, so the agenda keeps working" do
      stub_request(:post, "#{api}/freeBusy").to_return(status: 500)

      expect(gateway.busy_intervals(day)).to eq []
    end
  end

  describe "#upsert_event" do
    let(:booking) { book(:haircut, at: "2026-12-03 10:00") }
    let(:event_body) { { headers: { "Content-Type" => "application/json" }, body: { id: "event-1" }.to_json } }

    it "creates the event and returns its id" do
      stub_request(:post, "#{api}/calendars/primary/events").to_return(event_body)

      expect(gateway.upsert_event(booking)).to eq "event-1"
      expect(a_request(:post, "#{api}/calendars/primary/events").with { |request|
        event = JSON.parse(request.body)
        event["summary"].include?(booking.service.name) && event.dig("start", "timeZone") == "Europe/Lisbon"
      }).to have_been_made
    end

    it "updates the event when the booking already has one" do
      booking.update_column(:calendar_event_id, "event-1")
      stub_request(:put, "#{api}/calendars/primary/events/event-1").to_return(event_body)

      expect(gateway.upsert_event(booking)).to eq "event-1"
    end
  end

  describe "#delete_event" do
    it "deletes the event" do
      stub = stub_request(:delete, "#{api}/calendars/primary/events/event-1").to_return(status: 204)

      gateway.delete_event("event-1")

      expect(stub).to have_been_requested
    end

    it "ignores an event that no longer exists" do
      stub_request(:delete, "#{api}/calendars/primary/events/event-1").to_return(status: 410)

      expect { gateway.delete_event("event-1") }.not_to raise_error
    end

    it "raises other errors, so the job retries" do
      stub_request(:delete, "#{api}/calendars/primary/events/event-1").to_return(status: 403)

      expect { gateway.delete_event("event-1") }.to raise_error(Google::Apis::ClientError)
    end
  end
end
