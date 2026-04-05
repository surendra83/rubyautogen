# frozen_string_literal: true

require "spec_helper"

RSpec.describe RubyAutoGen::Tools::Calculator do
  subject(:tool) { described_class.new }

  it "has a name and description" do
    expect(tool.name).to eq("calculator")
    expect(tool.description).not_to be_empty
  end

  it "evaluates basic arithmetic" do
    expect(tool.call(expression: "2 + 3")).to eq("5")
    expect(tool.call(expression: "10 * 4")).to eq("40")
    expect(tool.call(expression: "100 / 4")).to eq("25")
  end

  it "evaluates float expressions" do
    expect(tool.call(expression: "1.5 + 2.5")).to eq("4.0")
  end

  it "handles power operator" do
    expect(tool.call(expression: "2 ** 8")).to eq("256")
  end

  it "raises on unsafe expressions" do
    expect { tool.call(expression: "system('ls')") }.to raise_error(RubyAutoGen::ToolExecutionError)
  end

  it "returns error string for division by zero" do
    result = tool.call(expression: "1 / 0")
    expect(result).to include("zero")
  end
end

RSpec.describe RubyAutoGen::Tools::Registry do
  subject(:registry) { described_class.new }

  it "registers and retrieves tools" do
    registry.register(RubyAutoGen::Tools::Calculator)
    tool = registry["calculator"]
    expect(tool).to be_a(RubyAutoGen::Tools::Calculator)
  end

  it "raises ToolNotFoundError for unknown tools" do
    expect { registry["nonexistent"] }.to raise_error(RubyAutoGen::ToolNotFoundError)
  end

  it "executes a tool by name" do
    registry.register(RubyAutoGen::Tools::Calculator)
    result = registry.execute("calculator", expression: "7 * 6")
    expect(result).to eq("42")
  end

  it "supports << alias" do
    registry << RubyAutoGen::Tools::Calculator
    expect(registry.size).to eq(1)
  end
end
