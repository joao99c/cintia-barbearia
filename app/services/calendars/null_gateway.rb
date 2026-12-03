# Null Object pattern (GoF): a member without Google Calendar connected.
# Responds to the same interface as GoogleGateway, doing nothing.
module Calendars
  class NullGateway
    def busy_intervals(_range) = []

    def upsert_event(_booking) = nil

    def delete_event(_event_id) = nil
  end
end
