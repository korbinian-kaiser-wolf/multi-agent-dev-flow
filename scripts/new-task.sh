#!/bin/bash
# new-task.sh — Create a new task file in tasks/inbox/
#
# Usage:
#   new-task -m "my-task-name"
#   ./scripts/new-task.sh -m "add login screen"
#
# The -m flag sets the task filename (spaces → hyphens, lowercased).

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
INBOX_DIR="$REPO_ROOT/tasks/inbox"

usage() {
  echo "Usage: new-task -m \"task-name\""
  echo ""
  echo "  -m    Task filename (spaces become hyphens, lowercased)"
  echo ""
  echo "Example:"
  echo "  new-task -m \"add push notifications\""
  exit 1
}

# Parse -m flag
TASK_NAME=""
while getopts ":m:" opt; do
  case $opt in
    m) TASK_NAME="$OPTARG" ;;
    *) usage ;;
  esac
done

if [[ -z "$TASK_NAME" ]]; then
  usage
fi

# Slugify: lowercase, spaces → hyphens, strip non-alphanumeric except hyphens
SLUG=$(echo "$TASK_NAME" | tr '[:upper:]' '[:lower:]' | tr ' ' '-' | tr -cd '[:alnum:]-')

OUTFILE="$INBOX_DIR/${SLUG}.md"

if [[ -f "$OUTFILE" ]]; then
  echo "Error: $OUTFILE already exists."
  exit 1
fi

cat > "$OUTFILE" <<EOF
# Task: What you want built

## Goal
Clear description of the end result.

## Constraints
- Any rules (language, no external libs, etc.)

## Output Files
- src/whatever.py

## Acceptance Criteria
- How you know it's done
EOF

echo "Created: $OUTFILE"
