Before committing changes, review all staged changes and check:

- **Language conventions**: All code, prompts, and comments must be English-only, no Chinese characters.
- **CSS impact**: Check if CSS changes affect global styles or other unrelated components. Grep for shared class names and selectors to verify scope.
- **Logic scope**: Verify that added/modified logic only affects the intended module, not the entire project. Check for changes to shared utils, global state, common configs, etc.
- **Dependency safety**: No new inline dependencies without checking ESM/CJS compatibility.

Report a pass/fail summary of all checks before proceeding with the commit.
