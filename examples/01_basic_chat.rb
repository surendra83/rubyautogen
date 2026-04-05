# frozen_string_literal: true
# examples/01_basic_chat.rb
#
# Simplest possible example: one AssistantAgent + one UserProxyAgent.
# The assistant solves a coding task; the user proxy runs the code.
#
# Run:
#   OPENAI_API_KEY=sk-... ruby examples/01_basic_chat.rb

require "rubyautogen"

RubyAutoGen.configure do |c|
  c.openai_api_key = ENV.fetch("OPENAI_API_KEY")
  c.default_model  = "gpt-4o"
  c.max_rounds     = 6
end

# ---- Define agents -------------------------------------------------------

assistant = RubyAutoGen::Agents::AssistantAgent.new(
  name:           "Coder",
  system_message: <<~SYS
    You are an expert Ruby developer.
    When asked to write code, produce a clean, working Ruby snippet inside a ```ruby block.
    After the code is executed successfully, end with TERMINATE.
  SYS
)

user = RubyAutoGen::Agents::UserProxyAgent.new(
  name:                   "TaskRunner",
  human_input_mode:       :never,
  code_execution_enabled: true
)

# ---- Run the conversation ------------------------------------------------

user.initiate_chat(
  assistant,
  message: "Write a Ruby method that returns the first N Fibonacci numbers, then call it with N=10 and print the result."
)
