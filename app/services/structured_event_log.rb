# frozen_string_literal: true

module StructuredEventLog
  module_function

  def emit(event, request_id: Current.request_id, photo_id: nil, provider: nil, **extra)
    Rails.logger.info(
      {
        event: event,
        request_id: request_id,
        photo_id: photo_id,
        provider: provider,
        **extra
      }.compact.to_json
    )
  end
end
