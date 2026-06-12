# multi-agent-dev-flow

A lightweight multi-agent pipeline for software development tasks. An orchestrator decomposes work and routes it through four specialised agents — each with an isolated context and a specific model — ending at a hard review gate before anything is marked done.

## How it works

```
Orchestrator (Claude Code)
  ├── Researcher  → qwen3-coder    (local, Ollama)
  ├── Developer   → qwen3-coder    (local, Ollama)
  ├── Tester      → nemotron-3-nano:4b  (local, Ollama)
  └── Reviewer    → claude-opus-4-6    (API, hard gate)
```

Each agent gets only the context it needs. Local Ollama models handle the grunt work — research, implementation, and tests. Opus only fires at the review gate, where reasoning quality matters most.

## Setup

```bash
bash setup.sh
```

This installs Ollama, pulls the two local models (~12 GB total), installs Claude Code, and makes all scripts executable.

You'll need a Claude API key set in your environment:
```bash
export ANTHROPIC_API_KEY=sk-...
```

## Usage

**1. Create a task**
```bash
bash scripts/new-task.sh -m "add user authentication"
# → creates tasks/inbox/add-user-authentication.md
```

**2. Fill in the task file** — goal, constraints, output files, acceptance criteria.

**3. Run the orchestrator**
```bash
claude
```

The orchestrator reads the oldest task from `tasks/inbox/`, spawns agents in order, and waits for your approval before marking anything done.

## Project structure

```
agents/
  orchestrator.md       # Orchestrator system prompt
  developer.md          # Developer system prompt
  researcher.md         # Researcher system prompt
  tester.md             # Tester system prompt
  reviewer.md           # Reviewer system prompt
  run_developer.sh
  run_researcher.sh
  run_tester.sh
  run_reviewer.sh
docs/adr/
  001-reviewer-always-opus.md
memory/
  context.md            # Active task context (gitignored)
  research_cache.md     # Cached research results (gitignored)
tasks/
  inbox/                # Drop task files here
  done/                 # Completed tasks land here (gitignored)
scripts/
  new-task.sh           # Task file generator
CLAUDE.md               # Orchestrator instructions for Claude Code
setup.sh
```

## Adapting to your stack

- **Developer model:** swap `qwen3-coder` in `run_developer.sh` for any Ollama model
- **Tester model:** swap `nemotron-3-nano:4b` in `run_tester.sh` for a model that knows your test framework
- **Test command:** edit the bottom of `run_tester.sh` — replace the placeholder with `pytest`, `npm test`, `go test ./...`, etc.
- **Test path derivation:** edit `run_tester.sh` to match your project's source → test directory mapping

The Reviewer model (`claude-opus-4-6`) should not be changed — see [ADR-001](docs/adr/001-reviewer-always-opus.md).

## Token efficiency

- Each agent runs with an isolated context — no shared history bloating every call
- The semantic cache in `run_researcher.sh` skips LLM calls for repeated queries (requires `@claude-flow/cli`)
- Cheap local models absorb ~80% of calls; Opus is reserved for the final gate
