# frozen_string_literal: true

module RubyAutoGen
  module Memory
    # Conversation buffer with a sliding window — keeps only the last N turns
    # plus any system messages, preventing context overflow.
    class ConversationBuffer < Base
      attr_reader :max_messages

      # @param max_messages [Integer] Maximum non-system messages to keep
      def initialize(max_messages: 20)
        @max_messages = max_messages
        @system_msgs  = []
        @conv_msgs    = []
      end

      def add(role:, content:, **meta)
        entry = { role: role, content: content, timestamp: Time.now, **meta }

        if role == "system"
          @system_msgs << entry
        else
          @conv_msgs << entry
          @conv_msgs.shift while @conv_msgs.size > @max_messages
        end
        self
      end

      def messages
        (@system_msgs + @conv_msgs).dup
      end

      def clear
        @system_msgs.clear
        @conv_msgs.clear
        self
      end

      def size
        @system_msgs.size + @conv_msgs.size
      end
    end
  end
end
