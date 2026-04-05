# frozen_string_literal: true

class OauthTokenService
  class RefreshError < StandardError; end

  def self.refresh!(provider_account)
    new(provider_account).refresh!
  end

  def initialize(provider_account)
    @account = provider_account
  end

  def refresh!
    case @account.provider
    when "google"
      refresh_google!
    when "onedrive"
      refresh_microsoft!
    else
      raise RefreshError, "unsupported provider"
    end
  end

  private

  def refresh_google!
    client = OAuth2::Client.new(
      ENV.fetch("GOOGLE_CLIENT_ID", "unset"),
      ENV.fetch("GOOGLE_CLIENT_SECRET", "unset"),
      site: "https://oauth2.googleapis.com",
      token_url: "https://oauth2.googleapis.com/token"
    )
    token = OAuth2::AccessToken.new(
      client,
      @account.access_token,
      refresh_token: @account.refresh_token
    )
    new_token = token.refresh!
    persist_tokens!(new_token)
  end

  def refresh_microsoft!
    client = OAuth2::Client.new(
      ENV.fetch("MICROSOFT_CLIENT_ID", "unset"),
      ENV.fetch("MICROSOFT_CLIENT_SECRET", "unset"),
      site: "https://login.microsoftonline.com",
      token_url: "https://login.microsoftonline.com/common/oauth2/v2.0/token"
    )
    token = OAuth2::AccessToken.new(
      client,
      @account.access_token,
      refresh_token: @account.refresh_token
    )
    new_token = token.refresh!
    persist_tokens!(new_token)
  end

  def persist_tokens!(token)
    @account.update!(
      access_token: token.token,
      refresh_token: token.refresh_token.presence || @account.refresh_token,
      expires_at: token.expires_at ? Time.at(token.expires_at) : nil
    )
  end
end
