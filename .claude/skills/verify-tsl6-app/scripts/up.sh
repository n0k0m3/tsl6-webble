#!/usr/bin/env bash
# Starts one verification run: a static server for public/ and an isolated headless Chrome on the app.
#   up.sh <run> [query]      query defaults to "mock=h2" (the app with the mock BLE board)
# Prints the app URL and the browser session name. Ready = the page shows its tab bar (#tabs .tab).
source "$(dirname "$0")/lib.sh"
run_name "${1:-}"; QUERY="${2:-mock=h2}"
own_run
if [[ -f "$RUN_DIR/server.pid" ]] && kill -0 "$(cat "$RUN_DIR/server.pid")" 2>/dev/null; then
  echo "run $RUN is up already: $(cat "$RUN_DIR/url"). Use another run name, or down.sh $RUN first." >&2; exit 1
fi
mkdir -p "$RUN_DIR/evidence"
echo "$PUBLIC" > "$RUN_DIR/owner"
nohup node "$HERE/serve.mjs" 0 > "$RUN_DIR/server.log" 2>&1 &
echo $! > "$RUN_DIR/server.pid"
for _ in $(seq 50); do grep -q '^ready ' "$RUN_DIR/server.log" && break; sleep 0.2; done
URL="$(sed -n 's/^ready //p' "$RUN_DIR/server.log")"
[[ -n "$URL" ]] || { echo "the server did not start:" >&2; cat "$RUN_DIR/server.log" >&2; exit 1; }
echo "$URL" > "$RUN_DIR/url"
pw open --browser=chrome > "$RUN_DIR/open.log" || { cat "$RUN_DIR/open.log" >&2; exit 1; }
# No run goes to the network. The release lookups (flash sites, GitHub) get "{}", which the app reads as "no release".
for host in api.github.com raw.githubusercontent.com scrl-flash.surge.sh scrl-flash-preview.surge.sh; do
  pw route "https://$host/**" --body '{}' --content-type application/json --header 'access-control-allow-origin: *' >> "$RUN_DIR/open.log"
done
pw goto "${URL}index.html?${QUERY}" >> "$RUN_DIR/open.log"
pw run-code "async page => { await page.waitForSelector('#tabs .tab', { timeout: 15000 }); return 'ok'; }" > /dev/null
echo "ready ${URL}index.html?${QUERY}  session $SESSION  evidence $RUN_DIR/evidence"
