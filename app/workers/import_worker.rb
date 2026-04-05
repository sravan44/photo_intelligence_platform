# frozen_string_literal: true

class ImportWorker
  include Sidekiq::Job
  include Lockable

  sidekiq_options queue: :default, retry: 5

  sidekiq_retry_in do |count, _exception|
    (count**4) + 15 + (rand(30) * (count + 1))
  end

  def perform(provider, external_id, provider_account_id, request_id = nil)
    Current.request_id = request_id if request_id.present?
    account = ProviderAccount.find(provider_account_id)

    StructuredEventLog.emit("import_started", provider: provider)

    with_named_lock("import:#{provider}:#{external_id}") do
      importer = Importers::GenericImporter.new(provider_account: account, external_id: external_id)
      photo = importer.call

      StructuredEventLog.emit("import_completed", provider: provider, photo_id: photo.id)
      MetadataWorker.perform_async(photo.id, account.id, request_id)
    end
  end
end
