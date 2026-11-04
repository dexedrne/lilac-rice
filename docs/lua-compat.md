# Lua configuration over the upstream desktop

The layer requires Hyprland 0.57 or newer. Its `hyprland.lua` loads modules from
`hypr/lua/`. Upstream `.conf` files remain installed for scripts that read them;
this repository does not ship replacement copies of those files.

`lua/vars.lua` reads app defaults from upstream `UserConfigs/01-UserDefaults.conf`
and colours from `wallust/wallust-hyprland.conf`. `lua/animations.lua` reads
`UserConfigs/UserAnimations.conf`. The animation keybind reloads the compositor
after the upstream picker closes; reload manually if you launch that picker
another way.

`lua/env.lua` puts `hypr/compat/bin` first on PATH for programs Hyprland launches:

| shim | behavior |
|---|---|
| `hyprctl` | translates legacy dispatch and keyword calls to the Lua API; other subcommands pass through to `/usr/bin/hyprctl` |
| `wallust` | runs the real tool, then reloads compositor colours |
| `hypr-monitors2lua` | converts an upstream monitor profile to Lua |

The blur, layout and game-mode script overrides call the Lua actions directly.
Legacy compositor versions are unsupported.

No monitor configuration is bundled. Convert your selected upstream profile
before restarting the compositor, using its actual filename:

```sh
~/.config/hypr/compat/bin/hypr-monitors2lua ~/.config/hypr/Monitor_Profiles/YOUR_PROFILE.conf > ~/.config/hypr/monitors.lua
hyprctl reload
```

Re-run the converter after changing profiles. The unmodified upstream monitor
picker writes `.conf`, so it does not update the layer's Lua monitor layout.
`monitors.lua` and optional `workspaces.lua` are loaded only when present.

Check the installed configuration yourself before restarting:

```sh
env -u HYPRLAND_INSTANCE_SIGNATURE Hyprland --verify-config
```

Use `HYPRCTL_COMPAT_DEBUG=1` to inspect a translated call without running it.
Upstream script paths and compositor APIs may change; verify against your
installed versions. Never restart `systemd-logind` to test this layer.
