#!/bin/bash
# PostToolUse(Edit|Write) — sensor, not a gate.
#
# Debug logging is how you find a bug; leaving it in is how it reaches review.
# Reports console.log / debugger left in the file that was just edited.

set -u
INPUT=$(cat)

python3 - "$INPUT" <<'PY'
import json, os, re, sys

try:
    payload = json.loads(sys.argv[1])
except Exception:
    sys.exit(0)

path = payload.get("tool_input", {}).get("file_path", "")
if not path or not path.endswith((".ts", ".tsx", ".js", ".jsx", ".mjs", ".cjs", ".vue", ".svelte")):
    sys.exit(0)

PATTERN = re.compile(r"\b(console\.log|debugger)\b")
hits = []
try:
    with open(path, encoding="utf-8", errors="replace") as fh:
        for number, line in enumerate(fh, 1):
            if PATTERN.search(line):
                hits.append(f"{number}: {line.strip()[:100]}")
except OSError:
    sys.exit(0)

if hits:
    shown = "\n".join(hits[:5])
    more = f"\n… and {len(hits) - 5} more" if len(hits) > 5 else ""
    print(json.dumps({
        "systemMessage": (
            f"NOTE: debug output left in {os.path.basename(path)}:\n{shown}{more}\n"
            "Remove it before the change is reviewed, or say why it stays."
        )
    }))

sys.exit(0)
PY
