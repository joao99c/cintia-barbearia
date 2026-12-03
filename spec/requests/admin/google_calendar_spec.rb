require "rails_helper"

RSpec.describe "Backoffice Google Calendar connection" do
  let(:rui) { users(:rui) }

  before { post session_path, params: { email_address: rui.email_address, password: "password123" } }

  it "sends the member to Google's consent page with a state" do
    get connect_admin_google_calendar_path

    expect(response.location).to start_with("https://accounts.google.com/o/oauth2/auth")
    expect(response.location).to include("state=#{session[:google_oauth_state]}")
  end

  describe "callback" do
    before { get connect_admin_google_calendar_path }

    let(:state) { session[:google_oauth_state] }

    it "connects the calendar when Google returns the same state" do
      allow(Calendars::GoogleOAuth).to receive(:connect!)

      get callback_admin_google_calendar_path(state: state, code: "the-code")

      expect(Calendars::GoogleOAuth).to have_received(:connect!).with(user: rui, code: "the-code", redirect_uri: anything)
      expect(flash[:notice]).to eq I18n.t("admin.google_calendar.callback.connected")
    end

    it "refuses a different state" do
      allow(Calendars::GoogleOAuth).to receive(:connect!)

      get callback_admin_google_calendar_path(state: "forged", code: "the-code")

      expect(Calendars::GoogleOAuth).not_to have_received(:connect!)
      expect(flash[:alert]).to eq I18n.t("admin.google_calendar.callback.cancelled")
    end

    it "warns when Google refuses the code" do
      allow(Calendars::GoogleOAuth).to receive(:connect!).and_raise(Signet::AuthorizationError, "invalid_grant")

      get callback_admin_google_calendar_path(state: state, code: "the-code")

      expect(flash[:alert]).to eq I18n.t("admin.google_calendar.callback.failed")
    end
  end

  it "disconnects the calendar" do
    rui.create_calendar_connection!(access_token: "access")

    delete admin_google_calendar_path

    expect(rui.reload.calendar_connection).to be_nil
    expect(flash[:notice]).to eq I18n.t("admin.google_calendar.destroy.disconnected")
  end
end
