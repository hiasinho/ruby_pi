# frozen_string_literal: true

module RubyPi
  module AI
    class Error < RubyPi::Error; end
    class ConfigurationError < Error; end
    class UnknownTransportError < ConfigurationError; end
    class RequestError < Error; end
    class AbortError < Error; end
  end
end
