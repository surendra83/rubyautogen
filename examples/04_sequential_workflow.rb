# frozen_string_literal: true
# examples/04_sequential_workflow.rb
#
# A three-stage pipeline where each agent transforms the output
# of the previous one:
#
#   Researcher → Writer → Editor
#
# Run:
#   OPENAI_API_KEY=sk-... ruby examples/04_sequential_workflow.rb

require "rubyautogen"

RubyAutoGen.configure do |c|
  c.openai_api_key = ENV.fetch("OPENAI_API_KEY")
  c.default_model  = "gpt-4o"
end

# ---- Define pipeline stages ----------------------------------------------

researcher = RubyAutoGen::Agents::AssistantAgent.new(
  name:           "Researcher",
  system_message: <<~SYS
    You are a technical researcher.
    Given a topic, return 5 concise bullet points of key facts.
    Be factual and precise. No fluff.
  SYS
)

writer = RubyAutoGen::Agents::AssistantAgent.new(
  name:           "Writer",
  system_message: <<~SYS
    You are a technical blog writer.
    Given a set of bullet points, turn them into a well-structured, engaging blog post
    with an intro, 3-4 paragraphs, and a conclusion. Use Markdown formatting.
  SYS
)

editor = RubyAutoGen::Agents::AssistantAgent.new(
  name:           "Editor",
  system_message: <<~SYS
    You are a professional editor.
    Polish the given blog post:
    - Fix grammar, flow, and clarity.
    - Improve the title if needed.
    - Keep technical accuracy.
    Return the final, publication-ready post.
  SYS
)

# ---- Run the pipeline ----------------------------------------------------

workflow = RubyAutoGen::Teams::SequentialWorkflow.new(
  agents:  [researcher, writer, editor],
  verbose: true
)

final_post = workflow.run("The benefits of using Ruby for scripting and automation")

puts "\n#{'=' * 60}"
puts "FINAL PUBLISHED POST"
puts "=" * 60
puts final_post

puts "\n#{'=' * 60}"
puts "PIPELINE SUMMARY"
puts "=" * 60
puts workflow.summary
