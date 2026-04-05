# frozen_string_literal: true

require "fileutils"

module RubyAutoGen
  module Tools
    # File read/write tool for agents that need to work with the filesystem.
    class FileTool < Base
      tool_name        "file_tool"
      tool_description "Read or write files on the local filesystem."

      parameter :action,
                type:        "string",
                description: "Action: read | write | append | delete | list",
                required:    true,
                enum:        %w[read write append delete list]

      parameter :path,
                type:        "string",
                description: "File path (relative or absolute)",
                required:    true

      parameter :content,
                type:        "string",
                description: "Content to write (required for write/append)",
                required:    false

      def execute(action:, path:, content: nil)
        case action.to_sym
        when :read   then read_file(path)
        when :write  then write_file(path, content)
        when :append then append_file(path, content)
        when :delete then delete_file(path)
        when :list   then list_dir(path)
        else
          raise ToolExecutionError, "Unknown action: #{action}"
        end
      end

      private

      def read_file(path)
        raise ToolExecutionError, "File not found: #{path}" unless File.exist?(path)
        File.read(path)
      end

      def write_file(path, content)
        raise ToolExecutionError, "Content required for write" if content.nil?
        FileUtils.mkdir_p(File.dirname(path))
        File.write(path, content)
        "Written #{content.length} bytes to #{path}"
      end

      def append_file(path, content)
        raise ToolExecutionError, "Content required for append" if content.nil?
        File.open(path, "a") { |f| f.write(content) }
        "Appended #{content.length} bytes to #{path}"
      end

      def delete_file(path)
        raise ToolExecutionError, "File not found: #{path}" unless File.exist?(path)
        File.delete(path)
        "Deleted #{path}"
      end

      def list_dir(path)
        raise ToolExecutionError, "Directory not found: #{path}" unless Dir.exist?(path)
        entries = Dir.entries(path).reject { |e| e.start_with?(".") }
        entries.join("\n")
      end
    end
  end
end
