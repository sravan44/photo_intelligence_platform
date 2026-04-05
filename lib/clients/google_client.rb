# frozen_string_literal: true

module Clients
  class GoogleClient
    DRIVE_BASE = "https://www.googleapis.com/drive/v3"

    def initialize(access_token:)
      @access_token = access_token
      @conn = Faraday.new(url: DRIVE_BASE) do |f|
        f.response :json, content_type: /\bjson/
        f.adapter Faraday.default_adapter
      end
    end

    def list_files(mime_contains: "image/", page_token: nil)
      params = {
        q: "mimeType contains '#{mime_contains}' and trashed = false",
        fields: "nextPageToken, files(id, name, mimeType, size, modifiedTime)",
        pageSize: 100
      }
      params[:pageToken] = page_token if page_token
      get("/files", params)
    end

    def download_file(file_id)
      Faraday.get("https://www.googleapis.com/drive/v3/files/#{file_id}") do |req|
        req.params["alt"] = "media"
        req.headers["Authorization"] = "Bearer #{@access_token}"
      end
    end

    private

    def get(path, params)
      @conn.get(path) do |req|
        req.headers["Authorization"] = "Bearer #{@access_token}"
        req.params.update(params)
      end
    end
  end
end
