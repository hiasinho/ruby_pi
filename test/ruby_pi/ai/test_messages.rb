# frozen_string_literal: true

require "test_helper"

# rubocop:disable Metrics/MethodLength
class TestRubyPiAIMessages < Minitest::Test
  def test_message_normalizes_content_blocks
    message = RubyPi::AI::Message.new(
      role: :user,
      content: [{ type: "text", text: "hello" }],
      metadata: { custom: true }
    )

    assert_equal "user", message.role
    assert_instance_of RubyPi::AI::Content::Text, message.content.first
    assert_equal({ role: "user", content: [{ type: "text", text: "hello" }], custom: true }, message.to_h)
  end

  def test_assistant_result_normalizes_content_and_preserves_metadata
    result = RubyPi::AI::AssistantResult.new(
      provider: "openai",
      api: "openai-responses",
      model: "gpt-5.5",
      response_model: "gpt-5.5-2026-01-01",
      response_id: "resp_1",
      content: [{ type: "thinking", text: "plan" }, { type: "text", text: "answer" }]
    )

    assert_equal "stop", result.stop_reason
    assert_equal [RubyPi::AI::Content::Thinking, RubyPi::AI::Content::Text], result.content.map(&:class)
    assert_equal "gpt-5.5", result.to_h.fetch(:model)
    assert_equal "gpt-5.5-2026-01-01", result.to_h.fetch(:response_model)
  end

  def test_assistant_result_predicates
    assert_predicate RubyPi::AI::AssistantResult.new(stop_reason: "error"), :error?
    assert_predicate RubyPi::AI::AssistantResult.new(stop_reason: "aborted"), :aborted?
  end
end
# rubocop:enable Metrics/MethodLength
