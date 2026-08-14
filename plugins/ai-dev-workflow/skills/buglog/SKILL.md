---
name: buglog
description: "Summarise a bug that was just solved in this session and append it to the matching design document's 'Issue log' section. Use right after a fix lands, or when the user says: 'log this bug', 'record what we just fixed', 'write this up', 'append to the issue log', '记一下这个 bug', '把刚才那个问题记下来', '复盘一下这个 bug'. Reads the fix out of the current conversation — never asks the user to describe it again."
user-invocable: true
disable-model-invocation: false
allowed-tools: Read, Grep, Glob, Bash, Write, Edit, Agent
argument-hint: "[keyword of the target document, optional]"
effort: default
---

Invoked after a bug has been solved. Pull the facts out of the conversation and file them.

## 1. Extract

Summarise from the current session — **do not ask the user to restate anything**:

- **Symptom** — what the bug looked like
- **Investigation** — how it was located; the judgements and inferences that mattered
- **Root cause** — why it happened, and the underlying mechanism
- **Fix** — the approach and direction, not the code

## 2. Locate the document

- Documents live in `$DOCS_DIR` when that variable is set (resolve it with `echo $DOCS_DIR` first — never use the literal string), otherwise in `docs/` in the current repository
- If `$ARGUMENTS` is given, match it against filenames in that directory
- If not, infer the document from the feature area the bug belongs to
- If several documents match, list them and let the user pick
- If none match, ask which document to append to

## 3. Append

- Check whether the document already has an `## Issue log` section
  - **Yes** — append at the end of it, continuing the existing numbering
  - **No** — create `## Issue log` at the end of the document
- One entry per bug:

```markdown
### {n}. {one-line summary}

- **Symptom**: {what was observed}
- **Investigation**: {the key judgements that located it}
- **Root cause**: {cause and the underlying mechanism}
- **Fix**: {approach and direction}
```

## Rules

- Show the reasoning, not the code. This log exists to capture how the problem was cornered.
- Root cause means the mechanism, not "line 42 was wrong".
- The fix section describes direction; it does not paste diffs.
- Keep entries short and exact. No filler.
- Match the surrounding style of the document.
- Print the entry for confirmation before writing it.
