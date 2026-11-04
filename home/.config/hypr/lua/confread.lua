-- Readers for the few hyprlang (.conf) files that other tools still write.
--
-- Hyprland 0.57 only reads Lua, but these files are still produced by tools
-- outside Hyprland, so the Lua config reads them instead of duplicating them:
--   * wallust/wallust-hyprland.conf  <- wallust (wallpaper colours)
--   * UserConfigs/UserAnimations.conf <- scripts/Animations.sh (animation picker)
-- Hyprland reloads when they change: compat/bin/wallust runs `hyprctl reload` after
-- `wallust run`, and the animation keybind reloads after the upstream picker closes.

local M = {}

function M.read(path)
    local f = io.open(path, "r")
    if not f then return nil end
    local s = f:read("a")
    f:close()
    return s
end

local function strip_comment(line)
    return (line:gsub("%s+#.*$", ""):gsub("^%s*#.*$", ""))
end

local function trim(s)
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- "$color12 = rgb(544395)" -> { color12 = "rgb(544395)", ... }
function M.vars(path)
    local out = {}
    local text = M.read(path)
    if not text then return out end
    for line in text:gmatch("[^\n]+") do
        local k, v = strip_comment(line):match("^%s*%$([%w_]+)%s*=%s*(.-)%s*$")
        if k then out[k] = v end
    end
    return out
end

local function truthy(v)
    v = trim(v):lower()
    return v == "1" or v == "yes" or v == "true" or v == "on"
end

local function split_commas(s)
    local parts = {}
    for p in (s .. ","):gmatch("([^,]*),") do parts[#parts + 1] = trim(p) end
    return parts
end

-- Applies an animations { ... } block from a hyprlang file:
--   enabled = yes
--   bezier = name, x0, y0, x1, y1
--   animation = leaf, on/off, speed, curve[, style]
-- Returns false if the file is missing, so the caller can fall back.
function M.apply_animations(path)
    local text = M.read(path)
    if not text then return false end
    local enabled = true
    for raw in text:gmatch("[^\n]+") do
        local line = trim(strip_comment(raw))
        local key, val = line:match("^([%w_]+)%s*=%s*(.+)$")
        if key == "enabled" then
            enabled = truthy(val)
        elseif key == "bezier" then
            local p = split_commas(val)
            -- 0.57 only accepts points within [-1, 2] (one old preset has a 6.9): clamp
            local function cl(v) return math.max(-1, math.min(2, tonumber(v) or 0)) end
            hl.curve(p[1], { type = "bezier", points = {
                { cl(p[2]), cl(p[3]) }, { cl(p[4]), cl(p[5]) },
            } })
        elseif key == "animation" then
            local p = split_commas(val)
            local spec = { leaf = p[1], enabled = truthy(p[2]) }
            if spec.enabled then
                -- 0.57 caps speed at 100 (the old borderangle preset used 180)
                spec.speed = math.min(tonumber(p[3]) or 1, 100)
                if p[4] and p[4] ~= "" then spec.bezier = p[4] end
                if p[5] and p[5] ~= "" then spec.style = p[5] end
            end
            hl.animation(spec)
        end
    end
    hl.config({ animations = { enabled = enabled } })
    return true
end

return M
