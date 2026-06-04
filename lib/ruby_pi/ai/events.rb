# frozen_string_literal: true

module RubyPi
  module AI
    Event = Data.define(:type, :data) do
      def initialize(type:, data: {})
        super(type: type.to_s, data: data.freeze)
      end

      def to_h
        { type: type }.merge(data)
      end
    end
  end
end
