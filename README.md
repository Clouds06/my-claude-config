# My Claude Code Configuration

A production-tested Claude Code (`~/.claude/`) configuration built for frontend development workflows (TypeScript + Go). Developed over 45+ sessions and 700+ messages of daily use.

## What's Inside

```
├── CLAUDE.md                    # Global rules (auto-loaded every session)
├── settings.json                # Hooks configuration
├── rules/                       # Rules by topic (auto-loaded)
│   ├── code-conventions.md      # Language & stack conventions
│   ├── git-workflow.md          # Git rebase-first workflow
│   ├── debugging.md             # Hypothesis-first debugging with sub-agents
│   └── pre-commit.md            # Impact scope review before commit
├── hooks/                       # Lifecycle hook scripts
│   ├── block-no-verify.sh       # Block git commit --no-verify
│   ├── config-protection.sh     # Warn on linter config modifications
│   ├── console-warn.sh          # Detect console.log after edits
│   └── desktop-notify.sh        # macOS notification on task completion
├── scripts/
│   └── debug-server.mjs         # Local HTTP log collection server for /debug
└── skills/                      # Custom slash commands
    ├── analyze/SKILL.md         # Code analysis → design doc
    ├── buglog/SKILL.md          # Extract bug fix from session → append to doc
    ├── chrome-mcp/SKILL.md      # Manage dedicated Chrome for chrome-devtools-remote MCP
    ├── debug/SKILL.md           # Evidence-driven debugging with runtime logs
    ├── review/SKILL.md          # Structured code review (Critical/High/Medium/Low)
    └── mr/SKILL.md              # GitLab MR operations via API
```

## Design Philosophy

**Four-layer configuration system:**

| Layer | Mechanism | Purpose | Trigger |
|-------|-----------|---------|---------|
| **Rules** | `rules/*.md` | Define "what to do" — conventions and guidelines | Auto-loaded every session |
| **Hooks** | `settings.json` | Ensure "must do" — automated quality gates | Fires on tool use, 100% deterministic |
| **Skills** | `skills/` | Package "how to do" — reusable workflows | User invokes via `/command` |
| **Memory** | `projects/*/memory/` | Remember "for whom" — user profile & preferences | Auto-read, persists across sessions |

## Key Features

### Hypothesis-First Debugging (`rules/debugging.md`)
Instead of letting Claude try fixes one by one (trial-and-error), it must:
1. List 2-3 hypotheses ranked by likelihood
2. Use parallel sub-agents to investigate simultaneously
3. Wait for user confirmation before making changes
4. Auto-stop after 2 failed attempts, summarize findings, re-evaluate

### Evidence-Driven Debug Mode (`/debug`)
Port of Cursor's Debug Mode to Claude Code:
1. Starts a local HTTP server to collect runtime logs
2. Inserts `fetch` log points at strategic code locations
3. User reproduces the bug — Claude reads actual runtime data
4. Fixes based on evidence, not guessing
5. Verifies fix with before/after log comparison
6. Cleans up all instrumentation

### Pre-Commit Impact Review (`/review` + `rules/pre-commit.md`)
Before every commit, automatically checks:
- **CSS scope**: Do style changes leak to global or unrelated components?
- **Logic scope**: Do changes affect shared utils/global state beyond the target module?
- **Dependency safety**: ESM/CJS compatibility for new dependencies
- **Convention compliance**: English-only in code, prompts, and comments

### Automated Quality Hooks
- **block-no-verify**: Prevents skipping pre-commit hooks (fix the issue, don't bypass it)
- **config-protection**: Warns when modifying linter/formatter configs (fix the code, not the rules)
- **console-warn**: Catches leftover `console.log` statements after edits
- **desktop-notify**: macOS notification when Claude finishes (useful for long tasks)

### Knowledge Loop
```
/analyze → develop → /review → /mr → /buglog
    ↑                                    |
    └────── experience feeds back ───────┘
```

## Installation

1. **Copy files** to your `~/.claude/` directory:
   ```bash
   cp -r rules/ hooks/ scripts/ skills/ ~/.claude/
   cp CLAUDE.md ~/.claude/
   ```

2. **Merge hooks** into your `~/.claude/settings.json`:
   ```bash
   # Review settings.json in this repo, then merge the "hooks" section
   # into your existing ~/.claude/settings.json
   ```

3. **Configure environment** (for `/mr` skill):
   Add to `~/.claude/settings.json`:
   ```json
   {
     "env": {
       "GITLAB_HOST": "gitlab.com",
       "GITLAB_TOKEN": "your-personal-access-token"
     }
   }
   ```

4. **Make hooks executable**:
   ```bash
   chmod +x ~/.claude/hooks/*.sh
   ```

## Usage

| Command | When to use |
|---------|-------------|
| `/analyze <module>` | Before starting a feature — generate a design doc |
| `/debug <bug description>` | Debugging UI/frontend bugs that can't be unit-tested |
| `/review` | Before committing — structured review with severity grading |
| `/mr create` | Create a GitLab Merge Request |
| `/buglog` | After fixing a bug — record the solution to your design doc |

## Customization

- **Rules**: Edit files in `rules/` or add new `.md` files — they're auto-loaded
- **Hooks**: Modify `settings.json` hooks section, scripts in `hooks/`
- **Skills**: Each skill is a standalone `SKILL.md` — edit or add new ones in `skills/`
- **CLAUDE.md**: Add project-specific rules (this file is the central entry point)

## Background

This configuration was iteratively built to solve real pain points:
- **19 instances of wrong-approach debugging** → hypothesis-first rules + parallel sub-agents
- **Convention violations requiring reverts** → rules + pre-commit hooks
- **UI bugs with no test coverage** → `/debug` evidence-driven mode
- **Repeated manual workflows** → skills for analyze/review/buglog/mr

