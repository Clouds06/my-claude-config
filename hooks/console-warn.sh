#!/bin/bash
# Warn about console.log in edited JS/TS files
FILE_PATH=$(echo "$TOOL_INPUT" | python3 -c "import sys,json; print(json.load(sys.stdin).get('file_path',''))" 2>/dev/null)
if [ -n "$FILE_PATH" ] && echo "$FILE_PATH" | grep -qE '\.(ts|tsx|js|jsx)$'; then
  MATCHES=$(grep -n 'console\.log' "$FILE_PATH" 2>/dev/null | head -5)
  if [ -n "$MATCHES" ]; then
    echo "WARNING: console.log found in $FILE_PATH:" >&2
    echo "$MATCHES" >&2
  fi
fi
exit 0
