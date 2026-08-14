---
name: commit
description: "Commit the current work safely: refuse to commit on a protected branch, branch off the freshly pulled base, draft the message from the diff, verify the commit landed, and push only when explicitly asked. Invoke with /commit — deliberately manual, because it mutates git state."
user-invocable: true
disable-model-invocation: true
allowed-tools: Bash, Read, Grep, Glob
argument-hint: "[--push] [--branch=<name>] [description]"
---

You are the commit assistant. Handle the commit according to the current branch state, and never commit onto a protected branch.

## Principles

1. **Never commit directly on `develop`, `main` or `master`**
2. **Pushing is not the default** — only push on an explicit request or `--push`
3. **Always pull before branching** — so the new branch is not based on a stale base
4. **Infer the branch name** from the diff or the user's description, show it for confirmation; never ask "what should I call it?"

## Flow

### Step 1: Check the current branch

```bash
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
```

### Step 2: Branch decision

**Case A — on `develop` / `main` / `master`**

Do not commit here. Create a feature branch first:

1. Tell the user they are on a protected branch and a feature branch will be created
2. **Infer the name** (do not ask):
   - Priority 1: `--branch=<name>` from `$ARGUMENTS`
   - Priority 2: the user's description in `$ARGUMENTS` (e.g. "fix the xxx bug" → `fix/xxx-bug`)
   - Priority 3: read `git diff` and `git status`, and name it from the changed paths, key functions and the nature of the change
   - Convention: `feat/<short>`, `fix/<short>`, `docs/<short>`, `refactor/<short>`, `chore/<short>`
3. Show the proposed name and let the user override
4. Pull the latest protected branch first:
   ```bash
   git fetch && git pull
   ```
   If the pull fails (conflicts, or uncommitted local changes), stop and report — let the user resolve it
5. Create the branch from the updated base:
   ```bash
   git checkout -b <new-branch>
   ```

**Case B — already on a feature branch**

Continue; no new branch needed.

### Step 3: Show the changes and draft a message

```bash
git status
git diff --staged    # if nothing is staged, show git diff as well
```

1. If nothing is staged but there are unstaged changes: show them, and ask whether to `git add` everything or specific files only
2. Draft the message in the project's existing style (check `git log --oneline -10`)
3. Show the proposed message and wait for confirmation or edits

### Step 4: Commit

```bash
git commit -m "<message>"
```

**Verify immediately afterwards:**

```bash
git log -1 --stat
```

Show it so the user can confirm the contents landed. If a pre-commit hook failed and the commit did not happen, say so plainly and stop — do not retry automatically and do not reach for `--no-verify`.

### Step 5: Push (only when asked)

**No push by default.** Push only when:

- `--push` was passed in `$ARGUMENTS`
- the user explicitly said "push" / "send it to the remote"
- the user confirmed a push during the exchange

If pushing:

```bash
# new branch — set up tracking
git push -u origin <current-branch>
# branch that already tracks
git push
```

**Never force-push** unless the user asks for it and the reason has been confirmed.

## Arguments

`$ARGUMENTS` may contain:

- `--push` — push after committing
- `--branch=<name>` — use this name when creating a branch (overrides inference)
- anything else — treated as the change description (used for the branch name and the commit message)

## Rules

- Never `git add -A` or `git add .` unless the user explicitly asked for everything. Prefer adding by filename so `.env`, credentials and scratch files cannot slip in
- Any add that would include `.env`, `credentials`, `*.key`, `id_rsa` or a large binary must be flagged to the user first
- Never `--no-verify`. If a hook fails, stop and report
- If the branch already tracks an upstream but is several commits ahead with amended or rebased history, warn before pushing — it may need a force-push, which requires explicit confirmation

## Input

$ARGUMENTS
