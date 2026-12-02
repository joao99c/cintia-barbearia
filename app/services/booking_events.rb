# Padrão Observer (GoF): quando algo acontece a uma marcação, os interessados
# são avisados sem que o código que muda a marcação os conheça.
#
#   BookingEvents.publish(:confirmed, booking)
#
# Para reagir a um novo evento, acrescente a classe do subscritor à lista.
# Os nomes são strings para continuarem válidos quando o código recarrega em desenvolvimento.
module BookingEvents
  SUBSCRIBERS = {
    confirmed: %w[Subscribers::CalendarSync Subscribers::ClientMessages],
    cancelled: %w[Subscribers::CalendarSync Subscribers::ClientMessages],
    completed: [],
    no_show: []
  }.freeze

  def self.publish(event, booking)
    SUBSCRIBERS.fetch(event, []).each do |subscriber|
      subscriber.constantize.new.call(event, booking)
    rescue StandardError => error
      # Um subscritor com problemas nunca impede a marcação.
      Rails.logger.error("[BookingEvents] #{subscriber} falhou em #{event}: #{error.class}: #{error.message}")
    end
  end
end
