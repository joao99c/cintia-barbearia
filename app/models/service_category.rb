class ServiceCategory < ApplicationRecord
  has_many :services, -> { order(:position, :name) }, dependent: :restrict_with_error

  validates :name, presence: true

  scope :ordered, -> { order(:position, :name) }

  # Categories with at least one visible service, with services preloaded.
  def self.for_menu
    ordered.includes(:services).select { |category| category.services.any?(&:active) }
  end
end
