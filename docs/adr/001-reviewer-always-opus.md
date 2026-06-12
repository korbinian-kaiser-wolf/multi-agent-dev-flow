# ADR-001: Reviewer Agent Always Uses claude-opus-4-6

**Status:** Accepted  
**Date:** 2026-05-04

---

## Context

The multi-agent pipeline has a hard quality gate: the Reviewer must approve work before it can be marked done. The Reviewer's verdict is final — it decides whether a task ships or goes back to Developer/Tester for another round. The cost and accuracy of this step directly determines overall pipeline quality.

## Decision

`run_reviewer.sh` is hardwired to `--model claude-opus-4-6`. This is non-negotiable.

```bash
REVIEW_OUTPUT=$(claude -p "$FULL_PROMPT" --model claude-opus-4-6 2>&1)
```

No flag, environment variable, or config override should change this. The Reviewer model must not be swapped to a Sonnet variant or a local Ollama model.

## Why

1. **Opus is the most capable model** — the Reviewer enforces architecture, correctness, security, and test coverage. A weaker model produces false APPROVEDs.
2. **The cost is justified** — Reviewer runs once per task (or twice on retry). Opus cost per task is ~$0.05–$0.20 depending on file count. Acceptable for a final quality gate.
3. **Exit-code signaling** — `run_reviewer.sh` exits 0 (APPROVED) or 1 (NEEDS_WORK). This binary signal drives the orchestrator's retry logic and must remain stable.

## Consequences

- Every task incurs at least one Opus API call
- Local Ollama models handle all other agents — Opus spend is isolated to the review gate
- The APPROVED/NEEDS_WORK verdict format in `agents/reviewer.md` must not be changed, as the exit-code logic depends on it
