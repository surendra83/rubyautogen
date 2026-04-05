# frozen_string_literal: true

require "logger"
require "json"

require_relative "rubyautogen/version"
require_relative "rubyautogen/configuration"
require_relative "rubyautogen/errors"

# LLM Adapters
require_relative "rubyautogen/llm/base"
require_relative "rubyautogen/llm/openai"
require_relative "rubyautogen/llm/gemini"
require_relative "rubyautogen/llm/anthropic"
require_relative "rubyautogen/llm/ollama"

# Memory
require_relative "rubyautogen/memory/base"
require_relative "rubyautogen/memory/in_memory"
require_relative "rubyautogen/memory/conversation_buffer"

# Tools
require_relative "rubyautogen/tools/base"
require_relative "rubyautogen/tools/registry"
require_relative "rubyautogen/tools/calculator"
require_relative "rubyautogen/tools/web_search"
require_relative "rubyautogen/tools/file_tool"
require_relative "rubyautogen/tools/code_executor"

# Agents
require_relative "rubyautogen/agents/base_agent"
require_relative "rubyautogen/agents/conversable_agent"
require_relative "rubyautogen/agents/assistant_agent"
require_relative "rubyautogen/agents/user_proxy_agent"
require_relative "rubyautogen/agents/group_chat_manager"

# Teams / Workflows
require_relative "rubyautogen/teams/group_chat"
require_relative "rubyautogen/teams/sequential_workflow"
require_relative "rubyautogen/teams/round_robin_workflow"

# Utils
require_relative "rubyautogen/utils/logger"
require_relative "rubyautogen/utils/code_extractor"
require_relative "rubyautogen/utils/message_formatter"

##
# RubyAutoGen — Multi-agent AI framework for Ruby
#
# @example Quick start
#   RubyAutoGen.configure do |c|
#     c.openai_api_key = ENV["OPENAI_API_KEY"]
#     c.default_llm    = :openai
#     c.default_model  = "gpt-4o"
#   end
#
#   assistant = RubyAutoGen::Agents::AssistantAgent.new(name: "Assistant")
#   user      = RubyAutoGen::Agents::UserProxyAgent.new(name: "User", human_input_mode: :never)
#
#   user.initiate_chat(assistant, message: "Write a Ruby method to compute Fibonacci numbers.")
#
module RubyAutoGen
  class << self
    attr_writer :configuration

    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def logger
      configuration.logger
    end

    def reset!
      @configuration = Configuration.new
    end
  end
end
