# Ruby puro: ruby -Itest test/models/phone_number_test.rb
require "minitest/autorun"
require_relative "../../app/models/phone_number" unless defined?(PhoneNumber)

class PhoneNumberTest < Minitest::Test
  def test_portuguese_mobile_without_prefix
    assert_equal "+351912345678", PhoneNumber.normalize("912 345 678")
  end

  def test_keeps_international_numbers
    assert_equal "+351912345678", PhoneNumber.normalize("+351 912-345-678")
    assert_equal "+34612345678", PhoneNumber.normalize("0034 612 345 678")
  end

  def test_validity
    assert PhoneNumber.new("912345678").valid?
    refute PhoneNumber.new("123").valid?
    refute PhoneNumber.new("").valid?
  end

  def test_display_format
    assert_equal "+351 912 345 678", PhoneNumber.new("912345678").display
  end
end
