# frozen_string_literal: true

require "open3"
require "tempfile"

module RubyAutoGen
  module Tools
    # Executes code snippets in a sandboxed subprocess.
    # Supports Ruby, Python, and Bash.
    class CodeExecutor < Base
      tool_name        "code_executor"
      tool_description "Execute a code snippet and return stdout/stderr. Supports ruby, python3, bash."

      parameter :language,
                type:        "string",
                description: "Programming language: ruby | python | bash",
                required:    true,
                enum:        %w[ruby python python3 bash sh]

      parameter :code,
                type:        "string",
                description: "Source code to execute",
                required:    true

      LANG_COMMANDS = {
        "ruby"    => "ruby",
        "python"  => "python3",
        "python3" => "python3",
        "bash"    => "bash",
        "sh"      => "sh"
      }.freeze

      def execute(language:, code:)
        raise CodeExecutionError, "Code execution is disabled" unless RubyAutoGen.configuration.code_execution_enabled

        cmd = LANG_COMMANDS[language.downcase]
        raise ToolExecutionError, "Unsupported language: #{language}" unless cmd

        run_in_tempfile(cmd, code, extension_for(language))
      end

      private

      def run_in_tempfile(cmd, code, ext)
        timeout = RubyAutoGen.configuration.code_execution_timeout

        Tempfile.create(["rubyautogen_exec", ext]) do |f|
          f.write(code)
          f.flush

          stdout, stderr, status = Open3.capture3(
            cmd, f.path,
            timeout: timeout
          )

          result = []
          result << "Exit code: #{status.exitstatus}"
          result << "STDOUT:\n#{stdout}" unless stdout.strip.empty?
          result << "STDERR:\n#{stderr}" unless stderr.strip.empty?
          result.join("\n")
        end
      rescue Errno::ENOENT => e
        raise ToolExecutionError, "Command not found: #{e.message}"
      end

      def extension_for(lang)
        { "ruby" => ".rb", "python" => ".py", "python3" => ".py",
          "bash" => ".sh", "sh" => ".sh" }.fetch(lang.downcase, ".txt")
      end
    end
  end
end
