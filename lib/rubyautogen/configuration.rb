# frozen_string_literal: true

module RubyAutoGen
  # Global configuration for the RubyAutoGen framework.
  #
  # @example
  #   RubyAutoGen.configure do |c|
  #     c.openai_api_key  = "sk-..."
  #     c.default_llm     = :openai
  #     c.default_model   = "gpt-4o"
  #     c.max_rounds      = 20
  #   end
  #
  class Configuration
    # LLM provider API keys
    attr_accessor :openai_api_key
    attr_accessor :gemini_app_key 
    attr_accessor :anthropic_api_key
    attr_accessor :ollama_base_url

    # Default LLM settings
    attr_accessor :default_llm     # :openai | :anthropic | :ollama | :gemini
    attr_accessor :default_model
    attr_accessor :temperature
    attr_accessor :max_tokens

    # Agent defaults
    attr_accessor :max_rounds            # max conversation turns
    attr_accessor :max_consecutive_auto_reply

    # Code execution
    attr_accessor :code_execution_enabled
    attr_accessor :code_execution_timeout

    # Logging
    attr_accessor :logger
    attr_accessor :log_level

    def initialize
      @openai_api_key              = ENV.fetch("OPENAI_API_KEY", nil)
      @gemini_app_key              = ENV.fetch("GEMINI_API_KEY", nil)              
      @anthropic_api_key           = ENV.fetch("ANTHROPIC_API_KEY", nil)
      @ollama_base_url             = ENV.fetch("OLLAMA_BASE_URL", "http://localhost:11434")

      @default_llm                 = :openai
      @default_model               = "gpt-4o"
      @temperature                 = 0.7
      @max_tokens                  = 2048

      @max_rounds                  = 10
      @max_consecutive_auto_reply  = 5

      @code_execution_enabled      = true
      @code_execution_timeout      = 30

      @log_level                   = :info
      @logger                      = build_default_logger
    end

    def validate!
      case @default_llm
      when :openai
        raise ConfigurationError, "openai_api_key is required for :openai LLM" if @openai_api_key.nil?
      when :gemini
        raise ConfigurationError, "gemini_api_key is required for :gemini LLM" if @gemini_api_key.nil?  
      when :anthropic
        raise ConfigurationError, "anthropic_api_key is required for :anthropic LLM" if @anthropic_api_key.nil?
      when :ollama
        raise ConfigurationError, "ollama_base_url is required for :ollama LLM" if @ollama_base_url.nil?
      end
      self
    end

    private

    def build_default_logger
      log = ::Logger.new($stdout)
      log.progname  = "RubyAutoGen"
      log.level     = ::Logger::INFO
      log.formatter = proc do |severity, datetime, progname, msg|
        "[#{datetime.strftime('%H:%M:%S')}] #{severity.ljust(5)} [#{progname}] #{msg}\n"
      end
      log
    end
  end
end
