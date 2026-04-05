# frozen_string_literal: true
# examples/03_group_chat.rb
#
# Three agents collaborate in a group chat:
#   - Planner  → breaks down the task
#   - Coder    → writes the implementation
#   - Reviewer → reviews and suggests improvements
#
# Run:
#   OPENAI_API_KEY=sk-... ruby examples/03_group_chat.rb

require "rubyautogen"

RubyAutoGen.configure do |c|
  c.openai_api_key = ENV.fetch("OPENAI_API_KEY")
  c.default_model  = "gpt-4o"
  c.max_rounds     = 9
end

# ---- Define agents -------------------------------------------------------

planner = RubyAutoGen::Agents::AssistantAgent.new(
  name:           "Planner",
  description:    "Breaks down tasks into clear steps and delegates to the team.",
  system_message: <<~SYS
    You are a software architect. When given a task:
    1. Analyze it and produce a concise implementation plan (bullet points).
    2. Clearly state what the Coder should implement.
    Do NOT write code yourself. End your message with TERMINATE once the plan is accepted.
  SYS
)

coder = RubyAutoGen::Agents::AssistantAgent.new(
  name:           "Coder",
  description:    "Implements Ruby code based on the plan.",
  system_message: <<~SYS
    You are an expert Ruby developer.
    Read the plan from the Planner and write clean, idiomatic Ruby code.
    Wrap code in ```ruby blocks. After writing the code say "Ready for review."
  SYS
)

reviewer = RubyAutoGen::Agents::AssistantAgent.new(
  name:           "Reviewer",
  description:    "Reviews code quality, correctness, and suggests improvements.",
  system_message: <<~SYS
    You are a senior Ruby engineer who does code reviews.
    Review the code written by the Coder:
    - Check for correctness, edge cases, and Ruby best practices.
    - Suggest concrete improvements if needed.
    - If the code looks good, say "LGTM!" and end with TERMINATE.
  SYS
)

# ---- Set up group chat ---------------------------------------------------

group_chat = RubyAutoGen::Teams::GroupChat.new(
  agents:            [planner, coder, reviewer],
  speaker_selection: :round_robin  # planner → coder → reviewer → repeat
)

manager = RubyAutoGen::Agents::GroupChatManager.new(
  group_chat: group_chat
)

# ---- Kick off the conversation -------------------------------------------

manager.run(
  message: "Build a Ruby class called `PriorityQueue` that supports push(item, priority) and pop (returns highest priority item).",
  sender:  planner,
  max_rounds: 9
)

# ---- Print full transcript -----------------------------------------------

puts "\n#{'=' * 60}"
puts "FULL TRANSCRIPT"
puts "=" * 60
puts group_chat.summary
