# URLs para o browser (localhost com HTTPS)
keycloak_public = ENV.fetch("KEYCLOAK_PUBLIC_URL", "https://localhost:8443")
# URLs para comunicação interna entre containers
keycloak_internal = ENV.fetch("KEYCLOAK_INTERNAL_URL", "https://keycloak:8443")
keycloak_realm = ENV.fetch("KEYCLOAK_REALM", "rails-app")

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
    discovery: false,
    client_auth_method: :basic,
    client_options: {
      identifier: ENV.fetch("KEYCLOAK_CLIENT_ID", "rails-app"),
      secret: ENV.fetch("KEYCLOAK_CLIENT_SECRET", ""),
      redirect_uri: ENV.fetch("KEYCLOAK_REDIRECT_URI", "http://localhost:3000/auth/keycloak/callback"),
      scheme: "https",
      host: "keycloak",
      port: 8443,
      authorization_endpoint: "#{keycloak_public}/realms/#{keycloak_realm}/protocol/openid-connect/auth",
      token_endpoint: "#{keycloak_internal}/realms/#{keycloak_realm}/protocol/openid-connect/token",
      userinfo_endpoint: "#{keycloak_internal}/realms/#{keycloak_realm}/protocol/openid-connect/userinfo",
      jwks_uri: "#{keycloak_internal}/realms/#{keycloak_realm}/protocol/openid-connect/certs",
      end_session_endpoint: "#{keycloak_public}/realms/#{keycloak_realm}/protocol/openid-connect/logout"
    }
end

OmniAuth.config.logger = Rails.logger
OmniAuth.config.allowed_request_methods = [:post]
