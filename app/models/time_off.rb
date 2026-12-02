# Férias, doença, folgas pontuais ou encerramento da barbearia (user = nil).
class TimeOff < ApplicationRecord
  KINDS = %w[vacation sick personal closure].freeze

  belongs_to :user, optional: true

  enum :kind, KINDS.index_by(&:itself), default: "vacation"

  validates :starts_at, :ends_at, presence: true
  validate :ends_after_start

  scope :overlapping, ->(from, to) { where("starts_at < ? AND ends_at > ?", to, from) }
  scope :for_user, ->(user) { where(user_id: [ user.id, nil ]) }
  scope :upcoming, -> { where("ends_at > ?", Time.current).order(:starts_at) }

  def whole_business? = user_id.nil?

  private

  def ends_after_start
    return if starts_at.blank? || ends_at.blank?

    errors.add(:ends_at, "tem de ser depois do início") if ends_at <= starts_at
  end
end
