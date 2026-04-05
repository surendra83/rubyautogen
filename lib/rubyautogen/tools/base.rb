# frozen_string_literal: true

module RubyAutoGen
  module Tools
    # Base class for all tools/functions that agents can call.
    #
    # @example Defining a custom tool
    #   class MyTool < RubyAutoGen::Tools::Base
    #     tool_name        "my_tool"
    #     tool_description "Does something useful"
    #
    #     parameter :query, type: "string", description: "Input query", required: true
    #
    #     def execute(query:)
    #       "Result for: #{query}"
    #     end
    #   end
    #
    class Base
      class << self
        attr_reader :_tool_name, :_tool_description, :_parameters

        def tool_name(name = nil)
          name ? @_tool_name = name.to_s : @_tool_name
        end

        def tool_description(desc = nil)
          desc ? @_tool_description = desc : @_tool_description
        end

        def parameter(name, type: "string", description: "", required: false, enum: nil)
          @_parameters ||= {}
          param = { type: type, description: description }
          param[:enum] = enum if enum
          @_parameters[name.to_s] = { schema: param, required: required }
        end

        # Build OpenAI-compatible function definition
        def to_openai_tool
          props    = {}
          required = []

          (_parameters || {}).each do |name, cfg|
            props[name] = cfg[:schema]
            required << name if cfg[:required]
          end

          {
            type: "function",
            function: {
              name:        _tool_name,
              description: _tool_description,
              parameters:  {
                type:       "object",
                properties: props,
                required:   required
              }
            }
          }
        end

        # Build Anthropic-compatible tool definition
        def to_anthropic_tool
          props    = {}
          required = []

          (_parameters || {}).each do |name, cfg|
            props[name] = cfg[:schema]
            required << name if cfg[:required]
          end

          {
            name:         _tool_name,
            description:  _tool_description,
            input_schema: {
              type:       "object",
              properties: props,
              required:   required
            }
          }
        end
      end

      # Execute the tool with the given keyword arguments.
      # Override this in subclasses.
      def execute(**kwargs)
        raise NotImplementedError, "#{self.class}#execute must be implemented"
      end

      # Convenience: call execute and wrap errors
      def call(**kwargs)
        execute(**kwargs)
      rescue => e
        raise ToolExecutionError, "#{self.class.tool_name} failed: #{e.message}"
      end

      def name
        self.class._tool_name
      end

      def description
        self.class._tool_description
      end
    end
  end
end
