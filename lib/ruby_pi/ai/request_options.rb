# frozen_string_literal: true

# rubocop:disable Metrics/ModuleLength

module RubyPi
  module AI
    REQUEST_OPTION_ALIASES = {
      apiKey: :api_key,
      api_key: :api_key,
      sessionId: :session_id,
      session_id: :session_id,
      serviceTier: :service_tier,
      service_tier: :service_tier,
      reasoningEffort: :reasoning_effort,
      reasoning_effort: :reasoning_effort,
      cacheRetention: :cache_retention,
      cache_retention: :cache_retention,
      toolChoice: :tool_choice,
      tool_choice: :tool_choice,
      onPayload: :on_payload,
      on_payload: :on_payload,
      maxRetries: :max_retries,
      max_retries: :max_retries,
      maxTokens: :max_tokens,
      max_tokens: :max_tokens
    }.freeze
    REQUIRED_REQUEST_OPTIONS = %i[model context].freeze

    RequestOptions = Data.define(
      :model,
      :provider,
      :api,
      :context,
      :api_key,
      :session_id,
      :service_tier,
      :reasoning_effort,
      :cache_retention,
      :tool_choice,
      :on_payload,
      :max_retries,
      :max_tokens,
      :temperature,
      :headers,
      :tools,
      :signal,
      :transport
    ) do
      def self.normalize(options)
        normalized = normalize_aliases(options)
        missing = REQUIRED_REQUEST_OPTIONS.select { |key| !normalized.key?(key) || normalized[key].nil? }
        raise ArgumentError, "missing keyword: #{missing.first}" if missing.any?

        new(**normalized)
      end

      def self.normalize_aliases(options)
        options.each_with_object({}) do |(key, value), normalized|
          canonical = REQUEST_OPTION_ALIASES.fetch(key, key)
          if normalized.key?(canonical) && normalized[canonical] != value
            raise ArgumentError, "conflicting values for #{canonical}"
          end

          normalized[canonical] = value
        end
      end

      # rubocop:disable Metrics/ParameterLists, Metrics/MethodLength
      def initialize(
        model:,
        context:,
        provider: nil,
        api: nil,
        api_key: nil,
        session_id: nil,
        service_tier: nil,
        reasoning_effort: nil,
        cache_retention: nil,
        tool_choice: nil,
        on_payload: nil,
        max_retries: nil,
        max_tokens: nil,
        temperature: nil,
        headers: nil,
        tools: nil,
        signal: nil,
        transport: nil,
        **unknown
      )
        raise ArgumentError, "unknown keywords: #{unknown.keys.join(", ")}" if unknown.any?

        super(
          model:,
          provider:,
          api:,
          context:,
          api_key:,
          session_id:,
          service_tier:,
          reasoning_effort:,
          cache_retention:,
          tool_choice:,
          on_payload:,
          max_retries:,
          max_tokens:,
          temperature:,
          headers: headers || {},
          tools: tools || [],
          signal:,
          transport:
        )
      end
      # rubocop:enable Metrics/ParameterLists, Metrics/MethodLength

      def to_h
        members.to_h do |member|
          [member, public_send(member)]
        end.compact
      end
    end
  end
end
# rubocop:enable Metrics/ModuleLength
