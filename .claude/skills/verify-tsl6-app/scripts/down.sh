#!/usr/bin/env bash
# Stops one run: closes its browser session and stops its server. Keeps evidence/ and removes the other scratch.
#   down.sh <run>
# It stops only the pid that up.sh wrote, and only when that pid is the server of this checkout. Never kill by name.
source "$(dirname "$0")/lib.sh"
run_name "${1:-}"
[[ -d "$RUN_DIR" ]] || { echo "no run $RUN"; exit 0; }
own_run
pw close > /dev/null || true
if [[ -f "$RUN_DIR/server.pid" ]]; then
  PID="$(cat "$RUN_DIR/server.pid")"
  if kill -0 "$PID" 2>/dev/null && curl -fsS "$(cat "$RUN_DIR/url")__verify" 2>/dev/null | grep -q "\"pid\":$PID}"; then kill "$PID"; fi
fi
rm -rf "$RUN_DIR/.playwright-cli" "$RUN_DIR/server.pid" "$RUN_DIR/server.log" "$RUN_DIR/open.log" "$RUN_DIR/url" "$RUN_DIR/owner"
echo "down $RUN. Evidence kept: $RUN_DIR/evidence ($(find "$RUN_DIR/evidence" -type f | wc -l) files)"
