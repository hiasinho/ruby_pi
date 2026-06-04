# frozen_string_literal: true

module RubyPi
  module AI
    USAGE_TOKEN_FIELDS = %i[input output cache_read cache_write].freeze

    Usage = Data.define(:input, :output, :cache_read, :cache_write, :total_tokens) do
      def initialize(input: 0, output: 0, cache_read: 0, cache_write: 0, total_tokens: nil)
        input = normalize_counter(input)
        output = normalize_counter(output)
        cache_read = normalize_counter(cache_read)
        cache_write = normalize_counter(cache_write)
        total_tokens = normalize_counter(total_tokens || (input + output + cache_read + cache_write))
        super
      end

      # rubocop:disable Metrics/AbcSize
      def self.from_openai_completions(usage)
        usage = (usage || {}).transform_keys(&:to_sym)
        prompt_details = (usage[:prompt_tokens_details] || {}).transform_keys(&:to_sym)
        completion_tokens = normalize_counter(usage[:completion_tokens])
        cache_read = normalize_counter(prompt_details[:cached_tokens])
        cache_write = normalize_counter(prompt_details[:cache_write_tokens])
        prompt_tokens = normalize_counter(usage[:prompt_tokens])
        input = [prompt_tokens - cache_read - cache_write, 0].max

        new(input:, output: completion_tokens, cache_read:, cache_write:)
      end
      # rubocop:enable Metrics/AbcSize

      def self.from_openai_responses(usage)
        usage = (usage || {}).transform_keys(&:to_sym)
        input_details = (usage[:input_tokens_details] || {}).transform_keys(&:to_sym)
        cache_read = normalize_counter(input_details[:cached_tokens])
        input_tokens = normalize_counter(usage[:input_tokens])
        output = normalize_counter(usage[:output_tokens])
        input = [input_tokens - cache_read, 0].max

        new(input:, output:, cache_read:, total_tokens: usage[:total_tokens])
      end

      def self.normalize_counter(value)
        Integer(value || 0)
      end

      def component_sum
        input + output + cache_read + cache_write
      end

      def to_h
        {
          input: input,
          output: output,
          cache_read: cache_read,
          cache_write: cache_write,
          total_tokens: total_tokens
        }
      end

      def cost(pricing = nil, multiplier: 1.0, **rates)
        pricing = rates if pricing.nil?
        pricing = (pricing || {}).transform_keys(&:to_sym)
        USAGE_TOKEN_FIELDS.sum do |field|
          tokens = public_send(field)
          rate = pricing.fetch(field, 0).to_f
          (tokens * rate / 1_000_000.0)
        end * multiplier.to_f
      end

      private

      def normalize_counter(value)
        self.class.normalize_counter(value)
      end
    end
  end
end
