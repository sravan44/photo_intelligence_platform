# frozen_string_literal: true

module PlatformRedis
  class << self
    def pool
      @pool ||= Redis.new(url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0"))
    end

    alias_method :client, :pool
  end
end
