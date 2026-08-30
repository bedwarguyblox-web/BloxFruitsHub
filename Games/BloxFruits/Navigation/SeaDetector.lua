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

function SeaDetector.getSea()
    local placeId = game.PlaceId
    local map = workspace:FindFirstChild("Map") or workspace:FindFirstChild("World")
    
    -- 1. Prioritize live workspace landmarks (works across all place loading states)
    if map then
        if map:FindFirstChild("Turtle") or map:FindFirstChild("Castle On The Sea") or map:FindFirstChild("Mansion") or workspace:FindFirstChild("ThirdSea") then
            return 3
        elseif map:FindFirstChild("Cafe") or map:FindFirstChild("Kingdom of Rose") or map:FindFirstChild("Green Zone") or workspace:FindFirstChild("SecondSea") then
            return 2
        elseif map:FindFirstChild("Jungle") or map:FindFirstChild("Pirate Starter") or workspace:FindFirstChild("FirstSea") then
            return 1
        end
    end

    if workspace:FindFirstChild("ThirdSea") then return 3 end
    if workspace:FindFirstChild("SecondSea") then return 2 end

    -- 2. Fallback to Place IDs if workspace is not fully loaded
    if placeId == 4442272183 then
        return 2
    elseif placeId == 7449423635 then
        return 3
    elseif placeId == 2753915549 then
        -- 3. Last resort fallback based on map coordinates (only if in main game ID)
        local player = game:GetService("Players").LocalPlayer
        local char = player and player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local pos = hrp.Position
            if pos.X < -8000 then
                return 3
            elseif pos.X < -200 or pos.Z > 5000 then
                return 2
            end
        end
    end

    return 1
end

return SeaDetector
