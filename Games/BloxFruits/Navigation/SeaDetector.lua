--[[
    Utils/SeaDetector.lua
    Detects the current Blox Fruits Sea.
    Priority: PlaceId → Workspace landmarks → Player position → Default 1
    Waits for game to load before scanning.
--]]

local Players = game:GetService("Players")

local SeaDetector = {}
SeaDetector.__index = SeaDetector

-- Blox Fruits PlaceIds (each sea is a separate Place under the same Universe)
local SEA_BY_PLACE_ID = {
    [2753915549] = 1,  -- First Sea
    [4442272183] = 2,  -- Second Sea
    [7449423635] = 3,  -- Third Sea
}

-- Landmark names unique to each sea (checked inside workspace descendants)
local SEA3_LANDMARKS = {
    "Floating Turtle", "Castle on the Sea", "Mansion", "Hydra Island",
    "Great Tree", "Port Town", "Haunted Castle", "Sea of Treats",
}
local SEA2_LANDMARKS = {
    "Kingdom of Rose", "Green Zone", "Graveyard", "Dark Arena",
    "Cafe", "Hot and Cold", "Cursed Ship", "Ice Castle", "Forgotten Island",
}
local SEA1_LANDMARKS = {
    "Jungle", "Pirate Village", "Desert", "Frozen Village",
    "Marine Fortress", "Middle Town", "Fountain City", "Skylands",
    "Pirate Starter", "Starter",
}

local function hasAnyChild(parent, names)
    for _, name in ipairs(names) do
        if parent:FindFirstChild(name) then
            return true
        end
    end
    return false
end

function SeaDetector.getSea()
    -- 0. Wait for the game to be fully loaded so workspace is populated
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end

    -- 1. PlaceId is the most reliable instant check
    local placeId = game.PlaceId
    local seaFromPlace = SEA_BY_PLACE_ID[placeId]
    if seaFromPlace then
        return seaFromPlace
    end

    -- 2. Scan workspace for sea-specific landmarks
    --    Check direct children of workspace and also common map containers
    local searchRoots = {workspace}
    local map = workspace:FindFirstChild("Map")
    if map then table.insert(searchRoots, map) end
    local world = workspace:FindFirstChild("World")
    if world then table.insert(searchRoots, world) end

    for _, root in ipairs(searchRoots) do
        if hasAnyChild(root, SEA3_LANDMARKS) then return 3 end
        if hasAnyChild(root, SEA2_LANDMARKS) then return 2 end
        if hasAnyChild(root, SEA1_LANDMARKS) then return 1 end
    end

    -- Also check for direct sea marker folders
    if workspace:FindFirstChild("ThirdSea") then return 3 end
    if workspace:FindFirstChild("SecondSea") then return 2 end

    -- 3. Position-based fallback (wait for character to load)
    local player = Players.LocalPlayer
    if player then
        local char = player.Character or player.CharacterAdded:Wait()
        local hrp = char and char:WaitForChild("HumanoidRootPart", 5)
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
