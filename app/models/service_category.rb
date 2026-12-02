class ServiceCategory < ApplicationRecord
  has_many :services, -> { order(:position, :name) }, dependent: :restrict_with_error

  validates :name, presence: true

  scope :ordered, -> { order(:position, :name) }

  # Categorias com pelo menos um serviço visível, com os serviços já carregados.
  def self.for_menu
    ordered.includes(:services).select { |category| category.services.any?(&:active) }
  end
end
