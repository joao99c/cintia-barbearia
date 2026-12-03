module Admin
  class BaseController < ApplicationController
    layout "admin"

    private

    # Only the owner changes services, the team and settings.
    def require_owner!
      return if current_user.owner?

      redirect_to admin_root_path, alert: t("admin.owner_only")
    end

    def require_self_or_owner!(user)
      return if current_user.can_manage?(user)

      redirect_to admin_root_path, alert: t("admin.cannot_manage_member")
    end

    # Members without the owner role only see their own bookings.
    def visible_bookings
      current_user.owner? ? Booking.all : current_user.bookings
    end

    def visible_staff
      current_user.owner? ? User.active.ordered : User.where(id: current_user.id)
    end
  end
end
