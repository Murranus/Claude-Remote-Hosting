#!/bin/bash
# Keep a MacBook running with the lid closed. Restores normal sleep on exit.
# Usage: sudo bash closed-lid.sh [hours=4] [min_battery_percent=25]
# Stop early: Ctrl-C.   Emergency reset: sudo pmset -a disablesleep 0

HOURS="${1:-4}"
MIN_BATT="${2:-25}"

[[ "$(uname)" == "Darwin" ]] || { echo "macOS only."; exit 1; }
[[ "$EUID" -eq 0 ]] || { echo "Run with sudo: sudo bash $0 [hours] [min_battery]"; exit 1; }
[[ "$HOURS" =~ ^[1-9][0-9]*$ && "$MIN_BATT" =~ ^[0-9]+$ ]] || { echo "Use whole numbers, e.g. 4 25"; exit 1; }
MIN_BATT=$((10#$MIN_BATT))
(( MIN_BATT <= 100 )) || { echo "Battery percent must be 0-100."; exit 1; }

restore() { pmset -a disablesleep 0; echo "Normal sleep restored."; }
trap restore EXIT
trap 'exit 0' INT TERM HUP

pmset -a disablesleep 1 || exit 1
if ! pmset -g | grep -Eq 'SleepDisabled[[:space:]]+1'; then
  echo "macOS did not accept the setting."; exit 1
fi

END=$(( $(date +%s) + HOURS * 3600 ))
echo "Awake with lid closed for ${HOURS}h; stops at ${MIN_BATT}% on battery. Ctrl-C to stop."

while (( $(date +%s) < END )); do
  STATUS="$(pmset -g batt)"
  LEVEL="$(grep -Eo '[0-9]+%' <<<"$STATUS" | head -1 | tr -d '%')"
  if grep -q "Battery Power" <<<"$STATUS" && [[ -n "$LEVEL" ]] && (( LEVEL <= MIN_BATT )); then
    echo "Battery at ${LEVEL}%, stopping."; exit 0
  fi
  sleep 30 & wait $!
done
echo "Time is up."
