#!/bin/bash
# Suggest Compact Hook — warns every ~50 tool calls to compact proactively
# Runs as PostToolUse (async) — never blocks
#
# Uses a counter file to track calls since last compact suggestion

# NO set -euo pipefail — this is an async hook that must never fail

COUNTER_FILE="/tmp/ccgs-tool-counter.txt"
THRESHOLD=50

# Read or initialize counter
if [ -f "$COUNTER_FILE" ]; then
  COUNT=$(cat "$COUNTER_FILE" 2>/dev/null || echo "0")
else
  COUNT=0
fi

# Increment
COUNT=$((COUNT + 1))

# Check threshold
if [ "$COUNT" -ge "$THRESHOLD" ]; then
  # Reset counter
  echo "0" > "$COUNTER_FILE" 2>/dev/null || true
  # Warn via stderr (shows as advisory to Claude)
  echo "~${THRESHOLD} tool calls since last compaction suggestion. Consider running /compact if context is getting large." >&2
else
  echo "$COUNT" > "$COUNTER_FILE" 2>/dev/null || true
fi

exit 0
