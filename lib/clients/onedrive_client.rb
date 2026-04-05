# frozen_string_literal: true

module Clients
  class OnedriveClient
    GRAPH = "https://graph.microsoft.com/v1.0"

    def initialize(access_token:)
      @access_token = access_token
      @conn = Faraday.new(url: GRAPH) do |f|
        f.response :json, content_type: /\bjson/
        f.adapter Faraday.default_adapter
      end
    end

    def list_root_children
      @conn.get("/me/drive/root/children") do |req|
        req.headers["Authorization"] = "Bearer #{@access_token}"
        req.params["$top"] = "200"
      end
    end

    def download_item(item_id)
      Faraday.get("#{GRAPH}/me/drive/items/#{item_id}/content") do |req|
        req.headers["Authorization"] = "Bearer #{@access_token}"
      end
    end

    def upload_to_root(filename:, body:)
      safe_name = filename.gsub(/[^\w.\-]/, "_")
      path = "/me/drive/root:/#{safe_name}:/content"
      @conn.put(path) do |req|
        req.headers["Authorization"] = "Bearer #{@access_token}"
        req.headers["Content-Type"] = "application/octet-stream"
        req.body = body
      end
    end
  end
end
