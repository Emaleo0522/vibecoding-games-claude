#!/bin/bash
# Cost Tracker Hook — logs tool usage by category and model
# Runs as PostToolUse (async) — never blocks the workflow
#
# Logs to: production/session-logs/cost-log.jsonl
# Format: {"ts":"ISO","tool":"ToolName","agent":"agent_type","category":"category"}

# NO set -euo pipefail — this is an async hook that must never fail

# Read tool input from stdin (JSON)
INPUT=$(cat 2>/dev/null || echo "{}")

# Find a working Python — try python, python3, py (Windows compat)
PY=""
for cmd in python python3 py; do
  if command -v "$cmd" >/dev/null 2>&1; then
    PY="$cmd"
    break
  fi
done

if [ -n "$PY" ]; then
  TOOL_NAME=$(echo "$INPUT" | "$PY" -c "import sys,json; print(json.load(sys.stdin).get('tool_name','unknown'))" 2>/dev/null || echo "unknown")
  AGENT_TYPE=$(echo "$INPUT" | "$PY" -c "import sys,json; print(json.load(sys.stdin).get('agent_type','main'))" 2>/dev/null || echo "main")
else
  TOOL_NAME="unknown"
  AGENT_TYPE="main"
fi

# Categorize the tool
case "$TOOL_NAME" in
  Read|Glob|Grep)
    CATEGORY="search"
    ;;
  Write|Edit)
    CATEGORY="write"
    ;;
  Bash)
    CATEGORY="execute"
    ;;
  Agent)
    CATEGORY="delegation"
    ;;
  mcp__engram__*)
    CATEGORY="memory"
    ;;
  mcp__playwright__*|mcp__Claude_Preview__*)
    CATEGORY="preview"
    ;;
  *)
    CATEGORY="other"
    ;;
esac

# Ensure log directory exists
LOG_DIR="production/session-logs"
mkdir -p "$LOG_DIR" 2>/dev/null || true

# Append to JSONL log
TS=$(date -u +"%Y-%m-%dT%H:%M:%SZ" 2>/dev/null || date +"%Y-%m-%dT%H:%M:%S")
echo "{\"ts\":\"$TS\",\"tool\":\"$TOOL_NAME\",\"agent\":\"$AGENT_TYPE\",\"category\":\"$CATEGORY\"}" >> "$LOG_DIR/cost-log.jsonl" 2>/dev/null || true

# Exit cleanly — never block
exit 0
