--[[
    Data/ItemList.lua
    Tracks obtained and unobtained items by scanning live game data.
    
    Scanning strategy:
      1. Player's Backpack + Character (equipped tools)
      2. Player's Data folder (inventory values)
      3. ReplicatedStorage known containers
      4. Fallback: hardcoded Blox Fruits devil fruit list with categories
    
    Items are categorized and sorted for clean UI display.
--]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local ItemList = {}
ItemList.__index = ItemList

-- ── Hardcoded Devil Fruit Database ────────────────────────────────────────────
-- Used as fallback when live scanning finds nothing.
-- Categories: Common, Uncommon, Rare, Legendary, Mythical
local FRUIT_DATABASE = {
    -- Common
    {Name = "Rocket", Category = "Common"},
    {Name = "Spin", Category = "Common"},
    {Name = "Chop", Category = "Common"},
    {Name = "Spring", Category = "Common"},
    {Name = "Bomb", Category = "Common"},
    {Name = "Smoke", Category = "Common"},
    {Name = "Spike", Category = "Common"},
    {Name = "Kilo", Category = "Common"},

    -- Uncommon
    {Name = "Flame", Category = "Uncommon"},
    {Name = "Falcon", Category = "Uncommon"},
    {Name = "Ice", Category = "Uncommon"},
    {Name = "Sand", Category = "Uncommon"},
    {Name = "Dark", Category = "Uncommon"},
    {Name = "Diamond", Category = "Uncommon"},
    {Name = "Light", Category = "Uncommon"},
    {Name = "Love", Category = "Uncommon"},
    {Name = "Rubber", Category = "Uncommon"},
    {Name = "Barrier", Category = "Uncommon"},
    {Name = "Magma", Category = "Uncommon"},

    -- Rare
    {Name = "Quake", Category = "Rare"},
    {Name = "Buddha", Category = "Rare"},
    {Name = "String", Category = "Rare"},
    {Name = "Bird: Phoenix", Category = "Rare"},
    {Name = "Rumble", Category = "Rare"},
    {Name = "Paw", Category = "Rare"},
    {Name = "Gravity", Category = "Rare"},
    {Name = "Door", Category = "Rare"},

    -- Legendary
    {Name = "Dough", Category = "Legendary"},
    {Name = "Venom", Category = "Legendary"},
    {Name = "Shadow", Category = "Legendary"},
    {Name = "Control", Category = "Legendary"},
    {Name = "Spirit", Category = "Legendary"},
    {Name = "Portal", Category = "Legendary"},
    {Name = "Pain", Category = "Legendary"},
    {Name = "Blizzard", Category = "Legendary"},
    {Name = "Sound", Category = "Legendary"},

    -- Mythical
    {Name = "Dragon", Category = "Mythical"},
    {Name = "Leopard", Category = "Mythical"},
    {Name = "T-Rex", Category = "Mythical"},
    {Name = "Mammoth", Category = "Mythical"},
    {Name = "Kitsune", Category = "Mythical"},
}

-- ── Helpers ───────────────────────────────────────────────────────────────────

--- Checks if player currently has an item by name (in backpack, character, or data folder)
local function playerHasItem(itemName)
    -- Check Backpack
    if LocalPlayer:FindFirstChild("Backpack") then
        if LocalPlayer.Backpack:FindFirstChild(itemName) then
            return true
        end
    end

    -- Check currently equipped (in character)
    local char = LocalPlayer.Character
    if char and char:FindFirstChild(itemName) then
        return true
    end

    -- Check Data/Inventory
    local data = LocalPlayer:FindFirstChild("Data")
    if data then
        local inventory = data:FindFirstChild("Inventory")
        if inventory and inventory:FindFirstChild(itemName) then
            return true
        end

        -- Also check for direct value children matching fruit names
        local fruitValue = data:FindFirstChild(itemName)
        if fruitValue then return true end
    end

    -- Check StringValue-based inventories
    if data then
        for _, child in ipairs(data:GetChildren()) do
            if child:IsA("StringValue") and child.Value == itemName then
                return true
            end
        end
    end

    return false
end

--- Attempt to get icon/image for an item
local function getItemIcon(item)
    if not item then return "" end

    if typeof(item) == "Instance" then
        if item:IsA("Tool") and item.TextureId ~= "" then
            return item.TextureId
        end
        local icon = item:FindFirstChild("TextureId") or item:FindFirstChild("Icon")
        if icon and icon:IsA("StringValue") and icon.Value ~= "" then
            return icon.Value
        end
    end

    return ""
end

-- ── Public API ────────────────────────────────────────────────────────────────

--- Scan live game data and return (obtained, unobtained) item lists.
--- Falls back to hardcoded fruit database if live scanning yields nothing.
function ItemList.GetItemsLive()
    local obtained = {}
    local unobtained = {}
    local foundAny = false

    -- Strategy 1: Scan Backpack for all owned tools/items
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if item:IsA("Tool") then
                obtained[#obtained + 1] = {
                    Name = item.Name,
                    Image = getItemIcon(item),
                    Category = "Tool",
                }
                foundAny = true
            end
        end
    end

    -- Also check character for equipped tool
    local char = LocalPlayer.Character
    if char then
        for _, item in ipairs(char:GetChildren()) do
            if item:IsA("Tool") then
                -- Avoid duplicates
                local isDup = false
                for _, existing in ipairs(obtained) do
                    if existing.Name == item.Name then isDup = true break end
                end
                if not isDup then
                    obtained[#obtained + 1] = {
                        Name = item.Name,
                        Image = getItemIcon(item),
                        Category = "Equipped",
                    }
                    foundAny = true
                end
            end
        end
    end

    -- Strategy 2: Scan ReplicatedStorage for game item containers
    local searchContainers = {
        "Fruits", "Models", "Items", "FruitModels", "Weapons", "Swords",
        "Accessories", "SpecialItems"
    }

    for _, containerName in ipairs(searchContainers) do
        local container = ReplicatedStorage:FindFirstChild(containerName)
        if container then
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") or item:IsA("Model") then
                    local itemData = {
                        Name = item.Name,
                        Image = getItemIcon(item),
                        Category = containerName,
                    }

                    if playerHasItem(item.Name) then
                        obtained[#obtained + 1] = itemData
                    else
                        unobtained[#unobtained + 1] = itemData
                    end
                    foundAny = true
                end
            end
        end
    end

    -- Strategy 3: Fallback to hardcoded fruit database
    if not foundAny then
        for _, fruit in ipairs(FRUIT_DATABASE) do
            local itemData = {
                Name = fruit.Name,
                Image = "",
                Category = fruit.Category,
            }

            if playerHasItem(fruit.Name) then
                obtained[#obtained + 1] = itemData
            else
                unobtained[#unobtained + 1] = itemData
            end
        end
    end

    -- Sort alphabetically within each list
    table.sort(obtained, function(a, b) return a.Name < b.Name end)
    table.sort(unobtained, function(a, b) return a.Name < b.Name end)

    return obtained, unobtained
end

--- Get just the fruit inventory (subset of items)
function ItemList.GetFruits()
    local owned = {}
    for _, fruit in ipairs(FRUIT_DATABASE) do
        if playerHasItem(fruit.Name) then
            owned[#owned + 1] = {
                Name = fruit.Name,
                Category = fruit.Category,
            }
        end
    end
    return owned
end

return ItemList
