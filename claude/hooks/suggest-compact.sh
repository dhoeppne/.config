#!/usr/bin/env bash
SESSION_KEY="${CLAUDE_SESSION_ID:-$(date +%Y%m%d)}"
COUNT_FILE="/tmp/claude-tool-count-${SESSION_KEY}"
if [[ ! -f "$COUNT_FILE" ]]; then
  echo "0" > "$COUNT_FILE"
fi

count=$(($(cat "$COUNT_FILE") + 1))
echo "$count" > "$COUNT_FILE"

threshold="${COMPACT_THRESHOLD:-50}"
if [[ $count -eq $threshold ]]; then
  echo '{"message": "⚡ You have made '"$count"' tool calls this session. Consider running /compact at the next logical boundary (phase transition, milestone, or task switch)."}'
elif [[ $count -gt $threshold ]] && [[ $(( (count - threshold) % 25 )) -eq 0 ]]; then
  echo '{"message": "⚡ '"$count"' tool calls. If context feels heavy, /compact at the next natural break."}'
fi
