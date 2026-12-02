# A barbearia. Aplicação de empresa única: existe sempre um só registo.
# Padrão Singleton (GoF): o acesso faz-se sempre por Business.current.
class Business < ApplicationRecord
  VERIFICATION_CHANNELS = %w[sms email sms_and_email].freeze
  SLOT_INTERVALS = [ 5, 10, 15, 20, 30, 60 ].freeze

  enum :verification_channel, VERIFICATION_CHANNELS.index_by(&:itself), prefix: :verify_by, default: "sms"

  validates :name, :time_zone, presence: true
  validates :slot_interval_minutes, inclusion: { in: SLOT_INTERVALS }
  validates :min_notice_minutes, :max_days_ahead, :cancellation_notice_hours, :hold_minutes, :buffer_minutes,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :only_one_business, on: :create

  # Uma query por pedido ou job (fica em Current, que o Rails limpa no fim de cada um).
  def self.current
    Current.business ||= first || raise(ActiveRecord::RecordNotFound, "Empresa não configurada. Corra bin/rails db:seed")
  end

  def zone = ActiveSupport::TimeZone[time_zone]

  def today = zone.today

  def last_bookable_date = today + max_days_ahead.days

  def channels_for_verification
    verify_by_sms_and_email? ? %w[sms email] : [ verification_channel ]
  end

  private

  def only_one_business
    errors.add(:base, :already_configured) if Business.exists?
  end
end
