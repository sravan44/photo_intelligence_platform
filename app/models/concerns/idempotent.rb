# frozen_string_literal: true

module Idempotent
  extend ActiveSupport::Concern

  def idempotent_once(key, ttl: 86_400)
    full = "idempotent:#{key}"
    inserted = PlatformRedis.pool.set(full, "1", nx: true, ex: ttl)
    return false unless inserted

    yield
    true
  end

  def idempotent_reset(key)
    PlatformRedis.pool.del("idempotent:#{key}")
  end
end
