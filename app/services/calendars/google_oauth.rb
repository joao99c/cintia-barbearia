require "signet/oauth_2/client"

# OAuth 2.0 authorization with Google (only the member themselves connects their account).
module Calendars
  module GoogleOAuth
    SCOPES = %w[
      https://www.googleapis.com/auth/calendar.events
      https://www.googleapis.com/auth/calendar.freebusy
      openid
      email
    ].freeze

    module_function

    def configured? = ENV["GOOGLE_CLIENT_ID"].present? && ENV["GOOGLE_CLIENT_SECRET"].present?

    def client(redirect_uri: nil, connection: nil)
      Signet::OAuth2::Client.new(
        client_id: ENV["GOOGLE_CLIENT_ID"],
        client_secret: ENV["GOOGLE_CLIENT_SECRET"],
        authorization_uri: "https://accounts.google.com/o/oauth2/auth",
        token_credential_uri: "https://oauth2.googleapis.com/token",
        scope: SCOPES,
        redirect_uri: redirect_uri,
        access_token: connection&.access_token,
        refresh_token: connection&.refresh_token,
        expires_at: connection&.expires_at
      )
    end

    def authorization_url(redirect_uri:, state:)
      client(redirect_uri: redirect_uri).authorization_uri(access_type: "offline", prompt: "consent", state: state).to_s
    end

    # Exchanges the code returned by Google for tokens and saves the connection.
    def connect!(user:, code:, redirect_uri:)
      oauth = client(redirect_uri: redirect_uri)
      oauth.code = code
      oauth.fetch_access_token!

      connection = user.calendar_connection || user.build_calendar_connection
      connection.update!(
        access_token: oauth.access_token,
        refresh_token: oauth.refresh_token.presence || connection.refresh_token,
        expires_at: oauth.expires_at,
        account_email: (oauth.decoded_id_token&.dig("email") if oauth.id_token.present?)
      )
      connection
    end

    # Authorized client, refreshing the access token when it expires.
    def authorized_client(connection)
      oauth = client(connection: connection)
      if connection.access_token_expired?
        oauth.refresh!
        connection.update!(access_token: oauth.access_token, expires_at: oauth.expires_at)
      end
      oauth
    end
  end
end
