# frozen_string_literal: true

require "test_helper"

# rubocop:disable Metrics/AbcSize, Metrics/MethodLength
class TestRubyPiAIRequestOptions < Minitest::Test
  def test_normalizes_pi_style_aliases_to_ruby_keywords
    options = RubyPi::AI::RequestOptions.normalize(
      model: "gpt-test",
      context: [],
      apiKey: "key",
      sessionId: "session",
      serviceTier: "priority",
      reasoningEffort: "high",
      cacheRetention: "long",
      toolChoice: "auto",
      onPayload: proc {},
      maxRetries: 2,
      maxTokens: 100
    )

    assert_equal "key", options.api_key
    assert_equal "session", options.session_id
    assert_equal "priority", options.service_tier
    assert_equal "high", options.reasoning_effort
    assert_equal "long", options.cache_retention
    assert_equal "auto", options.tool_choice
    assert_equal 2, options.max_retries
    assert_equal 100, options.max_tokens
  end

  def test_preserves_nil_omission_in_serialized_options
    options = RubyPi::AI::RequestOptions.normalize(
      model: "gpt-test",
      context: [],
      temperature: nil,
      max_tokens: nil,
      reasoning_effort: nil
    )

    refute_includes options.to_h, :temperature
    refute_includes options.to_h, :max_tokens
    refute_includes options.to_h, :reasoning_effort
  end

  def test_conflicting_alias_values_raise
    assert_raises(ArgumentError) do
      RubyPi::AI::RequestOptions.normalize(
        model: "gpt-test",
        context: [],
        sessionId: "a",
        session_id: "b"
      )
    end
  end

  def test_missing_model_raises
    error = assert_raises(ArgumentError) do
      RubyPi::AI::RequestOptions.normalize(context: [])
    end

    assert_match(/missing keyword: model/, error.message)
  end

  def test_unknown_keyword_raises
    error = assert_raises(ArgumentError) do
      RubyPi::AI::RequestOptions.normalize(model: "gpt-test", context: [], unsupported: true)
    end

    assert_match(/unknown keywords: unsupported/, error.message)
  end
end
# rubocop:enable Metrics/AbcSize, Metrics/MethodLength
