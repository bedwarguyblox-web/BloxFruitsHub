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

    -- 2. Optimize Workspace Parts (Convert to Plastic material, keep visible)
    for _, item in ipairs(Workspace:GetDescendants()) do
        if item:IsA("BasePart") and not item:IsA("Terrain") then
            -- Skip player character parts to preserve character appearance
            local parentModel = item:FindFirstAncestorOfClass("Model")
            local isCharacter = parentModel and parentModel:FindFirstChildOfClass("Humanoid")
            
            if not isCharacter then
                -- Store original material if not already stored
                if not originalMaterials[item] then
                    originalMaterials[item] = {
                        Material = item.Material,
                        Reflectance = item.Reflectance
                    }
                end
                
                -- Convert material to Plastic for lower draw calls / shader complexity
                item.Material = Enum.Material.Plastic
                item.Reflectance = 0
            end
        elseif item:IsA("ParticleEmitter") or item:IsA("Trail") or item:IsA("Smoke") or item:IsA("Fire") then
            -- Note: Keep skill effects functional but disable background ambient visual clutter
            local parentName = item.Parent and item.Parent.Name or ""
            if not string.find(parentName:lower(), "skill") and not string.find(parentName:lower(), "fx") then
                if originalMaterials[item] == nil then
                    originalMaterials[item] = item.Enabled
                end
                item.Enabled = false
            end
        end
    end
end

function FPSBooster.Disable()
    -- 1. Restore Lighting
    if originalLightingProps["GlobalShadows"] ~= nil then
        Lighting.GlobalShadows = originalLightingProps["GlobalShadows"]
    end

    for effect, originalState in pairs(originalLightingEffects) do
        if effect and effect.Parent then
            effect.Enabled = originalState
        end
    end
    table.clear(originalLightingEffects)

    -- 2. Restore Parts & Visual Elements
    for part, data in pairs(originalMaterials) do
        if part and part.Parent then
            if typeof(data) == "table" then
                part.Material = data.Material
                part.Reflectance = data.Reflectance
            elseif typeof(data) == "boolean" then
                part.Enabled = data
            end
        end
    end
    table.clear(originalMaterials)
end

return FPSBooster
