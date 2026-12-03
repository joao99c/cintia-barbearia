# Value object: phone number normalized to E.164 (+351912345678).
# Assumes Portugal by default when the number has 9 digits.
class PhoneNumber
  DEFAULT_COUNTRY_CODE = "351".freeze
  E164 = /\A\+[1-9]\d{7,14}\z/

  def self.normalize(raw) = new(raw).to_s

  def initialize(raw)
    @raw = raw.to_s
  end

  def to_s
    digits = @raw.gsub(/[^\d+]/, "")
    digits = digits.sub(/\A00/, "+")
    return digits if digits.start_with?("+")
    return "+#{DEFAULT_COUNTRY_CODE}#{digits}" if digits.length == 9

    digits.empty? ? "" : "+#{digits}"
  end

  def valid? = E164.match?(to_s)

  # Readable version: +351 912 345 678
  def display
    value = to_s
    return value unless value.start_with?("+#{DEFAULT_COUNTRY_CODE}") && value.length == 13

    local = value.delete_prefix("+#{DEFAULT_COUNTRY_CODE}")
    "+#{DEFAULT_COUNTRY_CODE} #{local[0, 3]} #{local[3, 3]} #{local[6, 3]}"
  end
end
