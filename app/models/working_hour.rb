# Um intervalo de trabalho semanal (ex.: terça, 09:00–21:00).
class WorkingHour < ApplicationRecord
  belongs_to :user

  validates :wday, inclusion: { in: 0..6 }
  validates :starts_minute, :ends_minute, numericality: { only_integer: true, in: 0..(24 * 60) }
  validate :ends_after_start

  scope :on_wday, ->(wday) { where(wday: wday) }

  def self.minutes_from(hhmm)
    hours, minutes = hhmm.to_s.split(":").map(&:to_i)
    hours.to_i * 60 + minutes.to_i
  end

  def self.format_minutes(total)
    format("%02d:%02d", total / 60, total % 60)
  end

  def starts_label = self.class.format_minutes(starts_minute)

  def ends_label = self.class.format_minutes(ends_minute)

  # Intervalo concreto numa data, no fuso horário da barbearia.
  def interval_on(date, zone)
    midnight = zone.local(date.year, date.month, date.day)
    Availability::Interval.new(midnight + starts_minute.minutes, midnight + ends_minute.minutes)
  end

  private

  def ends_after_start
    return if starts_minute.blank? || ends_minute.blank?

    errors.add(:ends_minute, "tem de ser depois da hora de início") if ends_minute <= starts_minute
  end
end
