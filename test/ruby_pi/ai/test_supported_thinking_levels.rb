# frozen_string_literal: true

require "test_helper"

class TestRubyPiAISupportedThinkingLevels < Minitest::Test
  def setup
    RubyPi::AI.clear_models
    RubyPi::AI.register_builtins
  end

  def teardown
    RubyPi::AI.clear_models
  end

  def test_gpt_55_pro_supports_medium_high_and_xhigh_only
    model = RubyPi::AI.get_model("openai", "gpt-5.5-pro")

    assert_equal "openai-responses", model.api
    assert_equal %w[medium high xhigh], RubyPi::AI.supported_thinking_levels(model)
  end

  def test_xhigh_support_comes_from_explicit_model_mapping
    assert_includes RubyPi::AI.supported_thinking_levels("openai", "gpt-5.1-codex-max"), "xhigh"
    refute_includes RubyPi::AI.supported_thinking_levels("openai", "gpt-5-mini"), "xhigh"
  end

  def test_models_without_reasoning_only_support_off
    assert_equal %w[off], RubyPi::AI.supported_thinking_levels("openai", "gpt-4o")
  end
end
