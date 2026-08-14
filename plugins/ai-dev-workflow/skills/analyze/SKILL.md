---
name: analyze
description: "Analyse an existing feature area and produce a structured design document that an AI can execute against — dimension-by-dimension design plus an acceptance-checked task list. Use when the user asks to plan a feature before writing code, wants a design doc, wants the current implementation mapped out, or says: 'analyse this module', 'write a design doc', 'plan this feature', 'map the current implementation', '出个方案', '分析一下这块代码', '先设计再写', '拆成任务'. Not for writing the code itself, and not for debugging (use debug for that)."
user-invocable: true
disable-model-invocation: false
allowed-tools: Read, Grep, Glob, Bash, Write, Agent
argument-hint: <feature or module description>
effort: max
---

The user describes a feature area or a requirement. Produce a **design document meant to be executed by an AI**, not read as prose. The quality of this document decides the quality of everything built from it.

## Principles

1. **The document is a specification for an executor**, not an essay. High information density, exact locations, explicit stop boundaries.
2. **Every change point must resolve to `file:line` or `file#funcName`**; new files must carry a full path. "Modify the relevant files" is never acceptable.
3. **Tasks must be self-contained** — independently executable, independently acceptable, so the executor can finish one task and stop for review.
4. **Dimensions are elastic.** Required ones are always written; situational ones are written when the feature touches them; optional ones only when they matter.

## Process

### 1. Analyse the current state

- Locate the relevant code with Grep / Glob / Read
- For a large surface, run one round of parallel exploration with Agent first, then read the specific files
- Map: implementation logic, data flow, module dependencies, call relationships
- This becomes the "Current state" section

### 2. Design, dimension by dimension

Consider each dimension explicitly and state whether it applies:

- **Data flow / business flow** — the full path from user action to UI feedback
- **Failure and edge states** — loading / empty / error / permission / timeout / concurrency
- **Component breakdown** — if UI is involved: tree, responsibilities, communication
- **State management** — if data is involved: local / global / persisted / server ownership
- **API dependencies** — if a backend is involved: endpoints, fields, error states, priority
- **Routing and entry points** — if navigation is involved: routes, menu entries, URL params
- **Other** — as needed: performance, i18n, compatibility, permissions, analytics, test strategy

### 3. Produce the task list

Break the design into executable units:

- Tag each task `[priority P0/P1/P2, dependencies]`
- List the exact files involved
- State the boundary explicitly ("do X only; do not touch Y")
- Give acceptance criteria as a checklist, at least 2–3 items

### 4. Write the document

Follow the template below. Tell the user the intended filename, get confirmation, then write it to `$DOCS_DIR` if that variable is set (resolve it with `echo $DOCS_DIR` first — never write the literal string), otherwise to `docs/` in the current repository.

---

## Document template (follow exactly)

```markdown
# <feature> — design

## 1. Background and requirement
- Goal (1–2 sentences)
- User scenario
- In scope / explicitly out of scope

## 2. Current state
- Where the relevant code lives (annotate with `file:line`)
- How it works today
- What exists / what is missing
- Module dependencies involved

## 3. Design

### 3.1 Data flow / business flow  [required]
The full path from trigger to feedback:
user action → state change → API call → data write-back → UI update

### 3.2 Failure and edge states  [required]
| Case | Handling |
|------|----------|
| loading | ... |
| empty | ... |
| error | ... |
| insufficient permission | ... |
| timeout | ... |
| concurrent / duplicate submit | ... |

### 3.3 Component breakdown  [when UI is involved]
- Component tree (parent/child)
- Responsibilities, props, emits per component
- Generic vs domain components

### 3.4 State management  [when data is involved]
| State | Kind | Owner | Lifecycle |
|-------|------|-------|-----------|
| xxx | local/global/persisted/server | component/store/localStorage | init/update/cleanup |

### 3.5 API dependencies  [when a backend is involved]
| Endpoint | Method | Purpose | Blocking |
|----------|--------|---------|----------|
| `/api/xxx` | GET | ... | P0 |
Key fields and agreed error states

### 3.6 Routing and entry points  [when navigation is involved]
- New / changed routes
- Menu entry
- URL parameter design

### 3.7 Change map  [required]
Precise to the line:
- `src/xxx/yyy.ts:42` — modify `handleXxx`, add a `status` parameter
- `src/xxx/zzz.tsx` (new) — StatusFilter component
- `src/store/xxx.ts:15` — extend the `filters` field

### 3.8 Other considerations  [as needed]
performance / i18n / compatibility / permissions / analytics / tests

## 4. Tasks

### T1: <title>  [P0, no dependencies]
- **Files**: `a.ts`, `b.tsx`
- **Boundary**: do X only; do not touch Y or Z
- **Acceptance**:
  - [ ] verifiable criterion 1
  - [ ] verifiable criterion 2
  - [ ] verifiable criterion 3

### T2: <title>  [P0, depends on T1]
...

## 5. Risks and open questions
- ⚠️ Is backend field `xxx` stable — confirm with the backend owner
- ⚠️ Permission logic — not specified in the requirement, needs product input
- ⚠️ Expected data volume — above 1000 rows, virtual scrolling is needed
```

---

## Hard constraints

- ❌ No anchorless phrasing such as "modify the relevant files" or "improve the xxx logic"
- ❌ No unverifiable acceptance criteria such as "implement the feature"
- ❌ The design section must never be one or two paragraphs of prose; it is written per dimension
- ✅ Dimensions that do not apply may be dropped, but the required ones (data flow, failure states, change map) are always written
- ✅ Every change point must be directly Read-able without a Grep hunt
- ✅ Open questions must carry `⚠️` so they can be scanned later

## Filenames

Derive from the feature, hyphenated: `user-permissions-design.md`, `excel-export-design.md`, `comment-system-refactor-design.md`.

## Input

$ARGUMENTS
