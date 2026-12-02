# Fontes de "tempo ocupado" para um colaborador num intervalo.
#
# Padrão Composite (GoF): cada fonte responde a #intervals(range) e a Composite
# junta várias numa só, por isso o cálculo não sabe de onde vem a ocupação
# (marcações, férias, Google Calendar...). Acrescentar uma nova fonte = nova classe.
module Availability
  module BusySources
    class Bookings
      def initialize(user, except_booking: nil)
        @user = user
        @except_booking = except_booking
      end

      def intervals(range)
        scope = @user.bookings.occupying.between(range.starts_at, range.ends_at)
        scope = scope.where.not(id: @except_booking.id) if @except_booking
        scope.pluck(:starts_at, :ends_at).map { |from, to| Interval.new(from, to) }
      end
    end

    class TimeOffs
      def initialize(user)
        @user = user
      end

      def intervals(range)
        TimeOff.for_user(@user).overlapping(range.starts_at, range.ends_at)
               .pluck(:starts_at, :ends_at).map { |from, to| Interval.new(from, to) }
      end
    end

    class Calendar
      def initialize(gateway)
        @gateway = gateway
      end

      def intervals(range) = @gateway.busy_intervals(range)
    end

    class Composite
      def initialize(*sources)
        @sources = sources.flatten
      end

      def intervals(range) = @sources.flat_map { |source| source.intervals(range) }
    end

    def self.for(user, except_booking: nil)
      Composite.new(
        Bookings.new(user, except_booking: except_booking),
        TimeOffs.new(user),
        Calendar.new(Calendars::GatewayFactory.for(user))
      )
    end
  end
end
