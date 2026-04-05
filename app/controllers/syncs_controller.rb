# frozen_string_literal: true

class SyncsController < ApplicationController
  before_action :authenticate_api_user!

  def to_onedrive
    photo = Photo.find(params.require(:photo_id))
    source = ProviderAccount.find(params.require(:source_account_id))
    target = ProviderAccount.find(params.require(:target_account_id))

    SyncWorker.perform_async(photo.id, source.id, target.id, request.request_id)

    head :accepted
  end
end
