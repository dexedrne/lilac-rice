# lilac-rice

A small layer on top of [JaKooLit's Hyprland-Dots](https://github.com/JaKooLit/Hyprland-Dots): a Lua config for Hyprland 0.57 and newer, a panel for network, weather and wallpapers, and status chips for Waybar.

It is not a complete desktop. Install JaKooLit's dots first, they bring the scripts, themes, launchers, notifications and wallpaper tools. There are no themes or wallpapers in here.

```sh
git clone https://github.com/dexedrne/lilac-rice.git
cd lilac-rice
./install.sh --dry-run    # lists what it would copy
./install.sh --copy
env -u HYPRLAND_INSTANCE_SIGNATURE Hyprland --verify-config
```

The last command has to end with `config ok` before you log out or restart Hyprland. Files that get replaced stay next to the new ones as `*.pre-lilac`. `./install.sh --uninstall` removes the files you haven't changed, the backups you put back yourself.

## What you get

- **Lua config** for settings, key bindings and window rules. A small `hyprctl` translator keeps upstream's scripts working. Your monitor layout has to be converted once, see [docs/lua-compat.md](docs/lua-compat.md).
- **Panel**, opens on the wallpapers with `SUPER+CTRL+W`. Needs `quickshell` and Python 3.
- **Waybar chips** for Tailscale and for screen recording with OBS, plus chips for [wl-kvm-bridge](https://github.com/dexedrne/wl-kvm-bridge) and [ryzen-tiers](https://github.com/dexedrne/ryzen-tiers) if you use those. Need `jq`. You add them to your Waybar config yourself.

[docs/make-it-yours.md](docs/make-it-yours.md) shows how to add the chips, what recording needs, and where to set the browser, the keyboard layout and the place for the weather.

It relies on upstream's file names and on Hyprland's Lua interface. Both can change, so check it against the versions you have.

## Credits and licence

[NOTICE.md](NOTICE.md) says what comes from where. GPL-3.0-or-later, see [LICENSE](LICENSE).

Tests for the panel: `python3 -B -m unittest discover -s home/.config/quickshell/field-kit/tests -p 'test_*.py'`
