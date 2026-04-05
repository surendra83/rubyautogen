# frozen_string_literal: true

module RubyAutoGen
  module Agents
    # GroupChatManager orchestrates a multi-agent GroupChat.
    # It uses an LLM to decide which agent should speak next
    # (or follows a round-robin strategy as fallback).
    class GroupChatManager < ConversableAgent
      attr_reader :group_chat

      def initialize(group_chat:, name: "GroupChatManager", **kwargs)
        raise GroupChatError, "group_chat must be a Teams::GroupChat" unless group_chat.is_a?(Teams::GroupChat)

        super(
          name:             name,
          system_message:   build_manager_system_message(group_chat),
          human_input_mode: :never,
          **kwargs
        )
        @group_chat = group_chat
      end

      # Run the group chat starting from an initial message.
      # @param message      [String]  Opening message
      # @param sender       [BaseAgent] The agent who initiated the chat
      # @param max_rounds   [Integer]
      def run(message:, sender:, max_rounds: nil)
        max_rounds ||= RubyAutoGen.configuration.max_rounds
        @group_chat.reset!

        @group_chat.add_message(role: "user", name: sender.name, content: message)
        print_message(sender.name, message)

        max_rounds.times do |round|
          next_agent = select_next_agent(round)
          break if next_agent.nil?

          reply = next_agent.generate_reply(messages: @group_chat.messages)
          break if reply.nil? || reply.to_s.strip.upcase.include?(TERMINATE_SIGNAL)

          @group_chat.add_message(role: "assistant", name: next_agent.name, content: reply.to_s)
          print_message(next_agent.name, reply)
        end

        @group_chat.messages
      end

      private

      def select_next_agent(round)
        if @group_chat.speaker_selection == :auto && @llm
          select_by_llm
        else
          @group_chat.next_agent(round)
        end
      end

      def select_by_llm
        prompt_messages = @group_chat.messages.last(6).map do |m|
          { role: m[:role] == "assistant" ? "assistant" : "user",
            content: "[#{m[:name]}]: #{m[:content]}" }
        end

        agent_list = @group_chat.agents.map { |a| "- #{a.name}: #{a.description}" }.join("\n")

        selector_prompt = [{
          role: "user",
          content: <<~PROMPT
            You are managing a group chat. Based on the conversation so far, decide
            who should speak next. Choose ONLY from this list:
            #{agent_list}

            Reply with ONLY the agent's exact name, nothing else.
          PROMPT
        }]

        selected_name = @llm.chat(messages: prompt_messages + selector_prompt).strip
        @group_chat.find_agent(selected_name) || @group_chat.next_agent(0)
      end

      def build_manager_system_message(gc)
        names = gc.agents.map(&:name).join(", ")
        "You are managing a group chat between: #{names}. " \
          "Coordinate the conversation to solve the task efficiently."
      end

      def print_message(agent_name, content)
        RubyAutoGen.logger.info("\n[#{agent_name}]:\n#{content}\n")
      end
    end
  end
end
