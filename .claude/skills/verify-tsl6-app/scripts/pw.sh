#!/usr/bin/env bash
# Runs one playwright-cli command on the browser of a run, in the run folder.
#   pw.sh <run> <playwright-cli command and args>     e.g. pw.sh r1 click "[data-id=cap-start]"
# A relative --filename (screenshot) lands in the run folder: use --filename=evidence/<name>.png for proof.
source "$(dirname "$0")/lib.sh"
run_name "${1:-}"; shift
pw "$@"
