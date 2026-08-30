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
    -- Sea 1 (First Sea): Main hub + spawn
    -- Sea 2 (Second Sea): Kingdom of Rose hub
    -- Sea 3 (Third Sea): Mansion hub
    if placeId == 2753915549 then         -- Blox Fruits (main game)
        -- Determine sea from workspace landmarks at runtime
        local map = workspace:FindFirstChild("Map") or workspace:FindFirstChild("World")

        if map then
            -- Sea 3 landmarks
            if map:FindFirstChild("Turtle") or map:FindFirstChild("Castle On The Sea")
               or map:FindFirstChild("Mansion") or workspace:FindFirstChild("ThirdSea") then
                detectedSea = 3
            -- Sea 2 landmarks
            elseif map:FindFirstChild("Cafe") or map:FindFirstChild("Kingdom of Rose")
                or map:FindFirstChild("Green Zone") or workspace:FindFirstChild("SecondSea") then
                detectedSea = 2
            else
                detectedSea = 1
            end
        else
            -- Fallback: check for sea-specific NPCs / folders directly in workspace
            if workspace:FindFirstChild("ThirdSea") then
                detectedSea = 3
            elseif workspace:FindFirstChild("SecondSea") then
                detectedSea = 2
            else
                -- Last resort: check player's HumanoidRootPart position
                -- Sea 2 starts beyond X: ~-400, Sea 3 beyond X: ~-12000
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
                    detectedSea = 1 -- absolute fallback
                end
            end
        end
    else
        detectedSea = 1  -- unknown place, default
    end

    return detectedSea
end

return SeaDetector
