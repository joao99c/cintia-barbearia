# Equipa: adicionar colaboradores (recebem convite por email), editar, desativar.
module Admin
  class TeamMembersController < BaseController
    before_action :require_owner!, only: %i[new create destroy]
    before_action :set_member, only: %i[edit update destroy]
    before_action -> { require_self_or_owner!(@member) }, only: %i[edit update]

    def index
      @members = User.ordered.includes(:working_hours, :services, :calendar_connection)
    end

    def new
      @member = User.new(role: "barber", bookable: true, color: User::COLORS.sample)
    end

    def create
      @member = User.new(member_params.merge(password: SecureRandom.base58(24)))
      if @member.save
        @member.services = Service.active
        PasswordsMailer.invite(@member).deliver_later
        redirect_to edit_admin_team_member_schedule_path(@member), notice: t(".created", name: @member.first_name)
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit; end

    def update
      if @member.update(member_params)
        redirect_to admin_team_members_path, notice: t(".updated")
      else
        render :edit, status: :unprocessable_content
      end
    end

    # Desativar em vez de apagar: o histórico de marcações mantém-se.
    def destroy
      if @member == current_user
        redirect_to admin_team_members_path, alert: t(".cannot_deactivate_self")
      else
        @member.update!(active: false, bookable: false)
        @member.sessions.destroy_all
        redirect_to admin_team_members_path, notice: t(".deactivated", name: @member.first_name)
      end
    end

    private

    def set_member = @member = User.find(params[:id])

    def member_params
      permitted = %i[name email_address phone bio color bookable position]
      permitted += %i[role active] if current_user.owner?
      params.require(:user).permit(*permitted)
    end
  end
end
