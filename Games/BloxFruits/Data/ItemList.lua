--[[
    Modules/ItemList.lua
    Tracks obtained and unobtained items dynamically using live data from ReplicatedStorage.
    Includes item images/icons where available.
--]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local ItemList = {}
ItemList.__index = ItemList

-- Checks if local player currently owns an item
local function playerHasItem(itemName)
    if LocalPlayer:FindFirstChild("Backpack") and LocalPlayer.Backpack:FindFirstChild(itemName) then
        return true
    end
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild(itemName) then
        return true
    end
    local inventoryData = LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Inventory")
    if inventoryData and inventoryData:FindFirstChild(itemName) then
        return true
    end
    return false
end

-- Dynamically fetches items from game storage rather than relying on static tables
function ItemList.GetItemsLive()
    local obtained = {}
    local unobtained = {}

    -- Attempt to find the Models or Remotes directory where Blox Fruits stores items
    local modelsDir = ReplicatedStorage:FindFirstChild("Models") or ReplicatedStorage:FindFirstChild("Remotes")
    
    if modelsDir then
        for _, itemFolder in ipairs(modelsDir:GetChildren()) do
            -- Filter to tools or models representing items
            if itemFolder:IsA("Tool") or itemFolder:IsA("Model") then
                local itemName = itemFolder.Name
                local imageId = "rbxassetid://0" -- Placeholder image

                -- Try to find an icon/texture
                local icon = itemFolder:FindFirstChild("TextureId") or itemFolder:FindFirstChild("Icon")
                if icon and icon:IsA("StringValue") and icon.Value ~= "" then
                    imageId = icon.Value
                elseif itemFolder:IsA("Tool") and itemFolder.TextureId ~= "" then
                    imageId = itemFolder.TextureId
                end

                local itemData = {
                    Name = itemName,
                    Image = imageId,
                    Category = "Item"
                }

                if playerHasItem(itemName) then
                    table.insert(obtained, itemData)
                else
                    table.insert(unobtained, itemData)
                end
            end
        end
    end

    -- If no models were found, fallback to HTTP JSON fetch or basic static for robustness
    if #obtained == 0 and #unobtained == 0 then
        local success, liveData = pcall(function()
            local url = "https://raw.githubusercontent.com/bedwarguyblox-web/BloxFruitsHub/main/Games/BloxFruits/Data/Items.json"
            local res = game:HttpGet(url)
            return game:GetService("HttpService"):JSONDecode(res)
        end)
        
        if success and type(liveData) == "table" then
            for _, item in ipairs(liveData) do
                local itemData = {
                    Name = item.Name,
                    Image = item.Image or "rbxassetid://0",
                    Category = item.Category or "Item"
                }
                if playerHasItem(item.Name) then
                    table.insert(obtained, itemData)
                else
                    table.insert(unobtained, itemData)
                end
            end
        end
    end

    table.sort(obtained, function(a, b) return a.Name < b.Name end)
    table.sort(unobtained, function(a, b) return a.Name < b.Name end)

    return obtained, unobtained
end

return ItemList
