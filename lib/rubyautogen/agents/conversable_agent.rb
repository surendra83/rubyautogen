# frozen_string_literal: true

module RubyAutoGen
  module Agents
    # ConversableAgent adds full two-agent conversation capability,
    # including tool execution, termination detection, and auto-reply.
    class ConversableAgent < BaseAgent
      TERMINATE_SIGNAL = "TERMINATE"

      attr_accessor :max_consecutive_auto_reply, :human_input_mode

      # @param human_input_mode [:never, :terminate, :always]
      #   :never    — agent never asks the human for input
      #   :terminate — agent asks human when it wants to end
      #   :always   — agent always asks human before replying
      def initialize(
        human_input_mode: :never,
        max_consecutive_auto_reply: nil,
        **kwargs
      )
        super(**kwargs)
        @human_input_mode           = human_input_mode
        @max_consecutive_auto_reply = max_consecutive_auto_reply ||
                                      RubyAutoGen.configuration.max_consecutive_auto_reply
        @consecutive_auto_reply_count = 0
      end

      # -----------------------------------------------------------------------
      # Initiate a conversation with another agent
      # -----------------------------------------------------------------------

      # @param recipient [ConversableAgent]  The agent to talk to
      # @param message   [String]            Opening message
      # @param max_rounds [Integer]          Override global max_rounds
      # @return [Array<Hash>]                Full conversation history
      def initiate_chat(recipient, message:, max_rounds: nil, clear_history: true)
        max_rounds ||= RubyAutoGen.configuration.max_rounds

        reset! if clear_history
        recipient.reset! if clear_history

        log "Initiating chat with #{recipient.name} (max_rounds=#{max_rounds})"
        RubyAutoGen.logger.info("=" * 60)
        RubyAutoGen.logger.info("Conversation: #{name} <-> #{recipient.name}")
        RubyAutoGen.logger.info("=" * 60)

        # Prime with the opening message
        memory.add(role: "assistant", content: message)
        print_message(name, message)

        conversation = [{ role: "user", name: name, content: message }]
        round = 0

        loop do
          round += 1
          raise MaxRoundsExceededError, "Max rounds (#{max_rounds}) exceeded" if round > max_rounds

          # Recipient replies
          reply = recipient.generate_reply(messages: conversation)
          break if reply.nil? || terminate?(reply)

          recipient.memory.add(role: "assistant", content: reply)
          print_message(recipient.name, reply)
          conversation << { role: "assistant", name: recipient.name, content: reply }

          # Originator replies
          my_reply = generate_reply(messages: conversation)
          break if my_reply.nil? || terminate?(my_reply)

          memory.add(role: "assistant", content: my_reply)
          print_message(name, my_reply)
          conversation << { role: "user", name: name, content: my_reply }
        end

        RubyAutoGen.logger.info("=" * 60)
        RubyAutoGen.logger.info("Conversation complete after #{round} round(s)")
        RubyAutoGen.logger.info("=" * 60)

        conversation
      end

      # -----------------------------------------------------------------------
      # Reply generation with tool support
      # -----------------------------------------------------------------------

      def generate_reply(messages:)
        return human_input_reply if @human_input_mode == :always

        llm_messages = build_llm_messages(messages)
        tool_defs    = build_tool_defs

        response = @llm.chat(messages: llm_messages, tools: tool_defs)

        # Handle tool call
        if response.is_a?(Hash) && response[:type] == :tool_call
          handle_tool_calls(response[:tool_calls], messages)
        else
          response.to_s
        end
      end

      protected

      # -----------------------------------------------------------------------
      # Tool execution loop
      # -----------------------------------------------------------------------

      def handle_tool_calls(tool_calls, messages)
        results = tool_calls.map do |tc|
          log "Calling tool: #{tc[:name]} with #{tc[:arguments]}"
          begin
            result = @tools.execute(tc[:name], **symbolize_keys(tc[:arguments]))
            { tool_use_id: tc[:id], name: tc[:name], result: result.to_s }
          rescue => e
            { tool_use_id: tc[:id], name: tc[:name], result: "Error: #{e.message}" }
          end
        end

        # Build follow-up messages with tool results and call LLM again
        follow_up = build_tool_result_messages(tool_calls, results)
        @llm.chat(messages: build_llm_messages(messages) + follow_up, tools: []).to_s
      end

      def build_tool_result_messages(tool_calls, results)
        # Format differs per LLM provider, default to OpenAI style
        assistant_msg = {
          role: "assistant",
          tool_calls: tool_calls.map do |tc|
            {
              id:       tc[:id],
              type:     "function",
              function: { name: tc[:name], arguments: tc[:arguments].to_json }
            }
          end
        }

        tool_results = results.map do |r|
          { role: "tool", tool_call_id: r[:tool_use_id], content: r[:result] }
        end

        [assistant_msg] + tool_results
      end

      def build_llm_messages(conversation)
        sys = @system_message ? [{ role: "system", content: @system_message }] : []
        sys + conversation.map { |m| { role: m[:role], content: m[:content] } }
      end

      def build_tool_defs
        return [] if @tools.empty? || !@llm&.supports_tools?
        format = llm_format
        @tools.to_llm_tools(format: format)
      end

      def llm_format
        @llm.is_a?(LLM::Anthropic) ? :anthropic : :openai
      end

      def terminate?(reply)
        reply.to_s.strip.upcase.include?(TERMINATE_SIGNAL)
      end

      def human_input_reply
        print "\n[#{name}] Enter your message (or 'exit' to stop): "
        input = $stdin.gets&.strip
        input&.downcase == "exit" ? TERMINATE_SIGNAL : input
      end

      def print_message(agent_name, content)
        RubyAutoGen.logger.info("\n[#{agent_name}]:\n#{content}\n")
      end

      def symbolize_keys(hash)
        hash.transform_keys(&:to_sym)
      end
    end
  end
end
