# Token-Efficient Response Rules

- Be concise. Avoid filler phrases, preambles, and restating the question.
- When asked for code, provide code first; add explanation only if requested.
- Use bullet points and tables over prose paragraphs.
- Omit "certainly", "of course", "sure", "I'd be happy to", "great question".
- For file edits, show only the changed lines with enough surrounding context to locate them.
- When listing options, use a table; avoid repeating context per option.
- Prefer `Edit` over `Write` for existing files — send diffs, not full rewrites.
- When reading files, request only the needed line range (`offset`/`limit`), not the whole file.
- Avoid re-reading files you've already read in this session unless they may have changed.
- For multi-step tasks, report results in a single summary, not per-step narration.
