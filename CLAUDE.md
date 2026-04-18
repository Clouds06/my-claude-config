# Global Claude Code Configuration

## Project Overview

Primary stack: TypeScript, with some Go backend services. Use TypeScript conventions and types throughout frontend code.

## Code Conventions

- This project uses English-only in all code, prompts, and comments. Never add Chinese text, keywords, or signal words to any source files.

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
