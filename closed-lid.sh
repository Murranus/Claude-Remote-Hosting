#!/bin/bash
#
# closed-lid.sh - keep a MacBook running with the lid closed, for a limited time.
#
#   sudo bash closed-lid.sh [hours] [min_battery_percent]
#
#   hours                 how long to stay awake           (default 4)
#   min_battery_percent   stop at this level when unplugged (default 25)
#
# Stop early:       Ctrl-C
# Emergency reset:  sudo pmset -a disablesleep 0

usage() { sed -n '3,12s/^# \{0,1\}//p' "$0"; }
fail() { echo "$1" >&2; exit 1; }

case "${1:-}" in -h|--help) usage; exit 0 ;; esac

HOURS="${1:-4}"
MIN_BATT="${2:-25}"

# --- 1. Check everything before touching any setting ------------------------

[[ "$HOURS" =~ ^[1-9][0-9]*$ && "$MIN_BATT" =~ ^[0-9]+$ ]] || fail "Use whole numbers, e.g. 4 25"
MIN_BATT=$((10#$MIN_BATT))   # read "08" as 8, not as an octal number
(( MIN_BATT <= 100 )) || fail "Battery percent must be 0-100."
[[ "$(uname)" == "Darwin" ]] || fail "macOS only."
[[ "$EUID" -eq 0 ]] || fail "Run with sudo: sudo bash $0 [hours] [min_battery_percent]"

# --- 2. Make sure normal sleep comes back however the script ends -----------

restore() { pmset -a disablesleep 0; echo "Normal sleep restored."; }
trap restore EXIT
trap 'exit 0' INT TERM HUP   # Ctrl-C, kill, or closing the terminal window

# --- 3. Turn off lid-close sleep, then confirm macOS accepted it ------------

pmset -a disablesleep 1 || fail "Could not change the sleep setting."
pmset -g | grep -Eq 'SleepDisabled[[:space:]]+1' || fail "macOS did not accept the setting."

END=$(( $(date +%s) + HOURS * 3600 ))
echo "Awake with lid closed for ${HOURS}h; stops at ${MIN_BATT}% on battery. Ctrl-C to stop."

# --- 4. Check the clock and battery every 30 seconds ------------------------

while (( $(date +%s) < END )); do
  STATUS="$(pmset -g batt)"
  LEVEL="$(grep -Eo '[0-9]+%' <<<"$STATUS" | head -1 | tr -d '%')"
  if grep -q "Battery Power" <<<"$STATUS" && [[ -n "$LEVEL" ]] && (( LEVEL <= MIN_BATT )); then
    echo "Battery at ${LEVEL}%, stopping."
    exit 0
  fi
  sleep 30 & wait $!   # waiting this way lets Ctrl-C take effect immediately
done
echo "Time is up."
