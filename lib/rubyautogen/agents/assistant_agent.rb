# frozen_string_literal: true

module RubyAutoGen
  module Agents
    # AssistantAgent is an LLM-backed agent that can answer questions,
    # write code, use tools, and collaborate with other agents.
    #
    # @example
    #   assistant = RubyAutoGen::Agents::AssistantAgent.new(
    #     name: "Coder",
    #     system_message: "You are an expert Ruby developer. Write clean, idiomatic Ruby."
    #   )
    class AssistantAgent < ConversableAgent
      DEFAULT_SYSTEM_MESSAGE = <<~MSG.freeze
        You are a helpful AI assistant.
        Solve tasks step-by-step.
        When you have fully solved the task, end your reply with the word TERMINATE.
        If you need to write code, wrap it in ```ruby ... ``` blocks.
      MSG

      def initialize(
        name: "Assistant",
        system_message: DEFAULT_SYSTEM_MESSAGE,
        human_input_mode: :never,
        **kwargs
      )
        super(
          name:             name,
          system_message:   system_message,
          human_input_mode: human_input_mode,
          **kwargs
        )
      end
    end
  end
end
