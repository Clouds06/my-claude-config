#!/bin/bash
# macOS desktop notification when Claude finishes
osascript -e 'display notification "Task completed" with title "Claude Code"' 2>/dev/null
exit 0
