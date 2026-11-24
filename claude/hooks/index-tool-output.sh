#!/usr/bin/env bash
# This hook does NOT index automatically — it nudges Claude to call
# index_tool_output via the wd-context MCP when output is large enough
# to be worth caching for later search_tool_outputs retrieval.
input=$(cat)
tool_name=$(echo "$input" | jq -r '.tool_name // empty' 2>/dev/null)
output_len=$(echo "$input" | jq -r '.output // "" | length' 2>/dev/null)

if [[ "$output_len" -gt 500 ]] && [[ "$tool_name" =~ ^(Read|Bash|Grep)$ ]]; then
  echo '{"message": "📋 Large tool output detected. Consider calling index_tool_output to cache for later search_tool_outputs retrieval."}'
fi
