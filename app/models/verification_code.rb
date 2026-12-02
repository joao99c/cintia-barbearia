# Código de 6 dígitos enviado ao cliente para confirmar a marcação.
# Nunca se guarda o código em claro: apenas um HMAC.
class VerificationCode < ApplicationRecord
  CHANNELS = %w[sms email].freeze
  TTL = 10.minutes
  MAX_ATTEMPTS = 5

  belongs_to :booking

  validates :channel, inclusion: { in: CHANNELS }
  validates :destination, :code_digest, :expires_at, presence: true

  scope :usable, -> { where(consumed_at: nil).where("expires_at > ?", Time.current).where("attempts < ?", MAX_ATTEMPTS) }
  scope :sent_to_since, ->(destination, since) { where(destination: destination).where("created_at > ?", since) }

  def self.generate_code = format("%06d", SecureRandom.random_number(1_000_000))

  def self.digest(code)
    OpenSSL::HMAC.hexdigest("SHA256", Rails.application.secret_key_base, code.to_s.gsub(/\D/, ""))
  end

  def matches?(code)
    ActiveSupport::SecurityUtils.secure_compare(code_digest, self.class.digest(code))
  end

  def consume! = update!(consumed_at: Time.current)

  def register_attempt! = increment!(:attempts)
end
