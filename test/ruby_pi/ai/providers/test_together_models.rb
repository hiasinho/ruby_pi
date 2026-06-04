# frozen_string_literal: true

require "test_helper"

# rubocop:disable Metrics/AbcSize, Metrics/MethodLength
class TestRubyPiAITogetherModels < Minitest::Test
  def setup
    RubyPi::AI.clear_models
    RubyPi::AI.register_builtins
  end

  def teardown
    RubyPi::AI.clear_models
  end

  def test_kimi_k26_metadata_routes_through_together_completions
    model = RubyPi::AI.get_model("together", "moonshotai/Kimi-K2.6")
    metadata = model.metadata

    assert_equal "together", model.provider
    assert_equal "openai-completions", model.api
    assert_equal "https://api.together.ai/v1", metadata.fetch(:base_url)
    assert_equal 262_144, metadata.fetch(:context_window)
    assert_equal 131_000, metadata.fetch(:max_tokens)
    assert_equal %w[text image], metadata.fetch(:modalities)
    assert_equal({ input: 1.2, output: 4.5, cache_read: 0.2, cache_write: 0 }, metadata.fetch(:pricing))
    assert_equal "max_tokens", metadata.fetch(:max_tokens_field)
    refute metadata.fetch(:supports_store)
    refute metadata.fetch(:supports_developer_role)
    refute metadata.fetch(:supports_strict_tools)
    refute metadata.fetch(:supports_long_cache_retention)
    refute metadata.fetch(:supports_reasoning_effort)
    assert_equal "together", metadata.fetch(:thinking_format)
  end

  def test_together_reasoning_variants_match_provider_surfaces
    gpt_oss = RubyPi::AI.get_model("together", "openai/gpt-oss-120b").metadata
    deepseek = RubyPi::AI.get_model("together", "deepseek-ai/DeepSeek-V4-Pro").metadata
    minimax = RubyPi::AI.get_model("together", "MiniMaxAI/MiniMax-M2.7").metadata

    assert gpt_oss.fetch(:supports_reasoning_effort)
    assert_equal "openai", gpt_oss.fetch(:thinking_format)
    refute_includes RubyPi::AI.supported_thinking_levels("together", "openai/gpt-oss-120b"), "off"

    assert deepseek.fetch(:supports_reasoning_effort)
    assert_equal "together", deepseek.fetch(:thinking_format)
    assert_equal %w[off high], RubyPi::AI.supported_thinking_levels("together", "deepseek-ai/DeepSeek-V4-Pro")

    refute minimax.fetch(:supports_reasoning)
    assert_empty RubyPi::AI.supported_thinking_levels("together", "MiniMaxAI/MiniMax-M2.7")
  end
end
# rubocop:enable Metrics/AbcSize, Metrics/MethodLength
