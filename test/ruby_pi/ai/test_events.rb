# frozen_string_literal: true

require "test_helper"

class TestRubyPiAIEvents < Minitest::Test
  def test_event_helpers_build_normalized_lifecycle_events
    event = RubyPi::AI::Event.text_delta("hi", response_id: "resp_1")

    assert_equal "text_delta", event.type
    assert_predicate event, :text?
    assert_equal({ type: "text_delta", text: "hi", response_id: "resp_1" }, event.to_h)
  end

  def test_toolcall_event_omits_nil_fields
    event = RubyPi::AI::Event.toolcall_delta(id: "call_1", arguments_delta: "{}")

    assert_predicate event, :toolcall?
    assert_equal({ type: "toolcall_delta", id: "call_1", arguments_delta: "{}" }, event.to_h)
  end

  def test_terminal_predicate
    assert_predicate RubyPi::AI::Event.done(RubyPi::AI::AssistantResult.new), :terminal?
    assert_predicate RubyPi::AI::Event.error("bad"), :terminal?
  end
end
