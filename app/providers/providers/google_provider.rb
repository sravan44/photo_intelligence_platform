# frozen_string_literal: true

require "stringio"

module Providers
  class GoogleProvider < BaseProvider
    def fetch_files(page_token: nil)
      ensure_fresh_token!
      client = Clients::GoogleClient.new(access_token: provider_account.access_token)
      resp = client.list_files(page_token: page_token)
      parse_json_response(resp)
    end

    def download(external_id)
      ensure_fresh_token!
      client = Clients::GoogleClient.new(access_token: provider_account.access_token)
      resp = client.download_file(external_id)
      raise "Google download failed: #{resp.status}" unless resp.success?

      { data: resp.body, content_type: resp.headers["content-type"] }
    end

    def upload(filename:, body:, parent_id: nil)
      ensure_fresh_token!
      conn = Faraday.new(url: "https://www.googleapis.com") do |f|
        f.adapter Faraday.default_adapter
      end
      upload = conn.post("/upload/drive/v3/files") do |req|
        req.params["uploadType"] = "media"
        req.headers["Authorization"] = token_header
        req.headers["Content-Type"] = "application/octet-stream"
        req.body = body
      end
      raise "Google upload failed: #{upload.status}" unless upload.success?

      meta = JSON.parse(upload.body)
      file_id = meta["id"]
      patch = conn.patch("/drive/v3/files/#{file_id}") do |req|
        req.headers["Authorization"] = token_header
        req.headers["Content-Type"] = "application/json"
        req.body = { name: filename, parents: parent_id ? [parent_id] : nil }.compact.to_json
      end
      raise "Google metadata patch failed: #{patch.status}" unless patch.success?

      JSON.parse(patch.body)
    end

    private

    def token_header
      "Bearer #{provider_account.access_token}"
    end

    def parse_json_response(resp)
      body =
        if resp.body.is_a?(Hash)
          resp.body
        else
          JSON.parse(resp.body.to_s)
        end
      { files: body["files"] || [], next_page_token: body["nextPageToken"] }
    end
  end
end
