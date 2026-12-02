class ServiceAssignment < ApplicationRecord
  belongs_to :service
  belongs_to :user

  validates :user_id, uniqueness: { scope: :service_id }
end
