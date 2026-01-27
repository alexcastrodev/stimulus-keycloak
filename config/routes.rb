Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Authentication routes
  get "/login", to: "sessions#new", as: :login
  delete "/logout", to: "sessions#destroy", as: :logout
  get "/register", to: "registrations#new", as: :register

  # OmniAuth callbacks
  get "/auth/:provider/callback", to: "sessions#create"
  post "/auth/:provider/callback", to: "sessions#create"
  get "/auth/failure", to: "sessions#failure"

  # Dashboard
  get "/dashboard", to: "dashboard#show", as: :dashboard

  # Root
  root "sessions#new"
end
