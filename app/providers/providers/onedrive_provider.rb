# frozen_string_literal: true

module Providers
  class OnedriveProvider < BaseProvider
    def fetch_files(page_token: nil)
      ensure_fresh_token!
      client = Clients::OnedriveClient.new(access_token: provider_account.access_token)
      resp = client.list_root_children
      body =
        if resp.body.is_a?(Hash)
          resp.body
        else
          JSON.parse(resp.body.to_s)
        end
      items = (body["value"] || []).select { |i| (i["mimeType"].to_s).start_with?("image/") }
      { files: items, next_page_token: body["@odata.nextLink"] }
    end

    def download(external_id)
      ensure_fresh_token!
      client = Clients::OnedriveClient.new(access_token: provider_account.access_token)
      resp = client.download_item(external_id)
      raise "OneDrive download failed: #{resp.status}" unless resp.success?

      { data: resp.body, content_type: resp.headers["content-type"] }
    end

    def upload(filename:, body:, parent_id: nil)
      ensure_fresh_token!
      client = Clients::OnedriveClient.new(access_token: provider_account.access_token)
      resp = client.upload_to_root(filename: filename, body: body)
      raise "OneDrive upload failed: #{resp.status}" unless resp.success?

      resp.body.is_a?(Hash) ? resp.body : JSON.parse(resp.body.to_s)
    end
  end
end
