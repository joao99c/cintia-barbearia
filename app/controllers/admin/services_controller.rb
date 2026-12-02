module Admin
  class ServicesController < BaseController
    before_action :require_owner!, except: :index
    before_action :set_service, only: %i[edit update destroy]

    def index
      @categories = ServiceCategory.ordered.includes(services: :users)
    end

    def new
      @service = Service.new(service_category_id: params[:service_category_id], duration_minutes: 30, active: true, user_ids: User.bookable.ids)
    end

    def create
      @service = Service.new(service_params)
      if @service.save
        redirect_to admin_services_path, notice: "Serviço criado."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @service.update(service_params)
        redirect_to admin_services_path, notice: "Serviço atualizado."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    # Serviços com histórico não se apagam: ficam escondidos.
    def destroy
      if @service.bookings.exists?
        @service.update!(active: false)
        redirect_to admin_services_path, notice: "O serviço tem marcações no histórico: foi escondido do site."
      else
        @service.destroy!
        redirect_to admin_services_path, notice: "Serviço apagado."
      end
    end

    private

    def set_service = @service = Service.find(params[:id])

    def service_params
      params.require(:service).permit(:name, :description, :service_category_id, :duration_minutes, :price, :position, :active, user_ids: [])
    end
  end
end
