# Configure the layer

Choose themes, bar layouts, terminal colours and wallpapers using the upstream
Hyprland-Dots tools. This layer supplies no complete theme.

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

## Screen recording

The recording chip starts OBS, records the screen and closes OBS again. It needs OBS,
`wl-clipboard` and the Python module websocket-client (`python-websocket-client` on
Arch, `python3-websocket` on Debian and Ubuntu). Set up OBS once:

1. Create a profile named `ScreenRec` and set its recording path to `~/Videos/Screencasts`,
   the folder a right-click on the chip opens.
2. Create a scene collection named `Screen` with a *Screen Capture (PipeWire)* source.
   `SCREENREC_COLLECTION` picks another one.
3. Under *Tools > WebSocket Server Settings* enable the server, leave the port at 4455 and
   turn authentication off, because the script sends no password. Keep that port closed in
   your firewall: whoever can reach it can control OBS.

## Your own chips

A chip is a Waybar custom module whose script prints JSON with `text`, `tooltip`
and `class`. The states in `waybar/lilac-chips.css` are `ok`, `off`, `warn`,
`error`, `busy` and `rec`.

1. Add your script under `hypr/UserScripts/` and a definition in
   `waybar/lilac-chips.jsonc`.
2. Add the module to `group/chips` or `group/tools` in that same file.
3. Add its CSS selector to the state rules in `lilac-chips.css`.
4. Copy the changed layer files and restart Waybar.

Waybar keeps the first definition of a duplicated module key. Include the layer
before files defining the same names. A module's `class` must be a string or an
array of strings, rather than several class names in one string.

## Personal settings

| setting | location |
|---|---|
| panel forecast location | `FIELDKIT_LAT`, `FIELDKIT_LON`, `FIELDKIT_TZ`, `FIELDKIT_PLACE`, `FIELDKIT_UNITS` environment variables |
| wallpapers | `~/Pictures/wallpapers` |
| monitor layout | generate `hypr/monitors.lua` from your own profile; see `lua-compat.md` |
| touchpad device | `hypr/lua/vars.lua` |
| keyboard layout | `hypr/lua/settings.lua` |
| browser bindings | `hypr/lua/keybinds.lua` |
| terminal / file manager | upstream `hypr/UserConfigs/01-UserDefaults.conf` |
| cursor | `hypr/lua/env.lua` |

Set panel environment variables in your session's environment before starting
Hyprland or quickshell. No location or monitor profile is bundled.

Run `scripts/check-no-secrets.sh` before publishing changes to your fork.
