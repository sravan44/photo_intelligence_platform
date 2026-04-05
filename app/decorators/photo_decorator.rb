# frozen_string_literal: true

class PhotoDecorator
  def initialize(photo)
    @photo = photo
  end

  def as_json(*)
    {
      id: @photo.id,
      file_name: @photo.file_name,
      content_hash: @photo.content_hash,
      providers: @photo.photo_storages.map(&:provider).uniq,
      sync_status: @photo.photo_storages.map { |ps| { provider: ps.provider, status: ps.status } },
      workflow: WorkflowTracker.get_state(@photo.id)
    }
  end
end
