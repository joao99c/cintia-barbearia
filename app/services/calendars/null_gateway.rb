# Padrão Null Object (GoF): colaborador sem Google Calendar ligado.
# Responde à mesma interface do GoogleGateway, sem fazer nada.
module Calendars
  class NullGateway
    def busy_intervals(_range) = []

    def upsert_event(_booking) = nil

    def delete_event(_event_id) = nil
  end
end
