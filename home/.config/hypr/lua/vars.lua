-- Shared paths, apps and colours (was the $variables spread across the .conf files).

local HOME = os.getenv("HOME")
local HYPR = HOME .. "/.config/hypr"
local confread = dofile(HYPR .. "/lua/confread.lua")

local V = {
    HOME        = HOME,
    HYPR        = HYPR,
    scriptsDir  = HYPR .. "/scripts",
    UserScripts = HYPR .. "/UserScripts",
    UserConfigs = HYPR .. "/UserConfigs",
    configs     = HYPR .. "/configs",

    mainMod = "SUPER",

    -- term/files come from UserConfigs/01-UserDefaults.conf below (still the
    -- one place to change them: RofiSearch.sh and WaybarScripts.sh read it too)
    edit  = os.getenv("EDITOR") or "nano",

    -- configs/Laptops.conf (ASUS touchpad name from the upstream dots)
    touchpad = "asue1209:00-04f3:319f-touchpad",

    wallustFile    = HYPR .. "/wallust/wallust-hyprland.conf",
    animationsFile = HYPR .. "/UserConfigs/UserAnimations.conf",
}

local defaults = confread.vars(HYPR .. "/UserConfigs/01-UserDefaults.conf")
V.term  = defaults.term or "kitty"
V.files = defaults.files or "thunar"

-- wallust colours, re-read on every config load (compat/bin/wallust reloads after `wallust run`).
-- Fallbacks are the colours that were in the file on 2026-11-01.
local fallback = {
    background = "rgb(1A191E)", foreground = "rgb(E9C3E3)",
    color0  = "rgb(413F45)", color10 = "rgb(251939)",
    color12 = "rgb(544395)", color15 = "rgb(D7A1CF)",
}
V.colors = setmetatable(confread.vars(V.wallustFile), { __index = fallback })

return V
