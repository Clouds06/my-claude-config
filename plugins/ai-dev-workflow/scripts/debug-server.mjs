#!/usr/bin/env node
/**
 * Debug Log Collection Server
 * Receives runtime logs from instrumented code via HTTP POST.
 * Writes NDJSON (one JSON per line) to a session-specific log file.
 *
 * Usage: node debug-server.mjs [port] [session-id]
 * Default: port=7486, session-id=auto-generated
 */

import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';

const port = parseInt(process.argv[2]) || 7486;
const sessionId = process.argv[3] || crypto.randomBytes(3).toString('hex');
const logDir = path.join(process.env.HOME, '.claude', 'debug-logs');
const logFile = path.join(logDir, `debug-${sessionId}.log`);
const ingestPath = `/ingest/${sessionId}`;

fs.mkdirSync(logDir, { recursive: true });

const server = http.createServer((req, res) => {
  // CORS headers for browser fetch
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, X-Debug-Session-Id');

  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    res.end();
    return;
  }

  if (req.method === 'GET' && req.url === '/status') {
    const exists = fs.existsSync(logFile);
    const lineCount = exists ? fs.readFileSync(logFile, 'utf-8').trim().split('\n').filter(Boolean).length : 0;
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ sessionId, port, logFile, lineCount }));
    return;
  }

  if (req.method === 'GET' && req.url === '/logs') {
    if (!fs.existsSync(logFile)) {
      res.writeHead(200, { 'Content-Type': 'text/plain' });
      res.end('');
      return;
    }
    res.writeHead(200, { 'Content-Type': 'application/x-ndjson' });
    fs.createReadStream(logFile).pipe(res);
    return;
  }

  if (req.method === 'DELETE' && req.url === '/logs') {
    if (fs.existsSync(logFile)) fs.writeFileSync(logFile, '');
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ cleared: true }));
    return;
  }

  if (req.method === 'POST' && req.url === ingestPath) {
    let body = '';
    req.on('data', chunk => { body += chunk; });
    req.on('end', () => {
      try {
        const data = JSON.parse(body);
        data._receivedAt = Date.now();
        fs.appendFileSync(logFile, JSON.stringify(data) + '\n');
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end('{"ok":true}');
      } catch (e) {
        res.writeHead(400, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ error: 'Invalid JSON' }));
      }
    });
    return;
  }

  res.writeHead(404);
  res.end('Not found');
});

server.listen(port, '127.0.0.1', () => {
  // Output session info as JSON for the skill to parse
  console.log(JSON.stringify({
    sessionId,
    port,
    logFile,
    ingestUrl: `http://127.0.0.1:${port}${ingestPath}`,
    statusUrl: `http://127.0.0.1:${port}/status`,
    logsUrl: `http://127.0.0.1:${port}/logs`,
    clearUrl: `http://127.0.0.1:${port}/logs`
  }));
});

// Graceful shutdown
process.on('SIGINT', () => { server.close(); process.exit(0); });
process.on('SIGTERM', () => { server.close(); process.exit(0); });
