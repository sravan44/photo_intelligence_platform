# frozen_string_literal: true

class HomeController < ActionController::Base
  def index
    @app_name = "Photo Intelligence Platform"
    @status = "ok"
    @health_path = "/up"
    @routes_path = "/routes"

    respond_to do |format|
      format.html
      format.json do
        render json: {
          name: @app_name,
          status: @status,
          docs: @routes_path,
          health: @health_path
        }
      end
    end
  end

  def routes
    @endpoints = [
      ["Health", "GET", "/up"],
      ["Imports Google", "POST", "/imports/google"],
      ["Sync To OneDrive", "POST", "/sync/to_onedrive"],
      ["Photos Index", "GET", "/photos"],
      ["Photos Similar", "GET", "/photos/similar"],
      ["Auth Google", "GET", "/auth/google"],
      ["Auth Google Callback", "GET", "/auth/google/callback"],
      ["Auth OneDrive", "GET", "/auth/onedrive"],
      ["Auth OneDrive Callback", "GET", "/auth/onedrive/callback"],
      ["Sidekiq Web", "GET", "/sidekiq"]
    ]

    respond_to do |format|
      format.html
      format.json do
        render json: {
          endpoints: @endpoints.to_h do |name, method, path|
            [name.downcase.tr(" ", "_"), "#{method} #{path}"]
          end
        }
      end
    end
  end
end
