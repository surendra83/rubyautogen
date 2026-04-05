# Changelog

All notable changes to RubyAutoGen will be documented in this file.

The format follows [Keep a Changelog](https://github.com/surendra83/rubyautogen/en/1.0.0/).

---

## [0.1.0] - 2025-04-05

### Added
- **LLM Adapters**: OpenAI, Anthropic, and Ollama backends
- **Agents**
  - `AssistantAgent` — LLM-powered agent with configurable system prompt
  - `UserProxyAgent` — human proxy with auto-reply and code execution
  - `GroupChatManager` — orchestrates multi-agent group chats
- **Teams / Workflows**
  - `GroupChat` — shared conversation for N agents
  - `SequentialWorkflow` — pipeline: output of agent N → input of agent N+1
  - `RoundRobinWorkflow` — agents take turns until termination
- **Tools**
  - `Calculator` — safe math expression evaluator
  - `WebSearch` — DuckDuckGo instant answer search
  - `FileTool` — read / write / append / delete / list files
  - `CodeExecutor` — run Ruby, Python, or Bash snippets in a subprocess
  - `Registry` — tool registry with OpenAI & Anthropic format export
- **Memory**
  - `InMemory` — simple in-process array store
  - `ConversationBuffer` — sliding-window buffer that prevents context overflow
- **Utils**
  - `CodeExtractor` — extract fenced code blocks from LLM replies
  - `MessageFormatter` — build and pretty-print message hashes
- Full RSpec test suite
- 8 runnable example scripts
