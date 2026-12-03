require "rails_helper"

# Who can do what in the backoffice:
# - signed out: nothing (redirected to sign in);
# - barber (Rui): only their own bookings, profile, schedule and time off;
# - owner (Cíntia): everything.
RSpec.describe "Backoffice permissions" do
  let(:cintia) { users(:cintia) }
  let(:rui) { users(:colaborador) }
  let(:owner_only) { I18n.t("admin.owner_only") }
  let(:cannot_manage) { I18n.t("admin.cannot_manage_member") }

  def sign_in(user)
    post session_path, params: { email_address: user.email_address, password: "password123" }
    expect(response).to redirect_to(admin_root_url)
  end

  describe "signed out" do
    it "redirects to sign in and returns to the requested page afterwards" do
      get admin_agenda_path
      expect(response).to redirect_to(new_session_path)

      post session_path, params: { email_address: cintia.email_address, password: "password123" }
      expect(response).to redirect_to(admin_agenda_url)
    end

    it "cannot change a booking's status" do
      patch transition_admin_booking_path(bookings(:confirmada), to: "completed")
      expect(response).to redirect_to(new_session_path)
      expect(bookings(:confirmada).reload).to be_confirmed
    end

    it "cannot sign in with a wrong password" do
      post session_path, params: { email_address: cintia.email_address, password: "wrong" }
      expect(response).to redirect_to(new_session_path)
      get admin_root_path
      expect(response).to redirect_to(new_session_path)
    end

    it "a deactivated member is locked out, even with an open session" do
      sign_in rui
      rui.update!(active: false)
      get admin_root_path
      expect(response).to redirect_to(new_session_path)
    end
  end

  describe "barber" do
    before { sign_in rui }

    it "opens the day-to-day pages" do
      [ admin_root_path, admin_agenda_path, admin_bookings_path, admin_services_path, admin_team_members_path,
        admin_clients_path, admin_google_calendar_path, new_admin_booking_path ].each do |path|
        get path
        expect(response).to have_http_status(:ok), "#{path} should open (got #{response.status})"
      end
    end

    it "cannot open owner-only pages" do
      [ edit_admin_settings_path, new_admin_service_path, edit_admin_service_path(services(:corte)),
        new_admin_service_category_path, new_admin_team_member_path ].each do |path|
        get path
        expect(response).to redirect_to(admin_root_path), "#{path} should be owner-only"
        expect(flash[:alert]).to eq owner_only
      end
    end

    it "cannot change settings, services or the team" do
      expect {
        patch admin_settings_path, params: { business: { name: "Other" } }
        patch admin_service_path(services(:corte)), params: { service: { price: "1" } }
        delete admin_service_path(services(:corte))
        delete admin_team_member_path(cintia)
        post admin_team_members_path, params: { user: { name: "Intruder", email_address: "x@example.com" } }
      }.not_to change { [ Business.current.reload.name, services(:corte).reload.attributes, cintia.reload.active, User.count ] }
    end

    it "only sees, opens and changes their own bookings" do
      mine = book(:corte, at: "2026-12-01 10:00", with: rui, client: clients(:joana))
      theirs = book(:barba, at: "2026-12-01 11:00", with: cintia, client: clients(:bloqueado))

      get admin_bookings_path
      expect(response.body).to include(clients(:joana).name)
      expect(response.body).not_to include(clients(:bloqueado).name)

      get admin_booking_path(theirs)
      expect(response).to have_http_status(:not_found)

      patch transition_admin_booking_path(theirs, to: "completed")
      expect(response).to have_http_status(:not_found)
      delete admin_booking_path(theirs)
      expect(response).to have_http_status(:not_found)
      expect(theirs.reload).to be_confirmed

      patch transition_admin_booking_path(mine, to: "completed")
      expect(mine.reload).to be_completed
    end

    it "cannot create a walk-in booking for another member" do
      expect {
        post admin_bookings_path, params: {
          service_id: services(:corte).id, user_id: cintia.id, starts_at: lisbon("2026-12-03 10:00").iso8601,
          name: "Pedro", phone: "914 555 222"
        }
      }.not_to change(Booking, :count)
      expect(response).to have_http_status(:not_found)
    end

    it "edits their own profile but cannot promote or deactivate themselves" do
      patch admin_team_member_path(rui), params: { user: { name: "Rui B.", role: "owner", active: "0" } }
      expect(response).to redirect_to(admin_team_members_path)
      expect(rui.reload).to have_attributes(name: "Rui B.", role: "barber", active: true)
    end

    it "cannot edit someone else's profile, schedule or time off" do
      get edit_admin_team_member_path(cintia)
      expect(flash[:alert]).to eq cannot_manage

      patch admin_team_member_path(cintia), params: { user: { name: "Other" } }
      expect(flash[:alert]).to eq cannot_manage
      expect(cintia.reload.name).to eq "Cíntia Silva"

      get edit_admin_team_member_schedule_path(cintia)
      expect(response).to redirect_to(admin_root_path)

      expect {
        post admin_team_member_time_offs_path(cintia), params: { time_off: { kind: "vacation", starts_at: "2026-12-10 00:00", ends_at: "2026-12-10 23:59" } }
      }.not_to change(TimeOff, :count)
      expect(flash[:alert]).to eq cannot_manage
    end

    it "adds their own vacation but not a whole-shop closure" do
      post admin_team_member_time_offs_path(rui), params: {
        time_off: { kind: "vacation", starts_at: "2026-12-10 00:00", ends_at: "2026-12-10 23:59", whole_business: "1" }
      }
      expect(TimeOff.last).to have_attributes(user: rui, kind: "vacation")
    end

    it "cannot delete a whole-shop closure" do
      closure = TimeOff.create!(user: nil, kind: "closure", starts_at: lisbon("2026-12-24 00:00"), ends_at: lisbon("2026-12-26 23:59"))
      delete admin_team_member_time_off_path(rui, closure)
      expect(response).to have_http_status(:not_found)
      expect(TimeOff.exists?(closure.id)).to be true
    end
  end

  describe "owner" do
    before { sign_in cintia }

    it "opens owner-only pages" do
      [ edit_admin_settings_path, new_admin_service_path, new_admin_service_category_path, new_admin_team_member_path,
        edit_admin_team_member_path(rui), edit_admin_team_member_schedule_path(rui) ].each do |path|
        get path
        expect(response).to have_http_status(:ok), "#{path} should open (got #{response.status})"
      end
    end

    it "sees and changes the whole team's bookings" do
      theirs = book(:corte, at: "2026-12-01 10:00", with: rui)
      patch transition_admin_booking_path(theirs, to: "no_show")
      expect(theirs.reload).to be_no_show
    end

    it "changes a member's role and deactivates them (ending their sessions)" do
      rui.sessions.create!(user_agent: "spec", ip_address: "127.0.0.1")
      patch admin_team_member_path(rui), params: { user: { role: "owner" } }
      expect(rui.reload).to be_owner

      delete admin_team_member_path(rui)
      expect(rui.reload).to have_attributes(active: false, bookable: false)
      expect(rui.sessions).to be_empty
    end

    it "cannot deactivate their own account" do
      delete admin_team_member_path(cintia)
      expect(flash[:alert]).to eq I18n.t("admin.team_members.destroy.cannot_deactivate_self")
      expect(cintia.reload).to be_active
    end

    it "adds a whole-shop closure" do
      post admin_team_member_time_offs_path(cintia), params: {
        time_off: { kind: "vacation", starts_at: "2026-12-24 00:00", ends_at: "2026-12-26 23:59", whole_business: "1" }
      }
      expect(TimeOff.last).to have_attributes(user: nil, kind: "closure")
    end
  end
end
