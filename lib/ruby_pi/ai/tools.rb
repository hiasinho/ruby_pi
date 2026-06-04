# frozen_string_literal: true

module RubyPi
  module AI
    module Tools # :nodoc:
      module_function

      def normalize(tool)
        return tool if tool.is_a?(Definition)
        raise ArgumentError, "tool definition must be a Hash" unless tool.is_a?(Hash)

        Definition.from_hash(tool)
      end

      def normalize_all(tools)
        Array(tools).map { |tool| normalize(tool) }.freeze
      end

      Definition = Data.define(:name, :description, :parameters, :strict, :metadata) do
        def self.from_hash(tool)
          normalized = tool.transform_keys(&:to_sym)
          function = normalized[:function]
          return from_hash(function.merge(type: normalized[:type])) if function.is_a?(Hash)

          new(
            name: normalized.fetch(:name),
            description: normalized[:description],
            parameters: normalized[:parameters] || normalized[:schema] || {},
            strict: normalized[:strict],
            metadata: normalized.except(:name, :description, :parameters, :schema, :strict, :type)
          )
        end

        def initialize(name:, description: nil, parameters: {}, strict: nil, metadata: {})
          raise ArgumentError, "tool name cannot be empty" if name.to_s.empty?

          super(
            name: name.to_s,
            description:,
            parameters: parameters || {},
            strict:,
            metadata: (metadata || {}).freeze
          )
        end

        def to_h
          {
            type: "function",
            name: name,
            description: description,
            parameters: parameters,
            strict: strict
          }.compact.merge(metadata)
        end
      end
    end
  end
end
