# frozen_string_literal: true

class TokenValidityMiddleware
  REFRESH_THRESHOLD_SECONDS = 60

  def initialize(app)
    @app = app
  end

  def call(env)
    session = ActionDispatch::Request.new(env).session

    if session[:token_info]
      token_info = session[:token_info]
      remaining_seconds = (token_info[:expires_at] || 0) - Time.now.to_i
      if remaining_seconds <= REFRESH_THRESHOLD_SECONDS && token_info[:refresh_token].present?
        refresh_access_token(session)
      end
      
      fetch_userinfo(env, token_info[:access_token])
      userinfo = env["keycloak.userinfo"]
    end

    @app.call(env)
  end

  private

  def refresh_access_token(session)
    token_info = session[:token_info]
    refresh_token = token_info[:refresh_token]

    client = build_oauth_client(session)
    client.refresh_token = refresh_token

    new_token = client.access_token!(:refresh_token)

    session[:token_info] = {
      access_token: new_token.access_token,
      refresh_token: new_token.refresh_token || refresh_token,
      expires_at: Time.now.to_i + new_token.expires_in,
      issued_at: Time.now.to_i
    }

    Rails.logger.info("[TokenValidityMiddleware] Token refreshed successfully")
  rescue StandardError => e
    Rails.logger.error("[TokenValidityMiddleware] Failed to refresh token: #{e.message}")
    clear_session(session)
  end

  def build_oauth_client(session)
    keycloak_realm = get_current_realm(session)
    keycloak_internal = ENV.fetch("KEYCLOAK_INTERNAL_URL", "")
    token_endpoint = "#{keycloak_internal}/realms/#{keycloak_realm}/protocol/openid-connect/token"

    Rack::OAuth2::Client.new(
      identifier: ENV.fetch("KEYCLOAK_CLIENT_ID", ""),
      secret: ENV.fetch("KEYCLOAK_CLIENT_SECRET", ""),
      token_endpoint: token_endpoint
    )
  end

  def get_current_realm(session)
    case session[:provider].to_s
    when "keycloak"
      keycloak_realm = ENV.fetch("KEYCLOAK_REALM", "")
    when "keycloak_alternative"
      keycloak_realm = ENV.fetch("KEYCLOAK_ALTERNATIVE_REALM", "")
    else
      raise "Unknown provider: #{session[:provider]}"
    end

    keycloak_realm
  end

  def clear_session(session)
    session.delete(:token_info)
    session.delete(:user_id)
  end

  def fetch_userinfo(env, access_token)
    return unless access_token

    access_token_obj = OpenIDConnect::AccessToken.new(
      access_token: access_token,
      client: build_openid_client
    )

    env["keycloak.userinfo"] = access_token_obj.userinfo!
  rescue StandardError => e
    Rails.logger.error("[TokenValidityMiddleware] Failed to fetch userinfo: #{e.message}")
  end

  def build_openid_client(session)
    keycloak_internal = ENV.fetch("KEYCLOAK_INTERNAL_URL", "")
    keycloak_realm = get_current_realm(session)
    base_url = "#{keycloak_internal}/realms/#{keycloak_realm}/protocol/openid-connect"

    OpenIDConnect::Client.new(
      identifier: ENV.fetch("KEYCLOAK_CLIENT_ID", ""),
      secret: ENV.fetch("KEYCLOAK_CLIENT_SECRET", ""),
      userinfo_endpoint: "#{base_url}/userinfo"
    )
  end
end
