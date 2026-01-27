class RegistrationsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:new]

  def new
    keycloak_register_url = build_keycloak_register_url
    redirect_to keycloak_register_url, allow_other_host: true
  end

  private

  def build_keycloak_register_url
    issuer = ENV.fetch("KEYCLOAK_ISSUER", "http://keycloak:8080/realms/rails-app")
    client_id = ENV.fetch("KEYCLOAK_CLIENT_ID", "rails-app")
    redirect_uri = ENV.fetch("KEYCLOAK_REDIRECT_URI", "http://keycloak:3000/auth/keycloak/callback")

    "#{issuer}/protocol/openid-connect/registrations?client_id=#{client_id}&redirect_uri=#{CGI.escape(redirect_uri)}&response_type=code&scope=openid+email+profile"
  end
end
