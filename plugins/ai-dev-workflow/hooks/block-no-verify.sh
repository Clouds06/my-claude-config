#!/bin/bash
# PreToolUse(Bash) — hard gate.
#
# Refuses any git command that skips the pre-commit hooks. Weakening the gate is
# never the fix for a failing check; the failing check is the fix.
#
# Exit 0 = allow. Exit 2 = block and hand the reason back to Claude.

set -u
COMMAND=$(cat | python3 -c "
import json, sys
try:
    print(json.load(sys.stdin).get('tool_input', {}).get('command', ''))
except Exception:
    print('')
" 2>/dev/null)

case "$COMMAND" in
  *--no-verify*)
    echo "BLOCKED: --no-verify skips the pre-commit hooks. Fix what the hook reports instead of bypassing it." >&2
    exit 2
    ;;
esac

exit 0
