# frozen_string_literal: true

require "spec_helper"

RSpec.describe RubyAutoGen::Agents::AssistantAgent do
  let(:mock_llm) do
    instance_double(RubyAutoGen::LLM::OpenAI,
      chat:           "This is the answer. TERMINATE",
      supports_tools?: false
    )
  end

  subject(:agent) do
    described_class.new(name: "TestAssistant", llm: mock_llm)
  end

  it "has the correct name" do
    expect(agent.name).to eq("TestAssistant")
  end

  it "has a default system message" do
    expect(agent.system_message).to include("helpful AI assistant")
  end

  it "generates a reply using the LLM" do
    messages = [{ role: "user", content: "What is 2+2?" }]
    reply = agent.generate_reply(messages: messages)
    expect(reply).to include("answer")
  end

  it "resets memory on reset!" do
    agent.memory.add(role: "user", content: "test")
    agent.reset!
    conv = agent.memory.messages.reject { |m| m[:role] == "system" }
    expect(conv).to be_empty
  end

  it "can register tools" do
    agent.register_tool(RubyAutoGen::Tools::Calculator)
    expect(agent.has_tools?).to be(true)
  end
end

RSpec.describe RubyAutoGen::Agents::UserProxyAgent do
  subject(:user) { described_class.new(name: "TestUser", human_input_mode: :never) }

  it "auto-replies without human input" do
    messages = [{ role: "user", content: "Please respond." }]
    reply = user.generate_reply(messages: messages)
    expect(reply).to be_a(String)
  end

  it "terminates after max_consecutive_auto_reply" do
    user.max_consecutive_auto_reply = 2
    messages = [{ role: "user", content: "Test" }]

    3.times { user.generate_reply(messages: messages) }
    reply = user.generate_reply(messages: messages)
    expect(reply).to include("TERMINATE")
  end
end
