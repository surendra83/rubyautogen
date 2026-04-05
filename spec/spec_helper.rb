# frozen_string_literal: true

require "rubyautogen"

RSpec.configure do |config|
  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  config.before(:each) do
    RubyAutoGen.reset!
    RubyAutoGen.configure do |c|
      c.openai_api_key    = "test-key"
      c.anthropic_api_key = "test-key"
      c.gemini_api_key    = "test-key"
      c.default_llm       = :openai
      c.default_model     = "gpt-4o"
      c.log_level         = :fatal  # silence output in tests
    end
  end
end
