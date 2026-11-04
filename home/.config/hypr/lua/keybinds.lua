-- Keybinds. Converted from, in the old load order:
--   configs/Keybinds.conf -> configs/Laptops.conf -> UserConfigs/UserKeybinds.conf
-- (UserConfigs/Laptops.conf only defined variables.)
local V = dofile(os.getenv("HOME") .. "/.config/hypr/lua/vars.lua")
local mod, S, U = V.mainMod, V.scriptsDir, V.UserScripts
local dsp = hl.dsp

local function bind(keys, action, opts) return hl.bind(keys, action, opts) end
local function exec(cmd) return dsp.exec_cmd(cmd) end
local function notify(title, body)
    hl.exec_cmd("notify-send -e -u low -i " .. V.HOME .. "/.config/swaync/images/ja.png '" .. title .. "' '" .. body .. "'")
end

----------------------------------------------------------------------
-- configs/Keybinds.conf
----------------------------------------------------------------------
bind("CTRL + ALT + Delete", dsp.exit())                                   -- exit Hyprland
bind(mod .. " + Q", dsp.window.close())                                    -- close active (not kill)
bind(mod .. " + SHIFT + Q", exec(S .. "/KillActiveProcess.sh"))            -- kill active process
bind("CTRL + ALT + L", exec(S .. "/LockScreen.sh"))                        -- screen lock
bind("CTRL + ALT + P", exec(S .. "/Wlogout.sh"))                           -- power menu
bind(mod .. " + SHIFT + N", exec("swaync-client -t -sw"))                  -- notification panel
bind(mod .. " + SHIFT + E", exec(S .. "/Kool_Quick_Settings.sh"))          -- settings menu

-- Master layout
bind(mod .. " + CTRL + D", dsp.layout("removemaster"))
bind(mod .. " + I", dsp.layout("addmaster"))
bind(mod .. " + CTRL + Return", dsp.layout("swapwithmaster"))

-- Dwindle layout
bind(mod .. " + P", dsp.window.pseudo())
bind(mod .. " + M", dsp.layout("splitratio 0.3"))

-- Groups
bind(mod .. " + G", dsp.group.toggle())
bind(mod .. " + CTRL + tab", dsp.group.next())

-- Cycle windows if floating, bring to top
bind("ALT + tab", function()
    hl.dispatch(dsp.window.cycle_next())
    hl.dispatch(dsp.window.alter_zorder({ mode = "top" }))
end)

-- Special keys
bind("XF86AudioRaiseVolume", exec(S .. "/Volume.sh --inc"), { repeating = true, locked = true })
bind("XF86AudioLowerVolume", exec(S .. "/Volume.sh --dec"), { repeating = true, locked = true })
bind("XF86AudioMicMute", exec(S .. "/Volume.sh --toggle-mic"), { locked = true })
bind("XF86AudioMute", exec(S .. "/Volume.sh --toggle"), { locked = true })
bind("XF86Sleep", exec("systemctl suspend"), { locked = true })
bind("XF86RFKill", exec(S .. "/AirplaneMode.sh"), { locked = true })

-- Media
-- (the old xf86AudioPlayPause bind is dropped: no such key name exists)
bind("XF86AudioPause", exec(S .. "/MediaCtrl.sh --pause"), { locked = true })
bind("XF86AudioPlay", exec(S .. "/MediaCtrl.sh --pause"), { locked = true })
bind("XF86AudioNext", exec(S .. "/MediaCtrl.sh --nxt"), { locked = true })
bind("XF86AudioPrev", exec(S .. "/MediaCtrl.sh --prv"), { locked = true })
bind("XF86AudioStop", exec(S .. "/MediaCtrl.sh --stop"), { locked = true })

-- Screenshots
bind(mod .. " + Print", exec(S .. "/ScreenShot.sh --now"))
bind(mod .. " + SHIFT + Print", exec(S .. "/ScreenShot.sh --area"))
bind(mod .. " + CTRL + Print", exec(S .. "/ScreenShot.sh --in5"))
bind(mod .. " + CTRL + SHIFT + Print", exec(S .. "/ScreenShot.sh --in10"))
bind("ALT + Print", exec(S .. "/ScreenShot.sh --active"))
bind(mod .. " + SHIFT + S", exec(S .. "/ScreenShot.sh --swappy"))

-- Resize windows
bind(mod .. " + SHIFT + left", dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
bind(mod .. " + SHIFT + right", dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
bind(mod .. " + SHIFT + up", dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
bind(mod .. " + SHIFT + down", dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true })

-- Move / swap / focus windows
for key, dir in pairs({ left = "left", right = "right", up = "up", down = "down" }) do
    bind(mod .. " + CTRL + " .. key, dsp.window.move({ direction = dir }))
    bind(mod .. " + ALT + " .. key, dsp.window.swap({ direction = dir }))
    bind(mod .. " + " .. key, dsp.focus({ direction = dir }))
end

-- Workspaces
bind(mod .. " + tab", dsp.focus({ workspace = "m+1" }))
bind(mod .. " + SHIFT + tab", dsp.focus({ workspace = "m-1" }))

-- Special workspace
bind(mod .. " + SHIFT + U", dsp.window.move({ workspace = "special", follow = true }))
bind(mod .. " + U", dsp.workspace.toggle_special("special"))

-- 1..10 by keycode (code:10 = key 1 ... code:19 = key 0)
for i = 1, 10 do
    local key = "code:" .. (9 + i)
    bind(mod .. " + " .. key, dsp.focus({ workspace = tostring(i) }))
    bind(mod .. " + SHIFT + " .. key, dsp.window.move({ workspace = tostring(i), follow = true }))
    bind(mod .. " + CTRL + " .. key, dsp.window.move({ workspace = tostring(i), follow = false }))
end
bind(mod .. " + SHIFT + bracketleft", dsp.window.move({ workspace = "-1", follow = true }))
bind(mod .. " + SHIFT + bracketright", dsp.window.move({ workspace = "+1", follow = true }))
bind(mod .. " + CTRL + bracketleft", dsp.window.move({ workspace = "-1", follow = false }))
bind(mod .. " + CTRL + bracketright", dsp.window.move({ workspace = "+1", follow = false }))

-- Scroll through existing workspaces
bind(mod .. " + mouse_down", dsp.focus({ workspace = "e+1" }))
bind(mod .. " + mouse_up", dsp.focus({ workspace = "e-1" }))
bind(mod .. " + period", dsp.focus({ workspace = "e+1" }))
bind(mod .. " + comma", dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mouse
bind(mod .. " + mouse:272", dsp.window.drag(), { mouse = true })
bind(mod .. " + mouse:273", dsp.window.resize(), { mouse = true })

----------------------------------------------------------------------
-- SUPER J / K / O follow the layout.
-- Was scripts/KeybindsLayoutInit.sh (startup) + scripts/ChangeLayout.sh
-- (SUPER ALT L), which used `hyprctl keyword bind/unbind`.
----------------------------------------------------------------------
local layoutBinds = {}
local function setLayoutBinds(layout, withSplit)
    for _, b in ipairs(layoutBinds) do b:remove() end
    layoutBinds = {}
    if layout == "master" then
        layoutBinds[#layoutBinds + 1] = bind(mod .. " + J", dsp.layout("cyclenext"))
        layoutBinds[#layoutBinds + 1] = bind(mod .. " + K", dsp.layout("cycleprev"))
    else
        layoutBinds[#layoutBinds + 1] = bind(mod .. " + J", dsp.window.cycle_next())
        layoutBinds[#layoutBinds + 1] = bind(mod .. " + K", dsp.window.cycle_next({ next = false }))
        if withSplit then -- ChangeLayout.sh added SUPER O only when switching back to dwindle
            layoutBinds[#layoutBinds + 1] = bind(mod .. " + O", dsp.layout("togglesplit"))
        end
    end
end
setLayoutBinds("dwindle")

-- Functions shared with scripts: `hyprctl eval 'KooL.gameMode()'` etc.
-- (scripts/GameMode.sh, ChangeBlur.sh and ChangeLayout.sh now just call these).
KooL = KooL or {}

function KooL.toggleLayout()
    if hl.get_config("general.layout") == "master" then
        hl.config({ general = { layout = "dwindle" } })
        setLayoutBinds("dwindle", true)
        notify(" Dwindle Layout", "")
    else
        hl.config({ general = { layout = "master" } })
        setLayoutBinds("master")
        notify(" Master Layout", "")
    end
end
bind(mod .. " + ALT + L", function() KooL.toggleLayout() end)

----------------------------------------------------------------------
-- configs/Laptops.conf
----------------------------------------------------------------------
bind("XF86KbdBrightnessDown", exec(S .. "/BrightnessKbd.sh --dec"), { repeating = true })
bind("XF86KbdBrightnessUp", exec(S .. "/BrightnessKbd.sh --inc"), { repeating = true })
bind("XF86Launch1", exec("rog-control-center"))
bind("XF86Launch3", exec("asusctl led-mode -n"))
bind("XF86Launch4", exec("asusctl profile -n"))
bind("XF86MonBrightnessDown", exec(S .. "/Brightness.sh --dec"), { repeating = true })
bind("XF86MonBrightnessUp", exec(S .. "/Brightness.sh --inc"), { repeating = true })

-- Touchpad toggle (was scripts/TouchPad.sh via `hyprctl keyword $TOUCHPAD_ENABLED`)
local touchpadOn = true
bind("XF86TouchpadToggle", function()
    touchpadOn = not touchpadOn
    hl.device({ name = V.touchpad, enabled = touchpadOn })
    notify(touchpadOn and " Enabling" or " Disabling", " touchpad")
end)

bind(mod .. " + F6", exec(S .. "/ScreenShot.sh --now"))
bind(mod .. " + SHIFT + F6", exec(S .. "/ScreenShot.sh --area"))
bind(mod .. " + CTRL + F6", exec(S .. "/ScreenShot.sh --in5"))
bind(mod .. " + ALT + F6", exec(S .. "/ScreenShot.sh --in10"))
bind("ALT + F6", exec(S .. "/ScreenShot.sh --active"))

----------------------------------------------------------------------
-- UserConfigs/UserKeybinds.conf
----------------------------------------------------------------------
bind(mod .. " + D", exec("pkill rofi || true && rofi -show drun -modi drun,filebrowser,run,window"))
-- Browsers (same flags as ~/.local/share/applications/*.desktop; the default browser
-- for links stays whatever xdg-settings says, currently Chromium)
bind(mod .. " + B", exec("brave --password-store=gnome-libsecret"))
bind(mod .. " + C", exec("/usr/bin/chromium --password-store=gnome-libsecret"))
bind(mod .. " + A", exec("pkill rofi || true && ags -t 'overview'"))
bind(mod .. " + Return", exec(V.term))
bind(mod .. " + E", exec(V.files))

bind(mod .. " + H", exec(S .. "/KeyHints.sh"))
bind(mod .. " + ALT + R", exec(S .. "/Refresh.sh"))
bind(mod .. " + ALT + E", exec(S .. "/RofiEmoji.sh"))
bind(mod .. " + S", exec(S .. "/RofiSearch.sh"))
bind(mod .. " + ALT + V", exec(S .. "/ClipManager.sh"))
bind(mod .. " + CTRL + R", exec(S .. "/RofiThemeSelector.sh"))
bind(mod .. " + CTRL + SHIFT + R", exec("pkill rofi || true && " .. S .. "/RofiThemeSelector-modified.sh"))

-- Blur toggle (was scripts/ChangeBlur.sh via `hyprctl keyword`)
function KooL.toggleBlur()
    if hl.get_config("decoration.blur.passes") == 2 then
        hl.config({ decoration = { blur = { size = 2, passes = 1 } } })
        notify(" Less Blur", "")
    else
        hl.config({ decoration = { blur = { size = 5, passes = 2 } } })
        notify(" Normal Blur", "")
    end
end
bind(mod .. " + ALT + O", function() KooL.toggleBlur() end)

-- Game mode (was scripts/GameMode.sh via `hyprctl --batch keyword ...`)
function KooL.gameMode()
    if hl.get_config("animations.enabled") then
        hl.config({
            animations = { enabled = false },
            decoration = { shadow = { enabled = false }, blur = { enabled = false }, rounding = 0 },
            general = { gaps_in = 0, gaps_out = 0, border_size = 1 },
        })
        hl.window_rule({ name = "gamemode-opaque", match = { class = ".*" },
                         opacity = "1 override 1 override 1 override" })
        hl.exec_cmd("awww kill")
        notify(" Gamemode:", " enabled")
    else
        -- restore wallpaper + colours, then reload the config to undo the above
        hl.exec_cmd("(awww-daemon --format xrgb && awww img $HOME/.config/rofi/.current_wallpaper) & sleep 0.1; "
            .. S .. "/WallustSwww.sh; sleep 0.5; " .. S .. "/Refresh.sh; "
            .. "notify-send -e -u normal -i $HOME/.config/swaync/images/ja.png ' Gamemode:' ' disabled'")
        hl.dispatch(dsp.reload_config())
    end
end
-- Super+Shift+G: with Feral gamemode installed this is the full game mode (performance power,
-- boost, full GPU clocks, CPU governor, effects off; see ~/.local/bin/gamemode-toggle and
-- ~/.config/gamemode.ini). Without gamemode it falls back to the visual-only mode above.
local function haveGamemode()
    local f = io.open("/usr/bin/gamemoded", "r")
    if f then f:close(); return true end
    return false
end
bind(mod .. " + SHIFT + G", function()
    if haveGamemode() then
        hl.exec_cmd(V.HOME .. "/.local/bin/gamemode-toggle")
    else
        KooL.gameMode()
    end
end)

bind(mod .. " + SHIFT + F", dsp.window.fullscreen())
bind(mod .. " + CTRL + F", dsp.window.fullscreen({ mode = "maximized" }))
bind(mod .. " + SPACE", dsp.window.float())

-- All-float mode for the current workspace (was `hyprctl dispatch workspaceopt allfloat`,
-- a dispatcher that no longer exists): floats every window, or re-tiles if all float.
bind(mod .. " + ALT + SPACE", function()
    local ws = hl.get_active_workspace()
    if not ws then return end
    local wins = hl.get_workspace_windows(ws)
    local anyTiled = false
    for _, w in ipairs(wins) do
        if not w.floating then anyTiled = true end
    end
    for _, w in ipairs(wins) do
        hl.dispatch(dsp.window.float({ window = "address:" .. w.address, action = anyTiled and "enable" or "disable" }))
    end
end)

-- Dropdown terminal
bind(mod .. " + SHIFT + Return", dsp.exec_cmd(V.term, {
    float = true,
    move = { "monitor_w*0.15", "monitor_h*0.05" },
    size = { "monitor_w*0.7", "monitor_h*0.6" },
}))

-- Desktop zoom (was `hyprctl keyword cursor:zoom_factor ...`)
local function zoomBy(mult)
    return function()
        local z = tonumber(hl.get_config("cursor.zoom_factor")) or 1
        if z < 1 then z = 1 end
        hl.config({ cursor = { zoom_factor = math.max(1, z * mult) } })
    end
end
bind(mod .. " + ALT + mouse_down", zoomBy(2.0))
bind(mod .. " + ALT + mouse_up", zoomBy(0.5))

-- Waybar
bind(mod .. " + CTRL + ALT + B", exec("pkill -SIGUSR1 waybar"))
bind(mod .. " + CTRL + B", exec(S .. "/WaybarStyles.sh"))
bind(mod .. " + ALT + B", exec(S .. "/WaybarLayout.sh"))

-- User scripts
bind(mod .. " + SHIFT + M", exec(U .. "/RofiBeats.sh"))
bind(mod .. " + W", exec(U .. "/WallpaperSelect.sh"))
bind(mod .. " + CTRL + W", exec(V.HOME .. "/.config/quickshell/field-kit/open.sh wallpaper"))
bind(mod .. " + SHIFT + W", exec(U .. "/WallpaperEffects.sh"))
bind("CTRL + ALT + W", exec(U .. "/WallpaperRandom.sh"))
bind(mod .. " + CTRL + O", exec("hyprctl setprop active opaque toggle"))
bind(mod .. " + SHIFT + K", exec(S .. "/KeyBinds.sh"))
bind(mod .. " + SHIFT + A", exec(S .. "/Animations.sh; hyprctl reload"))
bind(mod .. " + SHIFT + O", exec(U .. "/ZshChangeTheme.sh"))
bind("ALT + Shift_L", exec(S .. "/SwitchKeyboardLayout.sh"), { locked = true, non_consuming = true })
bind(mod .. " + ALT + C", exec(U .. "/RofiCalc.sh"))
