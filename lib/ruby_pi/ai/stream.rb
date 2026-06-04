# frozen_string_literal: true

require "json"

module RubyPi
  module AI
    class Stream # :nodoc:
      include Enumerable

      def initialize(events = [], final_result: nil, &producer)
        @events = events
        @producer = producer
        @final_result = final_result
        @drained = false
      end

      def each(&)
        return enum_for(__method__) unless block_given?

        drain.each(&)
      end

      def final_result
        drain unless @drained
        @final_result
      end

      private

      def drain
        return @events if @drained

        drain_producer
        finalize(result_from_events)
      rescue StandardError => e
        finalize(AssistantResult.new(stop_reason: "error", error_message: e.message))
        @events << Event.new(type: "error", data: { error: e })
      end

      def drain_producer
        return unless @producer

        produced = @producer.call
        return drain_stream(produced) if produced.is_a?(Stream)

        Array(produced).each { |event| @events << event }
      end

      def drain_stream(stream)
        stream.each { |event| @events << event }
        @final_result = stream.final_result
      end

      def finalize(result)
        @final_result ||= result
        @drained = true
        @events
      end

      def result_from_events
        done_result || error_result || lifecycle_result || AssistantResult.new
      end

      def done_result
        result = @events.rfind { |event| event.type == "done" }&.data&.fetch(:result, nil)
        result if result.is_a?(AssistantResult)
      end

      def error_result
        event = @events.rfind { |candidate| candidate.type == "error" }
        return unless event

        message = event.data.fetch(:message, nil) || event.data.fetch(:error, nil)&.message
        AssistantResult.new(stop_reason: "error", error_message: message)
      end

      def lifecycle_result
        content = LifecycleAccumulator.new(@events).content
        return if content.empty?

        AssistantResult.new(content:)
      end
    end

    # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/MethodLength, Metrics/PerceivedComplexity
    class LifecycleAccumulator # :nodoc:
      def initialize(events)
        @events = events
        @content = []
        @active_text = nil
        @active_thinking = nil
        @tool_calls = {}
      end

      def content
        @events.each { |event| apply(event) }
        flush_text
        flush_thinking
        @content.freeze
      end

      private

      def apply(event)
        case event.type
        when "text_start"
          flush_text
          @active_text = +event.data.fetch(:text, "").to_s
        when "text_delta"
          @active_text ||= +""
          @active_text << event.data.fetch(:text, "").to_s
        when "text_end"
          @active_text ||= +event.data.fetch(:text, "").to_s
          flush_text(signature: event.data[:signature] || event.data[:text_signature])
        when "thinking_start"
          flush_thinking
          @active_thinking = +event.data.fetch(:text, "").to_s
        when "thinking_delta"
          @active_thinking ||= +""
          @active_thinking << event.data.fetch(:text, "").to_s
        when "thinking_end"
          @active_thinking ||= +event.data.fetch(:text, "").to_s
          flush_thinking(signature: event.data[:signature] || event.data[:thinking_signature])
        when "toolcall_start", "toolcall_delta", "toolcall_end"
          apply_tool_call(event)
        end
      end

      def flush_text(signature: nil)
        return if @active_text.nil?

        @content << Content::Text.new(text: @active_text, signature:)
        @active_text = nil
      end

      def flush_thinking(signature: nil)
        return if @active_thinking.nil?

        @content << Content::Thinking.new(text: @active_thinking, signature:)
        @active_thinking = nil
      end

      def apply_tool_call(event)
        data = event.data
        key = tool_call_key(data)
        current = @tool_calls[key] ||= {
          id: data[:id] || data[:tool_call_id] || key,
          name: data[:name] || data[:tool_name],
          index: data[:index],
          partial_json: +""
        }
        current[:name] ||= data[:name] || data[:tool_name]
        current[:partial_json] << data.fetch(:arguments_delta, data.fetch(:partial_json, "")).to_s
        current[:arguments] = data[:arguments] if data.key?(:arguments)
        finalize_tool_call(key, current) if event.type == "toolcall_end"
      end

      def finalize_tool_call(key, current)
        arguments = current[:arguments] || parse_arguments(current[:partial_json])
        @content << Content::ToolCall.new(
          id: current[:id],
          name: current[:name],
          index: current[:index],
          arguments:
        )
        @tool_calls.delete(key)
      end

      def parse_arguments(partial_json)
        return {} if partial_json.nil? || partial_json.empty?

        JSON.parse(partial_json)
      rescue JSON::ParserError
        {}
      end

      def tool_call_key(data)
        id = data[:id] || data[:tool_call_id]
        existing = @tool_calls.find { |_key, current| current[:id] == id }&.first if id
        existing || data[:index] || id || @tool_calls.length
      end
    end
    # rubocop:enable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/MethodLength, Metrics/PerceivedComplexity
  end
end
