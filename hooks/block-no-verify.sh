#!/bin/bash
# Block --no-verify on git commits
if echo "$TOOL_INPUT" | grep -q '\-\-no-verify'; then
  echo "BLOCKED: Do not skip pre-commit hooks. Fix the issue instead." >&2
  exit 2
fi
exit 0
