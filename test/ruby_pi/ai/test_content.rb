# frozen_string_literal: true

require "test_helper"

# rubocop:disable Metrics/MethodLength
class TestRubyPiAIContent < Minitest::Test
  def test_text_content_normalizes_hashes_and_serializes_signature
    block = RubyPi::AI::Content.normalize(type: "text", text: "hello", text_signature: "sig")

    assert_instance_of RubyPi::AI::Content::Text, block
    assert_equal({ type: "text", text: "hello", signature: "sig" }, block.to_h)
  end

  def test_thinking_content_preserves_signatures
    block = RubyPi::AI::Content::Thinking.new(
      text: "reasoning",
      thinking_signature: "encrypted",
      thought_signature: "thought"
    )

    assert_equal(
      { type: "thinking", text: "reasoning", signature: "encrypted", thought_signature: "thought" },
      block.to_h
    )
  end

  def test_image_content_requires_data_or_url
    assert_raises(ArgumentError) { RubyPi::AI::Content::Image.new }

    block = RubyPi::AI::Content::Image.new(data: "abc", mime_type: "image/png")

    assert_equal({ type: "image", data: "abc", mime_type: "image/png" }, block.to_h)
  end

  def test_tool_call_finalization_removes_partial_json
    block = RubyPi::AI::Content::ToolCall.new(
      id: "call_1",
      name: "lookup",
      partial_json: "{\"city\":",
      arguments: { "city" => "Berlin" }
    ).finalized

    assert_equal(
      { type: "tool_call", id: "call_1", name: "lookup", arguments: { "city" => "Berlin" } },
      block.to_h
    )
  end

  def test_tool_result_normalizes_nested_content
    block = RubyPi::AI::Content::ToolResult.new(
      tool_call_id: "call_1",
      name: "lookup",
      content: [{ type: "text", text: "ok" }],
      error: true
    )

    assert_equal(
      {
        type: "tool_result",
        tool_call_id: "call_1",
        name: "lookup",
        content: [{ type: "text", text: "ok" }],
        error: true
      },
      block.to_h
    )
  end
end
# rubocop:enable Metrics/MethodLength
