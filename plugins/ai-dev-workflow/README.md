# ai-dev-workflow

Workflow skills and quality gates for AI-assisted development. Installed as a Claude Code plugin.

```
/plugin marketplace add Clouds06/my-claude-config
/plugin install ai-dev-workflow@my-claude-config
```

## Skills

| Skill | Invocation | What it does |
|---|---|---|
| `analyze` | auto or `/analyze` | Maps the current implementation, then writes a design doc whose change points resolve to `file:line` and whose tasks carry acceptance criteria |
| `debug` | auto or `/debug` | Ranks hypotheses, instruments the code with runtime logs against a local collection server, locates the cause from real values, then removes the logs |
| `review` | auto or `/review` | Severity-graded review focused on blast radius: CSS leaking past its component, shared utils, global state, config |
| `buglog` | auto or `/buglog` | Extracts a solved bug from the session and appends symptom / investigation / root cause / fix to the matching design doc |
| `commit` | `/commit` only | Refuses protected branches, branches off a freshly pulled base, drafts the message from the diff, verifies the commit landed |
| `mr` | `/mr` only | GitLab MR operations against any instance via `$GITLAB_HOST` |
| `chrome-cdp` | auto or `/chrome-cdp` | Runs a dedicated CDP Chrome on an isolated profile so browser automation never touches your daily browser session |

Skills with side effects (`commit`, `mr`) are manual-only. Skills that only read, or only write documents, are model-invocable.

## Hooks

| Hook | Event | Kind |
|---|---|---|
| `block-no-verify.sh` | PreToolUse(Bash) | **Hard** — refuses any git command carrying `--no-verify` |
| `require-evidence.sh` | Stop | **Hard** — blocks once when a turn changed files and claimed completion without running a single check |
| `config-protection.sh` | PreToolUse(Edit\|Write) | Sensor — flags edits to lint/format/type config |
| `console-warn.sh` | PostToolUse(Edit\|Write) | Sensor — reports `console.log` / `debugger` left behind |
| `desktop-notify.sh` | Stop | macOS notification |

`require-evidence.sh` is deliberately narrow: it fires only when all three of "files changed", "completion claimed" and "no verification command ran" hold, so exploratory and question-answer turns are never interrupted. Escape hatch: `export SKIP_EVIDENCE_GATE=1`.

## Requirements

- `python3` on PATH (hooks parse their stdin payload with it)
- macOS for `desktop-notify.sh` and `chrome-cdp` (both degrade quietly elsewhere)
- `$GITLAB_TOKEN` / `$GITLAB_HOST` for `mr`; `$DOCS_DIR` optional for `analyze` and `buglog`, which fall back to `docs/` in the current repo
