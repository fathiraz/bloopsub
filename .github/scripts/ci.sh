#!/usr/bin/env bash
# The one gate. CI, releases and the Blood upgrade check all run this script.
#   bash .github/scripts/ci.sh          every stage
#   bash .github/scripts/ci.sh serve    only the live compat stage, on binaries in $BIN_DIR
# Portable bash (macOS ships 3.2): no `wait -n`, no arrays, no GNU-only flags.
set -euo pipefail
cd "$(dirname "$0")/../.."

BIN_DIR=${BIN_DIR:-target}
mkdir -p "$BIN_DIR"
BIN_DIR=$(cd "$BIN_DIR" && pwd)
PORT=18085
LOG_DIR=$BIN_DIR/ci
pids=""

cleanup() {
  for p in $pids; do kill "$p" 2>/dev/null || true; done
  for p in $pids; do wait "$p" 2>/dev/null || true; done
}
trap cleanup EXIT

stage() { printf '\n== %s\n' "$1"; }
die() { printf 'ci: %s\n' "$1" >&2; exit 1; }

# The receiver prints its loopback URL on stderr; the server answers /healthz when ready.
wait_for() { # wait_for PID DESCRIPTION CHECK...
  local pid=$1 what=$2; shift 2
  for _ in $(seq 1 100); do
    kill -0 "$pid" 2>/dev/null || die "$what exited before it was ready"
    if "$@"; then return 0; fi
    sleep 0.1
  done
  die "$what not ready after 10 s"
}

healthy() { [ "$(curl -s --max-time 1 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/healthz" || true)" = 200 ]; }
printed_url() { grep -q '^http://127.0.0.1:[0-9]*$' "$LOG_DIR/callback.err"; }

serve() {
  stage "live compat against $BIN_DIR/bloopsub"
  mkdir -p "$LOG_DIR"
  : > "$LOG_DIR/callback.err"
  : > "$LOG_DIR/receipts.jsonl"
  "$BIN_DIR/callback" "$LOG_DIR/receipts.jsonl" 2> "$LOG_DIR/callback.err" &
  pids="$pids $!"
  wait_for $! "callback receiver" printed_url
  local callback_url
  callback_url=$(grep -m1 '^http://127.0.0.1:[0-9]*$' "$LOG_DIR/callback.err")

  # A leftover server would answer /healthz and the tests would run against the wrong binary.
  if healthy; then die "something already answers on 127.0.0.1:$PORT; stop it first"; fi
  "$BIN_DIR/bloopsub" start --host-port="127.0.0.1:$PORT" > "$LOG_DIR/bloopsub.log" 2>&1 &
  pids="$pids $!"
  wait_for $! "bloopsub" healthy

  export PUBSUB_TEST_REQUIRED=1 \
    PUBSUB_TEST_ENDPOINT="127.0.0.1:$PORT" \
    PUBSUB_TEST_CALLBACK_BASE_URL="$callback_url" \
    PUBSUB_TEST_CALLBACK_LOG="$LOG_DIR/receipts.jsonl" \
    BLOOD_NO_VERDICT_CACHE=1
  blood --frozen test -k compat --timeout 180
  blood --frozen test -k 'local callback' --timeout 180
}

if [ "${1:-}" = serve ]; then serve; exit 0; fi
[ $# -eq 0 ] || die "usage: ci.sh [serve]"

stage "check, lint, test"
blood --frozen check
blood --frozen lint
BLOOD_NO_VERDICT_CACHE=1 blood --frozen test

stage "generated bindings"
blood --frozen run bloopsub.tools.bindings.main -- check

stage "docs site and skill file"
blood --frozen run bloopsub.tools.site.main
cmp skills/bloopsub/SKILL.md target/site/skills/bloopsub/SKILL.md

stage "version.txt matches the CLI constant"
cli_version=$(sed -nE 's/^pub const VERSION: str = "([^"]+)".*/\1/p' app/cli.blood)
[ "$cli_version" = "$(cat version.txt)" ] || die "app/cli.blood says '$cli_version' but version.txt says '$(cat version.txt)'"

stage "release binary and callback receiver"
blood --frozen build bloopsub.app.main --release -o "$BIN_DIR/bloopsub"
blood --frozen build bloopsub.tests.callback.main -o "$BIN_DIR/callback"
blood --frozen build bloopsub.tui.main --release -o "$BIN_DIR/bloopsub-tui"

serve
printf '\nci: all stages passed\n'
