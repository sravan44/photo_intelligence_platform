# frozen_string_literal: true

module Deduplication
  class PhotoMatcher
    SIMILARITY_MAX_DISTANCE = Float(ENV.fetch("SIMILARITY_MAX_DISTANCE", "0.25"))

    # Three-level dedup: external id → content hash → optional embedding similarity
    def self.match(provider:, external_id:, content_hash:, bytes: nil)
      new(provider: provider, external_id: external_id, content_hash: content_hash, bytes: bytes).match
    end

    def initialize(provider:, external_id:, content_hash:, bytes: nil)
      @provider = provider
      @external_id = external_id
      @content_hash = content_hash
      @bytes = bytes
    end

    def match
      by_external = PhotoStorage.find_by(provider: @provider, external_id: @external_id)
      return Match.new(:external_id, by_external.photo) if by_external

      by_hash = Photo.find_by(content_hash: @content_hash)
      return Match.new(:content_hash, by_hash) if by_hash

      if @bytes.present? && Embedding.exists?
        vector = Ml::EmbeddingService.embed_image_bytes(@bytes)
        nearest = Embedding
          .nearest_neighbors(:vector, vector, distance: "cosine")
          .limit(1)
          .first
        if nearest && nearest.neighbor_distance.to_f <= SIMILARITY_MAX_DISTANCE
          return Match.new(:embedding_similarity, nearest.photo)
        end
      end

      Match.new(nil, nil)
    end

    Match = Struct.new(:reason, :photo)
  end
end
