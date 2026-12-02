#!/usr/bin/env bash
set -euo pipefail

SCRIPT="/Users/thinkcomputers/Desktop/automation.py"

export OLLAMA_HOST="${OLLAMA_HOST:-http://localhost:11434}"
export OLLAMA_MODEL="${OLLAMA_MODEL:-qwen2.5-coder:14b}"

python3 "$SCRIPT" "$@"