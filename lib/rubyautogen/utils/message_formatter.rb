# frozen_string_literal: true

module RubyAutoGen
  module Utils
    # Helpers for formatting messages consistently.
    module MessageFormatter
      # @param role    [String]
      # @param content [String]
      # @param name    [String, nil]
      # @return [Hash]
      def self.build(role:, content:, name: nil)
        msg = { role: role, content: content }
        msg[:name] = name if name
        msg
      end

      def self.user(content, name: nil)
        build(role: "user", content: content, name: name)
      end

      def self.assistant(content, name: nil)
        build(role: "assistant", content: content, name: name)
      end

      def self.system(content)
        build(role: "system", content: content)
      end

      def self.tool_result(content, tool_call_id:)
        { role: "tool", content: content.to_s, tool_call_id: tool_call_id }
      end

      # Pretty-print a conversation array
      def self.pretty_print(messages)
        messages.map do |m|
          name = m[:name] || m["name"] || m[:role] || m["role"]
          content = m[:content] || m["content"]
          "#{name.upcase}:\n#{content}"
        end.join("\n#{'-' * 60}\n")
      end
    end
  end
end
