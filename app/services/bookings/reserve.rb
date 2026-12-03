# Use case: reserve a time.
#
# - Online (client in the widget): stays "pending" for a few minutes while the
#   client confirms the code. The time is held during that period.
# - Backoffice (member): "confirmed" at once.
#
# The PostgreSQL exclusion constraint is the last line of defence against simultaneous
# bookings for the same time: if two requests arrive together, only one gets in.
module Bookings
  class Reserve < ApplicationCommand
    def initialize(service:, starts_at:, client_attributes:, user: nil, source: "online", notes: nil, business: Business.current)
      @service = service
      @starts_at = starts_at
      @client_attributes = client_attributes
      @user = user
      @source = source
      @notes = notes
      @business = business
    end

    def call
      Booking.expire_stale_holds!

      client = find_or_build_client
      return failure(client.errors.full_messages.to_sentence) unless client.valid?
      return failure(I18n.t("commands.bookings.reserve.blocked")) if client.blocked?

      slot = resolve_slot
      return failure(I18n.t("commands.bookings.reserve.unavailable")) unless slot

      booking = nil
      ActiveRecord::Base.transaction do
        client.save!
        booking = Booking.create!(
          client: client, user: slot.user, service: @service,
          starts_at: slot.starts_at, ends_at: slot.starts_at + @service.duration,
          price_cents: @service.price_cents, source: @source, notes: @notes,
          status: confirm_immediately? ? "confirmed" : "pending",
          confirmed_at: (Time.current if confirm_immediately?),
          hold_expires_at: (@business.hold_minutes.minutes.from_now unless confirm_immediately?)
        )
      end

      after_reserve(booking)
    rescue ActiveRecord::ExclusionViolation
      failure(I18n.t("commands.bookings.reserve.just_taken"))
    rescue ActiveRecord::RecordInvalid => error
      failure(error.record.errors.full_messages.to_sentence)
    end

    private

    def confirm_immediately?
      @source == "staff" || !@business.require_verification?
    end

    def find_or_build_client
      phone = PhoneNumber.normalize(@client_attributes[:phone])
      Client.find_or_initialize_by(phone: phone).tap do |client|
        client.name = @client_attributes[:name] if @client_attributes[:name].present?
        client.email = @client_attributes[:email] if @client_attributes[:email].present?
      end
    end

    def resolve_slot
      date = @starts_at.in_time_zone(@business.zone).to_date
      slots = Availability::Query.new(service: @service, user: @user, date: date, business: @business).slots
      slots.find { |slot| slot.starts_at == @starts_at }
    end

    def after_reserve(booking)
      if booking.confirmed?
        BookingEvents.publish(:confirmed, booking)
        return success(booking)
      end

      issued = Verification::Issue.call(booking: booking)
      return success(booking) if issued.success?

      # Without a code sent, the hold cannot be confirmed: free the time.
      booking.transition_to!("cancelled")
      failure(issued.error)
    end
  end
end
