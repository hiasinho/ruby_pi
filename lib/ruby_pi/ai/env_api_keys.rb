# frozen_string_literal: true

module RubyPi
  module AI # :nodoc:
    ENV_API_KEYS = {
      "openai" => %w[OPENAI_API_KEY],
      "together" => %w[TOGETHER_API_KEY]
    }.freeze

    class << self
      def find_env_keys(provider)
        ENV_API_KEYS.fetch(provider.to_s, []).select { |key| env_value?(key) }
      end

      def get_env_api_key(provider)
        key = find_env_keys(provider).first
        key && ENV.fetch(key)
      end

      private

      def env_value?(key)
        ENV.key?(key) && !ENV.fetch(key).to_s.empty?
      end
    end
  end
end
