# frozen_string_literal: true

module WorkflowTracker
  extend ActiveSupport::Concern

  WORKFLOW_KEY = "photo:%<id>s:workflow"

  STATES = %w[
    pending
    importing
    processing
    syncing
    completed
    failed
  ].freeze

  class << self
    def workflow_key(photo_id)
      format(WORKFLOW_KEY, id: photo_id)
    end

    def update_state(photo_id, state, step: nil)
      raise ArgumentError, "invalid state: #{state}" unless STATES.include?(state.to_s)

      payload = { status: state.to_s, step: step.to_s, updated_at: Time.current.iso8601 }
      PlatformRedis.pool.hset(workflow_key(photo_id), mapping: payload.transform_values(&:to_s))
      payload
    end

    def get_state(photo_id)
      raw = PlatformRedis.pool.hgetall(workflow_key(photo_id))
      return {} if raw.blank?

      raw.symbolize_keys
    end
  end

  class_methods do
    def update_state(photo_id, state, step: nil)
      WorkflowTracker.update_state(photo_id, state, step: step)
    end

    def get_state(photo_id)
      WorkflowTracker.get_state(photo_id)
    end
  end

  def update_workflow(state, step: nil)
    WorkflowTracker.update_state(id, state, step: step)
  end
end
