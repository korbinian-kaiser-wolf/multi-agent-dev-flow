#!/bin/bash
# Tester Agent Runner
# Usage: bash agents/run_tester.sh "<task description>" [file1 file2 ...]
#
# The tester inspects existing test files before writing new ones.
# Pass the source files that need test coverage as extra arguments.

set -e

TASK="$1"
shift

if [[ -z "$TASK" ]]; then
  echo "Usage: bash agents/run_tester.sh \"<task>\" [source_file ...]" >&2
  exit 1
fi

SYSTEM_PROMPT=$(cat agents/tester.md)
CONTEXT=$(cat memory/context.md 2>/dev/null || echo "No context yet.")
CACHE=$(cat memory/research_cache.md 2>/dev/null || echo "No research yet.")

# ── Collect source files to test ─────────────────────────────────────────────
SOURCE_SECTION=""
for f in "$@"; do
  if [[ -f "$f" ]]; then
    SOURCE_SECTION+=$'\n\n### Source file: '"$f"$'\n```\n'"$(cat "$f")"$'\n```'
  fi
done

# ── Collect existing test files ───────────────────────────────────────────────
# Adapt this path derivation to your project's test layout.
# Example below assumes: src/foo/bar.py → tests/unit/foo/test_bar.py
EXISTING_TESTS_SECTION=""
for f in "$@"; do
  TEST_PATH="${f/src\//tests/unit/}"
  TEST_FILE="$(dirname "$TEST_PATH")/test_$(basename "$TEST_PATH")"
  if [[ -f "$TEST_FILE" ]]; then
    EXISTING_TESTS_SECTION+=$'\n\n### Existing test file: '"$TEST_FILE"$'\n```\n'"$(cat "$TEST_FILE")"$'\n```'
  fi
done

FULL_PROMPT="## Orchestrator Context
$CONTEXT

## Research Available
$CACHE

## Source Files Requiring Tests
$SOURCE_SECTION

## Existing Test Files (extend these before creating new ones)
${EXISTING_TESTS_SECTION:-"No existing test files found for the given source files."}

## Task
$TASK"

# ── Run the tester agent ──────────────────────────────────────────────────────
COMBINED_PROMPT="$SYSTEM_PROMPT

$FULL_PROMPT"
AGENT_OUTPUT=$(ollama run nemotron-3-nano:4b "$COMBINED_PROMPT")
echo "$AGENT_OUTPUT"

# ── Run your test suite ───────────────────────────────────────────────────────
# Replace the command below with your project's test runner.
# Examples:
#   pytest tests/
#   npm test
#   go test ./...
#   make tests
echo ""
echo "=== Running test suite ==="
# YOUR_TEST_COMMAND_HERE
echo "[INFO] Add your test command above and remove this line."
