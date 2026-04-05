# frozen_string_literal: true

module RubyAutoGen
  module Memory
    # Simple in-memory store — all messages kept in a Ruby Array.
    class InMemory < Base
      def initialize
        @store = []
      end

      def add(role:, content:, **meta)
        @store << { role: role, content: content, timestamp: Time.now, **meta }
        self
      end

      def messages
        @store.dup
      end

      def clear
        @store.clear
        self
      end
    end
  end
end
