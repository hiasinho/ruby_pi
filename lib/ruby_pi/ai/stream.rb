# frozen_string_literal: true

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
        done_result || error_result || AssistantResult.new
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
    end
  end
end
