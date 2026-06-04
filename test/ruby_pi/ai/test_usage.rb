# frozen_string_literal: true

require "test_helper"

class TestRubyPiAIUsage < Minitest::Test
  def test_total_tokens_defaults_to_component_sum
    usage = RubyPi::AI::Usage.new(input: 10, output: 5, cache_read: 3, cache_write: 2)

    assert_equal 20, usage.total_tokens
    assert_equal 20, usage.component_sum
  end

  def test_openai_completions_usage_subtracts_cache_tokens_from_input
    usage = RubyPi::AI::Usage.from_openai_completions(
      prompt_tokens: 25,
      completion_tokens: 10,
      prompt_tokens_details: { cached_tokens: 5, cache_write_tokens: 4 }
    )

    assert_equal({ input: 16, output: 10, cache_read: 5, cache_write: 4, total_tokens: 35 }, usage.to_h)
  end

  def test_openai_responses_usage_subtracts_cached_tokens_from_input
    usage = RubyPi::AI::Usage.from_openai_responses(
      input_tokens: 30,
      output_tokens: 12,
      total_tokens: 42,
      input_tokens_details: { cached_tokens: 6 }
    )

    assert_equal({ input: 24, output: 12, cache_read: 6, cache_write: 0, total_tokens: 42 }, usage.to_h)
  end

  def test_cost_uses_per_million_token_rates
    usage = RubyPi::AI::Usage.new(input: 1_000_000, output: 500_000, cache_read: 250_000, cache_write: 0)

    assert_in_delta 3.5, usage.cost(input: 1.2, output: 4.5, cache_read: 0.2), 0.0001
    assert_in_delta 7.0, usage.cost({ input: 1.2, output: 4.5, cache_read: 0.2 }, multiplier: 2), 0.0001
  end
end
