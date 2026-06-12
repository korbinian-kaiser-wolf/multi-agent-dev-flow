#!/bin/bash
# Developer Agent Runner
# Usage: bash agents/run_developer.sh "implementation task"

TASK="$1"
SYSTEM_PROMPT=$(cat agents/developer.md)
CONTEXT=$(cat memory/context.md 2>/dev/null || echo "No context yet.")
CACHE=$(cat memory/research_cache.md 2>/dev/null || echo "No research yet.")

FULL_PROMPT="Context:
$CONTEXT

Research available:
$CACHE

Task: $TASK"

ollama run qwen3-coder "[SYSTEM PROMPT]:
$SYSTEM_PROMPT

---
$FULL_PROMPT"