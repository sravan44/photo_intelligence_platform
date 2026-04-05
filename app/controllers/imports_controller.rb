# frozen_string_literal: true

class ImportsController < ApplicationController
  before_action :authenticate_api_user!

  def google
    user = resolve_user!
    account = user.provider_accounts.find_by!(provider: :google)

    Array(params[:external_ids]).each do |external_id|
      ImportWorker.perform_async("google", external_id, account.id, request.request_id)
    end

    StructuredEventLog.emit("import_started", provider: "google", request_id: request.request_id)

    head :accepted
  end

  private

  def resolve_user!
    current_user_from_header || User.find(params.require(:user_id))
  end
end
