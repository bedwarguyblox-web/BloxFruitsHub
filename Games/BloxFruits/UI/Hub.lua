--[[
    UI/PC.lua
    PC Layout: Implemented using the open-source WindUI library.
]]

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local Config        = require(script.Parent.Parent.Core.Config)
local ItemList      = require(script.Parent.Parent.Data.ItemList)
local TPHandler     = require(script.Parent.Parent.Navigation.TPHandler)
local Waypoints     = require(script.Parent.Parent.Navigation.Waypoints)
local Misc          = require(script.Parent.Parent.Features.Misc)

local PCUI = {}
PCUI.__index = PCUI

function PCUI.Init()
    -- Load WindUI from CDN
    local success, result = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()
    end)

    if not success or not result then
        warn("[ScriptHub] Failed to load WindUI. Please check your internet connection or executor capabilities.")
        return
    end

    local WindUI = result

    -- Create Window
    local Window = WindUI:CreateWindow({
        Title = string.format("Blox Fruits Hub • Sea %d", Config.CurrentSea or 1),
        Folder = "BloxFruitsHub",
        Icon = "solar:gamepad-bold-duotone",
        HideSearchBar = false,
        OpenButton = {
            Title = "🍍 Open Hub",
            CornerRadius = UDim.new(1, 0),
            StrokeThickness = 3,
            Enabled = true,
            Draggable = true,
            OnlyMobile = false,
            Scale = 1,
            Color = ColorSequence.new(
                Color3.fromHex("#30FF6A"),
                Color3.fromHex("#10C550")
            ),
        },
        Topbar = {
            Height = 44,
            ButtonsType = "Mac",
        },
    })

    -- Add Tag
    Window:Tag({
        Title = "ScriptHub v1.0",
        Icon = "github",
        Color = Color3.fromHex("#1c1c1c"),
        Border = true,
    })

    -- Items Tab
    local ItemTab = Window:Tab({
        Title = "Item List",
        Icon = "solar:folder-2-bold",
        IconColor = Color3.fromHex("#7775F2"),
        IconShape = "Square",
        Border = true,
    })

    local obtained, unobtained = ItemList.GetItemsLive()
    
    local ObtainedSection = ItemTab:Section({
        Title = string.format("Obtained Items (%d)", #obtained),
        Opened = false,
    })

    if #obtained == 0 then
        ObtainedSection:Paragraph({Title = "None", Desc = "No items obtained."})
    else
        for _, item in ipairs(obtained) do
            ObtainedSection:Button({
                Title = item.Name,
                Desc = item.Category,
                Icon = item.Image,
                Callback = function() end
            })
        end
    end

    local UnobtainedSection = ItemTab:Section({
        Title = string.format("Unobtained Items (%d)", #unobtained),
        Opened = false,
    })

    if #unobtained == 0 then
        UnobtainedSection:Paragraph({Title = "All Done", Desc = "All items obtained!"})
    else
        for _, item in ipairs(unobtained) do
            UnobtainedSection:Button({
                Title = item.Name,
                Desc = item.Category,
                Icon = item.Image,
                Callback = function() end
            })
        end
    end

    -- Teleport Tab
    local TPTab = Window:Tab({
        Title = "Teleport",
        Icon = "solar:map-point-bold",
        IconColor = Color3.fromHex("#ECA201"),
        IconShape = "Square",
        Border = true,
    })

    local waypoints = Waypoints.GetWaypointsForSea(Config.CurrentSea or 1)
    for _, wp in ipairs(waypoints) do
        TPTab:Button({
            Title = "📍 " .. wp.Name,
            Callback = function()
                TPHandler.TeleportTo(wp.CFrame, Config.Settings.TeleportSpeed)
                WindUI:Notify({
                    Title = "Teleporting",
                    Content = "Moving to " .. wp.Name,
                    Duration = 3,
                })
            end,
        })
    end

    TPTab:Space()
    TPTab:Button({
        Title = "Cancel Active Teleport",
        Color = Color3.fromHex("#ff4830"),
        Icon = "shredder",
        Callback = function()
            TPHandler.Cancel()
            WindUI:Notify({
                Title = "Teleport Cancelled",
                Content = "Stopped teleportation sequence.",
                Duration = 3,
            })
        end,
    })

    -- Misc & Opt Tab
    local MiscTab = Window:Tab({
        Title = "Misc & Opt",
        Icon = "solar:settings-bold",
        IconColor = Color3.fromHex("#83889E"),
        IconShape = "Square",
        Border = true,
    })

    MiscTab:Toggle({
        Title = "FPS Booster (Graphics Optimizations)",
        Desc = "Improves performance by disabling heavy rendering features.",
        Default = Config.Settings.FPSBooster,
        Callback = function(state)
            Config.SetSetting("FPSBooster", state)
        end,
    })

    -- Auto Farm Tab
    local FarmTab = Window:Tab({
        Title = "Auto Farm",
        Icon = "solar:sword-bold",
        IconColor = Color3.fromHex("#10C550"),
        IconShape = "Square",
        Border = true,
    })

    FarmTab:Paragraph({
        Title = "Open Source Autofarms",
        Desc = "Select a maintained script from the list below to execute a reliable, open-source autofarm. Our internal autofarm was discontinued."
    })

    FarmTab:Button({
        Title = "Execute Redz Hub",
        Desc = "Highly recommended. Robust autofarm and features.",
        Icon = "solar:play-circle-bold",
        Callback = function()
            WindUI:Notify({Title = "Loading", Content = "Executing Redz Hub..."})
            loadstring(game:HttpGet("https://raw.githubusercontent.com/realredz/BloxFruits/refs/heads/main/Source.lua"))()
        end,
    })

    FarmTab:Button({
        Title = "Execute Mukuro Hub",
        Desc = "Classic, reliable autofarm script.",
        Icon = "solar:play-circle-bold",
        Callback = function()
            WindUI:Notify({Title = "Loading", Content = "Executing Mukuro Hub..."})
            loadstring(game:HttpGet("https://raw.githubusercontent.com/Fiend156/Mukuro/main/MukuroHub.lua"))()
        end,
    })
    
    FarmTab:Button({
        Title = "Execute Hoho Hub",
        Desc = "Another widely used robust script.",
        Icon = "solar:play-circle-bold",
        Callback = function()
            WindUI:Notify({Title = "Loading", Content = "Executing Hoho Hub..."})
            loadstring(game:HttpGet("https://raw.githubusercontent.com/acsu123/HOHO_H/main/Loading_UI"))()
        end,
    })

end

return PCUI
