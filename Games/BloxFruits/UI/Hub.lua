--[[
    UI/Hub.lua
    Unified UI layout using WindUI library.
    
    Tab structure:
      1. Auto Farm   – Level-based farming with one toggle + quest status display
      2. Teleport    – Sea-aware waypoint teleportation
      3. Item List   – Inventory browser with fruit database fallback
      4. Settings    – Performance, Combat, Grouping, and Teleport customization
    
    Fixes:
      - Double-load guard via _G.BloxFruitsHubUIActive
      - Fast Attack / NPC Grouping moved to Settings (not farm sub-modes)
      - Item List now always shows content via fallback database
      - FPS Booster toggle properly wired through Config.SetSetting
--]]

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local Config        = require(script.Parent.Parent.Core.Config)
local ItemList      = require(script.Parent.Parent.Data.ItemList)
local QuestData     = require(script.Parent.Parent.Data.QuestData)
local TPHandler     = require(script.Parent.Parent.Navigation.TPHandler)
local Waypoints     = require(script.Parent.Parent.Navigation.Waypoints)
local Misc          = require(script.Parent.Parent.Features.Misc)
local AutoFarmCore  = require(script.Parent.Parent.Features.AutoFarm.AutoFarmCore)

local Hub = {}
Hub.__index = Hub

function Hub.Init()
    -- ── Double-load guard ─────────────────────────────────────────────────────
    if _G.BloxFruitsHubUIActive then
        -- Destroy old UI first
        for _, gui in ipairs(CoreGui:GetChildren()) do
            if gui.Name == "WindUI" or gui.Name == "BloxFruitsHub" then
                gui:Destroy()
            end
        end
        -- Small delay to let cleanup finish
        task.wait(0.3)
    end
    _G.BloxFruitsHubUIActive = true

    -- ── Load WindUI ───────────────────────────────────────────────────────────
    local success, WindUI = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()
    end)

    if not success or not WindUI then
        warn("[ScriptHub] Failed to load WindUI. Please check your internet connection or executor capabilities.")
        _G.BloxFruitsHubUIActive = false
        return
    end

    -- ── Create Window ─────────────────────────────────────────────────────────
    local sea = Config.CurrentSea or 1

    local Window = WindUI:CreateWindow({
        Title = string.format("Blox Fruits Hub • Sea %d", sea),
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

    Window:Tag({
        Title = "ScriptHub v1.1",
        Icon = "github",
        Color = Color3.fromHex("#1c1c1c"),
        Border = true,
    })

    -- ══════════════════════════════════════════════════════════════════════════
    -- TAB 1: AUTO FARM (Level-based)
    -- ══════════════════════════════════════════════════════════════════════════

    local FarmTab = Window:Tab({
        Title = "Auto Farm",
        Icon = "solar:sword-bold",
        IconColor = Color3.fromHex("#10C550"),
        IconShape = "Square",
        Border = true,
    })

    -- Quest status display
    local playerLevel = AutoFarmCore.GetState().playerLevel
    local previewQuest = QuestData.GetQuestForLevel(playerLevel > 0 and playerLevel or 1, sea)
    local nextQuest = QuestData.GetNextQuest(playerLevel > 0 and playerLevel or 1, sea)

    local StatusSection = FarmTab:Section({
        Title = "📊 Farm Status",
        Box = true,
        BoxBorder = true,
        Opened = true,
    })

    StatusSection:Paragraph({
        Title = "Current Quest",
        Desc = previewQuest
            and string.format("🎯 %s (Lv %d) — %s", previewQuest.Target, previewQuest.Level, previewQuest.Area)
            or "No quest available",
    })

    StatusSection:Paragraph({
        Title = "Status",
        Desc = AutoFarmCore.GetState().status or "Idle",
    })

    if nextQuest then
        StatusSection:Paragraph({
            Title = "Next Quest",
            Desc = string.format("⏭ %s at Lv %d (%s)", nextQuest.Target, nextQuest.Level, nextQuest.Area),
        })
    end

    FarmTab:Space()

    -- Master toggle
    FarmTab:Toggle({
        Title = "⚡ Auto Farm (Level)",
        Desc = "Automatically farms the best quest for your current level. Handles quest pickup, farming, and turn-in.",
        Default = AutoFarmCore.GetState().isRunning,
        Callback = function(state)
            AutoFarmCore.Toggle(state, sea)
            Config.SetSetting("AutoFarmLevel", state)
        end,
    })

    -- ══════════════════════════════════════════════════════════════════════════
    -- TAB 2: TELEPORT
    -- ══════════════════════════════════════════════════════════════════════════

    local TPTab = Window:Tab({
        Title = "Teleport",
        Icon = "solar:map-point-bold",
        IconColor = Color3.fromHex("#ECA201"),
        IconShape = "Square",
        Border = true,
    })

    local waypoints = Waypoints.GetWaypointsForSea(sea)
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

    -- ══════════════════════════════════════════════════════════════════════════
    -- TAB 3: ITEM LIST
    -- ══════════════════════════════════════════════════════════════════════════

    local ItemTab = Window:Tab({
        Title = "Item List",
        Icon = "solar:folder-2-bold",
        IconColor = Color3.fromHex("#7775F2"),
        IconShape = "Square",
        Border = true,
    })

    -- Wrap in pcall so a failure here doesn't kill the whole UI
    local itemOk, obtained, unobtained = pcall(function()
        return ItemList.GetItemsLive()
    end)

    if not itemOk then
        obtained = {}
        unobtained = {}
        warn("[ScriptHub] ItemList scan failed: " .. tostring(obtained))
    end

    -- Obtained section
    local ObtainedSection = ItemTab:Section({
        Title = string.format("✅ Obtained (%d)", #obtained),
        Box = true,
        BoxBorder = true,
        Opened = false,
    })

    if #obtained == 0 then
        ObtainedSection:Paragraph({Title = "None", Desc = "No items detected in your inventory."})
    else
        for _, item in ipairs(obtained) do
            ObtainedSection:Button({
                Title = item.Name,
                Desc = item.Category or "Item",
                Callback = function() end,
            })
        end
    end

    -- Unobtained section
    local UnobtainedSection = ItemTab:Section({
        Title = string.format("❌ Unobtained (%d)", #unobtained),
        Box = true,
        BoxBorder = true,
        Opened = false,
    })

    if #unobtained == 0 then
        UnobtainedSection:Paragraph({Title = "All Done!", Desc = "You have all tracked items."})
    else
        for _, item in ipairs(unobtained) do
            UnobtainedSection:Button({
                Title = item.Name,
                Desc = item.Category or "Item",
                Callback = function() end,
            })
        end
    end

    -- ══════════════════════════════════════════════════════════════════════════
    -- TAB 4: SETTINGS (Performance, Combat, Grouping, Teleport)
    -- ══════════════════════════════════════════════════════════════════════════

    local SettingsTab = Window:Tab({
        Title = "Settings",
        Icon = "solar:settings-bold",
        IconColor = Color3.fromHex("#83889E"),
        IconShape = "Square",
        Border = true,
    })

    -- ── Performance Section ───────────────────────────────────────────────────
    local PerfSection = SettingsTab:Section({
        Title = "⚙ Performance",
        Box = true,
        BoxBorder = true,
        Opened = true,
    })

    PerfSection:Toggle({
        Title = "FPS Booster",
        Desc = "Disables shadows, particles, textures, and effects for better performance.",
        Default = Config.Settings.FPSBooster,
        Callback = function(state)
            Config.SetSetting("FPSBooster", state)
        end,
    })

    PerfSection:Toggle({
        Title = "Remove Fog",
        Desc = "Removes fog for better visibility.",
        Default = Config.Settings.RemoveFog,
        Callback = function(state)
            Config.SetSetting("RemoveFog", state)
        end,
    })

    SettingsTab:Space()

    -- ── Combat Settings Section ───────────────────────────────────────────────
    local CombatSection = SettingsTab:Section({
        Title = "⚔ Combat Settings",
        Box = true,
        BoxBorder = true,
        Opened = true,
    })

    CombatSection:Toggle({
        Title = "Fast Attack (M1)",
        Desc = "Enables rapid M1 attacks during farming. Only works while Auto Farm is active.",
        Default = Config.Settings.FastAttack,
        Callback = function(state)
            AutoFarmCore.SetFastAttack(state)
            Config.SetSetting("FastAttack", state)
        end,
    })

    CombatSection:Dropdown({
        Title = "Target Type",
        Values = {"NPCs", "Players", "Both"},
        Default = Config.Settings.TargetType,
        Callback = function(val)
            AutoFarmCore.SetTargetType(val)
            Config.SetSetting("TargetType", val)
        end,
    })

    CombatSection:Slider({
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

    CombatSection:Slider({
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

    SettingsTab:Space()

    -- ── NPC Grouping Settings Section ─────────────────────────────────────────
    local GroupSection = SettingsTab:Section({
        Title = "🧲 NPC Grouping Settings",
        Box = true,
        BoxBorder = true,
        Opened = true,
    })

    GroupSection:Toggle({
        Title = "NPC Grouping",
        Desc = "Pulls nearby NPCs to your position during farming for faster kills.",
        Default = Config.Settings.NPCGroup,
        Callback = function(state)
            AutoFarmCore.SetNPCGroup(state)
            Config.SetSetting("NPCGroup", state)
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

    SettingsTab:Space()

    -- ── Teleport Settings Section ─────────────────────────────────────────────
    local TPSettingsSection = SettingsTab:Section({
        Title = "🚀 Teleport Settings",
        Box = true,
        BoxBorder = true,
        Opened = false,
    })

    TPSettingsSection:Slider({
        Title = "Teleport Speed (studs/s)",
        Step = 50,
        Value = {
            Min = 50,
            Max = 2000,
            Default = Config.Settings.TeleportSpeed,
        },
        Callback = function(val)
            Config.SetSetting("TeleportSpeed", val)
        end,
    })

end

return Hub
