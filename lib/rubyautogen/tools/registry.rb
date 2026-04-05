# frozen_string_literal: true

module RubyAutoGen
  module Tools
    # Central registry for tools.  Agents look up tools here.
    class Registry
      def initialize
        @tools = {}
      end

      # Register a tool instance or class
      def register(tool)
        instance = tool.is_a?(Class) ? tool.new : tool
        @tools[instance.name] = instance
        RubyAutoGen.logger.debug("Registered tool: #{instance.name}")
        self
      end

      alias_method :<<, :register

      def [](name)
        @tools[name.to_s] || raise(ToolNotFoundError, "Tool '#{name}' not found")
      end

      def all
        @tools.values
      end

      def names
        @tools.keys
      end

      def empty?
        @tools.empty?
      end

      def size
        @tools.size
      end

      # Build the tool definitions array suitable for the given LLM format
      def to_llm_tools(format: :openai)
        all.map do |tool|
          case format
          when :openai     then tool.class.to_openai_tool
          when :anthropic  then tool.class.to_anthropic_tool
          else raise ArgumentError, "Unknown format: #{format}"
          end
        end
      end

      # Execute a tool by name with given arguments
      def execute(name, **kwargs)
        self[name].call(**kwargs)
      end
    end
  end
end
