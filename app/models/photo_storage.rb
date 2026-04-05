# frozen_string_literal: true

class PhotoStorage < ApplicationRecord
  belongs_to :photo

  enum :provider, { google: 0, onedrive: 1, local: 2 }
  enum :status, { pending: 0, synced: 1, failed: 2 }

  validates :external_id, presence: true, uniqueness: { scope: :provider }
end
