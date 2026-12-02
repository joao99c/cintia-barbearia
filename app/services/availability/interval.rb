# Value object: um intervalo de tempo [starts_at, ends_at[.
# Ruby puro (sem Rails) para poder ser testado isoladamente.
module Availability
  Interval = Struct.new(:starts_at, :ends_at) do
    def overlaps?(other, padding: 0)
      starts_at < other.ends_at + padding && other.starts_at < ends_at + padding
    end

    def duration = ends_at - starts_at

    def cover?(other) = starts_at <= other.starts_at && other.ends_at <= ends_at
  end
end
