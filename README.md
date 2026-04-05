
![AutoGen](docs/ruby_autogen.png)

# RubyAutoGen

A **multi-agent AI framework for Ruby**, inspired by [Microsoft AutoGen](https://github.com/microsoft/autogen).

Build powerful LLM-powered applications using multiple AI agents that collaborate, use tools, remember context, and solve complex tasks — all in idiomatic Ruby.

---

## ✨ Features

| Feature | Description |
|---|---|
| **Multi-LLM** | OpenAI (GPT-4o), Anthropic (Claude 3.5), Ollama (local) |
| **Agent Types** | AssistantAgent, UserProxyAgent, GroupChatManager |
| **Workflows** | Two-agent chat, GroupChat, Sequential pipeline, Round-robin |
| **Tool Calling** | Built-in Calculator, WebSearch, FileTool, CodeExecutor |
| **Custom Tools** | Subclass `Tools::Base` in ~10 lines |
| **Memory** | InMemory store, sliding-window ConversationBuffer |
| **Code Execution** | Auto-execute Ruby/Python/Bash from LLM replies |
| **Callbacks** | Hook into message send/receive events |

---

## 📦 Installation

Add to your `Gemfile`:

```ruby
gem "rubyautogen"
```

Then:

```bash
bundle install
```

Or install directly:

```bash
gem install rubyautogen
```

---

## ⚡ Quick Start

```ruby
require "rubyautogen"

RubyAutoGen.configure do |c|
  c.openai_api_key = ENV["OPENAI_API_KEY"]
  c.default_model  = "gpt-4o"
  c.max_rounds     = 6
end

assistant = RubyAutoGen::Agents::AssistantAgent.new(name: "Coder")
user      = RubyAutoGen::Agents::UserProxyAgent.new(name: "User", human_input_mode: :never)

user.initiate_chat(assistant, message: "Write a Ruby method to find prime numbers up to N.")
```

---

## 🏗 Project Structure

```
rubyautogen/
├── lib/
│   └── rubyautogen/
│       ├── agents/
│       │   ├── base_agent.rb          # Abstract base
│       │   ├── conversable_agent.rb   # Two-agent chat engine
│       │   ├── assistant_agent.rb     # LLM-backed agent
│       │   ├── user_proxy_agent.rb    # Human proxy / code runner
│       │   └── group_chat_manager.rb  # Multi-agent orchestrator
│       ├── teams/
│       │   ├── group_chat.rb          # Shared N-agent conversation
│       │   ├── sequential_workflow.rb # Pipeline A→B→C
│       │   └── round_robin_workflow.rb# Rotating turns
│       ├── llm/
│       │   ├── base.rb                # LLM adapter interface
│       │   ├── openai.rb              # OpenAI Chat Completions
│       │   ├── anthropic.rb           # Anthropic Messages API
│       │   └── ollama.rb              # Local Ollama models      |__ gemini.rb 
│       ├── memory/
│       │   ├── base.rb
│       │   ├── in_memory.rb
│       │   └── conversation_buffer.rb
│       ├── tools/
│       │   ├── base.rb                # Tool DSL base class
│       │   ├── registry.rb            # Tool registry
│       │   ├── calculator.rb
│       │   ├── web_search.rb
│       │   ├── file_tool.rb
│       │   └── code_executor.rb
│       ├── utils/
│       │   ├── code_extractor.rb
│       │   ├── message_formatter.rb
│       │   └── logger.rb
│       ├── configuration.rb
│       ├── errors.rb
│       └── version.rb
├── spec/                              # RSpec tests
├── examples/                          # 8 runnable examples
├── .env.example
├── Gemfile
├── Rakefile
└── rubyautogen.gemspec
```

---

## 📖 Usage Guide

### 1. Configuration

```ruby
RubyAutoGen.configure do |c|
  # LLM backends
  c.openai_api_key    = ENV["OPENAI_API_KEY"]
  c.anthropic_api_key = ENV["ANTHROPIC_API_KEY"]
  c.gemini_api_key    = ENV["GEMINI_API_KEY"]
  c.ollama_base_url   = "http://localhost:11434"

  # Which LLM to use by default
  c.default_llm    = :openai       # :openai | :anthropic | :ollama | :gemini
  c.default_model  = "gpt-4o"
  c.temperature    = 0.7
  c.max_tokens     = 2048

  # Conversation limits
  c.max_rounds                  = 10
  c.max_consecutive_auto_reply  = 5

  # Code execution
  c.code_execution_enabled = true
  c.code_execution_timeout = 30
end
```

---

### 2. Two-Agent Chat

The simplest pattern: one `AssistantAgent` solves tasks, one `UserProxyAgent` drives the conversation.

```ruby
assistant = RubyAutoGen::Agents::AssistantAgent.new(
  name:           "Solver",
  system_message: "You are an expert Ruby developer. Write clean code and end with TERMINATE."
)

user = RubyAutoGen::Agents::UserProxyAgent.new(
  name:                   "Driver",
  human_input_mode:       :never,   # fully automated
  code_execution_enabled: true      # auto-run code blocks
)

user.initiate_chat(assistant, message: "Sort a hash by its values in Ruby.")
```

**`human_input_mode` options:**
- `:never`     — fully automated, no human prompts
- `:terminate` — prompts human when agent wants to stop
- `:always`    — prompts human before every reply

---

### 3. Agents with Tools

Equip agents with callable tools. The LLM automatically decides when to use them.

```ruby
agent = RubyAutoGen::Agents::AssistantAgent.new(
  name:  "ToolAgent",
  tools: [
    RubyAutoGen::Tools::Calculator,
    RubyAutoGen::Tools::WebSearch,
    RubyAutoGen::Tools::FileTool,
    RubyAutoGen::Tools::CodeExecutor
  ]
)
```

---

### 4. Custom Tools

Subclass `Tools::Base` to create your own:

```ruby
class StockPriceTool < RubyAutoGen::Tools::Base
  tool_name        "get_stock_price"
  tool_description "Fetch the current stock price for a ticker symbol."

  parameter :ticker,   type: "string",  description: "Stock ticker, e.g. AAPL", required: true
  parameter :currency, type: "string",  description: "Currency code",            required: false

  def execute(ticker:, currency: "USD")
    # Call your stock API here
    "#{ticker}: $182.34 #{currency}"  # mock
  end
end

agent = RubyAutoGen::Agents::AssistantAgent.new(
  name:  "StockBot",
  tools: [StockPriceTool]
)
```

---

### 5. Group Chat (Multi-Agent)

Multiple agents collaborate on a shared task:

```ruby
planner  = RubyAutoGen::Agents::AssistantAgent.new(name: "Planner",  description: "Plans the task")
coder    = RubyAutoGen::Agents::AssistantAgent.new(name: "Coder",    description: "Writes code")
reviewer = RubyAutoGen::Agents::AssistantAgent.new(name: "Reviewer", description: "Reviews code")

chat    = RubyAutoGen::Teams::GroupChat.new(
  agents:            [planner, coder, reviewer],
  speaker_selection: :round_robin   # or :auto (LLM picks next speaker)
)

manager = RubyAutoGen::Agents::GroupChatManager.new(group_chat: chat)
manager.run(message: "Build a thread-safe counter in Ruby.", sender: planner)

puts chat.summary
```

---

### 6. Sequential Workflow

Output of agent A → input of agent B → input of agent C:

```ruby
researcher = RubyAutoGen::Agents::AssistantAgent.new(name: "Researcher")
writer     = RubyAutoGen::Agents::AssistantAgent.new(name: "Writer")
editor     = RubyAutoGen::Agents::AssistantAgent.new(name: "Editor")

pipeline = RubyAutoGen::Teams::SequentialWorkflow.new(agents: [researcher, writer, editor])
result   = pipeline.run("Write a blog post about metaprogramming in Ruby")
puts result
```

---

### 7. Round-Robin Workflow

Agents alternate turns until one outputs `TERMINATE`:

```ruby
critic  = RubyAutoGen::Agents::AssistantAgent.new(name: "Critic")
refiner = RubyAutoGen::Agents::AssistantAgent.new(name: "Refiner")

workflow = RubyAutoGen::Teams::RoundRobinWorkflow.new(agents: [critic, refiner], max_rounds: 6)
workflow.run("Improve this code: `def fib(n); n < 2 ? n : fib(n-1)+fib(n-2); end`")
```

---

### 8. Using Anthropic or Ollama

```ruby
# Anthropic Claude
RubyAutoGen.configure do |c|
  c.anthropic_api_key = ENV["ANTHROPIC_API_KEY"]
  c.default_llm       = :anthropic
  c.default_model     = "claude-3-5-sonnet-20241022"
end

# Local Ollama
RubyAutoGen.configure do |c|
  c.default_llm    = :ollama
  c.default_model  = "llama3"
end

# Per-agent LLM override
fast_agent = RubyAutoGen::Agents::AssistantAgent.new(
  name: "Speedy",
  llm:  RubyAutoGen::LLM::Ollama.new(model: "mistral")
)
```

---

## 🧪 Running Tests

```bash
bundle exec rspec
```

---

## 📚 Examples

| File | What it shows |
|---|---|
| `examples/01_basic_chat.rb`       | Simple two-agent conversation |
| `examples/02_agent_with_tools.rb` | Calculator + WebSearch tools |
| `examples/03_group_chat.rb`       | 3-agent group chat (Planner / Coder / Reviewer) |
| `examples/04_sequential_workflow.rb` | Research → Write → Edit pipeline |
| `examples/05_custom_tool.rb`      | Custom Weather + Currency tools |
| `examples/06_anthropic_backend.rb`| Anthropic Claude as the LLM |
| `examples/07_round_robin.rb`      | Critic ↔ Refiner code improvement loop |
| `examples/08_ollama_local.rb`     | Local LLM via Ollama (no API key needed) |

Run any example:

```bash
OPENAI_API_KEY=sk-... ruby examples/01_basic_chat.rb
```

---

## 🔌 LLM Compatibility

| Provider | Models | Tool Calling |
|---|---|---|
| OpenAI   | gpt-4o, gpt-4-turbo, gpt-3.5-turbo | ✅ |
| Anthropic| claude-3-5-sonnet, claude-3-opus, claude-3-haiku | ✅ |
| Ollama   | llama3, mistral, gemma, phi3, etc. | ❌ (text only) |

---

## 🛣 Roadmap

- [ ] Streaming responses
- [ ] Persistent memory (Redis / SQLite backends)
- [ ] RAG (Retrieval-Augmented Generation) support
- [ ] Web UI / dashboard
- [ ] Agent state persistence
- [ ] Async / concurrent agent execution
- [ ] LangChain-compatible tool adapters

---

## 🤝 Contributing

1. Fork the repo
2. Create a branch: `git checkout -b feature/my-feature`
3. Add tests and implementation
4. Run `bundle exec rspec` — all tests must pass
5. Open a Pull Request

---

## 📜 License

MIT — see [LICENSE](LICENSE).
