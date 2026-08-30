--[[
    Utils/SeaDetector.lua
    Detects the current Blox Fruits Sea based on PlaceId.
--]]

local SeaDetector = {}
SeaDetector.__index = SeaDetector

local SEA_PLACE_IDS = {
    [1] = {2753915549, 4777817887}, -- Sea 1 (First Sea / World 1)
    [2] = {4442272183, 7449423635}, -- Sea 2 (Second Sea / World 2)
    [3] = {7449423635, 1234567890}  -- Sea 3 (Third Sea / World 3)
}

local cachedSea = nil

function SeaDetector.getSea()
    if cachedSea then
        return cachedSea
    end

    local placeId = game.PlaceId

    -- Check known PlaceIDs for Blox Fruits
    if placeId == 2753915549 then
        cachedSea = 1
    elseif placeId == 4442272183 then
        cachedSea = 2
    elseif placeId == 7449423635 then
        cachedSea = 3
    else
        -- Fallback detection based on workspace landmarks if PlaceId doesn't match standard
        if game.Workspace:FindFirstChild("Map") then
            local map = game.Workspace.Map
            if map:FindFirstChild("Turtle") or map:FindFirstChild("Castle On The Sea") then
                cachedSea = 3
            elseif map:FindFirstChild("Cafe") or map:FindFirstChild("Green Zone") then
                cachedSea = 2
            else
                cachedSea = 1
            end
        else
            cachedSea = 1 -- Default fallback
        end
    end

    return cachedSea
end

return SeaDetector
