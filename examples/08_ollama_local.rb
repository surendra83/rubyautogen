# frozen_string_literal: true
# examples/08_ollama_local.rb
#
# Use a local LLM via Ollama — no API key needed!
# Make sure Ollama is running: `ollama serve`
# And you have a model: `ollama pull llama3`
#
# Run:
#   ruby examples/08_ollama_local.rb

require "rubyautogen"

RubyAutoGen.configure do |c|
  c.default_llm    = :ollama
  c.default_model  = "llama3"  # or mistral, gemma, etc.
  c.ollama_base_url = "http://localhost:11434"
  c.max_rounds     = 4
end

assistant = RubyAutoGen::Agents::AssistantAgent.new(
  name:           "LocalBot",
  system_message: "You are a helpful assistant running locally. Be concise."
)

user = RubyAutoGen::Agents::UserProxyAgent.new(
  name:             "User",
  human_input_mode: :never
)

user.initiate_chat(
  assistant,
  message: "What are 3 advantages of the Ruby programming language?"
)
