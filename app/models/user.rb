# A shop team member. At the same time:
# - someone who signs in to the backoffice, and
# - someone who takes bookings (if bookable).
class User < ApplicationRecord
  ROLES = %w[owner barber].freeze
  COLORS = %w[#0a0a0a #7a1c26 #1d4f91 #1f7a4d #9a6700 #6b3fa0].freeze

  has_secure_password

  has_many :sessions, dependent: :destroy
  has_many :service_assignments, dependent: :destroy
  has_many :services, through: :service_assignments
  has_many :working_hours, -> { order(:wday, :starts_minute) }, dependent: :destroy
  has_many :time_offs, dependent: :destroy
  has_many :bookings, dependent: :restrict_with_error
  has_one :calendar_connection, dependent: :destroy

  enum :role, ROLES.index_by(&:itself), default: "barber"

  normalizes :email_address, with: ->(email) { email.strip.downcase }

  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, allow_nil: true

  scope :active, -> { where(active: true) }
  scope :bookable, -> { active.where(bookable: true) }
  scope :ordered, -> { order(:position, :name) }

  generates_token_for :password_reset, expires_in: 48.hours do
    password_salt&.last(10)
  end

  def first_name = name.to_s.split.first

  def initials = name.to_s.split.map { |part| part[0] }.first(2).join.upcase

  def calendar_connected? = calendar_connection.present?

  def can_manage?(other_user) = owner? || other_user == self
end
