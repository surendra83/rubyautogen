# frozen_string_literal: true
# examples/02_agent_with_tools.rb
#
# An AssistantAgent equipped with Calculator + WebSearch tools.
# The LLM automatically decides when to call which tool.
#
# Run:
#   OPENAI_API_KEY=sk-... ruby examples/02_agent_with_tools.rb

require "rubyautogen"

RubyAutoGen.configure do |c|
  c.openai_api_key = ENV.fetch("OPENAI_API_KEY")
  c.default_model  = "gpt-4o"
end

# ---- Build a tool-equipped assistant ------------------------------------

research_assistant = RubyAutoGen::Agents::AssistantAgent.new(
  name:           "ResearchBot",
  system_message: "You are a research assistant. Use the available tools to answer questions accurately.",
  tools:          [
    RubyAutoGen::Tools::Calculator,
    RubyAutoGen::Tools::WebSearch
  ]
)

user = RubyAutoGen::Agents::UserProxyAgent.new(
  name:             "User",
  human_input_mode: :never
)

# ---- Ask a question that requires both tools ----------------------------

user.initiate_chat(
  research_assistant,
  message: "What is the square root of 144, and search for the latest news about Ruby programming language?"
)
