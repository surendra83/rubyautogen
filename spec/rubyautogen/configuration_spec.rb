# frozen_string_literal: true

require "spec_helper"

RSpec.describe RubyAutoGen::Configuration do
  subject(:config) { described_class.new }

  it "sets sensible defaults" do
    expect(config.default_llm).to eq(:openai)
    expect(config.default_model).to eq("gpt-4o")
    expect(config.temperature).to eq(0.7)
    expect(config.max_rounds).to eq(10)
    expect(config.code_execution_enabled).to be(true)
  end

  it "reads API keys from ENV" do
    allow(ENV).to receive(:fetch).with("OPENAI_API_KEY", nil).and_return("env-key")
    cfg = described_class.new
    expect(cfg.openai_api_key).to eq("env-key")
  end

  describe "#validate!" do
    it "raises when openai key is missing for :openai llm" do
      config.default_llm    = :openai
      config.openai_api_key = nil
      expect { config.validate! }.to raise_error(RubyAutoGen::ConfigurationError, /openai_api_key/)
    end

    it "raises when anthropic key is missing for :anthropic llm" do
      config.default_llm       = :anthropic
      config.anthropic_api_key = nil
      expect { config.validate! }.to raise_error(RubyAutoGen::ConfigurationError, /anthropic_api_key/)
    end

    it "returns self on success" do
      config.default_llm    = :openai
      config.openai_api_key = "sk-abc"
      expect(config.validate!).to be(config)
    end
  end
end
