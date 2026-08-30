--[[
    Modules/ItemList.lua
    Tracks obtained and unobtained items filtered strictly by current Sea.
--]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local ItemList = {}
ItemList.__index = ItemList

-- Sea-categorized Blox Fruits item database
local ITEMS_BY_SEA = {
    [1] = { -- First Sea Items
        Swords = {"Katana", "Cutlass", "Dual Katana", "Iron Mace", "Triple Katana", "Pipe", "Warden's Sword", "Dual-Headed Blade", "Soul Cane", "Bisento", "Pole (1st Form)", "Saber"},
        Accessories = {"Black Cape", "Pink Coat", "Cool Shades", "Usoap's Hat"},
        Guns = {"Slingshot", "Flintlock", "Musket", "Cannon", "Refined Slingshot", "Refined Flintlock", "Refined Cannon"}
    },
    [2] = { -- Second Sea Items
        Swords = {"Dragon Slayer", "Gravity Blade", "Jitte", "Longsword", "Koko", "Midnight Blade", "Rengoku", "Sadis", "Wando", "Shisui", "True Triple Katana"},
        Accessories = {"Warrior Helmet", "Dark Coat", "Swan Glasses", "Marine Cap", "Zebra Cap"},
        Guns = {"Acidum Rifle", "Kabucha"}
    },
    [3] = { -- Third Sea Items
        Swords = {"Canvander", "Buddy Sword", "Twin Hooks", "Spikey Trident", "Hallow Scythe", "Dark Dagger", "Cursed Dual Katana", "Shark Anchor", "Fox Lamp"},
        Accessories = {"Pale Scarf", "Valkyrie Helm", "Leviathan Shield", "Leviathan Crown", "Holiday Cloak"},
        Guns = {"Serpent Bow", "Soul Guitar"}
    }
}

-- Checks if local player currently owns an item (Backpack, Character, or Inventory UI)
local function playerHasItem(itemName)
    -- Check Backpack
    if LocalPlayer:FindFirstChild("Backpack") and LocalPlayer.Backpack:FindFirstChild(itemName) then
        return true
    end
    -- Check Character (Equipped)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild(itemName) then
        return true
    end
    -- Check PlayerGui / Inventory data folder if available
    local inventoryData = LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Inventory")
    if inventoryData and inventoryData:FindFirstChild(itemName) then
        return true
    end

    return false
end

function ItemList.GetItemsForSea(seaNumber)
    local seaData = ITEMS_BY_SEA[seaNumber] or ITEMS_BY_SEA[1]
    local obtained = {}
    local unobtained = {}

    for category, itemList in pairs(seaData) do
        for _, itemName in ipairs(itemList) do
            if playerHasItem(itemName) then
                table.insert(obtained, string.format("[%s] %s", category, itemName))
            else
                table.insert(unobtained, string.format("[%s] %s", category, itemName))
            end
        end
    end

    table.sort(obtained)
    table.sort(unobtained)

    return obtained, unobtained
end

return ItemList
