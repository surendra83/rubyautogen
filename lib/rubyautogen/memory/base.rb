# frozen_string_literal: true

module RubyAutoGen
  module Memory
    # Abstract base for memory backends.
    class Base
      # Add a message to memory
      # @param role    [String] "user" | "assistant" | "system" | "tool"
      # @param content [String]
      # @param meta    [Hash]   optional metadata
      def add(role:, content:, **meta)
        raise NotImplementedError
      end

      # Retrieve all stored messages as Array<Hash>
      def messages
        raise NotImplementedError
      end

      # Clear memory
      def clear
        raise NotImplementedError
      end

      # Number of stored messages
      def size
        messages.size
      end

      # Last N messages
      def last(n = 1)
        messages.last(n)
      end

      # Return messages formatted for an LLM call
      def to_llm_messages
        messages.map { |m| { role: m[:role], content: m[:content] } }
      end
    end
  end
end
