# frozen_string_literal: true

require "digest"
require "stringio"

module Ml
  class EmbeddingService
    class Error < StandardError; end

    CACHE_PREFIX = "embedding:sha256:"

    def self.embed_image_bytes(bytes, filename: "image.bin")
      new.embed_image_bytes(bytes, filename: filename)
    end

    def embed_image_bytes(bytes, filename: "image.bin")
      digest = Digest::SHA256.hexdigest(bytes)
      cache_key = "#{CACHE_PREFIX}#{digest}"
      cached = PlatformRedis.pool.get(cache_key)
      return JSON.parse(cached) if cached.present?

      response = http_client.post("/embed") do |req|
        req.body = {
          "file" => Faraday::Multipart::FilePart.new(StringIO.new(bytes), "application/octet-stream", filename)
        }
      end

      raise Error, "ML service error: #{response.status}" unless response.success?

      body = response.body.is_a?(Hash) ? response.body : JSON.parse(response.body.to_s)
      vector = body["vector"] || body["embedding"]
      raise Error, "missing vector in ML response" unless vector

      PlatformRedis.pool.setex(cache_key, 86_400, vector.to_json)
      vector
    end

    private

    def http_client
      @http_client ||= Faraday.new(url: base_url) do |f|
        f.request :multipart
        f.adapter Faraday.default_adapter
      end
    end

    def base_url
      ENV.fetch("ML_SERVICE_URL", "http://localhost:8000")
    end
  end
end
