# frozen_string_literal: true

module RubyAutoGen
  module LLM
    # Adapter for Google Gemini API (supports gemini-3.1-pro-preview and similar models)
    class Gemini < Base
      API_URL = "https://generativelanguage.googleapis.com"
      DEFAULT_MODEL = "gemini-3.1-pro-preview"

      def initialize(api_key: nil, **kwargs)
        kwargs[:model] ||= DEFAULT_MODEL
        super(**kwargs)

        @api_key = api_key || RubyAutoGen.configuration.gemini_api_key
        raise ConfigurationError, "Gemini API key is required" if @api_key.nil?
      end

      def supports_tools?
        true
      end

      # @param messages [Array<Hash>] e.g. [{role: "user", content: "..."}]
      # @param system [String] optional system instruction
      # @param tools [Array<Hash>] array of function declarations in Gemini format
      def chat(messages:, tools: [], system: nil, **kwargs)
        conn = build_connection(API_URL)

        payload = build_payload(messages, tools, system, **kwargs)

        log "Sending #{messages.size} messages to #{@model}"

        response = conn.post("/v1beta/models/#{@model}:generateContent?key=#{@api_key}") do |req|
          req.headers["Content-Type"] = "application/json"
          req.body = payload.to_json
        end

        handle_response_error(response)
        parse_response(response.body)
      end

      private

      def build_payload(messages, tools, system, **kwargs)
        contents = normalize_messages(messages)

        payload = { contents: contents }

        # System instruction (Gemini uses systemInstruction as a Content object)
        if system
          payload[:systemInstruction] = {
            parts: [{ text: system }]
          }
        end

        # Tools / Function calling
        if tools.any?
          payload[:tools] = [
            {
              functionDeclarations: tools
            }
          ]
        end

        payload.merge!(kwargs)
        payload
      end

      # Convert standard messages to Gemini format
      def normalize_messages(messages)
        messages.map do |m|
          role = case (m[:role] || m["role"]).to_s.downcase
                 when "assistant", "model"
                   "model"
                 else
                   "user"
                 end

          {
            role: role,
            parts: [
              { text: (m[:content] || m["content"]).to_s }
            ]
          }
        end
      end

      def parse_response(body)
        data = JSON.parse(body) rescue {}

        candidates = data["candidates"] || []
        return "" if candidates.empty?

        content = candidates.first["content"] || {}
        parts = content["parts"] || []

        # Check for tool calls (functionCall)
        tool_calls = parts.select { |p| p["functionCall"] }

        if tool_calls.any?
          {
            type: :tool_call,
            tool_calls: tool_calls.map do |tc|
              fc = tc["functionCall"]
              {
                id: SecureRandom.uuid,
                name: fc["name"],
                arguments: fc["args"] || {}
              }
            end
          }
        else
          # Regular text response
          parts.map { |p| p["text"] }.compact.join("\n").strip
        end
      end

      # Optional: basic error handling (you can expand this)
      def handle_response_error(response)
        return if response.success?

        error_body = JSON.parse(response.body) rescue { "error" => response.body }
        error_msg = error_body.dig("error", "message") || response.body

        raise "Gemini API Error (#{response.status}): #{error_msg}"
      end
    end
  end
end