# frozen_string_literal: true

module Lockable
  extend ActiveSupport::Concern

  DEFAULT_TTL = 120

  def with_named_lock(name, ttl: DEFAULT_TTL, &block)
    key = "lock:#{name}"
    token = SecureRandom.hex(16)
    acquired = PlatformRedis.pool.set(key, token, nx: true, ex: ttl)
    unless acquired
      Rails.logger.info({ event: "lock_contended", key: key }.to_json)
      return nil
    end
    begin
      yield
    ensure
      release_lock(key, token)
    end
  end

  def with_photo_lock(photo_id, ttl: DEFAULT_TTL)
    key = "lock:photo:#{photo_id}"
    token = SecureRandom.hex(16)
    acquired = PlatformRedis.pool.set(key, token, nx: true, ex: ttl)
    unless acquired
      Rails.logger.info({ event: "lock_contended", photo_id: photo_id, key: key }.to_json)
      return nil
    end
    begin
      yield
    ensure
      release_lock(key, token)
    end
  end

  private

  def release_lock(key, token)
    script = <<~LUA
      if redis.call("get", KEYS[1]) == ARGV[1] then
        return redis.call("del", KEYS[1])
      else
        return 0
      end
    LUA
    PlatformRedis.pool.eval(script, keys: [key], argv: [token])
  end
end
