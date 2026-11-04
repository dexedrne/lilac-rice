#!/usr/bin/env bash
# Bar chip that stands for the whole tools drawer, so a collapsed drawer still tells the story.
# rec = recording right now (red pill) | ok = at least one tool is on (green) | off = all off (gray)
# Add your own toggles: append to `on` when the tool is active.
on=()
rec=$("$HOME/.config/hypr/UserScripts/ScreenRec.sh" status 2>/dev/null)
case "$rec" in *'"class":"rec"'*) cls=rec; on+=("recording") ;; esac
[ -z "$cls" ] && { [ "${#on[@]}" -gt 0 ] && cls=ok || cls=off; }
if [ "${#on[@]}" -gt 0 ]; then tip="On: $(IFS=,; echo "${on[*]}" | sed 's/,/, /g')"; else tip="All tools off"; fi
jq -cn --arg c "$cls" --arg t "$tip"$'\nHover or click: show the tools drawer' '{text:"󰒓",tooltip:$t,class:$c}'
