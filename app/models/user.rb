# frozen_string_literal: true

class User < ApplicationRecord
  has_secure_password validations: false

  has_many :provider_accounts, dependent: :destroy

  validates :email, presence: true, uniqueness: true
end
