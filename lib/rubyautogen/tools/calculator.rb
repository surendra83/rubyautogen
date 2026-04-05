# frozen_string_literal: true

module RubyAutoGen
  module Tools
    # A simple calculator tool that safely evaluates math expressions.
    class Calculator < Base
      tool_name        "calculator"
      tool_description "Evaluate a mathematical expression. Supports +, -, *, /, **, sqrt, etc."

      parameter :expression,
                type:        "string",
                description: "Math expression to evaluate, e.g. '2 + 3 * 4' or 'Math.sqrt(16)'",
                required:    true

      SAFE_METHODS = %w[sqrt cbrt log log2 log10 sin cos tan abs ceil floor round].freeze

      def execute(expression:)
        # Whitelist: only digits, operators, parens, dots, spaces, and Math methods
        safe_expr = expression.gsub(/Math\.(\w+)/) do |match|
          method = Regexp.last_match(1)
          SAFE_METHODS.include?(method) ? match : raise(ToolExecutionError, "Unsafe Math method: #{method}")
        end

        unless safe_expr.match?(/\A[\d\s\+\-\*\/\.\(\)\*\*Math\.a-z]+\z/i)
          raise ToolExecutionError, "Unsafe expression: #{expression}"
        end

        result = eval(safe_expr) # rubocop:disable Security/Eval
        result.to_s
      rescue ZeroDivisionError
        "Error: division by zero"
      rescue => e
        raise ToolExecutionError, "Calculation error: #{e.message}"
      end
    end
  end
end
