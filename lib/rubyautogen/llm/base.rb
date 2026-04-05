# frozen_string_literal: true

require "faraday"
require "faraday/net_http"

module RubyAutoGen
  module LLM
    # Abstract base class for all LLM adapters.
    # Subclass this and implement #chat to add a new provider.
    class Base
      attr_reader :model, :temperature, :max_tokens

      def initialize(model: nil, temperature: nil, max_tokens: nil)
        cfg             = RubyAutoGen.configuration
        @model          = model        || cfg.default_model
        @temperature    = temperature  || cfg.temperature
        @max_tokens     = max_tokens   || cfg.max_tokens
      end

      # Send a chat completion request.
      #
      # @param messages [Array<Hash>] Array of {role:, content:} hashes
      # @param tools    [Array<Hash>] Optional tool/function definitions
      # @return [String] The assistant reply text
      def chat(messages:, tools: [], **kwargs)
        raise NotImplementedError, "#{self.class}#chat must be implemented"
      end

      # Whether this adapter supports function/tool calling
      def supports_tools?
        false
      end

      protected

      def log(msg)
        RubyAutoGen.logger.debug("[#{self.class.name}] #{msg}")
      end

      def build_connection(url, api_key: nil)
        Faraday.new(url: url) do |f|
          f.request  :json
          f.response :json
          f.headers["Authorization"] = "Bearer #{api_key}" if api_key
          f.headers["Content-Type"]  = "application/json"
          f.adapter :net_http
        end
      end

      def handle_response_error(response)
        return if response.status == 200

        raise RateLimitError.new(
          "Rate limited by API",
          status_code: response.status,
          response_body: response.body.to_s
        ) if response.status == 429

        raise LLMError.new(
          "LLM API error: HTTP #{response.status}",
          status_code: response.status,
          response_body: response.body.to_s
        )
      end
    end
  end
end
