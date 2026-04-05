# frozen_string_literal: true

module RubyAutoGen
  module Utils
    # Extracts fenced code blocks from LLM-generated text.
    module CodeExtractor
      # Regex to match ```language\n...code...\n```
      FENCE_PATTERN = /```(\w*)\n(.*?)```/m

      # @param text [String]  LLM reply that may contain code blocks
      # @return [Hash, nil]   { language:, code: } or nil if none found
      def self.extract(text)
        match = text.match(FENCE_PATTERN)
        return nil unless match

        language = match[1].strip
        code     = match[2].strip

        return nil if code.empty?

        # Default to ruby if no language specified
        language = "ruby" if language.empty?

        { language: language.downcase, code: code }
      end

      # Extract ALL code blocks from text
      # @return [Array<Hash>]
      def self.extract_all(text)
        text.scan(FENCE_PATTERN).map do |lang, code|
          next if code.strip.empty?
          { language: (lang.strip.empty? ? "ruby" : lang.strip.downcase), code: code.strip }
        end.compact
      end

      # Check whether text contains any code block
      def self.has_code?(text)
        text.match?(FENCE_PATTERN)
      end
    end
  end
end
