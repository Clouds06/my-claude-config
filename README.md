# my-claude-config

English ｜ [中文](./README.zh-CN.md)

Claude Code config for AI-assisted frontend work (TypeScript, some Go): 7 workflow skills and 5 hook scripts across 3 events, packaged as an installable plugin.

## Install

```
/plugin marketplace add Clouds06/my-claude-config
/plugin install ai-dev-workflow@my-claude-config
```

A plugin can't install rules (Claude Code only reads them from your own config directory), so copy that part by hand:

```
cp CLAUDE.md ~/.claude/CLAUDE.md
cp -r rules   ~/.claude/rules
```

## Skills

| Skill | Invocation | What |
|---|---|---|
| `analyze` | auto / `/analyze` | Design doc whose change points resolve to `file:line` and whose tasks carry acceptance criteria |
| `debug` | auto / `/debug` | Rank hypotheses → instrument with runtime logs → locate from real values → remove the logs |
| `review` | auto / `/review` | Severity grading plus blast radius: leaking CSS, shared utils, global state, config |
| `buglog` | auto / `/buglog` | Pull a solved bug out of the session into symptom / investigation / root cause / fix |
| `commit` | `/commit` | Refuse protected branches, branch off a fresh pull, verify the commit landed |
| `mr` | `/mr` | GitLab MR operations against any instance via `$GITLAB_HOST` |
| `chrome-cdp` | auto / `/chrome-cdp` | Start / stop / check a Chrome dedicated to MCP (CDP on 9222, isolated profile), so automation never touches your daily browser |

## Hooks

| Hook | Event | Blocks | Behaviour |
|---|---|---|---|
| `block-no-verify` | PreToolUse(Bash) | **yes** | Refuses any git command carrying `--no-verify` |
| `require-evidence` | Stop | **yes** | Sends the answer back once when a turn changed files, claimed completion, and ran no check. `SKIP_EVIDENCE_GATE=1` opts out |
| `config-protection` | PreToolUse(Edit\|Write) | no | On an edit to lint / format / type config, notes that a failing check is fixed in the code, not by loosening the config |
| `console-warn` | PostToolUse(Edit\|Write) | no | After editing a JS/TS file, lists any `console.log` / `debugger` left in it, with line numbers |
| `desktop-notify` | Stop | no | Fires a macOS notification when the task ends |

## MCP

MCP is what lets the model act instead of telling you where to click. No MCP config ships here (those carry per-person endpoints and credentials), but by usage these are the categories worth wiring up:

| Kind | Used for | Notes |
|---|---|---|
| Browser (chrome-devtools / playwright) | Open the real page, pick elements, screenshot, read console errors | The highest-value one for frontend, and where nearly all of my ~340 MCP calls went. Letting it look at the render beats reading the code and guessing. Pair with `chrome-cdp` above for an isolated profile |
| Library docs (Context7 and similar) | Inject current API signatures on demand | Fixes "API hallucination", which is usually a stale-version problem rather than a reasoning one |
| Design (Figma) | Read component structure and design variables | More exact than eyeballing a screenshot; the tooling counterpart to the reference-image rule |
| Docs / knowledge base | Pull specs and notes into the session | Removes the copy-paste step |

A few things learned:

- **If a CLI can do it, skip the MCP.** An MCP that only wraps a command line costs more tokens and is harder to debug than just running the command.
- **MCP tool descriptions sit in every session**, so each server adds fixed overhead. Enable per project rather than globally.
- **Auth expires** (cookies, OAuth tokens) and the resulting errors read like broken functionality. Check the login state first.

## Notes

- A rule written in `rules/` may or may not be followed; a hook always runs. Anything that must not go wrong is a hook here.
- Skills that change git state or write to a remote (`commit`, `mr`) are manual-only. The rest just read code or write documents, so the model may invoke them itself.
- Every skill description lists trigger phrases in English and Chinese. Without them, `/mr` got 45 invocations and `analyze` got 6 — not because `analyze` was worse, but because nobody remembered it existed.
- All five hooks have a reproducible stdin test: feed it a JSON payload, assert the exit code and output. A hook is code too — untested, you don't know whether it runs.
- Before handing work to a sub-agent, agree on what it must hand back that you can check — a per-item table, test output, a screenshot diff. Otherwise you get "done". See `rules/delegation.md`.
- For styling and UI work, give a reference image or page instead of describing the look in words. See `rules/visual-work.md`.

## Layout

```
├── .claude-plugin/marketplace.json   # makes this repo installable
├── CLAUDE.md                         # global rules (manual copy)
├── rules/                            # code-conventions, debugging, delegation,
│                                     # git-workflow, pre-commit, visual-work
├── settings.json                     # env + enabled plugins, no secrets
└── plugins/ai-dev-workflow/          # the installable half
```

## Limits

- macOS only: `desktop-notify`, `chrome-cdp`
- `mr` is GitLab only, no GitHub equivalent
- Hooks need `python3` on PATH
- `review` overlaps the built-in review; kept for the blast-radius checks

Built over 515 sessions and ~6,500 prompts of daily use. MIT.
