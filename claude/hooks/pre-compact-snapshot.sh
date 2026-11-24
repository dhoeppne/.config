#!/usr/bin/env bash
SESSION_KEY="${CLAUDE_SESSION_ID:-$(date +%Y%m%d)}"
SNAPSHOT_FLAG="/tmp/claude-snapshot-reminded-${SESSION_KEY}"

if [[ -f "$SNAPSHOT_FLAG" ]]; then
  exit 0
fi

# Own counter — independent of suggest-compact.sh
COUNT_FILE="/tmp/claude-snapshot-count-${SESSION_KEY}"
count=0
if [[ -f "$COUNT_FILE" ]]; then
  count=$(cat "$COUNT_FILE")
fi
count=$((count + 1))
echo "$count" > "$COUNT_FILE"

if [[ $count -ge 40 ]]; then
  touch "$SNAPSHOT_FLAG"
  echo '{"message": "💾 Context is getting large. Consider calling session_snapshot to preserve working state before your next /compact."}'
fi
