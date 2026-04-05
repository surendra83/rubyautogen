# frozen_string_literal: true
# examples/07_round_robin.rb
#
# A Critic and a Refiner take turns improving a piece of Ruby code
# in a round-robin loop until the Critic is satisfied.
#
# Run:
#   OPENAI_API_KEY=sk-... ruby examples/07_round_robin.rb

require "rubyautogen"

RubyAutoGen.configure do |c|
  c.openai_api_key = ENV.fetch("OPENAI_API_KEY")
  c.default_model  = "gpt-4o"
end

critic = RubyAutoGen::Agents::AssistantAgent.new(
  name:           "Critic",
  description:    "Reviews code and points out issues",
  system_message: <<~SYS
    You are a Ruby code critic. Review the code and:
    - List concrete issues (performance, style, edge cases).
    - If there are no more issues and the code is good, say "Code approved!" followed by TERMINATE.
    - Otherwise, describe exactly what needs to be fixed.
  SYS
)

refiner = RubyAutoGen::Agents::AssistantAgent.new(
  name:           "Refiner",
  description:    "Improves code based on feedback",
  system_message: <<~SYS
    You are a Ruby code refiner. Based on the critic's feedback:
    - Apply all suggested fixes.
    - Return the improved code in a ```ruby block.
    - Briefly explain what you changed.
  SYS
)

workflow = RubyAutoGen::Teams::RoundRobinWorkflow.new(
  agents:     [critic, refiner],
  max_rounds: 6,
  verbose:    true
)

initial_code = <<~CODE
  def find_duplicates(arr)
    result = []
    arr.each do |item|
      result << item if arr.count(item) > 1 && !result.include?(item)
    end
    result
  end
CODE

puts "Starting code:\n#{initial_code}"
puts "=" * 60

final = workflow.run("Review and improve this Ruby code:\n\n```ruby\n#{initial_code}\n```")

puts "\n#{'=' * 60}"
puts "FINAL RESULT:"
puts final

puts "\n#{'=' * 60}"
puts "FULL TRANSCRIPT:"
puts workflow.transcript
