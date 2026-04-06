# frozen_string_literal: true

require "sidekiq/web"

Rails.application.routes.draw do
  root "home#index"
  get "routes", to: "home#routes"
  get "ui/imports/google", to: "web/imports#google"
  get "ui/photos", to: "web/photos#index"

  get "up" => "rails/health#show", as: :rails_health_check

  post "imports/google", to: "imports#google"
  post "sync/to_onedrive", to: "syncs#to_onedrive"
  get "photos", to: "photos#index"
  get "photos/similar", to: "photos#similar"

  get "auth/google", to: "auth#google"
  get "auth/google/callback", to: "auth#google_callback"
  get "auth/onedrive", to: "auth#onedrive"
  get "auth/onedrive/callback", to: "auth#onedrive_callback"

  Sidekiq::Web.use Rack::Auth::Basic do |username, password|
    ActiveSupport::SecurityUtils.secure_compare(username.to_s, ENV.fetch("SIDEKIQ_WEB_USER", "admin")) &
      ActiveSupport::SecurityUtils.secure_compare(password.to_s, ENV.fetch("SIDEKIQ_WEB_PASSWORD", "changeme"))
  end
  mount Sidekiq::Web => "/sidekiq"
end
