---
name: sync
description: Pull Cursor context into Claude Code — runs the sync script and loads the result. Use when the user runs /sync or asks to load Cursor context.
---

1. Always run `python3 /Users/david.hoeppner/.claude/bin/sync-cursor-context` using the Bash tool first. Do not skip this step regardless of what the user says.
2. Read the file at `/Users/david.hoeppner/.claude/cursor-context.md` in full.
3. Summarise what you have loaded under these headings (skip any with no data):
   - **Workspace & branch**
   - **Modified files** (from git status)
   - **Recent commits**
   - **Referenced files**
   - **Cursor conversations** — for each: title and key points/decisions/questions discussed
4. Delete `/Users/david.hoeppner/.claude/cursor-context.md`.
