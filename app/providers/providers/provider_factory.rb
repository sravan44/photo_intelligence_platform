# frozen_string_literal: true

module Providers
  class ProviderFactory
    PROVIDERS = {
      "google" => GoogleProvider,
      "onedrive" => OnedriveProvider
    }.freeze

    def self.build(provider_account)
      klass = PROVIDERS.fetch(provider_account.provider) { raise ArgumentError, "unknown provider" }
      klass.new(provider_account: provider_account)
    end
  end
end
