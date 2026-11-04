# Configure the layer

Choose themes, bar layouts, terminal colours and wallpapers using the upstream
Hyprland-Dots tools. This layer supplies no complete theme.

## Chips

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

OBS recording expects its local WebSocket server and the setup described in
`hypr/UserScripts/obs_ws.py`; keep credentials in local state, outside this repo.
