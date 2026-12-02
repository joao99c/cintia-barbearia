# Núcleo do cálculo de horários livres. Ruby puro, sem base de dados nem Rails:
# recebe intervalos e devolve as horas de início possíveis.
#
#   Calculator.new(
#     opening:   [Interval],   # horário de trabalho nesse dia
#     busy:      [Interval],   # marcações, ausências, eventos do Google Calendar
#     duration:  2400,         # duração do serviço (segundos)
#     step:      900,          # intervalo entre horários propostos (segundos)
#     not_before: Time,        # agora + antecedência mínima
#     buffer:    0             # pausa obrigatória entre clientes (segundos)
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
