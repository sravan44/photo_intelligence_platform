# frozen_string_literal: true

class ProviderAccount < ApplicationRecord
  belongs_to :user

  enum :provider, { google: 0, onedrive: 1 }

  encrypts :access_token, :refresh_token

  validates :provider, uniqueness: { scope: :user_id }

  def expired?
    expires_at.present? && expires_at <= Time.current
  end
end
