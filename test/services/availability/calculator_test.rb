# Testes do núcleo de disponibilidade. Ruby puro: correm sem Rails nem base de dados.
#   ruby -Itest test/services/availability/calculator_test.rb
require "minitest/autorun"
unless defined?(Availability::Calculator)
  require_relative "../../../app/services/availability/interval"
  require_relative "../../../app/services/availability/calculator"
end

class Availability::CalculatorTest < Minitest::Test
  MIN = 60
  DAY = Time.new(2026, 12, 8, 0, 0, 0, "+00:00") # terça-feira

  def at(hour, minute = 0) = DAY + hour * 3600 + minute * MIN

  def interval(from, to) = Availability::Interval.new(from, to)

  def slots(opening: [ interval(at(9), at(12)) ], busy: [], duration: 30 * MIN, step: 15 * MIN, not_before: DAY, buffer: 0)
    Availability::Calculator.new(opening:, busy:, duration:, step:, not_before:, buffer:).slots
  end

  def labels(times) = times.map { |t| t.strftime("%H:%M") }

  def test_empty_day_offers_every_step_that_fits
    result = labels(slots(opening: [ interval(at(9), at(10)) ]))
    assert_equal %w[09:00 09:15 09:30], result
  end

  def test_service_must_fit_entirely_before_closing
    result = labels(slots(opening: [ interval(at(9), at(10)) ], duration: 45 * MIN))
    assert_equal %w[09:00 09:15], result
  end

  def test_existing_booking_blocks_overlapping_slots
    busy = [ interval(at(10), at(10, 30)) ]
    result = labels(slots(busy: busy))
    refute_includes result, "09:45" # 09:45–10:15 sobrepõe
    refute_includes result, "10:00"
    refute_includes result, "10:15"
    assert_includes result, "09:30"  # termina exatamente às 10:00
    assert_includes result, "10:30"  # começa quando a outra acaba
  end

  def test_buffer_adds_gap_around_bookings
    busy = [ interval(at(10), at(10, 30)) ]
    result = labels(slots(busy: busy, buffer: 15 * MIN))
    refute_includes result, "09:30"
    refute_includes result, "10:30"
    assert_includes result, "09:15"
    assert_includes result, "10:45"
  end

  def test_minimum_notice_hides_past_and_too_soon_slots
    result = labels(slots(not_before: at(10, 5)))
    assert_equal "10:15", result.first
  end

  def test_split_shift_with_lunch_break
    opening = [ interval(at(9), at(10)), interval(at(14), at(15)) ]
    result = labels(slots(opening: opening, duration: 60 * MIN))
    assert_equal %w[09:00 14:00], result
  end

  def test_time_off_covering_whole_day_leaves_nothing
    assert_empty slots(busy: [ interval(DAY, DAY + 24 * 3600) ])
  end

  def test_invalid_duration_raises
    assert_raises(ArgumentError) { slots(duration: 0) }
  end
end
