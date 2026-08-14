#!/bin/bash
# PreToolUse(Edit|Write) — sensor, not a gate.
#
# Editing a linter or formatter config while fixing code is usually the agent
# lowering the bar to make an error disappear. Sometimes it is legitimate, so
# this warns instead of blocking — but it puts the decision in front of a human.

set -u
INPUT=$(cat)

python3 - "$INPUT" <<'PY'
import json, os, sys

try:
    payload = json.loads(sys.argv[1])
except Exception:
    sys.exit(0)

path = payload.get("tool_input", {}).get("file_path", "")
name = os.path.basename(path)

WATCHED = (
    ".eslintrc", "eslint.config", "prettierrc", "prettier.config",
    "biome.json", "biome.jsonc", ".stylelintrc", "stylelint.config",
    "tsconfig.json", ".editorconfig",
)

if path and any(token in name for token in WATCHED):
    print(json.dumps({
        "systemMessage": (
            f"NOTE: {name} is a lint/format/type config. "
            "If this edit exists to silence an error, fix the code instead — "
            "say so explicitly if the config change is the real fix."
        )
    }))

sys.exit(0)
PY
