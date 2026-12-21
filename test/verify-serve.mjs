// The server of the verify-tsl6-app skill must answer a bad request and keep serving.
// A throw in its request handler stopped the process: a malformed escape (%E0%A4%A) and a NUL byte (%00) did that.
import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { once } from "node:events";
import { fileURLToPath } from "node:url";

const serve = fileURLToPath(new URL("../.claude/skills/verify-tsl6-app/scripts/serve.mjs", import.meta.url));
const proc = spawn(process.execPath, [serve, "0"], { stdio: ["ignore", "pipe", "inherit"] });
try {
  const [line] = await once(proc.stdout, "data");
  const url = String(line).match(/^ready (\S+)/)[1];
  for (const bad of ["%E0%A4%A", "%00", "a%00.js"]) {
    assert.equal((await fetch(url + bad)).status, 400, bad);
  }
  assert.equal((await fetch(url + "__verify")).status, 200, "the server still serves");
  assert.equal(proc.exitCode, null, "the server still runs");
  console.log("ok - serve.mjs answers 400 to a bad path and keeps serving");
} finally {
  proc.kill();
}
