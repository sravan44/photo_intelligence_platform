# frozen_string_literal: true

require "digest"

module Importers
  class GenericImporter < BaseImporter
    def call
      blob = provider.download(external_id)
      data = blob[:data]
      raise ImportError, "empty file" if data.blank?

      digest = Digest::SHA256.hexdigest(data)
      match = Deduplication::PhotoMatcher.match(
        provider: provider_account.provider,
        external_id: external_id,
        content_hash: digest,
        bytes: data
      )

      photo =
        if match.photo
          match.photo
        else
          Photo.create!(
            file_name: safe_filename,
            content_hash: digest,
            storage_url: nil
          )
        end

      upsert_storage!(photo, match.reason)

      WorkflowTracker.update_state(photo.id, "processing", step: "metadata")

      photo
    end

    private

    def upsert_storage!(photo, match_reason)
      storage = PhotoStorage.find_by(provider: provider_account.provider, external_id: external_id)
      meta = { imported_at: Time.current.iso8601, match_reason: match_reason&.to_s }.compact

      if storage
        storage.update!(
          photo: photo,
          status: :synced,
          metadata: storage.metadata.merge(meta),
          last_synced_at: Time.current
        )
      else
        PhotoStorage.create!(
          photo: photo,
          provider: provider_account.provider,
          external_id: external_id,
          status: :synced,
          metadata: meta,
          last_synced_at: Time.current
        )
      end
    end

    def safe_filename
      "import-#{external_id}"
    end
  end
end
