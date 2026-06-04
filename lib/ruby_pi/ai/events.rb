# frozen_string_literal: true

module RubyPi
  module AI
    EVENT_TEXT_TYPES = %w[text_start text_delta text_end].freeze
    EVENT_THINKING_TYPES = %w[thinking_start thinking_delta thinking_end].freeze
    EVENT_TOOLCALL_TYPES = %w[toolcall_start toolcall_delta toolcall_end].freeze
    EVENT_TERMINAL_TYPES = %w[done error].freeze

    Event = Data.define(:type, :data) do
      def initialize(type:, data: {})
        super(type: type.to_s, data: data.freeze)
      end

      def self.text_delta(text, **data)
        new(type: "text_delta", data: { text: }.merge(data))
      end

      def self.thinking_delta(text, **data)
        new(type: "thinking_delta", data: { text: }.merge(data))
      end

      def self.toolcall_delta(id:, name: nil, arguments_delta: nil, **data)
        new(type: "toolcall_delta", data: { id:, name:, arguments_delta: }.compact.merge(data))
      end

      def self.done(result)
        new(type: "done", data: { result: })
      end

      def self.error(error)
        data = error.respond_to?(:message) ? { error: } : { message: error.to_s }
        new(type: "error", data:)
      end

      def terminal?
        EVENT_TERMINAL_TYPES.include?(type)
      end

      def text?
        EVENT_TEXT_TYPES.include?(type)
      end

      def thinking?
        EVENT_THINKING_TYPES.include?(type)
      end

      def toolcall?
        EVENT_TOOLCALL_TYPES.include?(type)
      end

      def to_h
        { type: type }.merge(data)
      end
    end
  end
end
