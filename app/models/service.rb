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
  # Equipa que faz o serviço, já com o que o cálculo de horas livres precisa
  # (horário semanal e ligação ao Google). strict_loading avisa no log se alguém
  # voltar a carregar associações uma a uma (N+1).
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

  # Colaboradores ativos que fazem este serviço.
  def staff = users.bookable.ordered
end
