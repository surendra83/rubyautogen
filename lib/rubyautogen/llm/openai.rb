# frozen_string_literal: true

module RubyAutoGen
  module LLM
    # Adapter for OpenAI Chat Completions API (GPT-4o, GPT-4, GPT-3.5, etc.)
    class OpenAI < Base
      API_URL = "https://api.openai.com"

      def initialize(api_key: nil, **kwargs)
        super(**kwargs)
        @api_key = api_key || RubyAutoGen.configuration.openai_api_key
        raise ConfigurationError, "OpenAI API key is required" if @api_key.nil?
      end

      def supports_tools?
        true
      end

      # @param messages [Array<Hash>]  [{role: "user", content: "..."}]
      # @param tools    [Array<Hash>]  OpenAI function definitions
      # @return [String | Hash]  assistant text, or tool_call hash
      def chat(messages:, tools: [], **kwargs)
        conn    = build_connection(API_URL, api_key: @api_key)
        payload = build_payload(messages, tools, **kwargs)

        log "Sending #{messages.size} messages to #{@model}"
        response = conn.post("/v1/chat/completions", payload)
        handle_response_error(response)

        parse_response(response.body)
      end

      private

      def build_payload(messages, tools, **kwargs)
        payload = {
          model:       @model,
          messages:    messages,
          temperature: @temperature,
          max_tokens:  @max_tokens
        }.merge(kwargs)

        payload[:tools] = tools if tools.any?
        payload
      end

      def parse_response(body)
        choice  = body.dig("choices", 0, "message")
        return nil unless choice

        # If a tool call was requested, return structured data
        if (tool_calls = choice["tool_calls"])
          {
            type:       :tool_call,
            tool_calls: tool_calls.map do |tc|
              {
                id:        tc["id"],
                name:      tc.dig("function", "name"),
                arguments: JSON.parse(tc.dig("function", "arguments") || "{}")
              }
            end
          }
        else
          choice["content"].to_s.strip
        end
      end
    end
  end
end
