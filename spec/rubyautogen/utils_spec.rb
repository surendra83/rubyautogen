# frozen_string_literal: true

require "spec_helper"

RSpec.describe RubyAutoGen::Utils::CodeExtractor do
  describe ".extract" do
    it "extracts a ruby code block" do
      text = "Here is code:\n```ruby\nputs 'hello'\n```\nDone."
      result = described_class.extract(text)
      expect(result[:language]).to eq("ruby")
      expect(result[:code]).to eq("puts 'hello'")
    end

    it "extracts a python code block" do
      text = "```python\nprint('hello')\n```"
      result = described_class.extract(text)
      expect(result[:language]).to eq("python")
    end

    it "defaults to ruby when no language specified" do
      text = "```\nputs 42\n```"
      result = described_class.extract(text)
      expect(result[:language]).to eq("ruby")
    end

    it "returns nil when no code block found" do
      expect(described_class.extract("No code here")).to be_nil
    end
  end

  describe ".extract_all" do
    it "extracts multiple code blocks" do
      text = "```ruby\nputs 1\n```\nand\n```python\nprint(2)\n```"
      results = described_class.extract_all(text)
      expect(results.size).to eq(2)
      expect(results.map { |r| r[:language] }).to contain_exactly("ruby", "python")
    end
  end

  describe ".has_code?" do
    it "returns true when code block present" do
      expect(described_class.has_code?("```ruby\nputs 1\n```")).to be(true)
    end

    it "returns false when no code block" do
      expect(described_class.has_code?("plain text")).to be(false)
    end
  end
end
