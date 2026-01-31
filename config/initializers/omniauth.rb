keycloak_public = ENV.fetch("KEYCLOAK_PUBLIC_URL", "")
keycloak_internal = ENV.fetch("KEYCLOAK_INTERNAL_URL", "")
keycloak_realm = ENV.fetch("KEYCLOAK_REALM", "")
keycloak_alternative_realm = ENV.fetch("KEYCLOAK_ALTERNATIVE_REALM", "lekito")

# Desabilitar verificação SSL em desenvolvimento (certificado self-signed)
if Rails.env.development?
  OpenIDConnect.http_config do |config|
    config.ssl.verify = false
  end
  Rack::OAuth2.http_config do |config|
    config.ssl.verify = false
  end
end

Rails.application.config.middleware.use OmniAuth::Builder do
  provider :openid_connect,
    name: :keycloak,
    scope: [:openid, :email, :profile],
    response_type: :code,
    issuer: "#{keycloak_public}/realms/#{keycloak_realm}",
    client_options: {
      identifier: ENV.fetch("KEYCLOAK_CLIENT_ID", ""),
      secret: ENV.fetch("KEYCLOAK_CLIENT_SECRET", ""),
      redirect_uri: ENV.fetch("KEYCLOAK_REDIRECT_URI", ""),
      host: ENV.fetch("KEYCLOAK_HOSTNAME", ""),
      authorization_endpoint: "#{keycloak_public}/realms/#{keycloak_realm}/protocol/openid-connect/auth",
      end_session_endpoint: "#{keycloak_public}/realms/#{keycloak_realm}/protocol/openid-connect/logout",
      # internal endpoint for token exchange and user info
      token_endpoint: "#{keycloak_internal}/realms/#{keycloak_realm}/protocol/openid-connect/token",
      userinfo_endpoint: "#{keycloak_internal}/realms/#{keycloak_realm}/protocol/openid-connect/userinfo",
      jwks_uri: "#{keycloak_internal}/realms/#{keycloak_realm}/protocol/openid-connect/certs",
    }
  
  provider :openid_connect,
    name: :keycloak_alternative,
    scope: [:openid, :email, :profile],
    response_type: :code,
    issuer: "#{keycloak_public}/realms/#{keycloak_alternative_realm}",
    client_options: {
      identifier: ENV.fetch("KEYCLOAK_CLIENT_ID", ""),
      secret: "fPVDzPfCo5k0yxHOMKwD7H7WjhgatNNH",
      redirect_uri: ENV.fetch("KEYCLOAK_ALTERNATIVE_REDIRECT_URI", ""),
      host: ENV.fetch("KEYCLOAK_HOSTNAME", ""),
      authorization_endpoint: "#{keycloak_public}/realms/#{keycloak_alternative_realm}/protocol/openid-connect/auth",
      end_session_endpoint: "#{keycloak_public}/realms/#{keycloak_alternative_realm}/protocol/openid-connect/logout",
      # internal endpoint for token exchange and user info
      token_endpoint: "#{keycloak_internal}/realms/#{keycloak_alternative_realm}/protocol/openid-connect/token",
      userinfo_endpoint: "#{keycloak_internal}/realms/#{keycloak_alternative_realm}/protocol/openid-connect/userinfo",
      jwks_uri: "#{keycloak_internal}/realms/#{keycloak_alternative_realm}/protocol/openid-connect/certs",
    }
end

OmniAuth.config.logger = Rails.logger
OmniAuth.config.allowed_request_methods = [:post]
