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
        redirect_to admin_services_path, notice: t(".created")
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit; end

    def update
      if @service.update(service_params)
        redirect_to admin_services_path, notice: t(".updated")
      else
        render :edit, status: :unprocessable_content
      end
    end

    # Services with history are not deleted: they are hidden.
    def destroy
      if @service.bookings.exists?
        @service.update!(active: false)
        redirect_to admin_services_path, notice: t(".hidden")
      else
        @service.destroy!
        redirect_to admin_services_path, notice: t(".destroyed")
      end
    end

    private

    def set_service = @service = Service.find(params[:id])

    def service_params
      params.require(:service).permit(:name, :description, :service_category_id, :duration_minutes, :price, :position, :active, user_ids: [])
    end
  end
end
