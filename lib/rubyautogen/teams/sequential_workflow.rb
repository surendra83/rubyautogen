# frozen_string_literal: true

module RubyAutoGen
  module Teams
    # SequentialWorkflow runs agents in a pipeline:
    # the output of agent N becomes the input of agent N+1.
    #
    # @example
    #   researcher = RubyAutoGen::Agents::AssistantAgent.new(name: "Researcher")
    #   writer     = RubyAutoGen::Agents::AssistantAgent.new(name: "Writer")
    #   editor     = RubyAutoGen::Agents::AssistantAgent.new(name: "Editor")
    #
    #   workflow = RubyAutoGen::Teams::SequentialWorkflow.new(
    #     agents: [researcher, writer, editor]
    #   )
    #   result = workflow.run("Write a blog post about Ruby on Rails performance tips")
    class SequentialWorkflow
      attr_reader :agents, :results

      def initialize(agents:, verbose: true)
        raise ArgumentError, "Need at least one agent" if agents.empty?
        @agents  = agents
        @verbose = verbose
        @results = []
      end

      # @param task [String]  Initial task description
      # @return [String]      Final output from the last agent
      def run(task)
        @results.clear
        current_input = task

        @agents.each_with_index do |agent, idx|
          log_step(idx + 1, agent.name, current_input)

          messages = [{ role: "user", content: current_input }]
          reply    = agent.generate_reply(messages: messages)

          output = reply.to_s.strip
          output = strip_terminate(output)

          @results << { agent: agent.name, input: current_input, output: output }
          log_result(agent.name, output)

          current_input = output
        end

        @results.last[:output]
      end

      def summary
        @results.map do |r|
          "=== #{r[:agent]} ===\nInput:  #{r[:input][0..100]}...\nOutput: #{r[:output][0..200]}..."
        end.join("\n\n")
      end

      private

      def log_step(step, name, input)
        return unless @verbose
        RubyAutoGen.logger.info("\n[Step #{step}] #{name}")
        RubyAutoGen.logger.info("  Input: #{input[0..120]}#{input.length > 120 ? '...' : ''}")
      end

      def log_result(name, output)
        return unless @verbose
        RubyAutoGen.logger.info("  Output from #{name}: #{output[0..120]}#{output.length > 120 ? '...' : ''}")
      end

      def strip_terminate(text)
        text.gsub(/\bTERMINATE\b/i, "").strip
      end
    end
  end
end
