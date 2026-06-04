# frozen_string_literal: true

require "test_helper"

# rubocop:disable Metrics/MethodLength
class TestRubyPiAIStream < Minitest::Test
  def test_stream_derives_text_and_thinking_content_from_lifecycle_events
    stream = RubyPi::AI::Stream.new([
                                      RubyPi::AI::Event.new(type: "thinking_delta", data: { text: "plan" }),
                                      RubyPi::AI::Event.new(type: "thinking_end",
                                                            data: { thinking_signature: "sig_t" }),
                                      RubyPi::AI::Event.new(type: "text_delta", data: { text: "hello" }),
                                      RubyPi::AI::Event.new(type: "text_delta", data: { text: " world" }),
                                      RubyPi::AI::Event.new(type: "text_end", data: { text_signature: "sig_x" })
                                    ])

    result = stream.final_result

    assert_equal(
      [
        { type: "thinking", text: "plan", signature: "sig_t" },
        { type: "text", text: "hello world", signature: "sig_x" }
      ],
      result.content.map(&:to_h)
    )
  end

  def test_stream_derives_finalized_tool_call_content
    stream = RubyPi::AI::Stream.new([
                                      RubyPi::AI::Event.new(
                                        type: "toolcall_start",
                                        data: { id: "call_1", name: "lookup", index: 0 }
                                      ),
                                      RubyPi::AI::Event.toolcall_delta(
                                        id: "call_1",
                                        arguments_delta: '{"city":"Ber'
                                      ),
                                      RubyPi::AI::Event.toolcall_delta(
                                        id: "call_1",
                                        arguments_delta: 'lin"}'
                                      ),
                                      RubyPi::AI::Event.new(type: "toolcall_end", data: { id: "call_1" })
                                    ])

    assert_equal(
      [{ type: "tool_call", id: "call_1", name: "lookup", arguments: { "city" => "Berlin" }, index: 0 }],
      stream.final_result.content.map(&:to_h)
    )
  end

  def test_explicit_done_result_wins_over_lifecycle_content
    result = RubyPi::AI::AssistantResult.new(content: [{ type: "text", text: "done" }])
    stream = RubyPi::AI::Stream.new([
                                      RubyPi::AI::Event.text_delta("ignored"),
                                      RubyPi::AI::Event.done(result)
                                    ])

    assert_same result, stream.final_result
  end
end
# rubocop:enable Metrics/MethodLength
