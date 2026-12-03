require "rails_helper"

RSpec.describe "Backoffice clients, schedules and settings" do
  def sign_in(user) = post(session_path, params: { email_address: user.email_address, password: "password123" })

  describe "clients" do
    before { sign_in users(:rui) }

    let(:client) { clients(:joana) }

    it "searches clients and shows a client's history" do
      get admin_clients_path(q: "Joana")
      expect(response.body).to include(client.name)

      get admin_client_path(client)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(bookings(:confirmed).service.name)
    end

    it "blocks and unblocks a number" do
      patch admin_client_path(client), params: { block: "1" }
      expect(client.reload).to be_blocked
      expect(flash[:notice]).to eq I18n.t("admin.clients.update.updated")

      patch admin_client_path(client), params: { block: "0" }
      expect(client.reload).not_to be_blocked
    end

    it "saves internal notes" do
      patch admin_client_path(client), params: { client: { notes: "Prefers the morning" } }

      expect(response).to redirect_to(admin_client_path(client))
      expect(client.reload.notes).to eq "Prefers the morning"
    end
  end

  describe "weekly schedule" do
    let(:rui) { users(:rui) }

    before { sign_in rui }

    it "opens the member's own schedule" do
      get edit_admin_team_member_schedule_path(rui)
      expect(response).to have_http_status(:ok)
    end

    it "saves the schedule" do
      patch admin_team_member_schedule_path(rui), params: { schedule: {
        "3" => { open: "1", shifts: { "0" => { starts: "10:00", ends: "18:00" } } }
      } }

      expect(response).to redirect_to(admin_team_members_path)
      expect(rui.working_hours.reload.map(&:wday)).to eq [ 3 ]
    end

    it "shows the form again when a day has no hours" do
      patch admin_team_member_schedule_path(rui), params: { schedule: { "3" => { open: "1" } } }

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "settings" do
    before { sign_in users(:cintia) }

    let(:business) { businesses(:shop) }

    it "updates the booking rules" do
      get edit_admin_settings_path
      expect(response).to have_http_status(:ok)

      patch admin_settings_path, params: { business: { cancellation_notice_hours: 12, verification_channel: "email" } }

      expect(response).to redirect_to(edit_admin_settings_path)
      expect(business.reload).to have_attributes(cancellation_notice_hours: 12, verification_channel: "email")
    end

    it "refuses invalid settings" do
      patch admin_settings_path, params: { business: { name: "" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(business.reload.name).to be_present
    end
  end
end
