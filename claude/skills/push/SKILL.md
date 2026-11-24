---
name: push
description: Push current Claude Code session context to Cursor. Use when the user runs /push or wants to send context to Cursor.
---

Write a context summary to `/Users/david.hoeppner/.claude/claude-context.md` using the Write tool.

The file should contain:

```
<!-- claude-context pushed: <current datetime> -->

## Session Summary
<2-4 sentences on what was discussed and decided>

## Current State
<what is in progress, what was just completed>

## Key Decisions / Findings
<bullet points of anything Cursor won't know — design choices, root causes found, approaches agreed on>

## Modified Files
<list any files edited this session with one-line descriptions>

## Open Questions / Next Steps
<anything unresolved or that needs follow-up in Cursor>
```

Only include sections that have content. After writing the file, tell the user:
"Context written — press **Cmd+Shift+K** in Cursor to load it into chat."
