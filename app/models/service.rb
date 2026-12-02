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

  # Preço em euros para formulários (ex.: "2,5" ou "14").
  def price
    price_cents.to_d / 100
  end

  def price=(value)
    self.price_cents = (value.to_s.tr(",", ".").to_d * 100).round
  end

  def duration = duration_minutes.minutes

  # Colaboradores ativos que fazem este serviço.
  def staff = users.bookable.ordered
end
