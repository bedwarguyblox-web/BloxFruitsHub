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
    local detectedSea = 1

    local placeId = game.PlaceId

    -- Official Blox Fruits PlaceIds (as of 2024)
    -- Sea 1 (First Sea): 2753915549
    -- Sea 2 (Second Sea): 4442272183
    -- Sea 3 (Third Sea): 7449423635

    if placeId == 2753915549 then
        detectedSea = 1
    elseif placeId == 4442272183 then
        detectedSea = 2
    elseif placeId == 7449423635 then
        detectedSea = 3
    else
        -- Fallback: Check for landmarks in Workspace if in an unknown PlaceId
        local map = workspace:FindFirstChild("Map") or workspace:FindFirstChild("World")
        if map then
            if map:FindFirstChild("Turtle") or map:FindFirstChild("Castle On The Sea") or map:FindFirstChild("Mansion") or workspace:FindFirstChild("ThirdSea") then
                detectedSea = 3
            elseif map:FindFirstChild("Cafe") or map:FindFirstChild("Kingdom of Rose") or map:FindFirstChild("Green Zone") or workspace:FindFirstChild("SecondSea") then
                detectedSea = 2
            else
                detectedSea = 1
            end
        else
            if workspace:FindFirstChild("ThirdSea") then
                detectedSea = 3
            elseif workspace:FindFirstChild("SecondSea") then
                detectedSea = 2
            else
                local player = game:GetService("Players").LocalPlayer
                local char = player and player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local pos = hrp.Position
                    if pos.X < -8000 then
                        detectedSea = 3
                    elseif pos.X < -200 or pos.Z > 5000 then
                        detectedSea = 2
                    else
                        detectedSea = 1
                    end
                else
                    detectedSea = 1
                end
            end
        end
    end

    return detectedSea
end

return SeaDetector
