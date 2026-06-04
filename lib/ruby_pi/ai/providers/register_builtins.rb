# frozen_string_literal: true

# rubocop:disable Metrics/AbcSize, Metrics/MethodLength, Metrics/ModuleLength, Metrics/ParameterLists

module RubyPi
  module AI
    module Providers # :nodoc:
      OPENAI_BASE_URL = "https://api.openai.com/v1"
      TOGETHER_BASE_URL = "https://api.together.ai/v1"
      THINKING_ORDER = %w[off minimal low medium high xhigh].freeze

      class LazyTransport # :nodoc:
        def initialize(loader = nil, &block)
          @loader = loader || block
          @loaded_transport = nil
        end

        def stream(options)
          loaded_transport.stream(options)
        end

        private

        def loaded_transport
          @loaded_transport ||= @loader.call
        end
      end

      class UnimplementedTransport # :nodoc:
        def initialize(name)
          @name = name
        end

        def stream(_options)
          raise ConfigurationError, "AI transport #{@name} is not implemented yet"
        end
      end

      module_function

      def register_builtins(registry = RubyPi::AI)
        register_transports(registry)
        register_openai_models(registry)
        register_together_models(registry)
      end

      def register_transports(registry)
        registry.register_transport(
          "openai-responses",
          LazyTransport.new { UnimplementedTransport.new("openai-responses") }
        )
        registry.register_transport(
          "openai-completions",
          LazyTransport.new { UnimplementedTransport.new("openai-completions") }
        )
      end

      def register_openai_models(registry)
        openai_model(registry, "gpt-4o-mini", api: "openai-completions", reasoning: false)
        openai_model(registry, "gpt-4o", api: "openai-completions", reasoning: false)
        openai_model(registry, "gpt-5", xhigh: false)
        openai_model(registry, "gpt-5-mini", xhigh: false)
        openai_model(registry, "gpt-5-nano", xhigh: false)
        openai_model(registry, "gpt-5.1", xhigh: false)
        openai_model(registry, "gpt-5.1-codex-max", off: nil, xhigh: true)
        openai_model(registry, "gpt-5.2", xhigh: true)
        openai_model(registry, "gpt-5.2-codex", xhigh: true)
        openai_model(registry, "gpt-5.2-pro", xhigh: true)
        openai_model(registry, "gpt-5.3-codex", xhigh: true)
        openai_model(registry, "gpt-5.4", xhigh: true)
        openai_model(registry, "gpt-5.4-mini", xhigh: true)
        openai_model(registry, "gpt-5.4-nano", xhigh: true)
        openai_model(registry, "gpt-5.4-pro", xhigh: true)
        openai_model(registry, "gpt-5.5", off: nil, xhigh: true)
        openai_model(registry, "gpt-5.5-pro",
                     levels: { off: nil, minimal: nil, low: nil, medium: "medium", high: "high", xhigh: "xhigh" })
        openai_model(registry, "gpt-5-pro", xhigh: false)
      end

      def openai_model(registry, id, api: "openai-responses", reasoning: true, off: "none", xhigh: false, levels: nil)
        levels ||= if reasoning
                     base = { off: off, minimal: "minimal", low: "low", medium: "medium", high: "high" }
                     xhigh ? base.merge(xhigh: "xhigh") : base
                   else
                     { off: "none" }
                   end

        registry.register_model(
          provider: "openai",
          id: id,
          api: api,
          base_url: OPENAI_BASE_URL,
          env_keys: %w[OPENAI_API_KEY],
          context_window: 128_000,
          max_tokens: 16_384,
          modalities: %w[text image],
          supports_reasoning: reasoning,
          thinking_level_map: levels,
          supports_cache_retention: true,
          supports_store: true,
          supports_developer_role: true,
          supports_strict_tools: true,
          max_tokens_field: "max_completion_tokens"
        )
      end

      def register_together_models(registry)
        together_model(
          registry,
          "moonshotai/Kimi-K2.6",
          context_window: 262_144,
          max_tokens: 131_000,
          pricing: { input: 1.2, output: 4.5, cache_read: 0.2, cache_write: 0 },
          modalities: %w[text image],
          supports_reasoning: true,
          supports_reasoning_effort: false,
          thinking_format: "together",
          thinking_level_map: { off: "off", minimal: nil, low: nil, medium: nil, high: "high", xhigh: nil }
        )
        together_model(
          registry,
          "openai/gpt-oss-120b",
          supports_reasoning: true,
          supports_reasoning_effort: true,
          thinking_format: "openai",
          thinking_level_map: { off: nil, minimal: nil, low: "low", medium: "medium", high: "high", xhigh: nil }
        )
        together_model(
          registry,
          "deepseek-ai/DeepSeek-V4-Pro",
          supports_reasoning: true,
          supports_reasoning_effort: true,
          thinking_format: "together",
          thinking_level_map: { off: "off", minimal: nil, low: nil, medium: nil, high: "high", xhigh: nil }
        )
        together_model(
          registry,
          "MiniMaxAI/MiniMax-M2.7",
          supports_reasoning: false,
          supports_reasoning_effort: false,
          thinking_level_map: { off: nil, minimal: nil, low: nil, medium: nil }
        )
      end

      def together_model(registry, id, **metadata)
        defaults = {
          base_url: TOGETHER_BASE_URL,
          env_keys: %w[TOGETHER_API_KEY],
          context_window: 128_000,
          max_tokens: 16_384,
          pricing: { input: 0, output: 0, cache_read: 0, cache_write: 0 },
          modalities: %w[text],
          supports_cache_retention: false,
          supports_long_cache_retention: false,
          supports_store: false,
          supports_developer_role: false,
          supports_strict_tools: false,
          max_tokens_field: "max_tokens"
        }

        registry.register_model(provider: "together", id: id, api: "openai-completions", **defaults.merge(metadata))
      end
    end
  end
end
# rubocop:enable Metrics/AbcSize, Metrics/MethodLength, Metrics/ModuleLength, Metrics/ParameterLists
