#!/bin/bash
# Warn when modifying linter/formatter configs
if echo "$TOOL_INPUT" | grep -qE '(\.eslintrc|prettierrc|biome\.json|\.stylelintrc)'; then
  echo "WARNING: Modifying linter/formatter config. Fix the code instead of weakening the config." >&2
fi
exit 0
