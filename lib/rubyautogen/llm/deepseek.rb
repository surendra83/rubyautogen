# frozen_string_literal: true

module RubyAutoGen
  module LLM
    # Adapter for DeepSeek (OpenAI-compatible API)
    class DeepSeek < Base
      API_URL       = "https://api.deepseek.com"
      DEFAULT_MODEL = "deepseek-chat"

      def initialize(api_key: nil, **kwargs)
        kwargs[:model] ||= DEFAULT_MODEL
        super(**kwargs)
        @api_key = api_key || RubyAutoGen.configuration.deepseek_api_key
        raise ConfigurationError, "DeepSeek API key is required" if @api_key.nil?
      end

      def supports_tools?
        true
      end

      # @param messages [Array<Hash>]
      # @param tools [Array<Hash>]
      def chat(messages:, tools: [], system: nil, **kwargs)
        conn = build_connection(API_URL)

        payload = build_payload(messages, tools, system, **kwargs)

        log "Sending #{messages.size} messages to #{@model}"

        response = conn.post("/v1/chat/completions") do |req|
          req.headers["Authorization"] = "Bearer #{@api_key}"
          req.headers["Content-Type"]  = "application/json"
          req.body = payload
        end

        handle_response_error(response)
        parse_response(response.body)
      end

      private

      def build_payload(messages, tools, system, **kwargs)
        msgs = normalize_messages(messages, system)

        payload = {
          model: @model,
          messages: msgs
        }

        # Tool calling (OpenAI style)
        if tools.any?
          payload[:tools] = tools
          payload[:tool_choice] = "auto"
        end

        payload.merge(kwargs)
      end

      def normalize_messages(messages, system)
        msgs = []

        # Add system message if present
        if system
          msgs << { role: "system", content: system }
        end

        messages.each do |m|
          msgs << {
            role: m[:role] || m["role"],
            content: m[:content] || m["content"]
          }
        end

        msgs
      end

      def parse_response(body)
        choices = body["choices"] || []
        return "" if choices.empty?

        message = choices.first["message"]

        # Tool call handling
        if message["tool_calls"]
          {
            type: :tool_call,
            tool_calls: message["tool_calls"].map do |tc|
              {
                id: tc["id"],
                name: tc["function"]["name"],
                arguments: JSON.parse(tc["function"]["arguments"] || "{}")
              }
            end
          }
        else
          message["content"]
        end
      end

      # Optional: basic error handling (you can expand this)
      def handle_response_error(response)
        return if response.success?
        error_body = JSON.parse(response.body) rescue { "error" => response.body }
        error_msg = error_body.dig("error", "message") || response.body
        raise "DeepSeek API Error (#{response.status}): #{error_msg}"
      end
    end
  end
end