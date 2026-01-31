class SessionsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:new, :create, :failure]

  def new
    redirect_to dashboard_path if logged_in?
  end

  def create
    user = User.find_or_create_from_omniauth(auth_hash)
    puts ">>> Auth Hash: #{auth_hash.inspect}"

    if user.persisted?
      session[:provider] = auth_hash["provider"]
      session[:user_id] = user.id
      store_token_info(auth_hash)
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
    issuer = case session[:provider].to_s
             when "keycloak"
               "#{ENV.fetch('KEYCLOAK_PUBLIC_URL', '')}/realms/#{ENV.fetch('KEYCLOAK_REALM', '')}"
             when "keycloak_alternative"
               "#{ENV.fetch('KEYCLOAK_PUBLIC_URL', '')}/realms/#{ENV.fetch('KEYCLOAK_ALTERNATIVE_REALM', 'lekito')}"
             else
               raise "Unknown provider: #{session[:provider]}"
             end

    post_logout_redirect = ENV.fetch("KEYCLOAK_POST_LOGOUT_REDIRECT_URI", "")
    "#{issuer}/protocol/openid-connect/logout?post_logout_redirect_uri=#{CGI.escape(post_logout_redirect)}&client_id=#{ENV.fetch('KEYCLOAK_CLIENT_ID', '')}"
  end

  def store_token_info(auth)
    credentials = auth["credentials"]
    return unless credentials

    session[:token_info] = {
      access_token: credentials["token"],
      refresh_token: credentials["refresh_token"],
      expires_at: Time.now.to_i + credentials["expires_in"],
      issued_at: Time.now.to_i
    }
  end
end
