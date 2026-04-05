# frozen_string_literal: true

class ApplicationController < ActionController::API
  before_action :assign_request_context

  private

  def assign_request_context
    Current.request_id = request.request_id
  end

  def authenticate_api_user!
    token = request.headers["Authorization"].to_s.delete_prefix("Bearer ").presence
    expected = ENV.fetch("API_BEARER_TOKEN", "development-token")
    unless ActiveSupport::SecurityUtils.secure_compare(token.to_s, expected)
      render json: { error: "unauthorized" }, status: :unauthorized
    end
  end

  def current_user_from_header
    uid = request.headers["X-User-Id"].presence
    return User.find_by(id: uid) if uid

    email = request.headers["X-User-Email"].presence
    User.find_by(email: email) if email
  end
end
