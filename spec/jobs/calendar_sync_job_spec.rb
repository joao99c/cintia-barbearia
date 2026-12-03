require "rails_helper"

RSpec.describe CalendarSyncJob do
  let(:booking) { bookings(:confirmed) }
  let(:gateway) { instance_double(Calendars::GoogleGateway) }

  before { allow(Calendars::GatewayFactory).to receive(:for).with(booking.user).and_return(gateway) }

  it "creates the event and keeps its id on the booking" do
    allow(gateway).to receive(:upsert_event).with(booking).and_return("event-1")

    described_class.perform_now(booking.id, "upsert")

    expect(booking.reload.calendar_event_id).to eq "event-1"
  end

  it "deletes the event and forgets its id" do
    booking.update_column(:calendar_event_id, "event-1")
    allow(gateway).to receive(:delete_event)

    described_class.perform_now(booking.id, "delete")

    expect(gateway).to have_received(:delete_event).with("event-1")
    expect(booking.reload.calendar_event_id).to be_nil
  end

  it "does nothing for a deleted booking" do
    described_class.perform_now(0, "upsert")

    expect(Calendars::GatewayFactory).not_to have_received(:for)
  end

  it "uses the null gateway for a member without Google connected" do
    allow(Calendars::GatewayFactory).to receive(:for).and_call_original

    described_class.perform_now(booking.id, "upsert")

    expect(booking.reload.calendar_event_id).to be_nil
  end
end
