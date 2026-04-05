# frozen_string_literal: true

class MetadataWorker
  include Sidekiq::Job
  include Lockable

  sidekiq_options queue: :embeddings, retry: 5

  def perform(photo_id, provider_account_id, request_id = nil)
    Current.request_id = request_id if request_id.present?
    photo = Photo.find(photo_id)
    account = ProviderAccount.find(provider_account_id)

    with_photo_lock(photo_id) do
      WorkflowTracker.update_state(photo_id, "processing", step: "embedding")

      storage = photo.photo_storages.find_by(provider: account.provider)
      raise "no storage for provider #{account.provider}" unless storage

      provider = Providers::ProviderFactory.build(account)
      blob = provider.download(storage.external_id)
      bytes = blob[:data]

      vector = Ml::EmbeddingService.embed_image_bytes(bytes, filename: photo.file_name)
      embedding = Embedding.find_or_initialize_by(photo_id: photo.id)
      embedding.vector = vector
      embedding.save!

      WorkflowTracker.update_state(photo_id, "completed", step: "embedding_stored")
    end
  end
end
