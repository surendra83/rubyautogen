# frozen_string_literal: true

require "spec_helper"

RSpec.describe RubyAutoGen::Memory::InMemory do
  subject(:memory) { described_class.new }

  it "stores and retrieves messages" do
    memory.add(role: "user", content: "Hello")
    memory.add(role: "assistant", content: "Hi there!")
    expect(memory.size).to eq(2)
    expect(memory.messages.first[:content]).to eq("Hello")
  end

  it "clears messages" do
    memory.add(role: "user", content: "Hello")
    memory.clear
    expect(memory.size).to eq(0)
  end

  it "returns LLM-formatted messages" do
    memory.add(role: "user", content: "Hello")
    msgs = memory.to_llm_messages
    expect(msgs).to eq([{ role: "user", content: "Hello" }])
  end
end

RSpec.describe RubyAutoGen::Memory::ConversationBuffer do
  subject(:memory) { described_class.new(max_messages: 3) }

  it "keeps only the last N conversation messages" do
    5.times { |i| memory.add(role: "user", content: "Message #{i}") }
    conv_msgs = memory.messages.reject { |m| m[:role] == "system" }
    expect(conv_msgs.size).to eq(3)
    expect(conv_msgs.last[:content]).to eq("Message 4")
  end

  it "always retains system messages" do
    memory.add(role: "system", content: "You are helpful")
    5.times { |i| memory.add(role: "user", content: "Message #{i}") }
    system_msgs = memory.messages.select { |m| m[:role] == "system" }
    expect(system_msgs.size).to eq(1)
  end
end
