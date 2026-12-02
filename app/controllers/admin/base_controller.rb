module Admin
  class BaseController < ApplicationController
    layout "admin"

    private

    # Só a gestão (owner) mexe em serviços, equipa e definições.
    def require_owner!
      return if current_user.owner?

      redirect_to admin_root_path, alert: "Só a gestão pode fazer esta alteração."
    end

    def require_self_or_owner!(user)
      return if current_user.can_manage?(user)

      redirect_to admin_root_path, alert: "Não tem permissão para alterar este colaborador."
    end

    # Colaboradores sem perfil de gestão só veem as próprias marcações.
    def visible_bookings
      current_user.owner? ? Booking.all : current_user.bookings
    end

    def visible_staff
      current_user.owner? ? User.active.ordered : User.where(id: current_user.id)
    end
  end
end
