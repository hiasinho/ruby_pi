# frozen_string_literal: true

module RubyPi
  module AI
    Message = Data.define(:role, :content, :name, :tool_call_id, :metadata) do
      def initialize(role:, content: [], name: nil, tool_call_id: nil, metadata: {})
        super(
          role: role.to_s,
          content: Content.normalize_all(content),
          name: name&.to_s,
          tool_call_id: tool_call_id&.to_s,
          metadata: (metadata || {}).freeze
        )
      end

      def to_h
        {
          role: role,
          content: content.map(&:to_h),
          name: name,
          tool_call_id: tool_call_id
        }.compact.merge(metadata)
      end
    end

    AssistantResult = Data.define(
      :role,
      :provider,
      :api,
      :model,
      :response_model,
      :response_id,
      :stop_reason,
      :error_message,
      :content,
      :usage
    ) do
      # rubocop:disable Metrics/ParameterLists, Metrics/MethodLength
      def initialize(
        role: "assistant",
        provider: nil,
        api: nil,
        model: nil,
        response_model: nil,
        response_id: nil,
        stop_reason: "stop",
        error_message: nil,
        content: [],
        usage: Usage.new
      )
        super(
          role:,
          provider:,
          api:,
          model:,
          response_model:,
          response_id:,
          stop_reason: stop_reason.to_s,
          error_message:,
          content: Content.normalize_all(content),
          usage:
        )
      end
      # rubocop:enable Metrics/ParameterLists, Metrics/MethodLength

      def error?
        stop_reason == "error"
      end

      def aborted?
        stop_reason == "aborted"
      end

      # rubocop:disable Metrics/MethodLength
      def to_h
        {
          role: role,
          provider: provider,
          api: api,
          model: model,
          response_model: response_model,
          response_id: response_id,
          stop_reason: stop_reason,
          error_message: error_message,
          content: content.map(&:to_h),
          usage: usage.to_h
        }.compact
      end
      # rubocop:enable Metrics/MethodLength
    end
  end
end
