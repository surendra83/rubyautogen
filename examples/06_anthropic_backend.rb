# frozen_string_literal: true
# examples/06_anthropic_backend.rb
#
# Same two-agent chat but using Anthropic Claude as the LLM backend.
#
# Run:
#   ANTHROPIC_API_KEY=sk-ant-... ruby examples/06_anthropic_backend.rb

require "rubyautogen"

RubyAutoGen.configure do |c|
  c.anthropic_api_key = ENV.fetch("ANTHROPIC_API_KEY")
  c.default_llm       = :anthropic
  c.default_model     = "claude-3-5-sonnet-20241022"
  c.max_rounds        = 5
end

assistant = RubyAutoGen::Agents::AssistantAgent.new(
  name: "ClaudeAssistant"
)

user = RubyAutoGen::Agents::UserProxyAgent.new(
  name:             "User",
  human_input_mode: :never
)

user.initiate_chat(
  assistant,
  message: "Explain the difference between Ruby's Proc and Lambda in 3 bullet points, with a code example for each."
)
