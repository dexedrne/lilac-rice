-- Animations come from UserConfigs/UserAnimations.conf, because the animation
-- picker (SUPER SHIFT A -> scripts/Animations.sh) copies presets from
-- animations/*.conf into that file and then runs `hyprctl reload`.
local V = dofile(os.getenv("HOME") .. "/.config/hypr/lua/vars.lua")
local confread = dofile(V.HYPR .. "/lua/confread.lua")

if not confread.apply_animations(V.animationsFile) then
    -- File missing: same values the file had on 2026-11-01.
    hl.config({ animations = { enabled = true } })
    local function bez(n, a, b, c2, d) hl.curve(n, { type = "bezier", points = { { a, b }, { c2, d } } }) end
    bez("wind", 0.05, 0.9, 0.1, 1.05)
    bez("winIn", 0.1, 1.1, 0.1, 1.1)
    bez("winOut", 0.3, -0.3, 0, 1)
    bez("liner", 1, 1, 1, 1)
    bez("overshot", 0.05, 0.9, 0.1, 1.05)
    bez("smoothOut", 0.5, 0, 0.99, 0.99)
    bez("smoothIn", 0.5, -0.5, 0.68, 1.5)
    hl.animation({ leaf = "windows", enabled = true, speed = 6, bezier = "wind", style = "slide" })
    hl.animation({ leaf = "windowsIn", enabled = true, speed = 5, bezier = "winIn", style = "slide" })
    hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "smoothOut", style = "slide" })
    hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "wind", style = "slide" })
    hl.animation({ leaf = "border", enabled = true, speed = 1, bezier = "liner" })
    hl.animation({ leaf = "borderangle", enabled = true, speed = 100, bezier = "liner" })
    hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "smoothOut" })
    hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "overshot" })
    hl.animation({ leaf = "workspacesIn", enabled = true, speed = 5, bezier = "winIn", style = "slide" })
    hl.animation({ leaf = "workspacesOut", enabled = true, speed = 5, bezier = "winOut", style = "slide" })
end
