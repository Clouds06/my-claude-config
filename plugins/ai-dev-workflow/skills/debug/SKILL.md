---
name: debug
description: "Evidence-driven debugging with runtime log instrumentation — rank hypotheses, insert logs, reproduce, analyse the real values, fix, verify, remove the logs. Use when a bug's cause is not obvious from reading the code, when a previous guess already failed, or when the user says: 'debug this', 'why is this happening', 'add logging and find out', 'it fails only at runtime', '查一下为什么', '插日志排查', '别猜，找证据'. Never fix without log evidence."
user-invocable: true
disable-model-invocation: false
allowed-tools: Bash, Read, Write, Edit, Grep, Glob, Agent
argument-hint: <bug description>
effort: max
---

# Evidence-Driven Debug Mode

Use runtime log instrumentation to debug issues with actual evidence instead of guessing. **Never fix without log evidence.**

## Workflow

### Phase 1: Setup & Hypotheses

1. **Start the debug log server** (if not already running):
   ```bash
   node "${CLAUDE_PLUGIN_ROOT}/scripts/debug-server.mjs" &
   ```
   Parse the JSON output to get `sessionId`, `ingestUrl`, and `logFile`.

2. **Analyze the bug** described in `$ARGUMENTS` and formulate **3-5 hypotheses** about the root cause. Present them to the user ranked by likelihood.

### Phase 2: Instrument Code

3. **Insert log points** at strategic locations based on the hypotheses. Each log point is a `fetch` call wrapped in `// #region debug-log` ... `// #endregion`:

   For **JavaScript/TypeScript** (browser or Node):
   ```typescript
   // #region debug-log
   fetch('INGEST_URL', {
     method: 'POST',
     headers: { 'Content-Type': 'application/json', 'X-Debug-Session-Id': 'SESSION_ID' },
     body: JSON.stringify({
       sessionId: 'SESSION_ID',
       location: 'file.tsx:lineNumber',
       message: 'Description of what is being logged',
       data: { /* relevant variables */ },
       hypothesisId: 'A',
       timestamp: Date.now()
     })
   }).catch(() => {});
   // #endregion
   ```

   Replace `INGEST_URL` and `SESSION_ID` with actual values from step 1.

   **Where to insert logs (choose based on hypotheses):**

   | Location | Purpose |
   |----------|---------|
   | Function entry | Capture input arguments |
   | Function exit / return | Capture return value |
   | Before/after key operations | Track state changes |
   | if/else branches | Confirm which path executed |
   | State updates (setState, atom writes) | Track state transitions |
   | Event handlers | Confirm if/when events fire |
   | API call responses | Capture response data |

4. **Clear the log file** before each reproduction:
   ```bash
   curl -X DELETE http://127.0.0.1:PORT/logs
   ```

### Phase 3: Reproduce & Analyze

5. **Ask the user to reproduce the bug.** Wait for them to confirm reproduction is complete.

6. **Read and analyze the logs:**
   ```bash
   cat LOG_FILE
   ```
   Or:
   ```bash
   curl http://127.0.0.1:PORT/logs
   ```

   For each hypothesis, check:
   - Does the log evidence support or refute it?
   - What was the actual execution path?
   - What values were unexpected?

7. **Present findings** to the user:
   - Which hypotheses are confirmed/refuted by evidence
   - The identified root cause with log evidence
   - Proposed fix

### Phase 4: Fix & Verify

8. **Implement the fix.** Keep all debug logs in place — do NOT remove them yet.

9. **Clear logs again**, ask the user to reproduce, then read the new logs to verify:
   - The root cause no longer appears
   - The expected behavior is confirmed in logs

10. **Present verification results** to the user.

### Phase 5: Cleanup

11. Only after the user confirms the fix works, **remove all debug instrumentation**:
    ```bash
    # Find and show all debug log regions
    grep -rn '#region debug-log' . --include='*.ts' --include='*.tsx' --include='*.js' --include='*.jsx'
    ```
    Remove each `// #region debug-log` ... `// #endregion` block.

12. **Stop the debug server:**
    ```bash
    curl http://127.0.0.1:PORT/status  # check if running
    kill $(lsof -ti:PORT) 2>/dev/null   # stop server
    ```

## Key Principles

- **NEVER fix without log evidence** — always reproduce and read logs first
- **Keep logs after fix** — remove only after verification succeeds
- **Clear logs before each reproduction** — avoid mixing old and new data
- **One hypothesis per log point** — tag each log with `hypothesisId` for traceability
- **Logs must be non-breaking** — always `.catch(() => {})`, wrap in `#region` for folding
- **Minimal instrumentation** — only log what hypotheses require, don't scatter logs everywhere

## Input

$ARGUMENTS
