require "rails_helper"

RSpec.describe Calendars::GoogleOAuth do
  let(:token_url) { "https://oauth2.googleapis.com/token" }
  let(:user) { users(:rui) }

  around do |example|
    original = ENV.to_h.slice("GOOGLE_CLIENT_ID", "GOOGLE_CLIENT_SECRET")
    ENV.update("GOOGLE_CLIENT_ID" => "client-id", "GOOGLE_CLIENT_SECRET" => "client-secret")
    example.run
  ensure
    ENV.delete("GOOGLE_CLIENT_ID")
    ENV.delete("GOOGLE_CLIENT_SECRET")
    ENV.update(original)
  end

  def token_response(**tokens)
    { headers: { "Content-Type" => "application/json" }, body: { token_type: "Bearer", expires_in: 3600, **tokens }.to_json }
  end

  it "is configured when the client id and secret are set" do
    expect(described_class).to be_configured
  end

  it "builds the consent URL with offline access and the state" do
    url = described_class.authorization_url(redirect_uri: "https://example.com/callback", state: "abc")

    expect(url).to start_with("https://accounts.google.com/o/oauth2/auth")
    expect(url).to include("access_type=offline", "state=abc", "client_id=client-id")
  end

  describe ".connect!" do
    it "exchanges the code for tokens and saves the connection" do
      stub_request(:post, token_url).with(body: hash_including("code" => "the-code"))
        .to_return(token_response(access_token: "access", refresh_token: "refresh"))

      connection = described_class.connect!(user: user, code: "the-code", redirect_uri: "https://example.com/callback")

      expect(connection).to be_persisted
      expect(connection.access_token).to eq "access"
      expect(connection.refresh_token).to eq "refresh"
      expect(connection.expires_at).to be_within(1.minute).of(1.hour.from_now)
    end

    it "keeps the previous refresh token when Google doesn't send a new one" do
      user.create_calendar_connection!(access_token: "old", refresh_token: "kept")
      stub_request(:post, token_url).to_return(token_response(access_token: "new"))

      connection = described_class.connect!(user: user, code: "the-code", redirect_uri: "https://example.com/callback")

      expect(connection.reload).to have_attributes(access_token: "new", refresh_token: "kept")
    end
  end

  describe ".authorized_client" do
    it "refreshes an expired access token and saves it" do
      connection = user.create_calendar_connection!(access_token: "old", refresh_token: "refresh", expires_at: 1.hour.ago)
      stub_request(:post, token_url).with(body: hash_including("grant_type" => "refresh_token"))
        .to_return(token_response(access_token: "fresh"))

      expect(described_class.authorized_client(connection).access_token).to eq "fresh"
      expect(connection.reload.access_token).to eq "fresh"
    end

    it "uses a valid access token as is" do
      connection = user.create_calendar_connection!(access_token: "valid", expires_at: 1.hour.from_now)

      expect(described_class.authorized_client(connection).access_token).to eq "valid"
      expect(a_request(:post, token_url)).not_to have_been_made
    end
  end
end
