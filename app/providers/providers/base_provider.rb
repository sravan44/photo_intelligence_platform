# frozen_string_literal: true

module Providers
  class BaseProvider
    class NotImplementedError < StandardError; end

    attr_reader :provider_account

    def initialize(provider_account:)
      @provider_account = provider_account
    end

    def fetch_files(**_opts)
      raise NotImplementedError, "#{self.class}#fetch_files"
    end

    def download(external_id)
      raise NotImplementedError, "#{self.class}#download"
    end

    def upload(filename:, body:, parent_id: nil)
      raise NotImplementedError, "#{self.class}#upload"
    end

    protected

    def ensure_fresh_token!
      return unless provider_account.expired?

      OauthTokenService.refresh!(provider_account)
    end
  end
end
