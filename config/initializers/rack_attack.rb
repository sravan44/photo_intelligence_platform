# frozen_string_literal: true

class Rack::Attack
  Rack::Attack.cache.store =
    if Rails.env.production?
      ActiveSupport::Cache::RedisCacheStore.new(
        url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0"),
        namespace: "rack_attack"
      )
    else
      ActiveSupport::Cache::MemoryStore.new
    end

  throttle("imports/ip", limit: 30, period: 1.minute) do |req|
    req.ip if req.path == "/imports/google" && req.post?
  end

  throttle("api/ip", limit: 300, period: 1.minute) do |req|
    req.ip if req.path.start_with?("/photos", "/sync")
  end

  self.throttled_responder = lambda do |_env|
    [429, { "Content-Type" => "application/json" }, [{ error: "rate_limited" }.to_json]]
  end
end

Rails.application.config.middleware.use Rack::Attack
