# frozen_string_literal: true

class AuthController < ApplicationController
  def google
    url = google_client.auth_code.authorize_url(
      redirect_uri: google_redirect_uri,
      scope: "https://www.googleapis.com/auth/drive",
      access_type: "offline",
      prompt: "consent",
      state: params[:user_id].to_s
    )
    redirect_to url, allow_other_host: true
  end

  def google_callback
    token = google_client.auth_code.get_token(params[:code], redirect_uri: google_redirect_uri)
    user = User.find(params[:state])
    persist_provider_account!(user, :google, token)
    render json: { status: "connected", provider: "google" }
  end

  def onedrive
    url = microsoft_client.auth_code.authorize_url(
      redirect_uri: microsoft_redirect_uri,
      scope: "offline_access Files.ReadWrite",
      state: params[:user_id].to_s
    )
    redirect_to url, allow_other_host: true
  end

  def onedrive_callback
    token = microsoft_client.auth_code.get_token(params[:code], redirect_uri: microsoft_redirect_uri)
    user = User.find(params[:state])
    persist_provider_account!(user, :onedrive, token)
    render json: { status: "connected", provider: "onedrive" }
  end

  private

  def google_client
    OAuth2::Client.new(
      ENV.fetch("GOOGLE_CLIENT_ID", "google-client-id"),
      ENV.fetch("GOOGLE_CLIENT_SECRET", "google-secret"),
      site: "https://accounts.google.com",
      authorize_url: "https://accounts.google.com/o/oauth2/v2/auth",
      token_url: "https://oauth2.googleapis.com/token"
    )
  end

  def microsoft_client
    OAuth2::Client.new(
      ENV.fetch("MICROSOFT_CLIENT_ID", "ms-client-id"),
      ENV.fetch("MICROSOFT_CLIENT_SECRET", "ms-secret"),
      site: "https://login.microsoftonline.com",
      authorize_url: "https://login.microsoftonline.com/common/oauth2/v2.0/authorize",
      token_url: "https://login.microsoftonline.com/common/oauth2/v2.0/token"
    )
  end

  def google_redirect_uri
    ENV.fetch("GOOGLE_REDIRECT_URI", "http://localhost:3000/auth/google/callback")
  end

  def microsoft_redirect_uri
    ENV.fetch("MICROSOFT_REDIRECT_URI", "http://localhost:3000/auth/onedrive/callback")
  end

  def persist_provider_account!(user, provider, token)
    account = ProviderAccount.find_or_initialize_by(user: user, provider: provider)
    account.access_token = token.token
    account.refresh_token = token.refresh_token if token.refresh_token
    account.expires_at = token.expires_at ? Time.at(token.expires_at) : nil
    account.metadata = (account.metadata || {}).merge("updated_at" => Time.current.iso8601)
    account.save!
  end
end
