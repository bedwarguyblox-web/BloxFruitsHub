--[[
    Modules/FPSBooster.lua
    Reversible visual optimization and graphics booster.
    Reduces GPU/CPU strain while preserving critical gameplay visuals.
--]]

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local FPSBooster = {}
FPSBooster.__index = FPSBooster

-- Cache tables for restoring original state when toggled off
local originalMaterials = {}
local originalLightingProps = {}
local originalLightingEffects = {}
local isEnabled = false

-- Safe visual optimization list
local SAFE_OPTIMIZE_MATERIALS = {
    [Enum.Material.SmoothPlastic] = true,
    [Enum.Material.Plastic] = true,
}

function FPSBooster.Toggle(state)
    if isEnabled == state then return end
    isEnabled = state

    if isEnabled then
        FPSBooster.Enable()
    else
        FPSBooster.Disable()
    end
end

function FPSBooster.Enable()
    -- 1. Cache & Optimize Lighting settings
    originalLightingProps["GlobalShadows"] = Lighting.GlobalShadows
    originalLightingProps["Technology"] = Lighting.Technology
    
    Lighting.GlobalShadows = false
    
    -- Cache lighting effects (Atmosphere, Bloom, DepthOfField, SunRays)
    for _, effect in ipairs(Lighting:GetChildren()) do
        if effect:IsA("PostEffect") or effect:IsA("Atmosphere") then
            if originalLightingEffects[effect] == nil then
                originalLightingEffects[effect] = effect.Enabled
            end
            effect.Enabled = false
        end
    end

    -- Optimize Terrain Water
    if Workspace:FindFirstChildOfClass("Terrain") then
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        originalLightingProps["WaterWaveSize"] = terrain.WaterWaveSize
        originalLightingProps["WaterWaveSpeed"] = terrain.WaterWaveSpeed
        originalLightingProps["WaterReflectance"] = terrain.WaterReflectance
        terrain.WaterWaveSize = 0
        terrain.WaterWaveSpeed = 0
        terrain.WaterReflectance = 0
    end

    -- 2. Optimize Workspace Parts (Convert to Plastic material, keep visible)
    task.spawn(function()
        local descendants = Workspace:GetDescendants()
        local batchCount = 0
        
        for _, item in ipairs(descendants) do
            if item:IsA("BasePart") and not item:IsA("Terrain") then
                -- Skip player character parts to preserve character appearance
                local parentModel = item:FindFirstAncestorOfClass("Model")
                local isCharacter = parentModel and parentModel:FindFirstChildOfClass("Humanoid")
                
                if not isCharacter then
                    if not originalMaterials[item] then
                        originalMaterials[item] = {
                            Material = item.Material,
                            Reflectance = item.Reflectance,
                            CastShadow = item.CastShadow
                        }
                    end
                    
                    item.Material = Enum.Material.Plastic
                    item.Reflectance = 0
                    item.CastShadow = false
                end
            elseif item:IsA("Texture") or item:IsA("Decal") then
                -- Hide textures/decals for max FPS boost
                if originalMaterials[item] == nil then
                    originalMaterials[item] = item.Transparency
                end
                item.Transparency = 1
            elseif item:IsA("ParticleEmitter") or item:IsA("Trail") or item:IsA("Smoke") or item:IsA("Fire") then
                local parentName = item.Parent and item.Parent.Name or ""
                if not string.find(parentName:lower(), "skill") and not string.find(parentName:lower(), "fx") then
                    if originalMaterials[item] == nil then
                        originalMaterials[item] = item.Enabled
                    end
                    item.Enabled = false
                end
            end
            
            -- Yield to prevent script timeout/freezing
            batchCount = batchCount + 1
            if batchCount % 500 == 0 then
                task.wait()
            end
        end
    end)
end

function FPSBooster.Disable()
    -- 1. Restore Lighting
    if originalLightingProps["GlobalShadows"] ~= nil then
        Lighting.GlobalShadows = originalLightingProps["GlobalShadows"]
    end

    if Workspace:FindFirstChildOfClass("Terrain") then
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if originalLightingProps["WaterWaveSize"] then terrain.WaterWaveSize = originalLightingProps["WaterWaveSize"] end
        if originalLightingProps["WaterWaveSpeed"] then terrain.WaterWaveSpeed = originalLightingProps["WaterWaveSpeed"] end
        if originalLightingProps["WaterReflectance"] then terrain.WaterReflectance = originalLightingProps["WaterReflectance"] end
    end

    for effect, originalState in pairs(originalLightingEffects) do
        if effect and effect.Parent then
            effect.Enabled = originalState
        end
    end
    table.clear(originalLightingEffects)

    -- 2. Restore Parts & Visual Elements
    task.spawn(function()
        local batchCount = 0
        for part, data in pairs(originalMaterials) do
            if part and part.Parent then
                if typeof(data) == "table" then
                    part.Material = data.Material
                    part.Reflectance = data.Reflectance
                    if data.CastShadow ~= nil then part.CastShadow = data.CastShadow end
                elseif typeof(data) == "boolean" then
                    part.Enabled = data
                elseif typeof(data) == "number" then
                    part.Transparency = data
                end
            end
            
            batchCount = batchCount + 1
            if batchCount % 500 == 0 then
                task.wait()
            end
        end
        table.clear(originalMaterials)
    end)
end

return FPSBooster
