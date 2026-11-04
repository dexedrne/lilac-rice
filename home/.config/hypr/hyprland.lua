-- Hyprland 0.57+ config (Lua). Layer for the upstream desktop scripts.
-- https://wiki.hypr.land/configuring/
--
-- The upstream .conf files stay installed: some scripts
-- read them (RofiSearch.sh, WaybarScripts.sh and KeyBinds.sh read
-- UserConfigs/*.conf). Two of them are still the source of truth and are
-- read from Lua: wallust/wallust-hyprland.conf (colours) and
-- UserConfigs/UserAnimations.conf (animation picker).
--
-- Layout:
--   lua/vars.lua         paths, apps, wallust colours
--   lua/env.lua          environment variables (+ hyprctl compat shim on PATH)
--   lua/startup.lua      autostart
--   lua/keybinds.lua     all keybinds
--   lua/windowrules.lua  window + layer rules
--   lua/settings.lua     general/decoration/input/misc/... options
--   lua/animations.lua   animations (from UserConfigs/UserAnimations.conf)
--   lua/gestures.lua     touchpad gestures
--   monitors.lua         monitor layout (written by nwg-displays and MonitorProfiles.sh)
--   workspaces.lua       optional, written by nwg-displays
--   compat/bin/hyprctl   translates old `hyprctl dispatch/keyword` calls
--   compat/bin/wallust   reloads Hyprland after `wallust run` (new colours)
--   compat/bin/hypr-monitors2lua  converts Monitor_Profiles/*.conf for MonitorProfiles.sh
--
-- Check changes before restarting:  env -u HYPRLAND_INSTANCE_SIGNATURE Hyprland --verify-config

local HYPR = os.getenv("HOME") .. "/.config/hypr"
local function load(name) dofile(HYPR .. "/" .. name .. ".lua") end
local function loadIfExists(name)
    local f = io.open(HYPR .. "/" .. name .. ".lua", "r")
    if f then f:close(); load(name) end
end

load("lua/env")
load("lua/startup")
load("lua/keybinds")
load("lua/windowrules")
load("lua/settings")
load("lua/animations")
load("lua/gestures")
loadIfExists("monitors")   -- nwg-displays / MonitorProfiles.sh write this
loadIfExists("workspaces") -- nwg-displays writes this if you set workspace rules there
