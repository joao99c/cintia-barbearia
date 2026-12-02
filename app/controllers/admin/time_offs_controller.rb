# Férias, doença, folgas e encerramentos.
module Admin
  class TimeOffsController < BaseController
    before_action :set_member
    before_action -> { require_self_or_owner!(@member) }

    def index
      @time_offs = TimeOff.where(user_id: [ @member.id, nil ]).upcoming
    end

    def new
      start = business.today + 1.day
      @time_off = @member.time_offs.new(kind: "vacation", starts_at: start.beginning_of_day, ends_at: start.end_of_day.change(sec: 0))
    end

    def create
      attributes = time_off_params
      whole_business = attributes.delete(:whole_business) == "1" && current_user.owner?
      @time_off = TimeOff.new(attributes.merge(user: whole_business ? nil : @member))
      @time_off.kind = "closure" if whole_business

      if @time_off.save
        redirect_to admin_team_member_time_offs_path(@member), notice: "Ausência registada. Esses horários deixam de aparecer no site."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def destroy
      scope = current_user.owner? ? TimeOff.where(user_id: [ @member.id, nil ]) : @member.time_offs
      time_off = scope.find(params[:id])
      time_off.destroy!
      redirect_to admin_team_member_time_offs_path(@member), notice: "Ausência removida."
    end

    private

    def set_member = @member = User.find(params[:team_member_id])

    def time_off_params = params.require(:time_off).permit(:starts_at, :ends_at, :kind, :note, :whole_business)
  end
end
