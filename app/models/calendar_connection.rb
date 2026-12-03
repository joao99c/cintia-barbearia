# A member's OAuth authorization for their Google Calendar.
class CalendarConnection < ApplicationRecord
  belongs_to :user

  encrypts :access_token
  encrypts :refresh_token

  validates :provider, :calendar_id, presence: true

  def access_token_expired? = expires_at.blank? || expires_at <= 1.minute.from_now
end
