# frozen_string_literal: true

module RubyAutoGen
  module Teams
    # GroupChat holds a set of agents and shared conversation history.
    # Used together with GroupChatManager to run multi-agent discussions.
    #
    # @example
    #   planner  = RubyAutoGen::Agents::AssistantAgent.new(name: "Planner", description: "Plans the approach")
    #   coder    = RubyAutoGen::Agents::AssistantAgent.new(name: "Coder",   description: "Writes the code")
    #   reviewer = RubyAutoGen::Agents::AssistantAgent.new(name: "Reviewer",description: "Reviews the code")
    #
    #   chat    = RubyAutoGen::Teams::GroupChat.new(agents: [planner, coder, reviewer])
    #   manager = RubyAutoGen::Agents::GroupChatManager.new(group_chat: chat)
    #   manager.run(message: "Build a REST API in Ruby", sender: planner)
    class GroupChat
      attr_reader :agents, :messages, :speaker_selection

      # @param agents            [Array<Agents::BaseAgent>]  Participants
      # @param max_rounds        [Integer]
      # @param speaker_selection [:round_robin | :auto]
      #   :round_robin  — agents take turns in order
      #   :auto         — GroupChatManager's LLM picks the next speaker
      def initialize(agents:, max_rounds: nil, speaker_selection: :round_robin)
        raise GroupChatError, "Need at least 2 agents" if agents.size < 2

        @agents            = agents
        @max_rounds        = max_rounds || RubyAutoGen.configuration.max_rounds
        @speaker_selection = speaker_selection
        @messages          = []
        @turn_index        = 0
      end

      def add_message(role:, name:, content:)
        @messages << { role: role, name: name, content: content, timestamp: Time.now }
      end

      def next_agent(round)
        @agents[round % @agents.size]
      end

      def find_agent(name)
        @agents.find { |a| a.name.downcase == name.downcase }
      end

      def reset!
        @messages.clear
        @turn_index = 0
        @agents.each(&:reset!)
      end

      def summary
        @messages.map { |m| "[#{m[:name]}]: #{m[:content]}" }.join("\n\n")
      end

      def agent_names
        @agents.map(&:name)
      end
    end
  end
end
