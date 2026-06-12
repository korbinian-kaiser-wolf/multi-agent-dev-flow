#!/bin/bash
# One-shot setup script
set -e

echo "=== Multi-Agent Dev Flow Setup ==="

# 1. Install Ollama
if ! command -v ollama &> /dev/null; then
  echo "Installing Ollama..."
  curl -fsSL https://ollama.com/install.sh | sh
else
  echo "Ollama already installed."
fi

# 2. Pull models
echo "Pulling researcher + developer model (qwen3-coder ~9GB)..."
ollama pull qwen3-coder

echo "Pulling tester model (nemotron-3-nano:4b ~2.8GB)..."
ollama pull nemotron-3-nano:4b

# 3. Install Claude Code (used by the Reviewer agent)
if ! command -v claude &> /dev/null; then
  echo "Installing Claude Code..."
  npm install -g @anthropic-ai/claude-code
else
  echo "Claude Code already installed."
fi

# 4. Make scripts executable
chmod +x agents/run_researcher.sh
chmod +x agents/run_developer.sh
chmod +x agents/run_tester.sh
chmod +x agents/run_reviewer.sh
chmod +x scripts/new-task.sh

echo ""
echo "=== Setup complete ==="
echo "Drop a task in tasks/inbox/ then run: claude"
