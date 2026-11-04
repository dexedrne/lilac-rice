# lilac-rice

A small Hyprland desktop layer: Lua configuration and CLI compatibility shims,
a quickshell field-kit panel, and Waybar status chips.

**Install [JaKooLit's Hyprland-Dots](https://github.com/JaKooLit/Hyprland-Dots) first,
then copy this layer.** Upstream supplies the desktop scripts, themes, launchers,
notifications and wallpaper tooling. This repository supplies the additions listed below.
See [NOTICE.md](NOTICE.md) for attribution.

## Install

The Lua configuration requires Hyprland 0.57 or newer. Install upstream and its
dependencies before applying the layer. Save your working configuration first.

```sh
./install.sh --dry-run     # inspect the copy operations
./install.sh --copy        # copy only this layer over the upstream installation
```

The installer backs up replaced files as `*.pre-lilac` (numbered if a backup
already exists). It preserves upstream files absent from this repository.
`--uninstall` removes unmodified layer files; restore the backups yourself.

The equivalent manual operation is to merge `home/` into your home directory,
backing up files with the same paths. Keep the upstream directories in place.
There is no stow mode: this is a copy layer over an existing desktop.

Before restarting your compositor, run this yourself in the installed session:

```sh
env -u HYPRLAND_INSTANCE_SIGNATURE Hyprland --verify-config
```

## Included additions

- `hypr/hyprland.lua` and `hypr/lua/`: Lua settings, bindings and window rules.
  Upstream `.conf` files remain available to scripts that read them.
- `hypr/compat/bin/`: legacy `hyprctl` translation, wallust colour reload and a
  monitor-profile converter. See [docs/lua-compat.md](docs/lua-compat.md).
- `quickshell/field-kit/`: network, weather and wallpaper panel; open it with
  `SUPER+CTRL+W`. Requires quickshell and Python 3.
- `hypr/UserScripts/`: recording through OBS WebSocket, Tailscale status and the
  tools drawer handle. Requires `jq`; recording also uses OBS and `wl-clipboard`.
- `waybar/lilac-chips.jsonc` and `lilac-chips.css`: module definitions, groups and
  chip styles to merge into your chosen upstream bar.

No full themes, wallpapers, terminal/music configuration or upstream asset bundle
are included. Choose those in the upstream desktop.

## Enable the chips

Add `$HOME/.config/waybar/lilac-chips.jsonc` to the `include` array of your chosen
Waybar layout, before other includes that might define the same module names.
Add `group/chips` to a `modules-left`, `modules-center` or `modules-right` array.
The group contains a recording drawer, Tailscale status and the KVM chip.

In the selected upstream CSS file, put imports first:

```css
@import url("../lilac-chips.css");
```

That path assumes a style under `~/.config/waybar/style/`; adjust it for other
locations. Restart Waybar after changing its configuration.

Optional companion modules:

| modules | install first |
|---|---|
| `custom/kvm` | [wl-kvm-bridge](https://github.com/dexedrne/wl-kvm-bridge) |
| `custom/powerprofile`, `custom/cpuboost` | [ryzen-tiers](https://github.com/dexedrne/ryzen-tiers) |

Add power and boost modules to your layout if wanted. Remove `custom/kvm` from
`group/chips` if you do not use its companion. No fan-control module is included.

## Configure and check

See [docs/make-it-yours.md](docs/make-it-yours.md) for panel settings and adding a
chip. Run `scripts/check-no-secrets.sh` before publishing changes to your fork.

Offline panel checks (no compositor or network required):

```sh
python3 -B -m unittest discover -s home/.config/quickshell/field-kit/tests -p 'test_*.py'
```

The layer depends on upstream file names and on the Lua compositor interface;
check compatibility with your installed versions before applying it.

Licence: GPL-3.0-or-later; see [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md).
