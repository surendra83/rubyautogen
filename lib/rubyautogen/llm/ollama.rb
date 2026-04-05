# frozen_string_literal: true

module RubyAutoGen
  module LLM
    # Adapter for Ollama — run local LLMs (Llama 3, Mistral, Gemma, etc.)
    class Ollama < Base
      DEFAULT_MODEL = "llama3"

      def initialize(base_url: nil, **kwargs)
        kwargs[:model] ||= DEFAULT_MODEL
        super(**kwargs)
        @base_url = base_url || RubyAutoGen.configuration.ollama_base_url
      end

      # @param messages [Array<Hash>]
      # @return [String]
      def chat(messages:, tools: [], **_kwargs)
        conn    = build_connection(@base_url)
        payload = { model: @model, messages: messages, stream: false }

        log "Sending #{messages.size} messages to Ollama (#{@model})"
        response = conn.post("/api/chat", payload)
        handle_response_error(response)

        response.body.dig("message", "content").to_s.strip
      end
    end
  end
end
