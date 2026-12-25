#!/usr/bin/env bash
# Copy this layer over an existing JaKooLit Hyprland-Dots installation.
#   ./install.sh [--copy]      copy files, backing up replacements
#   ./install.sh --dry-run     print operations without changing files
#   ./install.sh --uninstall   remove unmodified layer files; backups stay
#   ./install.sh --deps        print dependency notes
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
pkg="$here/home"
dry=0; uninstall=0

for a in "$@"; do
  case "$a" in
    --copy) ;; --dry-run) dry=1 ;; --uninstall) uninstall=1 ;;
    --deps) echo 'Install JaKooLit Hyprland-Dots and its dependencies first; this layer also uses quickshell, Python 3, jq and, for screen recording, OBS, wl-clipboard and the Python module websocket-client.' ; exit 0 ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 2 ;;
  esac
done
say() { echo "+ $*"; }
do_() { if [ "$dry" = 1 ]; then say "$@"; else "$@"; fi; }

if [ "$uninstall" = 1 ]; then
  # copy mode: remove files that still match the repo byte for byte; leave anything you edited
  while IFS= read -r -d '' f; do
    rel=${f#"$pkg"/}; t="$HOME/$rel"
    if [ -L "$f" ]; then [ -L "$t" ] && [ "$(readlink "$t")" = "$(readlink "$f")" ] && do_ rm -f "$t"
    elif [ -f "$t" ] && [ ! -L "$t" ] && cmp -s "$f" "$t"; then do_ rm -f "$t"; fi
  done < <(find "$pkg" \( -type f -o -type l \) -print0)
  echo "Removed unmodified copies. Files you edited were left alone. Backups (*.pre-lilac) were not restored."
  exit 0
fi

command -v Hyprland >/dev/null || echo "warning: Hyprland not found. This config needs Hyprland >= 0.57 (Lua config)." >&2

[ -d "$HOME/.config/hypr/scripts" ] && [ -d "$HOME/.config/waybar" ] || {
  echo "Install JaKooLit Hyprland-Dots first, then copy this layer." >&2
  exit 1
}
while IFS= read -r -d '' f; do
  rel=${f#"$pkg"/}; t="$HOME/$rel"
  do_ mkdir -p "$(dirname "$t")"
  if [ -e "$t" ] || [ -L "$t" ]; then
    if [ -L "$f" ]; then do_ rm -f "$t"; else cmp -s "$f" "$t" 2>/dev/null && continue; do_ mv --backup=numbered "$t" "$t.pre-lilac"; fi
  fi
  if [ -L "$f" ]; then do_ ln -s "$(readlink "$f")" "$t"; else do_ install -m "$(stat -c %a "$f")" "$f" "$t"; fi
done < <(find "$pkg" \( -type f -o -type l \) -print0)

do_ mkdir -p "$HOME/Pictures/wallpapers" "$HOME/.config/hypr/wallpaper_effects" "$HOME/Videos/Screencasts"
cat <<'MSG'

Layer copied. Next:
  1. Merge waybar/lilac-chips.jsonc and lilac-chips.css into your upstream bar; see README.md.
  2. Configure FIELDKIT_* for the panel; see docs/make-it-yours.md.
  3. Optional companions: wl-kvm-bridge (KVM) and ryzen-tiers (power / boost).
  4. Generate your monitor layout and verify the installed Lua configuration; see docs/lua-compat.md.
MSG
