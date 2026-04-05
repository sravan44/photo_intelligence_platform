# frozen_string_literal: true

class SyncWorker
  include Sidekiq::Job
  include Lockable

  sidekiq_options queue: :sync, retry: 5

  def perform(photo_id, source_account_id, target_account_id, request_id = nil)
    target = nil
    Current.request_id = request_id if request_id.present?
    photo = Photo.find(photo_id)
    source = ProviderAccount.find(source_account_id)
    target = ProviderAccount.find(target_account_id)

    StructuredEventLog.emit("sync_started", photo_id: photo_id, provider: target.provider)

    with_photo_lock(photo_id) do
      WorkflowTracker.update_state(photo_id, "syncing", step: "cross_provider")

      Sync::GenericSync.new(photo: photo, source_account: source, target_account: target).call
    end
  rescue StandardError => e
    StructuredEventLog.emit(
      "sync_failed",
      photo_id: photo_id,
      provider: target&.provider,
      error: e.message
    )
    WorkflowTracker.update_state(photo_id, "failed", step: e.class.name)
    raise e
  end
end
