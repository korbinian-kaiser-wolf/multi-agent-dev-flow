#!/bin/bash
# Researcher Agent Runner
# Usage: bash agents/run_researcher.sh "your query here"

QUERY="$1"
SYSTEM_PROMPT=$(cat agents/researcher.md)
CONTEXT=$(cat memory/context.md 2>/dev/null || echo "No context yet.")

# ── AgentDB cache check (ruflo-rag-memory) ────────────────────────────────────
# Search semantic memory before invoking the LLM. Skips ollama if a
# sufficiently similar answer already exists (score >= 0.75).
CACHE_HIT=""
if command -v npx &>/dev/null; then
  CACHE_HIT=$(npx --yes @claude-flow/cli@latest memory search \
    --query "$QUERY" \
    --namespace research \
    --threshold 0.75 \
    --format text 2>/dev/null || true)
fi

if [[ -n "$CACHE_HIT" ]]; then
  echo "[Researcher] Cache hit — returning stored result (skipped LLM call)."
  echo "$CACHE_HIT"
  echo "$CACHE_HIT" | tee -a memory/research_cache.md
  exit 0
fi

# ── No cache hit — invoke LLM ─────────────────────────────────────────────────
FULL_PROMPT="Context from orchestrator:
$CONTEXT

Task: $QUERY"

RESEARCH_OUTPUT=$(ollama run qwen3-coder "[SYSTEM PROMPT]:
$SYSTEM_PROMPT

---
$FULL_PROMPT")

echo "$RESEARCH_OUTPUT"
echo "$RESEARCH_OUTPUT" >> memory/research_cache.md

# ── Store result in AgentDB for future semantic search ────────────────────────
if command -v npx &>/dev/null; then
  CACHE_KEY="research-$(echo "$QUERY" | tr '[:upper:]' '[:lower:]' | tr ' ' '-' | cut -c1-60)-$(date +%Y-%m-%d)"
  npx --yes @claude-flow/cli@latest memory store \
    --key "$CACHE_KEY" \
    --value "$RESEARCH_OUTPUT" \
    --namespace research 2>/dev/null || true
fi