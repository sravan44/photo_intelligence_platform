# frozen_string_literal: true

module Search
  class SimilaritySearch
    METADATA_BOOST = 1.1

    def self.call(photo_id:, limit: 10)
      cache_key = "search:similar:#{photo_id}:#{limit}"
      cached = PlatformRedis.pool.get(cache_key)
      return JSON.parse(cached, symbolize_names: true) if cached.present?

      photo = Photo.find(photo_id)
      embedding = photo.embedding
      return [] unless embedding&.vector

      rows = Embedding
        .nearest_neighbors(:vector, embedding.vector, distance: "cosine")
        .where.not(photo_id: photo_id)
        .limit(limit * 3)

      ranked = rows.map { |row| score_row(row) }
      ranked.sort_by! { |r| r[:adjusted_distance].to_f }
      payload = ranked.first(limit)

      PlatformRedis.pool.setex(cache_key, 300, payload.to_json)
      payload
    end

    def self.score_row(row)
      distance = row.neighbor_distance.to_f
      boost = row.photo.photo_storages.any? { |ps| ps.metadata["boost"].present? } ? METADATA_BOOST : 1.0
      adjusted = distance / boost

      { photo_id: row.photo_id, distance: distance, adjusted_distance: adjusted, metadata_boost: boost }
    end
  end
end
