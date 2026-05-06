# Global Claude Code Configuration

## Project Overview

Primary stack: TypeScript, with some Go backend services. Use TypeScript conventions and types throughout frontend code.

## Code Conventions

- This project uses English-only in all code, prompts, and comments. Never add Chinese text, keywords, or signal words to any source files.

## Code Simplicity

- Write the minimum code that solves the stated problem. No speculative features, no "flexibility" or configurability the user didn't ask for.
- Don't add error handling for scenarios that can't actually occur in this codebase. Trust internal code and framework guarantees; only validate at real system boundaries.
- Don't introduce abstractions for code used in only one place. Inline it.
- If your draft is significantly longer or more layered than the task seems to require, stop and ask whether the extra complexity is wanted before continuing.

## Surgical Edits

- When editing existing code, change only what's needed for the task. Don't reformat, rename, or "clean up" adjacent code, comments, or imports that weren't part of the request.
- Don't delete pre-existing dead code, commented-out blocks, or seemingly-redundant logic — they may exist for reasons not visible. Mention them in your summary instead of removing.
- Match the surrounding style even if you'd write it differently from scratch.
- Only remove imports, variables, or functions that YOUR changes orphaned, never pre-existing unused ones.

## Git Workflow

- Always use `git rebase` instead of `git merge` for integrating changes. Ask before choosing a git strategy if unclear.
- After `git commit --amend` or any rebase operation, always run `git log -1 --stat` to verify the amend/rebase actually took effect before pushing. Pre-commit hook failures can cause silent amend failures, leaving the old commit in place.
- Never commit directly on `develop`, `main`, or `master` branches. If currently on one of these branches, first pull the latest remote version (`git fetch && git pull`), then create a new feature branch before committing.

## File Targeting

- Before editing any file, if multiple similar files could be the intended target (e.g. settings panel vs main page, multiple config files), list the 2-3 candidates with their roles and ask the user to confirm before modifying.

## Debugging Guidelines

- When debugging UI/CSS issues, do NOT attempt multiple speculative fixes in sequence. Instead, ask the user to describe or screenshot the exact behavior first, then propose ONE targeted approach before making changes.
- When encountering errors, ask the user for clarification about the error source before attempting fixes. Do not assume which command or process caused an error.
- Before making any changes, list your top 2-3 hypotheses ranked by likelihood with supporting evidence. Wait for confirmation before investigating.
- When debugging unfamiliar modules or complex issues, first use sub-agents to explore the relevant codebase (search for related handlers, patterns, and dependencies), then report findings with file paths and a summary before making any changes.
- When multiple hypotheses exist, spawn parallel sub-agents to investigate each hypothesis simultaneously rather than trying them one by one. Each agent reports back evidence and confidence level, then pick the most likely root cause before fixing.
- If a fix attempt fails twice, stop and summarize: what has been tried, what was learned, and what the remaining hypotheses are. Re-evaluate the direction with the user before continuing. If the issue turns out to involve multiple files or unfamiliar modules, suggest running /analyze first.

## Remote Server Operations

- When editing files on a remote server via SSH, prefer writing content locally to /tmp/ then `scp` + execute, rather than using heredoc (`cat << 'EOF'`). Heredoc with zsh causes silent content corruption (especially curly braces in Python f-strings).
- When SSH connection is unstable or a command will take >30 seconds, give the user the command to execute themselves (in tmux/nohup) rather than attempting it via SSH. Format as a code block.

## Pre-Commit Review

Before committing changes, review all staged changes and check:

- **Language conventions**: All code, prompts, and comments must be English-only, no Chinese characters.
- **CSS impact**: Check if CSS changes affect global styles or other unrelated components. Grep for shared class names and selectors to verify scope.
- **Logic scope**: Verify that added/modified logic only affects the intended module, not the entire project. Check for changes to shared utils, global state, common configs, etc.
- **Dependency safety**: No new inline dependencies without checking ESM/CJS compatibility.
- Report a pass/fail summary of all checks before proceeding with the commit.
