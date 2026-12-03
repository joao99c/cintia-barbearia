require "rails_helper"

# Services and categories, managed by the owner.
RSpec.describe "Backoffice services and categories" do
  before { post session_path, params: { email_address: users(:cintia).email_address, password: "password123" } }

  def notice = flash[:notice]

  describe "services" do
    it "opens the new and edit forms" do
      get new_admin_service_path(service_category_id: service_categories(:hair).id)
      expect(response).to have_http_status(:ok)
      get edit_admin_service_path(services(:haircut))
      expect(response).to have_http_status(:ok)
    end

    it "creates a service with a price in euros" do
      expect {
        post admin_services_path, params: { service: {
          name: "Corte criança", service_category_id: service_categories(:hair).id, duration_minutes: 20, price: "8,5",
          user_ids: [ users(:cintia).id ]
        } }
      }.to change(Service, :count).by(1)

      expect(response).to redirect_to(admin_services_path)
      expect(notice).to eq I18n.t("admin.services.create.created")
      expect(Service.last).to have_attributes(price_cents: 850, users: [ users(:cintia) ])
    end

    it "shows the form again when the service is invalid" do
      post admin_services_path, params: { service: { name: "", service_category_id: service_categories(:hair).id, duration_minutes: 0 } }

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "updates a service" do
      patch admin_service_path(services(:beard)), params: { service: { duration_minutes: 25 } }

      expect(response).to redirect_to(admin_services_path)
      expect(services(:beard).reload.duration_minutes).to eq 25
    end

    it "refuses an invalid update" do
      patch admin_service_path(services(:beard)), params: { service: { name: "" } }

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "hides a service with bookings instead of deleting it" do
      delete admin_service_path(services(:haircut))

      expect(notice).to eq I18n.t("admin.services.destroy.hidden")
      expect(services(:haircut).reload.active).to be false
    end

    it "deletes a service without bookings" do
      service = Service.create!(name: "Sobrancelha", service_category: service_categories(:beard), duration_minutes: 10, price_cents: 300)

      expect { delete admin_service_path(service) }.to change(Service, :count).by(-1)
      expect(notice).to eq I18n.t("admin.services.destroy.destroyed")
    end
  end

  describe "categories" do
    it "sends the list to the services page" do
      get admin_service_categories_path
      expect(response).to redirect_to(admin_services_path)
    end

    it "opens the new and edit forms" do
      get new_admin_service_category_path
      expect(response).to have_http_status(:ok)
      get edit_admin_service_category_path(service_categories(:hair))
      expect(response).to have_http_status(:ok)
    end

    it "creates, renames and deletes an empty category" do
      post admin_service_categories_path, params: { service_category: { name: "Coloração" } }
      category = ServiceCategory.find_by!(name: "Coloração")
      expect(notice).to eq I18n.t("admin.service_categories.create.created")

      patch admin_service_category_path(category), params: { service_category: { name: "Cor" } }
      expect(category.reload.name).to eq "Cor"

      expect { delete admin_service_category_path(category) }.to change(ServiceCategory, :count).by(-1)
      expect(notice).to eq I18n.t("admin.service_categories.destroy.destroyed")
    end

    it "refuses an invalid category" do
      post admin_service_categories_path, params: { service_category: { name: "" } }
      expect(response).to have_http_status(:unprocessable_content)

      patch admin_service_category_path(service_categories(:hair)), params: { service_category: { name: "" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "keeps a category that still has services" do
      expect { delete admin_service_category_path(service_categories(:hair)) }.not_to change(ServiceCategory, :count)
      expect(flash[:alert]).to eq I18n.t("admin.service_categories.destroy.has_services")
    end
  end
end
