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
local AutoFarmCore  = require(script.Parent.Parent.Features.AutoFarm.AutoFarmCore)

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

    FarmTab:Toggle({
        Title = "⚡ Master Auto Farm",
        Desc = "Enable or disable all active farming features.",
        Default = AutoFarmCore.GetState().autoFarmEnabled,
        Callback = function(state)
            AutoFarmCore.SetAutoFarm(state)
        end,
    })

    FarmTab:Space()

    local AttackSection = FarmTab:Section({
        Title = "⚔ Fast Attack (M1)",
        Box = true,
        BoxBorder = true,
        Opened = true,
    })

    AttackSection:Toggle({
        Title = "Enable Fast Attack",
        Default = AutoFarmCore.GetState().fastAttackEnabled,
        Callback = function(state)
            AutoFarmCore.SetFastAttack(state)
        end,
    })

    AttackSection:Dropdown({
        Title = "Target Type",
        Values = {"NPCs", "Players", "Both"},
        Default = Config.Settings.TargetType,
        Callback = function(val)
            AutoFarmCore.SetTargetType(val)
            Config.SetSetting("TargetType", val)
        end,
    })

    AttackSection:Slider({
        Title = "Attack Speed (s)",
        Step = 0.05,
        Value = {
            Min = 0.05,
            Max = 1.0,
            Default = Config.Settings.AttackSpeed,
        },
        Callback = function(val)
            AutoFarmCore.SetAttackSpeed(val)
            Config.SetSetting("AttackSpeed", val)
        end,
    })

    AttackSection:Slider({
        Title = "Attack Range (studs)",
        Step = 1,
        Value = {
            Min = 5,
            Max = 100,
            Default = Config.Settings.AttackRange,
        },
        Callback = function(val)
            AutoFarmCore.SetAttackRange(val)
            Config.SetSetting("AttackRange", val)
        end,
    })

    FarmTab:Space()

    local GroupSection = FarmTab:Section({
        Title = "🧲 NPC Grouping",
        Box = true,
        BoxBorder = true,
        Opened = true,
    })

    GroupSection:Toggle({
        Title = "Enable NPC Grouping",
        Default = AutoFarmCore.GetState().npcGroupEnabled,
        Callback = function(state)
            AutoFarmCore.SetNPCGroup(state)
        end,
    })

    GroupSection:Dropdown({
        Title = "Gather Radius",
        Values = {"All Map (0)", "50", "100", "200", "500"},
        Default = Config.Settings.GatherRadius == 0 and "All Map (0)" or tostring(Config.Settings.GatherRadius),
        Callback = function(val)
            local n = val == "All Map (0)" and 0 or tonumber(val) or 0
            AutoFarmCore.SetGatherRadius(n)
            Config.SetSetting("GatherRadius", n)
        end,
    })

    GroupSection:Slider({
        Title = "Spread (studs)",
        Step = 1,
        Value = {
            Min = 0,
            Max = 20,
            Default = Config.Settings.SpreadRadius,
        },
        Callback = function(val)
            AutoFarmCore.SetSpreadRadius(val)
            Config.SetSetting("SpreadRadius", val)
        end,
    })

end

return PCUI
