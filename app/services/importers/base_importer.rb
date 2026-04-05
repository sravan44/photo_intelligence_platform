# frozen_string_literal: true

module Importers
  class BaseImporter
    class ImportError < StandardError; end

    attr_reader :provider_account, :external_id

    def initialize(provider_account:, external_id:)
      @provider_account = provider_account
      @external_id = external_id
    end

    def call
      raise NotImplementedError, "#{self.class}#call"
    end

    protected

    def provider
      @provider ||= Providers::ProviderFactory.build(provider_account)
    end
  end
end
