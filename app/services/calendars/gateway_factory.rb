# Factory: devolve o "gateway" de calendário certo para um colaborador.
# Quem usa o gateway nunca precisa de perguntar "está ligado ao Google?".
module Calendars
  module GatewayFactory
    def self.for(user)
      connection = user.calendar_connection
      return NullGateway.new unless connection && GoogleOAuth.configured?

      GoogleGateway.new(connection)
    end
  end
end
