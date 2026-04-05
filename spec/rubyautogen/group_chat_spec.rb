# frozen_string_literal: true

require "spec_helper"

RSpec.describe RubyAutoGen::Teams::GroupChat do
  let(:agent1) { RubyAutoGen::Agents::AssistantAgent.new(name: "Alice", llm: nil) }
  let(:agent2) { RubyAutoGen::Agents::AssistantAgent.new(name: "Bob",   llm: nil) }

  subject(:chat) { described_class.new(agents: [agent1, agent2]) }

  it "requires at least 2 agents" do
    expect { described_class.new(agents: [agent1]) }
      .to raise_error(RubyAutoGen::GroupChatError)
  end

  it "returns agents in round-robin order" do
    expect(chat.next_agent(0)).to eq(agent1)
    expect(chat.next_agent(1)).to eq(agent2)
    expect(chat.next_agent(2)).to eq(agent1)
  end

  it "adds and retrieves messages" do
    chat.add_message(role: "user", name: "Human", content: "Hello")
    expect(chat.messages.size).to eq(1)
    expect(chat.messages.first[:content]).to eq("Hello")
  end

  it "finds agents by name (case-insensitive)" do
    expect(chat.find_agent("alice")).to eq(agent1)
    expect(chat.find_agent("BOB")).to eq(agent2)
    expect(chat.find_agent("unknown")).to be_nil
  end

  it "resets messages on reset!" do
    chat.add_message(role: "user", name: "H", content: "hi")
    chat.reset!
    expect(chat.messages).to be_empty
  end
end
