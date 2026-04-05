# frozen_string_literal: true

module RubyAutoGen
  # Base error class for all RubyAutoGen errors
  class Error < StandardError; end

  # Raised when configuration is invalid
  class ConfigurationError < Error; end

  # Raised for LLM API failures
  class LLMError < Error
    attr_reader :status_code, :response_body

    def initialize(msg = nil, status_code: nil, response_body: nil)
      super(msg)
      @status_code   = status_code
      @response_body = response_body
    end
  end

  # Raised when an LLM rate limit is hit
  class RateLimitError < LLMError; end

  # Raised when a tool is not found
  class ToolNotFoundError < Error; end

  # Raised when tool execution fails
  class ToolExecutionError < Error; end

  # Raised when code execution is disabled or fails
  class CodeExecutionError < Error; end

  # Raised when the maximum number of rounds is exceeded
  class MaxRoundsExceededError < Error; end

  # Raised when agent validation fails
  class AgentError < Error; end

  # Raised when a group chat has invalid configuration
  class GroupChatError < Error; end
end
