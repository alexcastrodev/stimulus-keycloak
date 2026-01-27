class SessionsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:new, :create, :failure]

  def new
    redirect_to dashboard_path if logged_in?
  end

  def create
    user = User.find_or_create_from_omniauth(auth_hash)

    if user.persisted?
      session[:user_id] = user.id
      redirect_to dashboard_path, notice: "Login realizado com sucesso!"
    else
      redirect_to login_path, alert: "Erro ao fazer login. Tente novamente."
    end
  end

  def destroy
    keycloak_logout_url = build_keycloak_logout_url
    reset_session
    redirect_to keycloak_logout_url, allow_other_host: true
  end

  def failure
    redirect_to login_path, alert: "Falha na autenticacao: #{params[:message]}"
  end

  private

  def auth_hash
    request.env["omniauth.auth"]
  end

  def build_keycloak_logout_url
    issuer = ENV.fetch("KEYCLOAK_ISSUER", "http://keycloak:8080/realms/rails-app")
    post_logout_redirect = ENV.fetch("KEYCLOAK_POST_LOGOUT_REDIRECT_URI", "http://keycloak:3000/login")
    "#{issuer}/protocol/openid-connect/logout?post_logout_redirect_uri=#{CGI.escape(post_logout_redirect)}&client_id=#{ENV.fetch('KEYCLOAK_CLIENT_ID', 'rails-app')}"
  end
end
