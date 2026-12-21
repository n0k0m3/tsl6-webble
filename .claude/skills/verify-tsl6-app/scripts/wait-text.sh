#!/usr/bin/env bash
# Waits until the text of an element matches a JavaScript regexp, then prints the text. Exit 1 on timeout.
#   wait-text.sh <run> <css selector> <regexp> [timeout ms, default 8000]
source "$(dirname "$0")/lib.sh"
run_name "${1:-}"; SEL="${2:?selector}"; RE="${3:?regexp}"; MS="${4:-8000}"
CODE="async page => { const sel = $(node -p 'JSON.stringify(process.argv[1])' "$SEL"), re = new RegExp($(node -p 'JSON.stringify(process.argv[1])' "$RE"));
  const loc = page.locator(sel).first(); const end = Date.now() + $MS; let t = '';
  while (Date.now() < end) { t = await loc.innerText({ timeout: 1000 }).catch(() => ''); if (re.test(t)) return t; await page.waitForTimeout(150); }
  throw new Error('timeout: ' + sel + ' text ' + JSON.stringify(t.slice(0, 200)) + ' does not match ' + re); }"
OUT="$(pw --raw run-code "$CODE")" || { echo "$OUT" >&2; exit 1; }
echo "$OUT"
