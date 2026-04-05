# frozen_string_literal: true

require_relative "lib/rubyautogen/version"

Gem::Specification.new do |spec|
  spec.name          = "rubyautogen"
  spec.version       = RubyAutoGen::VERSION
  spec.authors       = ["Surendra Rai"]
  spec.email         = ["faren.rai26@gmail.com"]

  spec.summary       = "A multi-agent AI framework for Ruby, inspired by Microsoft AutoGen"
  spec.description   = <<~DESC
    RubyAutoGen is a powerful multi-agent conversation framework for Ruby.
    It enables building LLM-powered applications using multiple AI agents
    that can collaborate, use tools, remember context, and solve complex tasks.
  DESC
  spec.homepage      = "https://github.com/yourusername/rubyautogen"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata["homepage_uri"]    = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"]   = "#{spec.homepage}/CHANGELOG.md"

  spec.files = Dir[
    "lib/**/*",
    "LICENSE",
    "README.md",
    "CHANGELOG.md"
  ]

  spec.require_paths = ["lib"]

  # Core dependencies
  spec.add_dependency "faraday",          "~> 2.0"
  spec.add_dependency "faraday-net_http", "~> 3.0"
  spec.add_dependency "json",             "~> 2.0"
  spec.add_dependency "logger",           "~> 1.5"

  # Development dependencies
  spec.add_development_dependency "rspec",     "~> 3.12"
  spec.add_development_dependency "rubocop",   "~> 1.50"
  spec.add_development_dependency "rake",      "~> 13.0"
  spec.add_development_dependency "dotenv",    "~> 2.8"
  spec.add_development_dependency "vcr",       "~> 6.2"
  spec.add_development_dependency "webmock",   "~> 3.18"
end
