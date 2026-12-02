module Admin
  class SettingsController < BaseController
    before_action :require_owner!

    def edit; end

    def update
      if business.update(settings_params)
        redirect_to edit_admin_settings_path, notice: "Definições guardadas."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def settings_params
      params.require(:business).permit(
        :name, :tagline, :phone, :email, :address, :instagram,
        :slot_interval_minutes, :min_notice_minutes, :max_days_ahead, :cancellation_notice_hours,
        :hold_minutes, :buffer_minutes, :require_verification, :verification_channel
      )
    end
  end
end
