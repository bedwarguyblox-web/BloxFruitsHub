--[[
    Features/Misc.lua
    Misc module for Quality-of-Life options, optimization toggles, and UI integration.
    
    Bug fix: Now applies saved FPSBooster/RemoveFog state on Init (not just on future changes).
--]]

local Lighting = game:GetService("Lighting")
local Config = require(script.Parent.Parent.Core.Config)
local FPSBooster = require(script.Parent.Parent.Performance.FPSBooster)

local Misc = {}
Misc.__index = Misc

local originalFogEnd = Lighting.FogEnd
local _initialized = false

function Misc.Init()
    if _initialized then return end
    _initialized = true

    -- Connect setting change listeners for future changes
    Config.OnSettingChanged.Event:Connect(function(key, value)
        if key == "FPSBooster" then
            FPSBooster.Toggle(value)
        elseif key == "RemoveFog" then
            Misc.ToggleRemoveFog(value)
        end
    end)

    -- Apply any saved state that was loaded before this Init ran
    -- This fixes the bug where FPS Booster was ON in saved settings
    -- but never got applied because the listener wasn't connected yet.
    if Config.Settings.FPSBooster then
        FPSBooster.Toggle(true)
    end

    if Config.Settings.RemoveFog then
        Misc.ToggleRemoveFog(true)
    end
end

function Misc.ToggleRemoveFog(state)
    if state then
        originalFogEnd = Lighting.FogEnd
        Lighting.FogEnd = 999999
    else
        Lighting.FogEnd = originalFogEnd or 10000
    end
end

function Misc.ToggleFPSBooster(state)
    Config.SetSetting("FPSBooster", state)
end

return Misc
