# frozen_string_literal: true

require "test_helper"

# rubocop:disable Metrics/MethodLength
class TestRubyPiAIPublicAPI < Minitest::Test
  FakeTransport = Struct.new(:stream_result, :seen_options, keyword_init: true) do
    def stream(options)
      self.seen_options = options
      stream_result
    end
  end

  def teardown
    RubyPi::AI.clear_transports
    RubyPi::AI.clear_models
  end

  def test_root_require_exposes_ai_namespace
    assert defined?(RubyPi::AI)
    assert_respond_to RubyPi::AI, :stream
    assert_respond_to RubyPi::AI, :complete
    assert_respond_to RubyPi::AI, :stream_simple
    assert_respond_to RubyPi::AI, :complete_simple
    assert_respond_to RubyPi::AI, :get_model
  end

  def test_stream_dispatches_to_registered_transport
    result = RubyPi::AI::AssistantResult.new(model: "fake-model", content: [{ type: "text", text: "hello" }])
    stream = RubyPi::AI::Stream.new([
                                      RubyPi::AI::Event.new(type: "text_delta", data: { text: "hello" }),
                                      RubyPi::AI::Event.new(type: "done", data: { result: result })
                                    ])
    transport = FakeTransport.new(stream_result: stream)

    RubyPi::AI.register_transport(:fake, transport)

    events = RubyPi::AI.stream(model: "fake-model", context: [], transport: :fake).to_a

    assert_equal %w[text_delta done], events.map(&:type)
    assert_equal "fake-model", transport.seen_options.model
  end

  def test_model_lookup_returns_exact_registered_model
    RubyPi::AI.register_model(
      provider: "openai",
      id: "gpt-test",
      api: "openai-responses",
      context_window: 128_000
    )

    model = RubyPi::AI.get_model("openai", "gpt-test")

    assert_equal "openai", model.provider
    assert_equal "gpt-test", model.id
    assert_equal "openai-responses", model.api
    assert_equal 128_000, model.metadata.fetch(:context_window)
  end

  def test_stream_can_dispatch_through_registered_model_api
    result = RubyPi::AI::AssistantResult.new(model: "gpt-test")
    transport = FakeTransport.new(stream_result: RubyPi::AI::Stream.new([], final_result: result))
    RubyPi::AI.register_model(provider: "openai", id: "gpt-test", api: "openai-responses")
    RubyPi::AI.register_transport("openai-responses", transport)

    returned = RubyPi::AI.complete(model: "gpt-test", context: [], provider: "openai")

    assert_same result, returned
  end

  def test_complete_returns_stream_final_result
    result = RubyPi::AI::AssistantResult.new(model: "fake-model", content: [{ type: "text", text: "hello" }])
    RubyPi::AI.register_transport(:fake,
                                  FakeTransport.new(stream_result: RubyPi::AI::Stream.new([], final_result: result)))

    assert_same result, RubyPi::AI.complete(model: "fake-model", context: [], transport: :fake)
  end

  def test_simple_helpers_wrap_prompt_as_user_text_context
    result = RubyPi::AI::AssistantResult.new(model: "fake-model")
    transport = FakeTransport.new(stream_result: RubyPi::AI::Stream.new([], final_result: result))
    RubyPi::AI.register_transport(:fake, transport)

    returned = RubyPi::AI.complete_simple("Say hi", model: "fake-model", transport: :fake)

    assert_same result, returned
    assert_equal(
      [{ role: "user", content: [{ type: "text", text: "Say hi" }] }],
      transport.seen_options.context
    )
  end

  def test_missing_transport_raises_configuration_error
    error = assert_raises(RubyPi::AI::UnknownTransportError) do
      RubyPi::AI.stream(model: "fake-model", context: [])
    end

    assert_match(/no AI transport registered/, error.message)
  end

  def test_transport_request_failure_becomes_error_result
    transport = Class.new do
      def stream(_options)
        raise RubyPi::AI::RequestError, "provider unavailable"
      end
    end.new
    RubyPi::AI.register_transport(:fake, transport)

    stream = RubyPi::AI.stream(model: "fake-model", context: [], transport: :fake)

    assert_equal ["error"], stream.map(&:type)
    assert_equal "error", stream.final_result.stop_reason
    assert_equal "provider unavailable", stream.final_result.error_message
  end
end
# rubocop:enable Metrics/MethodLength
