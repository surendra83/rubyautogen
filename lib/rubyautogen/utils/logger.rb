# frozen_string_literal: true

module RubyAutoGen
  module Utils
    # Colour-coded console logger helpers.
    module Logger
      COLOURS = {
        reset:  "\e[0m",
        bold:   "\e[1m",
        cyan:   "\e[36m",
        green:  "\e[32m",
        yellow: "\e[33m",
        red:    "\e[31m",
        gray:   "\e[90m"
      }.freeze

      def self.agent_header(name)
        "#{COLOURS[:bold]}#{COLOURS[:cyan]}[#{name}]#{COLOURS[:reset]}"
      end

      def self.info(msg)
        "#{COLOURS[:green]}#{msg}#{COLOURS[:reset]}"
      end

      def self.warn(msg)
        "#{COLOURS[:yellow]}#{msg}#{COLOURS[:reset]}"
      end

      def self.error(msg)
        "#{COLOURS[:red]}#{msg}#{COLOURS[:reset]}"
      end

      def self.dim(msg)
        "#{COLOURS[:gray]}#{msg}#{COLOURS[:reset]}"
      end
    end
  end
end
