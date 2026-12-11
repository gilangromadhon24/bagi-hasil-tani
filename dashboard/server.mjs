#!/usr/bin/env node
// Dashboard mobile-app-builder: Node murni, tanpa dependensi.
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { execFile } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const argi = process.argv.indexOf('--project');
const ROOT = path.resolve(argi > 0 ? process.argv[argi + 1] : path.join(here, '..'));
const PORT = Number(process.env.PORT || 4000);
const B = path.join(ROOT, '.builder');

const TYPES = {
  '.html': 'text/html; charset=utf-8', '.css': 'text/css; charset=utf-8', '.png': 'image/png',
  '.jpg': 'image/jpeg', '.pdf': 'application/pdf', '.md': 'text/markdown; charset=utf-8',
  '.log': 'text/plain; charset=utf-8', '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml', '.txt': 'text/plain; charset=utf-8', '.js': 'text/javascript',
};
const ALLOWED = ['.builder/artifacts', '.builder/logs', 'design', 'promo', 'docs']
  .map((p) => path.join(ROOT, p));

const inside = (p, base) => p === base || p.startsWith(base + path.sep);
const json = (res, obj, code = 200) => {
  res.writeHead(code, { 'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store' });
  res.end(JSON.stringify(obj));
};
const tail = (file, n) => {
  try { return fs.readFileSync(file, 'utf8').split(/\r?\n/).filter(Boolean).slice(-n); } catch { return []; }
};

const clients = new Set();
let pending = new Set();
let timer = null;
const notify = (area) => {
  pending.add(area);
  clearTimeout(timer);
  timer = setTimeout(() => {
    const areas = [...pending]; pending = new Set();
    for (const c of clients) c.write(`event: update\ndata: ${JSON.stringify(areas)}\n\n`);
  }, 300);
};
const watch = (sub, fn) => {
  const p = path.join(ROOT, sub);
  try {
    fs.mkdirSync(p, { recursive: true });
    fs.watch(p, { recursive: true }, (_e, f) => {
      const rel = (f || '').toString().replace(/\\/g, '/');
      const area = fn(rel);
      if (area) notify(area);
    });
  } catch (e) { console.error('watch gagal', sub, e.message); }
};
watch('.builder', (f) => {
  if (f.startsWith('artifacts/live')) return null;
  if (f.startsWith('logs')) return 'log';
  return 'status';
});
watch('design', () => 'design');
watch('promo', () => 'promo');
watch('docs', () => 'docs');
setInterval(() => { for (const c of clients) c.write(': hb\n\n'); }, 15000);

http.createServer((req, res) => {
  const u = new URL(req.url, 'http://x');
  const p = decodeURIComponent(u.pathname);
  if (p === '/') {
    res.writeHead(200, { 'content-type': TYPES['.html'], 'cache-control': 'no-store' });
    return res.end(fs.readFileSync(path.join(here, 'index.html')));
  }
  if (p === '/api/status') {
    let status = null;
    try { status = JSON.parse(fs.readFileSync(path.join(B, 'status.json'), 'utf8')); } catch {}
    const events = tail(path.join(B, 'events.jsonl'), 300).map((l) => { try { return JSON.parse(l); } catch { return null; } }).filter(Boolean);
    let logs = [];
    try { logs = fs.readdirSync(path.join(B, 'logs')).filter((f) => f.endsWith('.log')).map((f) => '.builder/logs/' + f); } catch {}
    return json(res, { status, events, logs });
  }
  if (p === '/api/log') {
    const rel = u.searchParams.get('path') || '';
    const abs = path.resolve(ROOT, rel);
    if (!inside(abs, path.join(B, 'logs'))) return json(res, { error: 'ditolak' }, 403);
    return json(res, { path: rel, lines: tail(abs, Number(u.searchParams.get('lines') || 300)) });
  }
  if (p === '/api/git') {
    return execFile('git', ['log', '-n', '30', '--date=iso', '--pretty=format:@@%h|%ad|%s', '--name-status'], { cwd: ROOT }, (err, out) => {
      if (err) return json(res, { commits: [] });
      const commits = out.split('@@').filter(Boolean).map((blk) => {
        const [head, ...files] = blk.trim().split(/\r?\n/);
        const [hash, date, ...msg] = head.split('|');
        return { hash, date, subject: msg.join('|'), files: files.filter(Boolean) };
      });
      json(res, { commits });
    });
  }
  if (p === '/events') {
    res.writeHead(200, { 'content-type': 'text/event-stream', 'cache-control': 'no-cache', connection: 'keep-alive' });
    res.write('event: hello\ndata: "ok"\n\n');
    clients.add(res);
    req.on('close', () => clients.delete(res));
    return;
  }
  if (p.startsWith('/files/')) {
    const abs = path.resolve(ROOT, p.slice(7));
    if (!ALLOWED.some((a) => inside(abs, a))) { res.writeHead(403); return res.end('ditolak'); }
    return fs.readFile(abs, (err, buf) => {
      if (err) { res.writeHead(404); return res.end('tidak ada'); }
      res.writeHead(200, { 'content-type': TYPES[path.extname(abs).toLowerCase()] || 'application/octet-stream', 'cache-control': 'no-store' });
      res.end(buf);
    });
  }
  res.writeHead(404); res.end('tidak ada');
}).listen(PORT, () => console.log(`Dashboard: http://localhost:${PORT}  (project ${ROOT})`));
