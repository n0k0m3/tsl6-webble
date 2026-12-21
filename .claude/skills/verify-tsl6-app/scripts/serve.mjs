#!/usr/bin/env node
// Serves public/ of this checkout on 127.0.0.1 for a verification run. No build step: the app is static files.
//   node serve.mjs [port]     port 0 (the default) takes a free port
// Prints "ready <url>" when it listens. GET /__verify answers {"app":"tsl6-webble","root":...,"pid":...},
// so doctor.sh can tell that the port is this server and not another one.
import fs from "node:fs";
import http from "node:http";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../../../../public");
const TYPES = { ".html": "text/html", ".js": "text/javascript", ".css": "text/css", ".json": "application/json",
  ".woff2": "font/woff2", ".bin": "application/octet-stream" };
const server = http.createServer((req, res) => {
  // A throw in this handler stops the server. A malformed escape throws in decodeURIComponent, and a NUL byte
  // throws in fs.readFile, so both get 400 here.
  let url = null;
  try { url = decodeURIComponent(req.url.split("?")[0]); } catch {}
  if (url === null || url.includes("\0")) { res.writeHead(400); res.end(); return; }
  if (url === "/__verify") {
    res.writeHead(200, { "content-type": "application/json" });
    res.end(JSON.stringify({ app: "tsl6-webble", root, pid: process.pid }));
    return;
  }
  const file = path.join(root, url.replace(/\/$/, "/index.html"));
  if (!file.startsWith(root + path.sep)) { res.writeHead(403); res.end(); return; }
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404); res.end(); return; }
    res.writeHead(200, { "content-type": TYPES[path.extname(file)] || "application/octet-stream", "cache-control": "no-store" });
    res.end(data);
  });
});
server.listen(Number(process.argv[2] || 0), "127.0.0.1", () => {
  console.log(`ready http://127.0.0.1:${server.address().port}/`);
});
for (const sig of ["SIGTERM", "SIGINT"]) process.on(sig, () => server.close(() => process.exit(0)));
