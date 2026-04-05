# frozen_string_literal: true

require "uri"
require "net/http"

module RubyAutoGen
  module Tools
    # Web search tool using DuckDuckGo Instant Answer API (no key needed).
    class WebSearch < Base
      tool_name        "web_search"
      tool_description "Search the web using DuckDuckGo. Returns a summary of the top result."

      parameter :query,
                type:        "string",
                description: "Search query",
                required:    true

      parameter :max_results,
                type:        "integer",
                description: "Max number of results (default 3)",
                required:    false

      DDG_API = "https://api.duckduckgo.com/"

      def execute(query:, max_results: 3)
        uri = URI(DDG_API)
        uri.query = URI.encode_www_form(q: query, format: "json", no_html: 1, skip_disambig: 1)

        response = Net::HTTP.get_response(uri)
        raise ToolExecutionError, "HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

        data = JSON.parse(response.body)
        build_result(data, max_results)
      rescue JSON::ParserError => e
        raise ToolExecutionError, "Failed to parse search results: #{e.message}"
      end

      private

      def build_result(data, max_results)
        lines = []

        if data["AbstractText"] && !data["AbstractText"].empty?
          lines << "**Summary:** #{data['AbstractText']}"
          lines << "Source: #{data['AbstractURL']}" if data["AbstractURL"]
        end

        topics = (data["RelatedTopics"] || []).first(max_results)
        topics.each do |t|
          next unless t["Text"]
          lines << "\n- #{t['Text']}"
          lines << "  #{t['FirstURL']}" if t["FirstURL"]
        end

        lines.empty? ? "No results found for: #{data['QueryURL']}" : lines.join("\n")
      end
    end
  end
end
