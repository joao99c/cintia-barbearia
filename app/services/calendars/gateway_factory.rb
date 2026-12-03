# Factory: returns the right calendar "gateway" for a member.
# Callers never need to ask "is Google connected?".
module Calendars
  module GatewayFactory
    def self.for(user)
      connection = user.calendar_connection
      return NullGateway.new unless connection && GoogleOAuth.configured?

      GoogleGateway.new(connection)
    end
  end
end
