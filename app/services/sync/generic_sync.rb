# frozen_string_literal: true

module Sync
  class GenericSync
    class SyncError < StandardError; end

    def initialize(photo:, source_account:, target_account:)
      @photo = photo
      @source_account = source_account
      @target_account = target_account
    end

    def call
      src = Providers::ProviderFactory.build(@source_account)
      dst = Providers::ProviderFactory.build(@target_account)

      source_storage = @photo.photo_storages.find_by!(provider: @source_account.provider)
      blob = src.download(source_storage.external_id)
      data = blob[:data]
      raise SyncError, "empty payload" if data.blank?

      result = dst.upload(filename: @photo.file_name, body: data)
      external_id = extract_remote_id(result)

      raise SyncError, "missing remote id after upload" if external_id.blank?

      upsert_target_storage!(external_id)

      WorkflowTracker.update_state(@photo.id, "completed", step: "synced_to_#{@target_account.provider}")

      true
    end

    private

    def extract_remote_id(result)
      return result["id"] if result.is_a?(Hash) && result["id"].present?

      JSON.parse(result.to_s)["id"]
    rescue JSON::ParserError
      nil
    end

    def upsert_target_storage!(external_id)
      storage = PhotoStorage.find_by(provider: @target_account.provider, external_id: external_id)
      meta = { synced_from: @source_account.provider, at: Time.current.iso8601 }

      if storage
        storage.update!(
          photo: @photo,
          status: :synced,
          metadata: storage.metadata.merge(meta),
          last_synced_at: Time.current
        )
      else
        PhotoStorage.create!(
          photo: @photo,
          provider: @target_account.provider,
          external_id: external_id,
          status: :synced,
          metadata: meta,
          last_synced_at: Time.current
        )
      end
    end
  end
end
