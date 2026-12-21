#!/usr/bin/env bash
# Read-only check of one run: is it worth driving? Exit 0 = yes. It changes nothing.
#   doctor.sh <run>
source "$(dirname "$0")/lib.sh"
run_name "${1:-}"
own_run
fail() { echo "FAIL $*"; exit 1; }
command -v playwright-cli > /dev/null || fail "playwright-cli is not on PATH"
[[ -f "$RUN_DIR/server.pid" && -f "$RUN_DIR/url" ]] || fail "run $RUN was not started (up.sh $RUN)"
PID="$(cat "$RUN_DIR/server.pid")"; URL="$(cat "$RUN_DIR/url")"
kill -0 "$PID" 2>/dev/null || fail "server pid $PID is not running"
INFO="$(curl -fsS "${URL}__verify")" || fail "no answer from ${URL}__verify"
node -e 'const i = JSON.parse(process.argv[1]); if (i.app !== "tsl6-webble" || i.root !== process.argv[2] || i.pid !== +process.argv[3]) process.exit(1)' \
  "$INFO" "$PUBLIC" "$PID" || fail "the port answers for another server: $INFO (want root $PUBLIC, pid $PID)"
PAGE="$(pw --raw eval '() => JSON.stringify({ url: location.href, tabs: document.querySelectorAll("#tabs .tab").length, mock: document.body.classList.contains("is-mock") })')" \
  || fail "browser session $SESSION does not answer: $PAGE"
echo "$PAGE" | grep -q "${URL}" || fail "the browser shows another page: $PAGE"
# --raw prints the JSON text as a JSON string, so parse it two times.
node -e 'process.exit(JSON.parse(JSON.parse(process.argv[1])).tabs > 0 ? 0 : 1)' "$PAGE" || fail "the page has no tab bar (#tabs .tab): $PAGE"
echo "ok   server $URL (pid $PID, root $PUBLIC), browser $SESSION, page $PAGE, commit $(git -C "$PUBLIC" rev-parse --short HEAD)$(git -C "$PUBLIC" diff --quiet HEAD -- . || echo '+changes')"
