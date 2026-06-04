# frozen_string_literal: true

module RubyPi
  module AI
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
        stop_reason: "normal",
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
          stop_reason:,
          error_message:,
          content: content.freeze,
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
          content: content,
          usage: usage.to_h
        }.compact
      end
      # rubocop:enable Metrics/MethodLength
    end
  end
end
