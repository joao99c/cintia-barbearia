# Horário semanal de um colaborador (até dois intervalos por dia, para a pausa de almoço).
module Admin
  class SchedulesController < BaseController
    before_action :set_member
    before_action -> { require_self_or_owner!(@member) }

    def edit
      @week = WeeklySchedule.from(@member)
    end

    def update
      @week = WeeklySchedule.from_params(params.fetch(:schedule, {}))
      if @week.valid? && @week.save_for(@member)
        redirect_to admin_team_members_path, notice: "Horário de #{@member.first_name} guardado."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def set_member = @member = User.find(params[:team_member_id])
  end
end
