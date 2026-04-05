# frozen_string_literal: true

module RubyAutoGen
  module Teams
    # RoundRobinWorkflow passes a shared task through agents in rotation
    # until a termination signal is received or max_rounds is hit.
    #
    # @example
    #   critic  = RubyAutoGen::Agents::AssistantAgent.new(name: "Critic")
    #   refiner = RubyAutoGen::Agents::AssistantAgent.new(name: "Refiner")
    #
    #   workflow = RubyAutoGen::Teams::RoundRobinWorkflow.new(
    #     agents: [critic, refiner],
    #     max_rounds: 4
    #   )
    #   result = workflow.run("Improve this code: def fib(n); n < 2 ? n : fib(n-1)+fib(n-2); end")
    class RoundRobinWorkflow
      attr_reader :agents, :history

      def initialize(agents:, max_rounds: nil, verbose: true)
        raise ArgumentError, "Need at least one agent" if agents.empty?
        @agents     = agents
        @max_rounds = max_rounds || RubyAutoGen.configuration.max_rounds
        @verbose    = verbose
        @history    = []
      end

      # @param task [String]
      # @return [String]  The final message in the conversation
      def run(task)
        @history.clear
        @history << { role: "user", name: "Human", content: task }

        @max_rounds.times do |round|
          agent  = @agents[round % @agents.size]
          reply  = agent.generate_reply(messages: @history)
          text   = reply.to_s.strip

          log(agent.name, text) if @verbose

          if text.upcase.include?("TERMINATE")
            @history << { role: "assistant", name: agent.name, content: text.gsub(/\bTERMINATE\b/i, "").strip }
            break
          end

          @history << { role: "assistant", name: agent.name, content: text }
        end

        @history.last[:content]
      end

      def transcript
        @history.map { |m| "[#{m[:name]}]: #{m[:content]}" }.join("\n\n")
      end

      private

      def log(name, content)
        RubyAutoGen.logger.info("\n[#{name}]:\n#{content}\n")
      end
    end
  end
end
