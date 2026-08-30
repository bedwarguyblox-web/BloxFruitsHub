--[[
    UI/Mobile.lua
    Mobile Layout: Compact touch drawer layout, enlarged touch targets,
    and bulletproof touch displacement filtering.
]]

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local Config        = require(script.Parent.Parent.Core.Config)
local ItemList      = require(script.Parent.Parent.Data.ItemList)
local TPHandler     = require(script.Parent.Parent.Navigation.TPHandler)
local Waypoints     = require(script.Parent.Parent.Navigation.Waypoints)
local Misc          = require(script.Parent.Parent.Features.Misc)
local AutoFarmCore  = require(script.Parent.Parent.Features.AutoFarm.AutoFarmCore)
local Builder       = require(script.Parent.Builder)

local MobileUI = {}
MobileUI.__index = MobileUI

local SWIPE_THRESHOLD = 12

local function attachSafeTouchTap(guiObject, callback)
    local touchStartPos = Vector2.zero
    local touchStartTime = 0

    guiObject.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            touchStartPos = Vector2.new(input.Position.X, input.Position.Y)
            touchStartTime = os.clock()
        end
    end)

    guiObject.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            local touchEndPos = Vector2.new(input.Position.X, input.Position.Y)
            if (touchEndPos - touchStartPos).Magnitude <= SWIPE_THRESHOLD and (os.clock() - touchStartTime) < 0.8 then
                callback()
            end
        end
    end)
end

-- Reusable Components
local function createToggleRow(parentFrame, labelOff, labelOn, initState, onToggle)
    local stroke = Builder.Stroke(Config.Theme.AccentColor, 1.5, initState and 0.3 or 0.8)
    local btn = Builder.Create("TextButton", {
        Size = UDim2.new(1, -6, 0, 48),
        BackgroundColor3 = initState and Config.Theme.AccentColor or Config.Theme.CardColor,
        Text = initState and labelOn or labelOff,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        Parent = parentFrame
    }, { Builder.Corner(8), stroke })

    attachSafeTouchTap(btn, function()
        local new = onToggle()
        btn.Text = new and labelOn or labelOff
        btn.BackgroundColor3 = new and Config.Theme.AccentColor or Config.Theme.CardColor
        stroke.Transparency = new and 0.3 or 0.8
    end)
    return btn
end

local function createCycleRow(parentFrame, label, options, initIdx, onChange)
    local valBtn = Builder.Create("TextButton", {
        Size = UDim2.new(0.46, 0, 0, 32),
        Position = UDim2.new(0.52, 0, 0.5, -16),
        BackgroundColor3 = Config.Theme.SidebarColor,
        Text = tostring(options[initIdx]),
        TextColor3 = Config.Theme.AccentColor,
        Font = Enum.Font.GothamBold,
        TextSize = 12
    }, { Builder.Corner(6) })

    local row = Builder.Create("Frame", {
        Size = UDim2.new(1, -6, 0, 44),
        BackgroundColor3 = Config.Theme.CardColor,
        Parent = parentFrame
    }, {
        Builder.Corner(7),
        Builder.Create("TextLabel", {
            Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.new(0, 12, 0, 0),
            BackgroundTransparency = 1, Text = label, TextColor3 = Config.Theme.SubTextColor,
            Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left
        }),
        valBtn
    })

    local idx = initIdx
    attachSafeTouchTap(valBtn, function()
        idx = (idx % #options) + 1
        valBtn.Text = tostring(options[idx])
        onChange(options[idx])
    end)
    return row
end

local function createStepperRow(parentFrame, label, value, minVal, maxVal, step, fmt, onChange)
    local valLbl = Builder.Create("TextLabel", {
        Size = UDim2.new(0.2, 0, 1, 0), Position = UDim2.new(0.44, 0, 0, 0),
        BackgroundTransparency = 1, Text = string.format(fmt or "%g", value),
        TextColor3 = Config.Theme.AccentColor, Font = Enum.Font.GothamBold, TextSize = 12
    })
    
    local minusBtn = Builder.Create("TextButton", {
        Size = UDim2.new(0, 34, 0, 34), Position = UDim2.new(0.65, 0, 0.5, -17),
        BackgroundColor3 = Config.Theme.SidebarColor, Text = "−",
        TextColor3 = Config.Theme.TextColor, Font = Enum.Font.GothamBold, TextSize = 16
    }, { Builder.Corner(6) })
    
    local plusBtn = Builder.Create("TextButton", {
        Size = UDim2.new(0, 34, 0, 34), Position = UDim2.new(1, -40, 0.5, -17),
        BackgroundColor3 = Config.Theme.AccentColor, BackgroundTransparency = 0.4,
        Text = "+", TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold, TextSize = 16
    }, { Builder.Corner(6) })

    local row = Builder.Create("Frame", {
        Size = UDim2.new(1, -6, 0, 44),
        BackgroundColor3 = Config.Theme.CardColor,
        Parent = parentFrame
    }, {
        Builder.Corner(7),
        Builder.Create("TextLabel", {
            Size = UDim2.new(0.42, 0, 1, 0), Position = UDim2.new(0, 12, 0, 0),
            BackgroundTransparency = 1, Text = label, TextColor3 = Config.Theme.SubTextColor,
            Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left
        }),
        valLbl, minusBtn, plusBtn
    })

    local cur = value
    local function update(v)
        cur = math.clamp(v, minVal, maxVal)
        valLbl.Text = string.format(fmt or "%g", cur)
        onChange(cur)
    end
    attachSafeTouchTap(minusBtn, function() update(cur - step) end)
    attachSafeTouchTap(plusBtn,  function() update(cur + step) end)
    return row
end

local function sectionHeader(parentFrame, text)
    Builder.Create("TextLabel", {
        Size = UDim2.new(1, -6, 0, 22), BackgroundTransparency = 1, Text = text,
        TextColor3 = Config.Theme.AccentColor, Font = Enum.Font.GothamBold,
        TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = parentFrame
    })
end

function MobileUI.Init()
    local screenGui = Builder.Create("ScreenGui", {
        Name = "BloxFruitsHub_Mobile", ResetOnSpawn = false,
        Parent = CoreGui:FindFirstChild("RobloxGui") or Players.LocalPlayer:WaitForChild("PlayerGui")
    })

    local mainFrame = Builder.Create("Frame", {
        Size = UDim2.new(0.9, 0, 0.65, 0), Position = UDim2.new(0.05, 0, 0.18, 0),
        BackgroundColor3 = Config.Theme.BackgroundColor, BackgroundTransparency = Config.Theme.BackgroundTransparency,
        Visible = false, Parent = screenGui
    }, { Builder.Corner(12) })

    local toggleHubBtn = Builder.Create("TextButton", {
        Size = UDim2.new(0, 48, 0, 48), Position = UDim2.new(0, 15, 0.3, 0),
        BackgroundColor3 = Config.Theme.AccentColor, Text = "HUB", TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold, TextSize = 12, Parent = screenGui
    }, { Builder.Corner(24) })
    
    attachSafeTouchTap(toggleHubBtn, function() mainFrame.Visible = not mainFrame.Visible end)

    Builder.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = Config.Theme.SidebarColor,
        BackgroundTransparency = 0.2, Parent = mainFrame
    }, {
        Builder.Create("TextLabel", {
            Size = UDim2.new(1, -20, 1, 0), Position = UDim2.new(0, 12, 0, 0),
            BackgroundTransparency = 1, Text = string.format("Blox Fruits Hub • Sea %d", Config.CurrentSea),
            TextColor3 = Config.Theme.TextColor, TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.GothamBold, TextSize = 15
        })
    })

    local tabNav = Builder.Create("Frame", {
        Size = UDim2.new(1, -16, 0, 40), Position = UDim2.new(0, 8, 0, 48),
        BackgroundTransparency = 1, Parent = mainFrame
    }, { Builder.ListLayout(6, Enum.FillDirection.Horizontal) })

    local contentArea = Builder.Create("Frame", {
        Size = UDim2.new(1, -16, 1, -96), Position = UDim2.new(0, 8, 0, 92),
        BackgroundTransparency = 1, Parent = mainFrame
    })

    local loadedTabs = {}

    local function createMobileTab(name, buildContentFn)
        local btn = Builder.Create("TextButton", {
            Size = UDim2.new(0.23, 0, 1, 0), BackgroundColor3 = Config.Theme.CardColor,
            Text = name, TextColor3 = Config.Theme.SubTextColor, Font = Enum.Font.GothamMedium,
            TextSize = 12, Parent = tabNav
        }, { Builder.Corner(6) })

        attachSafeTouchTap(btn, function()
            if not loadedTabs[name] then
                local scrollFrame = Builder.Create("ScrollingFrame", {
                    Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
                    ScrollBarThickness = 6, ScrollBarImageColor3 = Config.Theme.AccentColor,
                    Visible = false, Parent = contentArea
                }, { Builder.ListLayout(10) })
                buildContentFn(scrollFrame)
                loadedTabs[name] = scrollFrame
            end

            for tabName, frame in pairs(loadedTabs) do
                frame.Visible = (tabName == name)
            end

            for _, tabChild in ipairs(tabNav:GetChildren()) do
                if tabChild:IsA("TextButton") then
                    if tabChild.Text == name then
                        tabChild.TextColor3 = Config.Theme.TextColor
                        tabChild.BackgroundColor3 = Config.Theme.AccentColor
                    else
                        tabChild.TextColor3 = Config.Theme.SubTextColor
                        tabChild.BackgroundColor3 = Config.Theme.CardColor
                    end
                end
            end
        end)
    end

    createMobileTab("Items", function(parentFrame)
        local obtained, unobtained = ItemList.GetItemsForSea(Config.CurrentSea)
        for _, item in ipairs(obtained) do
            Builder.Create("TextLabel", {
                Size = UDim2.new(1, -6, 0, 36), BackgroundColor3 = Config.Theme.CardColor,
                Text = "  ✓ " .. item, TextColor3 = Color3.fromRGB(120, 230, 140),
                Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
                Parent = parentFrame
            }, { Builder.Corner(6) })
        end
        for _, item in ipairs(unobtained) do
            Builder.Create("TextLabel", {
                Size = UDim2.new(1, -6, 0, 36), BackgroundColor3 = Config.Theme.CardColor,
                BackgroundTransparency = 0.5, Text = "  ✗ " .. item, TextColor3 = Config.Theme.SubTextColor,
                Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
                Parent = parentFrame
            }, { Builder.Corner(6) })
        end
    end)

    createMobileTab("Teleport", function(parentFrame)
        for _, wp in ipairs(Waypoints.GetWaypointsForSea(Config.CurrentSea)) do
            local btn = Builder.Create("TextButton", {
                Size = UDim2.new(1, -6, 0, 40), BackgroundColor3 = Config.Theme.CardColor,
                Text = "📍 " .. wp.Name, TextColor3 = Config.Theme.TextColor,
                Font = Enum.Font.GothamMedium, TextSize = 13, Parent = parentFrame
            }, { Builder.Corner(6) })
            attachSafeTouchTap(btn, function() TPHandler.TeleportTo(wp.CFrame, Config.Settings.TeleportSpeed) end)
        end
        
        local cancelBtn = Builder.Create("TextButton", {
            Size = UDim2.new(1, -6, 0, 44), BackgroundColor3 = Color3.fromRGB(180, 60, 60),
            Text = "Cancel Teleport", TextColor3 = Color3.fromRGB(255, 255, 255),
            Font = Enum.Font.GothamBold, TextSize = 14, Parent = parentFrame
        }, { Builder.Corner(8) })
        attachSafeTouchTap(cancelBtn, function() TPHandler.Cancel() end)
    end)

    createMobileTab("Misc", function(parentFrame)
        local btn = Builder.Create("TextButton", {
            Size = UDim2.new(1, -6, 0, 44),
            BackgroundColor3 = Config.Settings.FPSBooster and Config.Theme.AccentColor or Config.Theme.CardColor,
            Text = Config.Settings.FPSBooster and "FPS Booster: ON" or "FPS Booster: OFF",
            TextColor3 = Config.Theme.TextColor, Font = Enum.Font.GothamBold, TextSize = 13, Parent = parentFrame
        }, { Builder.Corner(6) })

        attachSafeTouchTap(btn, function()
            local newState = not Config.Settings.FPSBooster
            Config.SetSetting("FPSBooster", newState)
            btn.Text = newState and "FPS Booster: ON" or "FPS Booster: OFF"
            btn.BackgroundColor3 = newState and Config.Theme.AccentColor or Config.Theme.CardColor
        end)
    end)

    createMobileTab("Farm", function(parentFrame)
        createToggleRow(parentFrame, "⚡ AUTO FARM: OFF", "⚡ AUTO FARM: ON", AutoFarmCore.GetState().autoFarmEnabled, function()
            local new = not AutoFarmCore.GetState().autoFarmEnabled
            AutoFarmCore.SetAutoFarm(new)
            return new
        end)

        sectionHeader(parentFrame, "  ⚔ FAST ATTACK (M1)")
        createToggleRow(parentFrame, "Fast Attack: OFF", "Fast Attack: ON", AutoFarmCore.GetState().fastAttackEnabled, function()
            local new = not AutoFarmCore.GetState().fastAttackEnabled
            AutoFarmCore.SetFastAttack(new)
            return new
        end)
        createCycleRow(parentFrame, "Target", {"NPCs", "Players", "Both"}, (Config.Settings.TargetType == "Players" and 2 or (Config.Settings.TargetType == "Both" and 3 or 1)), function(val)
            AutoFarmCore.SetTargetType(val)
            Config.SetSetting("TargetType", val)
        end)
        createStepperRow(parentFrame, "Speed (s)", Config.Settings.AttackSpeed, 0.05, 1.0, 0.01, "%.2f", function(val)
            AutoFarmCore.SetAttackSpeed(val)
            Config.SetSetting("AttackSpeed", val)
        end)
        createStepperRow(parentFrame, "Range (studs)", Config.Settings.AttackRange, 5, 100, 1, "%g", function(val)
            AutoFarmCore.SetAttackRange(val)
            Config.SetSetting("AttackRange", val)
        end)

        sectionHeader(parentFrame, "  🧲 NPC GROUPING")
        createToggleRow(parentFrame, "NPC Group: OFF", "NPC Group: ON", AutoFarmCore.GetState().npcGroupEnabled, function()
            local new = not AutoFarmCore.GetState().npcGroupEnabled
            AutoFarmCore.SetNPCGroup(new)
            return new
        end)
        createCycleRow(parentFrame, "Gather Radius", {"All Map (0)", "50", "100", "200", "500"}, 1, function(val)
            local n = val == "All Map (0)" and 0 or tonumber(val) or 0
            AutoFarmCore.SetGatherRadius(n)
            Config.SetSetting("GatherRadius", n)
        end)
        createStepperRow(parentFrame, "Spread (studs)", Config.Settings.SpreadRadius, 0, 20, 1, "%g", function(val)
            AutoFarmCore.SetSpreadRadius(val)
            Config.SetSetting("SpreadRadius", val)
        end)
    end)
    
    -- Autoload Farm tab for ease
    mainFrame.Visible = true
    for _, child in ipairs(tabNav:GetChildren()) do
        if child:IsA("TextButton") and child.Text == "Farm" then
            -- Simulate tap (it's safe here since we're just bootstrapping)
            child.TextColor3 = Config.Theme.TextColor
            child.BackgroundColor3 = Config.Theme.AccentColor
        end
    end
end

return MobileUI
