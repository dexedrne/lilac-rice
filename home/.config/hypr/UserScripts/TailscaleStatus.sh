#!/usr/bin/env bash
set -u

MODE="${1:-waybar}"
TAILSCALE_BIN="$(command -v tailscale 2>/dev/null || true)"
JQ_BIN="$(command -v jq 2>/dev/null || true)"

snapshot() {
	[ -n "$TAILSCALE_BIN" ] && [ -n "$JQ_BIN" ] || return 1
	timeout 3 "$TAILSCALE_BIN" status --json 2>/dev/null
}

state() {
	local raw="$1"
	printf '%s' "$raw" | "$JQ_BIN" -r '.BackendState // "Stopped"' 2>/dev/null
}

hosts() {
	local raw="$1"
	printf '%s' "$raw" | "$JQ_BIN" -r '
		[.Self, ((.Peer // {})[])]
		| map(select(.Online == true) | (.HostName // "")
			| gsub("[^A-Za-z0-9._-]"; "?"))
		| map(select(length > 0)) | unique | sort | .[]' 2>/dev/null
}

render() {
	local text="$1" tooltip="$2" class="$3"
	case "$MODE" in
		waybar)
			"$JQ_BIN" -cn --arg text "$text" --arg tooltip "$tooltip" \
				--arg class "$class" '{text:$text, tooltip:$tooltip, class:$class}'
			;;
		xfce)
			tooltip="${tooltip//$'\n'/\&#10;}"
			printf '<txt>%s</txt><tool>%s</tool><txtclick>%s menu</txtclick>\n' \
				"$text" "$tooltip" "$(readlink -f "$0")"
			;;
	esac
}

panel_status() {
	local raw backend names count tooltip
	if ! raw="$(snapshot)"; then
		render '󰒍' 'Tailscale unavailable' 'off'
		return
	fi
	backend="$(state "$raw")"
	case "$backend" in
		Running)
			names="$(hosts "$raw")"
			if [ -n "$names" ]; then
				count="$(printf '%s\n' "$names" | wc -l)"
				tooltip="Tailscale connected"$'\n'"Online: $(printf '%s\n' "$names" | paste -sd ', ' -)"
			else
				count=0
				tooltip="Tailscale connected"$'\n'"Online: none"
			fi
			render "󰒍 $count" "$tooltip" 'ok'
			;;
		NeedsLogin|NeedsMachineAuth)
			render '󰒍 !' 'Tailscale sign-in required' 'warn'
			;;
		*)
			render '󰒍' 'Tailscale unavailable' 'off'
			;;
	esac
}

report() {
	local raw backend names
	if ! raw="$(snapshot)"; then
		printf 'Tailscale unavailable\n'
		return 1
	fi
	backend="$(state "$raw")"
	printf 'Tailscale: %s\n' "$backend"
	names="$(hosts "$raw")"
	if [ -n "$names" ]; then
		printf 'Online machines:\n%s\n' "$names"
	else
		printf 'Online machines: none\n'
	fi
}

show_report() {
	local self
	self="$(readlink -f "$0")"
	if command -v kitty >/dev/null 2>&1; then
		kitty --hold --title 'Tailscale status' "$self" report >/dev/null 2>&1 &
	elif command -v xfce4-terminal >/dev/null 2>&1; then
		xfce4-terminal --hold --title='Tailscale status' -x "$self" report >/dev/null 2>&1 &
	else
		report
	fi
}

open_dashboard() {
	xdg-open 'https://login.tailscale.com/admin/machines' >/dev/null 2>&1 &
}

open_menu() {
	local choice
	choice="$(zenity --list --title='Tailscale' --hide-header --column='Action' \
		'Show status' 'Open dashboard' 2>/dev/null || true)"
	case "$choice" in
		'Show status') show_report ;;
		'Open dashboard') open_dashboard ;;
	esac
}

case "$MODE" in
	waybar|xfce) panel_status ;;
	report) report ;;
	show) show_report ;;
	dashboard) open_dashboard ;;
	menu) open_menu ;;
	*) printf 'usage: %s [waybar|xfce|report|show|dashboard|menu]\n' "$0" >&2; exit 2 ;;
esac
