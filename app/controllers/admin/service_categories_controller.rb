module Admin
  class ServiceCategoriesController < BaseController
    before_action :require_owner!
    before_action :set_category, only: %i[edit update destroy]

    def index = redirect_to(admin_services_path)

    def new
      @category = ServiceCategory.new(position: ServiceCategory.maximum(:position).to_i + 1)
    end

    def create
      @category = ServiceCategory.new(category_params)
      if @category.save
        redirect_to admin_services_path, notice: "Categoria criada."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @category.update(category_params)
        redirect_to admin_services_path, notice: "Categoria atualizada."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @category.destroy
        redirect_to admin_services_path, notice: "Categoria apagada."
      else
        redirect_to admin_services_path, alert: "Só é possível apagar categorias sem serviços."
      end
    end

    private

    def set_category = @category = ServiceCategory.find(params[:id])

    def category_params = params.require(:service_category).permit(:name, :position)
  end
end
