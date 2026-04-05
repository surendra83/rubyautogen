# frozen_string_literal: true

module RubyAutoGen
  module LLM
    # Adapter for Anthropic Messages API (Claude 3, Claude 2, etc.)
    class Anthropic < Base
      API_URL       = "https://api.anthropic.com"
      API_VERSION   = "2023-06-01"
      DEFAULT_MODEL = "claude-3-5-sonnet-20241022"

      def initialize(api_key: nil, **kwargs)
        kwargs[:model] ||= DEFAULT_MODEL
        super(**kwargs)
        @api_key = api_key || RubyAutoGen.configuration.anthropic_api_key
        raise ConfigurationError, "Anthropic API key is required" if @api_key.nil?
      end

      def supports_tools?
        true
      end

      # @param messages [Array<Hash>]  [{role: "user", content: "..."}]
      # @param system   [String]       Optional system prompt
      # @param tools    [Array<Hash>]  Anthropic tool definitions
      # @return [String | Hash]
      def chat(messages:, tools: [], system: nil, **kwargs)
        conn    = build_connection(API_URL)
        payload = build_payload(messages, tools, system, **kwargs)

        log "Sending #{messages.size} messages to #{@model}"
        response = conn.post("/v1/messages", payload) do |req|
          req.headers["x-api-key"]         = @api_key
          req.headers["anthropic-version"]  = API_VERSION
        end
        handle_response_error(response)

        parse_response(response.body)
      end

      private

      def build_payload(messages, tools, system, **kwargs)
        # Anthropic requires alternating user/assistant turns
        clean_msgs = normalize_messages(messages)

        payload = {
          model:      @model,
          max_tokens: @max_tokens,
          messages:   clean_msgs
        }.merge(kwargs)

        payload[:system] = system if system
        payload[:tools]  = tools  if tools.any?
        payload
      end

      # Anthropic doesn't allow system role in messages array
      def normalize_messages(messages)
        messages.reject { |m| m[:role] == "system" || m["role"] == "system" }
                .map    { |m| { role: m[:role] || m["role"], content: m[:content] || m["content"] } }
      end

      def parse_response(body)
        content = body["content"] || []

        tool_uses = content.select { |b| b["type"] == "tool_use" }
        if tool_uses.any?
          {
            type:       :tool_call,
            tool_calls: tool_uses.map do |tu|
              { id: tu["id"], name: tu["name"], arguments: tu["input"] || {} }
            end
          }
        else
          text_blocks = content.select { |b| b["type"] == "text" }
          text_blocks.map { |b| b["text"] }.join("\n").strip
        end
      end
    end
  end
end
