# frozen_string_literal: true

class Photo < ApplicationRecord
  include WorkflowTracker

  has_many :photo_storages, dependent: :destroy
  has_one :embedding, dependent: :destroy

  validates :file_name, presence: true
  validates :content_hash, presence: true, uniqueness: true

  # Avoid shadowing Object#hash — logical digest is `content_hash`
  alias_attribute :sha256_digest, :content_hash
end
