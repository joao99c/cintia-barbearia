# Cliente final. Não tem login: identifica-se pelo telemóvel, confirmado por código.
class Client < ApplicationRecord
  has_many :bookings, dependent: :restrict_with_error

  normalizes :phone, with: ->(phone) { PhoneNumber.normalize(phone) }
  normalizes :email, with: ->(email) { email.strip.downcase.presence }

  validates :name, presence: true, length: { maximum: 80 }
  validates :phone, presence: true, uniqueness: true, format: { with: PhoneNumber::E164 }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true

  scope :search, ->(query) {
    next all if query.blank?

    term = "%#{sanitize_sql_like(query.strip)}%"
    where("name ILIKE :t OR phone ILIKE :t OR email ILIKE :t", t: term)
  }

  def blocked? = blocked_at.present?

  def block! = update!(blocked_at: Time.current)

  def unblock! = update!(blocked_at: nil)

  def mark_phone_verified! = update!(phone_verified_at: Time.current)

  def phone_display = PhoneNumber.new(phone).display

  def first_name = name.to_s.split.first

  def no_show_count = bookings.no_show.count
end
