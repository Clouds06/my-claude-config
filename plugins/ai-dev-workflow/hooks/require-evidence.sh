#!/bin/bash
# Stop hook — the second hard gate.
#
# Blocks once when this turn (a) changed code, (b) claimed to be finished, and
# (c) never ran a single verification command. "It's done" without machine
# evidence is the most expensive failure mode of AI-assisted coding: it moves
# verification from the agent to whoever reads the diff next.
#
# Deliberately narrow. It stays silent unless all three conditions hold, so a
# pure question-answer turn or an exploratory turn is never interrupted.
#
# Escape hatch: export SKIP_EVIDENCE_GATE=1 when verification genuinely cannot
# run (no test runner, remote-only environment, work in progress).
#
# Exit 0 = allow stop. Exit 2 = block once and hand the message back to Claude.

set -u
[ "${SKIP_EVIDENCE_GATE:-0}" = "1" ] && exit 0

INPUT=$(cat)

python3 - "$INPUT" <<'PY'
import json, re, sys

def allow():
    sys.exit(0)

try:
    payload = json.loads(sys.argv[1])
except Exception:
    allow()

# Already re-entered after a previous block: never loop.
if payload.get("stop_hook_active"):
    allow()

path = payload.get("transcript_path")
if not path:
    allow()

try:
    with open(path, encoding="utf-8", errors="replace") as fh:
        lines = fh.readlines()
except OSError:
    allow()

# Only inspect the current turn: everything after the last user message.
turn = []
for line in reversed(lines):
    turn.append(line)
    try:
        entry = json.loads(line)
    except Exception:
        continue
    if entry.get("type") == "user":
        break
blob = "".join(turn)

EDIT_TOOLS = re.compile(r'"name"\s*:\s*"(Edit|Write|NotebookEdit)"')
if not EDIT_TOOLS.search(blob):
    allow()  # nothing was changed, nothing to verify

# The Chinese literals below are intentional and are the one exception to the
# English-only source rule: these are natural-language patterns to match against
# what the model actually writes. Drop them and the gate stops catching any
# completion claim made in Chinese.
CLAIM = re.compile(
    r"已完成|已修复|修好了|搞定|完成了|已实现|可以用了|已验证|都通过了"
    r"|all tests pass|tests? (now )?pass|works now|is now fixed|now fixed"
    r"|implementation (is )?complete|successfully (fixed|implemented|updated)",
    re.I,
)
if not CLAIM.search(blob):
    allow()  # no completion claim, nothing to hold to account

VERIFY = re.compile(
    r"\b(tsc|vitest|jest|pytest|playwright|eslint|biome|stylelint|shellcheck)\b"
    r"|\b(npm|pnpm|yarn|bun)\s+(run\s+)?(test|lint|typecheck|type-check|build|check)\b"
    r"|\b(go|cargo)\s+(test|build|vet)\b"
    r"|\bmake\s+(test|lint|check|build)\b",
    re.I,
)
if VERIFY.search(blob):
    allow()  # evidence exists

sys.stderr.write(
    "EVIDENCE GATE: this turn changed files and claimed to be finished, but no "
    "verification command ran.\n"
    "Run the project's own check (tests / type-check / lint / build, or a "
    "screenshot for UI work), report the actual output, and only then call it "
    "done. If verification genuinely cannot run here, say so explicitly instead "
    "of implying it passed.\n"
)
sys.exit(2)
PY

exit $?
