# Shared by the verify-tsl6-app helpers. Source it; do not run it.
# A run is one name (letters, digits, dashes). Its folder holds the server state and the evidence:
#   $VERIFY_TSL6_HOME/<run>/            owner, server.pid, server.log, url, browser scratch (.playwright-cli/)
#   $VERIFY_TSL6_HOME/<run>/evidence/   proof files. Cleanup never removes this folder.
set -euo pipefail
export NO_UPDATE_NOTIFIER=1 # playwright-cli: no update check on npm
VERIFY_TSL6_HOME="${VERIFY_TSL6_HOME:-$HOME/.cache/verify-tsl6-app}"
# pw() runs in the run folder, so a relative path would resolve a second time there.
[[ "$VERIFY_TSL6_HOME" == /* ]] || VERIFY_TSL6_HOME="$PWD/$VERIFY_TSL6_HOME"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PUBLIC="$(cd "$HERE/../../../../public" && pwd)"
run_name() {
  [[ "${1:-}" =~ ^[A-Za-z0-9-]+$ ]] || { echo "usage: $(basename "$0") <run> ...  (run = letters, digits, dashes)" >&2; exit 2; }
  RUN="$1"; RUN_DIR="$VERIFY_TSL6_HOME/$RUN"; SESSION="vtsl6-$RUN"
  own_run "${2:-}"
}
# playwright-cli for this run's browser. It runs in the run folder, so its snapshots and relative --filename paths land there.
pw() { (cd "$RUN_DIR" && playwright-cli -s="$SESSION" "$@" 2>&1); }
# A run folder belongs to the checkout that started it (file "owner"). run_name stops every helper when another checkout owns it.
# With "stop" (down.sh), a run whose owner folder no longer exists belongs to nobody, so any checkout can stop it.
own_run() {
  [[ ! -f "$RUN_DIR/owner" || "$(cat "$RUN_DIR/owner")" == "$PUBLIC" ]] && return 0
  [[ "${1:-}" == stop && ! -d "$(cat "$RUN_DIR/owner")" ]] && return 0
  echo "run $RUN belongs to $(cat "$RUN_DIR/owner"), not to $PUBLIC. Use another run name. If that checkout is gone, run down.sh $RUN first." >&2; exit 1
}
