class Service < ApplicationRecord
  belongs_to :service_category
  has_many :service_assignments, dependent: :destroy
  has_many :users, through: :service_assignments
  has_many :bookings, dependent: :restrict_with_error

  validates :name, presence: true
  validates :duration_minutes, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 480 }
  validates :price_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:position, :name) }

  # Price in euros for forms (e.g. "2,5" or "14").
  # Team members who do the service, preloaded with what the free-time calculation needs
  # (weekly schedule and Google connection). strict_loading logs a warning if anyone
  # goes back to loading associations one by one (N+1).
  def staff_for_availability
    staff.includes(:working_hours, :calendar_connection).strict_loading.to_a
  end

  def price
    price_cents.to_d / 100
  end

  def price=(value)
    self.price_cents = (value.to_s.tr(",", ".").to_d * 100).round
  end

  def duration = duration_minutes.minutes

  # Active members who do this service.
  def staff = users.bookable.ordered
end
