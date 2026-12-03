# Core of the free-time calculation. Plain Ruby, no database or Rails:
# takes ranges and returns the possible start times.
#
#   Calculator.new(
#     opening:   [Interval],   # working hours on that day
#     busy:      [Interval],   # bookings, absences, Google Calendar events
#     duration:  2400,         # service duration (seconds)
#     step:      900,          # gap between offered times (seconds)
#     not_before: Time,        # now + minimum notice
#     buffer:    0             # required buffer between clients (seconds)
#   ).slots  # => [Time, Time, ...]
module Availability
  class Calculator
    def initialize(opening:, busy:, duration:, step:, not_before:, buffer: 0)
      raise ArgumentError, "duration must be positive" unless duration.to_i.positive?
      raise ArgumentError, "step must be positive" unless step.to_i.positive?

      @opening = opening.sort_by(&:starts_at)
      @busy = busy
      @duration = duration
      @step = step
      @not_before = not_before
      @buffer = buffer
    end

    def slots
      @opening.flat_map { |window| candidates_in(window) }
              .reject { |candidate| conflicts?(candidate) }
              .map(&:starts_at)
              .uniq
    end

    private

    def candidates_in(window)
      candidates = []
      start = window.starts_at
      while start + @duration <= window.ends_at
        candidates << Interval.new(start, start + @duration) if start >= @not_before
        start += @step
      end
      candidates
    end

    def conflicts?(candidate)
      @busy.any? { |busy| candidate.overlaps?(busy, padding: @buffer) }
    end
  end
end
