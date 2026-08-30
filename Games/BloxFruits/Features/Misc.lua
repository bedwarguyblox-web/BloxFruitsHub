--[[
    Modules/Misc.lua
    Misc module for Quality-of-Life options, optimization toggles, and UI integration.
--]]

local Lighting = game:GetService("Lighting")
local Config = require(script.Parent.Parent.Core.Config)
local FPSBooster = require(script.Parent.Parent.Performance.FPSBooster)

local Misc = {}
Misc.__index = Misc

local originalFogEnd = Lighting.FogEnd

function Misc.Init()
    -- Connect setting change listeners
    Config.OnSettingChanged.Event:Connect(function(key, value)
        if key == "FPSBooster" then
            FPSBooster.Toggle(value)
        elseif key == "RemoveFog" then
            Misc.ToggleRemoveFog(value)
        end
    end)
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
