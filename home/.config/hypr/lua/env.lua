-- Environment variables (configs/ENVariables.conf + UserConfigs/01-UserDefaults.conf).
local V = dofile(os.getenv("HOME") .. "/.config/hypr/lua/vars.lua")

hl.env("DOTS_VERSION", "2.3.20")

-- Toolkit backends
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("CLUTTER_BACKEND", "wayland")

-- XDG
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")

-- Qt (qt5ct was set first and then overridden by qt6ct in the old config)
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_QUICK_CONTROLS_STYLE", "org.hyprland.style")

-- Scaling
hl.env("GDK_SCALE", "1")
hl.env("QT_SCALE_FACTOR", "1")

-- Cursor
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("HYPRCURSOR_SIZE", "24")

-- Apps
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("EDITOR", "vim")

-- hyprctl compatibility shim (compat/bin/hyprctl): translates old-style
-- `hyprctl dispatch <name> <args>` / `hyprctl keyword` calls made by the
-- JaKooLit scripts, waybar, swaync and hypridle into 0.57 Lua.
local compat = V.HYPR .. "/compat/bin"
local path = os.getenv("PATH") or "/usr/local/bin:/usr/bin"
if not path:find(compat, 1, true) then
    hl.env("PATH", compat .. ":" .. path)
end
