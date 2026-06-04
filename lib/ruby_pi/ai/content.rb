# frozen_string_literal: true

module RubyPi
  module AI
    # rubocop:disable Metrics/ModuleLength, Metrics/MethodLength
    module Content # :nodoc:
      module_function

      def normalize(block)
        return block if block.respond_to?(:to_h) && block.respond_to?(:type)
        return from_hash(block) if block.is_a?(Hash)

        Text.new(text: block.to_s)
      end

      def normalize_all(blocks)
        Array(blocks).map { |block| normalize(block) }.freeze
      end

      def from_hash(block)
        normalized = block.transform_keys(&:to_sym)

        case normalized.fetch(:type).to_s
        when "text"
          Text.new(**normalized.except(:type))
        when "thinking"
          Thinking.new(**normalized.except(:type))
        when "image"
          Image.new(**normalized.except(:type))
        when "tool_call", "toolCall"
          ToolCall.new(**normalized.except(:type))
        when "tool_result", "toolResult"
          ToolResult.new(**normalized.except(:type))
        else
          Generic.new(**normalized)
        end
      end

      def compact_hash(values)
        values.compact
      end

      Generic = Data.define(:type, :data) do
        def initialize(type:, **data)
          super(type: type.to_s, data: data.freeze)
        end

        def to_h
          { type: type }.merge(data)
        end
      end

      Text = Data.define(:type, :text, :signature) do
        def initialize(text:, signature: nil, text_signature: nil, type: "text")
          super(type: type.to_s, text: text.to_s, signature: signature || text_signature)
        end

        def to_h
          Content.compact_hash(type:, text:, signature:)
        end
      end

      Thinking = Data.define(:type, :text, :signature, :thought_signature) do
        def initialize(text:, signature: nil, thinking_signature: nil, thought_signature: nil, type: "thinking")
          super(
            type: type.to_s,
            text: text.to_s,
            signature: signature || thinking_signature,
            thought_signature:
          )
        end

        def to_h
          Content.compact_hash(type:, text:, signature:, thought_signature:)
        end
      end

      Image = Data.define(:type, :data, :mime_type, :url, :detail) do
        def initialize(data: nil, mime_type: nil, url: nil, detail: nil, type: "image")
          raise ArgumentError, "image content requires data or url" if data.nil? && url.nil?

          super(type: type.to_s, data:, mime_type:, url:, detail:)
        end

        def to_h
          Content.compact_hash(type:, data:, mime_type:, url:, detail:)
        end
      end

      ToolCall = Data.define(:type, :id, :name, :arguments, :index, :partial_json) do
        # rubocop:disable Metrics/ParameterLists
        def initialize(id:, name:, arguments: {}, index: nil, partial_json: nil, type: "tool_call")
          super(
            type: type.to_s,
            id: id.to_s,
            name: name.to_s,
            arguments: arguments || {},
            index:,
            partial_json:
          )
        end

        # rubocop:enable Metrics/ParameterLists

        def to_h
          Content.compact_hash(type:, id:, name:, arguments:, index:, partial_json:)
        end

        def finalized(arguments: self.arguments)
          with(arguments:, partial_json: nil)
        end
      end

      ToolResult = Data.define(:type, :tool_call_id, :name, :content, :error) do
        def initialize(tool_call_id:, name: nil, content: [], error: false, type: "tool_result")
          super(
            type: type.to_s,
            tool_call_id: tool_call_id.to_s,
            name: name&.to_s,
            content: Content.normalize_all(content),
            error: error ? true : false
          )
        end

        def to_h
          Content.compact_hash(
            type:,
            tool_call_id:,
            name:,
            content: content.map(&:to_h),
            error:
          )
        end
      end
    end
    # rubocop:enable Metrics/ModuleLength, Metrics/MethodLength
  end
end
