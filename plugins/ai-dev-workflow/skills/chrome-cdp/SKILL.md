---
name: chrome-cdp
description: Manage the lifecycle of a dedicated Chrome instance that browser MCP servers connect to over the DevTools Protocol (CDP on :9222, isolated profile). This manages the browser process, not the MCP tools themselves. Use when the user asks to start/stop/check that Chrome, says "use chrome mcp", "start the CDP chrome", "起一下 chrome mcp", "debug with chrome mcp", or asks for browser automation (open page, screenshot, inspect DOM, read console) without naming another browser tool.
user-invocable: true
disable-model-invocation: false
allowed-tools: Bash, Read
argument-hint: [start|stop|status]
---

# chrome-cdp

Launch, check, or stop a dedicated Chrome instance bound to Chrome DevTools Protocol on `127.0.0.1:9222`, used by the `chrome-devtools-remote` MCP server. Uses an isolated profile at `~/.chrome-mcp-profile` so it coexists with the user's daily Chrome.

## Actions

Argument from `$ARGUMENTS` (default `start` when empty):

- `start` — ensure MCP Chrome is running and reachable
- `stop` — terminate the MCP Chrome instance
- `status` — report current state without launching or killing

## start

1. **Probe** — check if CDP is already up:
   ```bash
   curl -s --max-time 2 http://localhost:9222/json/version
   ```
   If it returns JSON, skip to step 4 (already running).

2. **Launch** — **must use `open -na`** (not the binary path) to force a new instance, because the user's daily Chrome may be running:
   ```bash
   open -na "Google Chrome" --args \
     --remote-debugging-port=9222 \
     --user-data-dir=$HOME/.chrome-mcp-profile
   ```
   Pipe stderr/stdout nowhere — `open` detaches the child. Logs from Chrome itself go to `~/Library/Logs/Google/Chrome/`.

3. **Wait until ready** — poll up to 10× every 500ms:
   ```bash
   for i in $(seq 1 10); do
     curl -s --max-time 1 http://localhost:9222/json/version >/dev/null && break
     sleep 0.5
   done
   ```
   If it never answers, report failure and stop — do not retry blindly.

4. **Report state** (4 items, in this exact order):
   - **PID**: `pgrep -f "remote-debugging-port=9222" | head -1`
   - **Port**: 9222 (confirmed by `lsof -nP -iTCP:9222 -sTCP:LISTEN`)
   - **Profile**: `~/.chrome-mcp-profile`
   - **CDP URL**: `http://127.0.0.1:9222`

5. **Verify MCP channel** — call `mcp__chrome-devtools-remote__list_pages` once to confirm the MCP server is connected. If it fails, tell the user to `/mcp` → reconnect `chrome-devtools-remote`.

## stop

1. Find the main browser PID (parent, not renderer helpers):
   ```bash
   pgrep -f "Google Chrome.app/Contents/MacOS/Google Chrome.*remote-debugging-port=9222"
   ```
2. Send SIGTERM (graceful):
   ```bash
   pkill -f "Google Chrome.app/Contents/MacOS/Google Chrome.*remote-debugging-port=9222"
   ```
3. Confirm the port is released: `lsof -nP -iTCP:9222 -sTCP:LISTEN` should produce no output.
4. If still listening after 3 seconds, ask the user before escalating to SIGKILL (`pkill -9`).

Do **not** touch the user's daily Chrome (no user-data-dir match means different profile — leave it alone).

## status

Run and report in one pass:
```bash
pgrep -fl "remote-debugging-port=9222" | head -5
lsof -nP -iTCP:9222 -sTCP:LISTEN
curl -s --max-time 2 http://localhost:9222/json/version
```

Summarize as: running / not running, and whether the MCP endpoint responds.

## Known pitfalls (encode as rules, don't re-discover)

- **Never launch via the binary path** (`/Applications/Google Chrome.app/Contents/MacOS/Google Chrome ...`) when the user's daily Chrome is already running. macOS treats it as a duplicate launch, hands it to the existing process, and the debugging port is silently not opened. Always `open -na`.
- **Isolated profile is intentional** — `~/.chrome-mcp-profile` has no bookmarks/logins from the user's daily Chrome. If the user wants them, tell them to sign into their Google account inside the MCP Chrome window to sync. Do **not** switch to the default profile path (`~/Library/Application Support/Google/Chrome`) — it would force quitting their daily Chrome.
- **Don't kill by profile path alone** — match on `remote-debugging-port=9222` so the user's daily Chrome stays untouched.
- **One instance only** — if port 9222 is already listening, do not try to launch another. Reuse.
