#!/bin/bash
# Reviewer Agent Runner — always uses claude-opus-4-6 (best available Claude model)
# Usage: bash agents/run_reviewer.sh "<task description>" [file1 file2 ...]
#
# Exits 0 if APPROVED, exits 1 if NEEDS_WORK (so the orchestrator can branch on $?).

set -e

TASK="$1"
shift

if [[ -z "$TASK" ]]; then
  echo "Usage: bash agents/run_reviewer.sh \"<task>\" [file ...]" >&2
  exit 2
fi

SYSTEM_PROMPT=$(cat agents/reviewer.md)
CONTEXT=$(cat memory/context.md 2>/dev/null || echo "No context yet.")

# ── Collect files under review ────────────────────────────────────────────────
FILE_SECTION=""
for f in "$@"; do
  if [[ -f "$f" ]]; then
    FILE_SECTION+=$'\n\n### File: '"$f"$'\n```\n'"$(cat "$f")"$'\n```'
  fi
done

FULL_PROMPT="$SYSTEM_PROMPT

## Orchestrator Context
$CONTEXT

## Files Under Review
${FILE_SECTION:-"No specific files provided — review based on task description alone."}

## Review Task
$TASK"

# ── Invoke Claude (best model) ────────────────────────────────────────────────
REVIEW_OUTPUT=$(claude -p "$FULL_PROMPT" --model claude-opus-4-6 2>&1)
echo "$REVIEW_OUTPUT"

# ── Save review to memory so the orchestrator can read it ─────────────────────
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
{
  echo ""
  echo "---"
  echo "## Review — $TIMESTAMP"
  echo "$REVIEW_OUTPUT"
} >> memory/review_log.md

# ── Cost tracking (ruflo-cost-tracker) ───────────────────────────────────────
# Record token spend after every Reviewer run (Opus is expensive — track it).
# No-ops silently if ruflo MCP is not yet running.
if command -v npx &>/dev/null; then
  npx --yes @claude-flow/cli@latest cost report --period today \
    --append "memory/cost_log.md" 2>/dev/null || true
fi

# ── Exit code signals verdict to the orchestrator ────────────────────────────
if echo "$REVIEW_OUTPUT" | grep -q "VERDICT: APPROVED"; then
  exit 0
else
  exit 1
fi
