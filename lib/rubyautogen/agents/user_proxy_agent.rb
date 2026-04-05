# frozen_string_literal: true

module RubyAutoGen
  module Agents
    # UserProxyAgent acts as the human side of a conversation.
    # It can:
    #   - relay real human input (:always mode)
    #   - auto-execute code suggested by the assistant
    #   - automatically stop after N auto-replies (:never mode)
    #
    # @example Automated task runner
    #   user = RubyAutoGen::Agents::UserProxyAgent.new(
    #     name: "TaskRunner",
    #     human_input_mode: :never,
    #     code_execution_enabled: true
    #   )
    #
    # @example Human-in-the-loop
    #   user = RubyAutoGen::Agents::UserProxyAgent.new(
    #     name: "Human",
    #     human_input_mode: :always
    #   )
    class UserProxyAgent < ConversableAgent
      attr_accessor :code_execution_enabled

      def initialize(
        name: "UserProxy",
        human_input_mode: :terminate,
        code_execution_enabled: true,
        system_message: nil,
        **kwargs
      )
        super(
          name:             name,
          human_input_mode: human_input_mode,
          system_message:   system_message,
          **kwargs
        )
        @code_execution_enabled = code_execution_enabled
        @code_executor_tool     = Tools::CodeExecutor.new if code_execution_enabled
      end

      # UserProxy's reply logic:
      # 1. If human_input_mode is :always  → ask the human
      # 2. If last message contained code  → execute it and return result
      # 3. If auto-reply limit hit          → ask human or TERMINATE
      # 4. Otherwise                        → generic auto-reply
      def generate_reply(messages:)
        last_msg = messages.last&.dig(:content).to_s

        return human_input_reply if @human_input_mode == :always

        # Try auto-executing code blocks
        if @code_execution_enabled && (code_info = Utils::CodeExtractor.extract(last_msg))
          result = execute_code(code_info)
          @consecutive_auto_reply_count += 1
          return result
        end

        # Hit auto-reply limit
        if @consecutive_auto_reply_count >= @max_consecutive_auto_reply
          @consecutive_auto_reply_count = 0
          return human_input_or_terminate
        end

        @consecutive_auto_reply_count += 1
        auto_reply(last_msg)
      end

      private

      def execute_code(code_info)
        log "Executing #{code_info[:language]} code block..."
        result = @code_executor_tool.call(
          language: code_info[:language],
          code:     code_info[:code]
        )
        "Code executed successfully:\n\n#{result}"
      rescue CodeExecutionError, ToolExecutionError => e
        "Code execution failed: #{e.message}"
      end

      def auto_reply(last_message)
        # Simple echo/pass-through for automated workflows
        "Thank you. Please continue."
      end

      def human_input_or_terminate
        if @human_input_mode == :terminate
          print "\n[#{name}] Continue? (yes/no or type a message): "
          input = $stdin.gets&.strip
          return TERMINATE_SIGNAL if input.nil? || %w[no n exit quit].include?(input.downcase)
          input
        else
          TERMINATE_SIGNAL
        end
      end
    end
  end
end
