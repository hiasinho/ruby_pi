# frozen_string_literal: true

require_relative "ai/errors"
require_relative "ai/usage"
require_relative "ai/content"
require_relative "ai/tools"
require_relative "ai/messages"
require_relative "ai/events"
require_relative "ai/models"
require_relative "ai/request_options"
require_relative "ai/stream"
require_relative "ai/env_api_keys"
require_relative "ai/providers/register_builtins"

module RubyPi
  module AI # :nodoc:
    @transports = {}
    @models = ModelRegistry.new

    class << self
      def stream(**options)
        request_options = RequestOptions.normalize(options)
        transport_for(request_options).stream(request_options)
      rescue ConfigurationError, ArgumentError
        raise
      rescue StandardError => e
        Stream.new([Event.new(type: "error", data: { error: e })], final_result: error_result(e))
      end

      def complete(**)
        stream(**).final_result
      end

      def stream_simple(prompt, **options)
        stream(**simple_options(prompt, options))
      end

      def complete_simple(prompt, **)
        stream_simple(prompt, **).final_result
      end

      def get_model(provider, model_id)
        @models.fetch(provider, model_id)
      end

      alias model get_model

      def register_model(provider:, id:, api: nil, **metadata)
        @models.register(Model.new(provider:, id:, api:, **metadata))
      end

      def clear_models
        @models.clear
      end

      def register_builtins
        Providers.register_builtins(self)
      end

      def supported_thinking_levels(provider_or_model, model_id = nil)
        model = model_id ? get_model(provider_or_model, model_id) : provider_or_model
        map = model.metadata[:thinking_level_map] || {}
        map = map.transform_keys(&:to_sym)
        Providers::THINKING_ORDER.select { |level| map.key?(level.to_sym) && !map.fetch(level.to_sym).nil? }
      end

      alias get_supported_thinking_levels supported_thinking_levels

      def register_transport(name, transport)
        @transports[name.to_sym] = transport
      end

      def unregister_transport(name)
        @transports.delete(name.to_sym)
      end

      def clear_transports
        @transports.clear
      end

      def transports
        @transports.dup
      end

      private

      def simple_options(prompt, options)
        {
          context: [
            {
              role: "user",
              content: [{ type: "text", text: prompt.to_s }]
            }
          ]
        }.merge(options)
      end

      def transport_for(request_options)
        name = transport_name_for(request_options)
        raise UnknownTransportError, "no AI transport registered for #{request_options.model.inspect}" unless name

        transport = @transports[name.to_sym]
        raise UnknownTransportError, "unknown AI transport: #{name}" unless transport
        unless transport.respond_to?(:stream)
          raise ConfigurationError,
                "AI transport #{name} does not implement #stream"
        end

        transport
      end

      def transport_name_for(request_options)
        return request_options.transport if request_options.transport
        return request_options.api if request_options.api

        if request_options.provider
          model = @models.fetch(request_options.provider, request_options.model)
          return model.api || model.provider
        end

        nil
      rescue KeyError => e
        raise UnknownTransportError, e.message
      end

      def error_result(error)
        AssistantResult.new(stop_reason: "error", error_message: error.message)
      end
    end
    register_builtins
  end
end
