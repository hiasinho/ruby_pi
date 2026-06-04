# frozen_string_literal: true

module RubyPi
  module AI
    Usage = Data.define(:input, :output, :cache_read, :cache_write, :total_tokens) do
      def initialize(input: 0, output: 0, cache_read: 0, cache_write: 0, total_tokens: nil)
        input = Integer(input || 0)
        output = Integer(output || 0)
        cache_read = Integer(cache_read || 0)
        cache_write = Integer(cache_write || 0)
        total_tokens = Integer(total_tokens || (input + output + cache_read + cache_write))
        super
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
    end
  end
end
