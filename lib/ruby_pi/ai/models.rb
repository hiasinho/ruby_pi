# frozen_string_literal: true

module RubyPi
  module AI
    Model = Data.define(:provider, :id, :api, :metadata) do
      def initialize(provider:, id:, api: nil, **metadata)
        super(provider: provider.to_s, id: id.to_s, api: api&.to_s, metadata: metadata.freeze)
      end

      def to_h
        { provider: provider, id: id, api: api }.compact.merge(metadata)
      end
    end

    class ModelRegistry # :nodoc:
      def initialize
        @models = {}
      end

      def register(model)
        @models[key_for(model.provider, model.id)] = model
      end

      def fetch(provider, id)
        @models.fetch(key_for(provider, id)) do
          raise KeyError, "unknown AI model: #{provider}/#{id}"
        end
      end

      def clear
        @models.clear
      end

      def to_h
        @models.dup
      end

      private

      def key_for(provider, id)
        [provider.to_s, id.to_s]
      end
    end
  end
end
