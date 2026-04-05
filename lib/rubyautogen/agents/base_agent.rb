# frozen_string_literal: true

module RubyAutoGen
  module Agents
    # Abstract base class for all agents.
    # Every agent has a name, an LLM, memory, and a tool registry.
    class BaseAgent
      attr_reader   :name, :llm, :memory, :tools
      attr_accessor :system_message, :description

      # @param name           [String]        Unique agent identifier
      # @param llm            [LLM::Base]     LLM adapter instance (or nil → use default)
      # @param system_message [String]        System prompt for this agent
      # @param description    [String]        Human-readable description of the agent's role
      # @param memory         [Memory::Base]  Memory backend
      # @param tools          [Array]         Tool classes or instances
      def initialize(
        name:,
        llm:            nil,
        system_message: nil,
        description:    nil,
        memory:         nil,
        tools:          []
      )
        @name           = name
        @llm            = llm || build_default_llm
        @system_message = system_message
        @description    = description || "An AI agent named #{name}"
        @memory         = memory || Memory::ConversationBuffer.new
        @tools          = Tools::Registry.new
        @callbacks      = Hash.new { |h, k| h[k] = [] }

        Array(tools).each { |t| @tools.register(t) }

        seed_system_message if @system_message
      end

      # -----------------------------------------------------------------------
      # Core interface
      # -----------------------------------------------------------------------

      # Generate a reply to the given messages.
      # @param messages [Array<Hash>]  Full conversation so far
      # @return [String]
      def generate_reply(messages:)
        raise NotImplementedError, "#{self.class}#generate_reply must be implemented"
      end

      # Receive a message and store it in memory.
      def receive(message:, sender:)
        log "Received message from #{sender.name}"
        memory.add(role: "user", content: format_message(message, sender))
        run_callbacks(:on_message_received, message: message, sender: sender)
      end

      # Send a message to another agent.
      def send_message(message, recipient:)
        log "Sending message to #{recipient.name}"
        run_callbacks(:on_message_sent, message: message, recipient: recipient)
        recipient.receive(message: message, sender: self)
      end

      # -----------------------------------------------------------------------
      # Tool management
      # -----------------------------------------------------------------------

      def register_tool(tool)
        @tools.register(tool)
        self
      end

      def has_tools?
        !@tools.empty?
      end

      # -----------------------------------------------------------------------
      # Callbacks
      # -----------------------------------------------------------------------

      def on(event, &block)
        @callbacks[event] << block
        self
      end

      # -----------------------------------------------------------------------
      # Utilities
      # -----------------------------------------------------------------------

      def reset!
        @memory.clear
        seed_system_message if @system_message
        self
      end

      def to_s
        "#<#{self.class.name} name=#{@name}>"
      end

      def inspect
        to_s
      end

      protected

      def log(msg)
        RubyAutoGen.logger.debug("[#{name}] #{msg}")
      end

      def run_callbacks(event, **payload)
        @callbacks[event].each { |cb| cb.call(**payload) }
      end

      def format_message(message, sender)
        "[#{sender.name}]: #{message}"
      end

      def seed_system_message
        # Clear existing system messages first, then re-add
        @memory.instance_variable_get(:@system_msgs)&.clear
        @memory.add(role: "system", content: @system_message)
      end

      def build_default_llm
        cfg = RubyAutoGen.configuration
        case cfg.default_llm
        when :openai    then LLM::OpenAI.new
        when :gemini    then LLM::Gemini.new  
        when :anthropic then LLM::Anthropic.new
        when :ollama    then LLM::Ollama.new
        else
          raise ConfigurationError, "Unknown default_llm: #{cfg.default_llm}"
        end
      rescue ConfigurationError
        nil # Allow agents to be created without an API key during testing
      end
    end
  end
end
