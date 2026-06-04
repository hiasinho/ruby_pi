# frozen_string_literal: true

require "test_helper"

class TestRubyPiAIEnvAPIKeys < Minitest::Test
  def setup
    @original_openai = ENV.fetch("OPENAI_API_KEY", nil)
    @original_together = ENV.fetch("TOGETHER_API_KEY", nil)
    ENV.delete("OPENAI_API_KEY")
    ENV.delete("TOGETHER_API_KEY")
  end

  def teardown
    restore_env("OPENAI_API_KEY", @original_openai)
    restore_env("TOGETHER_API_KEY", @original_together)
  end

  def test_together_uses_only_together_api_key
    ENV["OPENAI_API_KEY"] = "openai-secret"
    ENV["TOGETHER_API_KEY"] = "together-secret"

    assert_equal ["TOGETHER_API_KEY"], RubyPi::AI.find_env_keys("together")
    assert_equal "together-secret", RubyPi::AI.get_env_api_key("together")
  end

  def test_empty_env_values_are_ignored
    ENV["TOGETHER_API_KEY"] = ""

    assert_empty RubyPi::AI.find_env_keys("together")
    assert_nil RubyPi::AI.get_env_api_key("together")
  end

  private

  def restore_env(key, value)
    if value.nil?
      ENV.delete(key)
    else
      ENV[key] = value
    end
  end
end
