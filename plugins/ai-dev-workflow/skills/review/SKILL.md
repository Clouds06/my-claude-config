---
name: review
description: "Review staged or recent changes with severity grading (Critical/High/Medium/Low) and, specifically, blast-radius analysis: does this CSS leak past its component, does this shared util change behaviour elsewhere, does this touch global state or config. Use before committing, or when the user says: 'review this', 'check my changes', 'did I break anything else', '看下这个改动', '影响范围有多大', '提交前检查一下'. Complements the built-in code review by focusing on scope leakage rather than line-level correctness."
user-invocable: true
disable-model-invocation: false
allowed-tools: Bash, Read, Grep, Glob, Agent, Edit
argument-hint: [commit range or file, optional]
effort: default
---

When the user invokes this skill, perform a structured code review on recent changes.

## 1. Determine Review Scope

- If `$ARGUMENTS` is provided, use it as the review target (file path, commit range, or branch)
- If no arguments, review all staged changes (`git diff --cached`)
- If nothing is staged, review the last commit (`git diff HEAD~1`)

## 2. Collect Changes

```bash
# Get the list of changed files
git diff --cached --name-only  # or adjust based on scope
# Get the full diff
git diff --cached
```

## 3. Structured Review

Review each changed file and categorize findings by severity:

### Critical
Issues that will cause bugs, data loss, or security vulnerabilities:
- Logic errors, race conditions, null pointer risks
- Security issues (XSS, injection, hardcoded secrets)
- Data loss risks

### High
Issues that violate project conventions or affect other modules:
- CSS changes that leak to global styles or unrelated components
- Logic changes that affect shared utils, global state, or modules beyond the target
- Language convention violations (Chinese text in English-only codebase)
- Git workflow violations (merge instead of rebase)

### Medium
Code quality issues:
- Duplicated code, poor naming
- Missing error handling at system boundaries
- ESM/CJS compatibility issues with new dependencies

### Low
Style and readability suggestions:
- Minor readability improvements
- Non-critical code organization

## 4. Output Format

Present findings as a checklist:

```
## Review Summary

**Scope**: [files reviewed]
**Verdict**: PASS / PASS WITH WARNINGS / NEEDS FIX

### Critical (X issues)
- [ ] [file:line] Description of the issue

### High (X issues)
- [ ] [file:line] Description of the issue

### Medium (X issues)
- [ ] [file:line] Description of the issue

### Low (X issues)
- [ ] [file:line] Description of the issue
```

## 5. Impact Scope Check

Always include an impact scope section:

```
### Impact Scope
- **CSS**: [Global styles affected? Shared class names used?]
- **Logic**: [Shared utils/global state/common configs modified?]
- **Dependencies**: [New dependencies added? ESM/CJS compatible?]
- **Other modules**: [Any changes that could affect code outside the target module?]
```

## Notes

- Focus on real issues, not nitpicks
- If no issues found at a severity level, omit that section
- For Critical and High issues, explain why and suggest a fix direction
- Do NOT auto-fix — only report findings for the user to decide
