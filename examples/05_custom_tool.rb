# frozen_string_literal: true
# examples/05_custom_tool.rb
#
# Shows how to define your own custom tool and give it to an agent.
#
# Run:
#   OPENAI_API_KEY=sk-... ruby examples/05_custom_tool.rb

require "rubyautogen"

RubyAutoGen.configure do |c|
  c.openai_api_key = ENV.fetch("OPENAI_API_KEY")
  c.default_model  = "gpt-4o"
end

# ---- Define a custom tool ------------------------------------------------

class WeatherTool < RubyAutoGen::Tools::Base
  tool_name        "get_weather"
  tool_description "Get the current weather for a city. Returns temperature and conditions."

  parameter :city,
            type:        "string",
            description: "City name, e.g. 'Tokyo' or 'New York'",
            required:    true

  parameter :unit,
            type:        "string",
            description: "Temperature unit: celsius or fahrenheit",
            required:    false,
            enum:        %w[celsius fahrenheit]

  # Simulate a weather API response
  FAKE_DATA = {
    "tokyo"     => { temp_c: 22, condition: "Partly cloudy" },
    "new york"  => { temp_c: 18, condition: "Sunny" },
    "london"    => { temp_c: 14, condition: "Overcast" },
    "sydney"    => { temp_c: 26, condition: "Clear skies" }
  }.freeze

  def execute(city:, unit: "celsius")
    data = FAKE_DATA[city.downcase] || { temp_c: 20, condition: "Unknown" }
    temp = unit == "fahrenheit" ? (data[:temp_c] * 9.0 / 5 + 32).round(1) : data[:temp_c]
    unit_sym = unit == "fahrenheit" ? "°F" : "°C"
    "#{city.capitalize}: #{temp}#{unit_sym}, #{data[:condition]}"
  end
end

# ---- Define another custom tool ------------------------------------------

class CurrencyConverter < RubyAutoGen::Tools::Base
  tool_name        "convert_currency"
  tool_description "Convert an amount from one currency to another using approximate rates."

  parameter :amount,   type: "number", description: "Amount to convert",        required: true
  parameter :from,     type: "string", description: "Source currency code",      required: true
  parameter :to,       type: "string", description: "Target currency code",      required: true

  RATES_TO_USD = { "USD" => 1.0, "EUR" => 1.08, "GBP" => 1.27, "JPY" => 0.0067, "INR" => 0.012 }.freeze

  def execute(amount:, from:, to:)
    from_rate = RATES_TO_USD[from.upcase] || 1.0
    to_rate   = RATES_TO_USD[to.upcase]   || 1.0
    converted = (amount.to_f * from_rate / to_rate).round(2)
    "#{amount} #{from.upcase} = #{converted} #{to.upcase}"
  end
end

# ---- Build agent with custom tools ---------------------------------------

travel_assistant = RubyAutoGen::Agents::AssistantAgent.new(
  name:           "TravelBot",
  system_message: "You are a helpful travel assistant. Use tools to provide accurate weather and currency information.",
  tools:          [WeatherTool, CurrencyConverter]
)

user = RubyAutoGen::Agents::UserProxyAgent.new(
  name:             "Traveler",
  human_input_mode: :never
)

# ---- Ask a multi-tool question -------------------------------------------

user.initiate_chat(
  travel_assistant,
  message: "I'm planning a trip to Tokyo. What's the weather like there? " \
           "Also, if I have 500 USD, how much is that in JPY?"
)
