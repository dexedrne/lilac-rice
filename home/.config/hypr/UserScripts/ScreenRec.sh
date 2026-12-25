#!/usr/bin/env bash
# Screen recording toggle for the waybar module custom/screenrec, driven by OBS (obs-websocket on 127.0.0.1:4455).
#   status  -> waybar JSON (idle / starting / recording + elapsed time)
#   toggle  -> start OBS if needed and record the screen, or stop (the file path goes to the clipboard, OBS quits again)
#   folder  -> open ~/Videos/Screencasts
# OBS profile "ScreenRec" + scene collection "Screen" (PipeWire screen capture + desktop audio) live in ~/.config/obs-studio.
# Hyprland 0.56.2 crashes on wl_shm screencopy (wf-recorder); OBS uses the portal/PipeWire path instead.
DIR="$HOME/Videos/Screencasts"; RUN="${XDG_RUNTIME_DIR:-/tmp}/screenrec-obs"; PIDF="$RUN.pid"; WS="$HOME/.config/hypr/UserScripts/obs_ws.py"
COLL="${SCREENREC_COLLECTION:-Screen}"
mkdir -p "$DIR"
obs_up() { [ -f "$PIDF" ] && kill -0 "$(cat "$PIDF")" 2>/dev/null; }
ws() { python3 "$WS" "$@" 2>/dev/null; }
jget() { python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get(sys.argv[1],""))' "$1"; }
note() { notify-send -a "Screen recording" ${3:+-u "$3"} -i media-record "$1" "$2" 2>/dev/null; }
wait_ws() { for _ in $(seq 1 60); do ws GetVersion >/dev/null && return 0; obs_up || return 1; sleep 0.5; done; return 1; }
quit_obs() { local p; p=$(cat "$PIDF" 2>/dev/null); [ -n "$p" ] && kill -TERM "$p" 2>/dev/null; rm -f "$PIDF"; }
start() {
  python3 -c 'import websocket' 2>/dev/null || { note "Recording needs the Python module websocket-client" "See docs/make-it-yours.md in lilac-rice" critical; return 1; }
  if ! obs_up; then
    note "Starting OBS" "Recording begins in a few seconds"
    setsid nohup obs --collection "$COLL" --profile ScreenRec --minimize-to-tray --disable-shutdown-check >/dev/null 2>&1 &
    echo $! > "$PIDF"
    wait_ws || { quit_obs; note "Could not start OBS" "Recording was not started" critical; return 1; }
    sleep 3   # let the screen-capture source come up
  fi
  local r; r=$(ws StartRecord)
  if [ -z "$r" ] || [ -n "$(echo "$r" | jget error)" ]; then note "Could not start recording" "$(echo "$r" | jget error)" critical; return 1; fi
  note "Recording started" "Click the bar icon again to stop"
}
stop() {
  local r f; r=$(ws StopRecord); f=$(echo "$r" | jget outputPath)
  for _ in $(seq 1 40); do [ "$(ws GetRecordStatus | jget outputActive)" = "False" ] && break; sleep 0.25; done
  if [ -n "$f" ] && [ -s "$f" ]; then printf '%s' "$f" | wl-copy 2>/dev/null; note "Recording saved" "$(basename "$f")\nPath copied to the clipboard"
  else note "Recording failed" "No file was written" critical; fi
  quit_obs
}
case "${1:-toggle}" in
  status)
    if ! obs_up; then printf '{"text":"󰑊","tooltip":"Screen record (OBS): click to start, right-click opens the folder","class":"off"}\n'; exit 0; fi
    s=$(ws GetRecordStatus)
    if [ "$(echo "$s" | jget outputActive)" = "True" ]; then
      ms=$(echo "$s" | jget outputDuration); e=$(( ${ms:-0} / 1000 ))
      printf '{"text":"󰑊 %d:%02d","tooltip":"Recording. Click to stop.","class":"rec"}\n' $((e/60)) $((e%60))
    else printf '{"text":"󰑊 …","tooltip":"OBS is starting","class":"warn"}\n'; fi ;;
  toggle)
    if obs_up && [ "$(ws GetRecordStatus | jget outputActive)" = "True" ]; then stop; else start; fi ;;
  folder) xdg-open "$DIR" >/dev/null 2>&1 & ;;
esac
