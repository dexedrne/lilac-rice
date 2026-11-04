#!/usr/bin/env bash
set -euo pipefail

mode="${1:-network}"
case "$mode" in
  network|bluetooth|weather|wallpaper) ;;
  *)
    printf 'unknown field-kit mode: %s\n' "$mode" >&2
    exit 2
    ;;
esac

qs="${QS_BIN:-qs}"   # set QS_BIN to a custom quickshell wrapper if you keep one

if "$qs" -c field-kit ipc call companion toggle "$mode" >/dev/null 2>&1; then
  exit 0
fi

# --no-detailed-logs: the detailed .qslog records every NetworkManager AP
# update (~100 MB/day) into /run/user/$UID; it filled that tmpfs on
# 2026-09-28 and rofi (Super+D) crashed with SIGBUS on its shm buffer.
"$qs" -c field-kit --no-detailed-logs -n -d >/dev/null
for _attempt in {1..40}; do
  if "$qs" -c field-kit ipc call companion open "$mode" >/dev/null 2>&1; then
    exit 0
  fi
  sleep 0.05
done

notify-send -u low "Field kit" "Could not open the $mode panel"
exit 1
