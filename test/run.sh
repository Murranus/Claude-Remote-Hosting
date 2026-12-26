#!/bin/bash
# Runs closed-lid.sh against a fake pmset. Never changes real sleep settings.
# Needs root, because the script does: sudo bash test/run.sh
cd "$(dirname "$0")/.." || exit 1
[[ "$EUID" -eq 0 ]] || { echo "Run with sudo."; exit 1; }
CALLS="$(mktemp)"; export CALLS
trap 'rm -f "$CALLS"' EXIT
export PATH="$PWD/test/mock:$PATH"
FAILED=0
check() { if "${@:2}"; then echo "ok   $1"; else echo "FAIL $1"; FAILED=1; fi; }
restored() { [[ "$(tail -1 "$CALLS")" == "pmset -a disablesleep 0" ]]; }
untouched() { [[ ! -s "$CALLS" ]]; }

bash closed-lid.sh 1 25 >/dev/null
check "low battery restores sleep" restored

: > "$CALLS"; bash closed-lid.sh 1 025 >/dev/null
check "leading zero in battery percent works" restored

: > "$CALLS"; MOCK_SLEEP_DISABLED=0 bash closed-lid.sh 1 5 >/dev/null 2>&1
check "setting refused by macOS restores sleep" restored

for case in "low battery limit|5|Battery Power" "plugged in|25|AC Power"; do
  IFS='|' read -r name limit power <<<"$case"
  : > "$CALLS"; MOCK_POWER="$power" bash closed-lid.sh 1 "$limit" >/dev/null & pid=$!
  sleep 1
  check "$name: still running" kill -0 "$pid"
  kill -TERM "$pid" 2>/dev/null; wait "$pid"
  check "$name: stopping restores sleep" restored
done

for args in "0 25" "abc 25" "4 101"; do
  read -r -a argv <<<"$args"
  : > "$CALLS"; bash closed-lid.sh "${argv[@]}" >/dev/null 2>&1
  check "bad input '$args' changes nothing" untouched
done
: > "$CALLS"; HELP="$(bash closed-lid.sh --help)"
check "--help changes nothing" untouched
check "--help explains usage" grep -q "min_battery_percent" <<<"$HELP"
exit "$FAILED"
