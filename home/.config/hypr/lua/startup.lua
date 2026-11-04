-- Autostart (was every exec-once, in the old load order:
--   hyprland.conf -> configs/Startup_Apps.conf -> UserConfigs/Startup_Apps.conf -> hyprland.conf)
local V = dofile(os.getenv("HOME") .. "/.config/hypr/lua/vars.lua")
local S, U = V.scriptsDir, V.UserScripts

hl.on("hyprland.start", function()
    local run = hl.exec_cmd

    -- initial theming on first boot only (no-op while ~/.config/hypr/.initial_startup_done exists)
    run(V.HYPR .. "/initial-boot.sh")

    -- configs/Startup_Apps.conf
    run("awww-daemon --format argb")
    run("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    run("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    run(S .. "/Dropterminal.sh kitty")
    run(S .. "/Polkit.sh")
    run("nm-applet --indicator")
    run("nm-tray")
    run("swaync")
    run("waybar")
    run("hypridle")
    run(S .. "/Hyprsunset.sh init")
    run("wl-paste --type text --watch cliphist store")
    run("wl-paste --type image --watch cliphist store")
    run("blueman-applet")
    -- scripts/KeybindsLayoutInit.sh is no longer run: lua/keybinds.lua sets SUPER J/K itself.

    -- UserConfigs/Startup_Apps.conf
    run("sleep 1 && (awww query || awww-daemon --format argb) && sleep 1 && awww img $HOME/.config/hypr/wallpaper_effects/.wallpaper_current")

    -- Start the user session properly (2026-08-23). Without these, hyprland-session.target
    -- and graphical-session.target never activate: xdg-desktop-portal stays dead (browser
    -- launches spray windows and error) and Chromium cannot reach gnome-keyring, so every
    -- v11-encrypted cookie fails to decrypt and you appear logged out of everything.
    run("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE")
    run("systemctl --user start hyprland-session.target")
end)
