-- Touchpad gestures (was the `gesture =` lines in configs/SystemSettings.conf).
local V = dofile(os.getenv("HOME") .. "/.config/hypr/lua/vars.lua")

local function zoomBy(mult)
    return function()
        local z = tonumber(hl.get_config("cursor.zoom_factor")) or 1
        if z < 1 then z = 1 end
        hl.config({ cursor = { zoom_factor = math.max(1, z * mult) } })
    end
end

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 4, direction = "up", action = zoomBy(1.5) })
hl.gesture({ fingers = 4, direction = "down", action = zoomBy(1 / 1.5) })
hl.gesture({ fingers = 3, direction = "up", action = function()
    hl.exec_cmd(V.scriptsDir .. "/OverviewToggle.sh")
end })
