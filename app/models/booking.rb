# A booking. Its life cycle follows a simple state machine (State pattern):
#
#   pending ──► confirmed ──► completed
#      │            ├──────► no_show
#      │            └──────► cancelled
#      ├──► cancelled
#      └──► expired   (the client did not confirm the code in time)
class Booking < ApplicationRecord
  class InvalidTransition < StandardError; end

  STATUSES = %w[pending confirmed completed no_show cancelled expired].freeze
  ACTIVE_STATUSES = %w[pending confirmed].freeze
  TRANSITIONS = {
    "pending" => %w[confirmed cancelled expired],
    "confirmed" => %w[completed no_show cancelled],
    "completed" => [],
    "no_show" => [],
    "cancelled" => [],
    "expired" => []
  }.freeze
  SOURCES = %w[online staff].freeze

  belongs_to :client
  belongs_to :user
  belongs_to :service
  has_many :verification_codes, dependent: :destroy

  has_secure_token :token, length: 24

  enum :status, STATUSES.index_by(&:itself), default: "pending"
  enum :source, SOURCES.index_by(&:itself), default: "online", prefix: :from

  validates :starts_at, :ends_at, presence: true
  validate :ends_after_start

  scope :chronological, -> { order(:starts_at) }
  scope :between, ->(from, to) { where("starts_at < ? AND ends_at > ?", to, from) }
  scope :on_day, ->(date, zone = Time.zone) {
    from = zone.local(date.year, date.month, date.day)
    between(from, from + 1.day)
  }
  scope :upcoming, -> { where("starts_at >= ?", Time.current).chronological }
  # Bookings that take up the agenda: confirmed, or pending within the hold deadline.
  scope :occupying, -> {
    confirmed.or(pending.where("hold_expires_at IS NULL OR hold_expires_at > ?", Time.current))
  }

  def self.expire_stale_holds!
    pending.where("hold_expires_at <= ?", Time.current).update_all(status: "expired", updated_at: Time.current)
  end

  def can_transition_to?(new_status) = TRANSITIONS.fetch(status, []).include?(new_status.to_s)

  def transition_to!(new_status)
    new_status = new_status.to_s
    raise InvalidTransition, "#{status} → #{new_status}" unless can_transition_to?(new_status)

    attributes = { status: new_status }
    attributes[:confirmed_at] = Time.current if new_status == "confirmed"
    attributes[:cancelled_at] = Time.current if new_status == "cancelled"
    update!(attributes)
  end

  def allowed_transitions = TRANSITIONS.fetch(status, [])

  def duration_minutes = ((ends_at - starts_at) / 60).round

  def hold_expired? = pending? && hold_expires_at.present? && hold_expires_at <= Time.current

  # The client can only cancel online up to X hours before (shop settings).
  def cancellable_by_client?(business = Business.current)
    (pending? || confirmed?) && starts_at > business.cancellation_notice_hours.hours.from_now
  end

  def status_label = I18n.t("enums.booking_status.#{status}")

  private

  def ends_after_start
    return if starts_at.blank? || ends_at.blank?

    errors.add(:ends_at, :after_start) if ends_at <= starts_at
  end
end
