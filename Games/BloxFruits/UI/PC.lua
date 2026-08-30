--[[
    UI/PC.lua
    PC Layout: Minimalistic, dark gray palette, sidebar navigation, clean dropdowns & toggles.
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

local PCUI = {}
PCUI.__index = PCUI

local loadedTabs = {}

-- Reusable Components
local function createSectionCard(parentFrame, title, layoutOrder)
    local arrow = Builder.Create("TextLabel", {
        Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(1, -28, 0.5, -11),
        BackgroundTransparency = 1, Text = "▼", TextColor3 = Config.Theme.AccentColor,
        Font = Enum.Font.GothamBold, TextSize = 11
    })
    
    local toggleBtn = Builder.Create("TextButton", {
        Size = UDim2.new(0, 50, 0, 24), Position = UDim2.new(1, -82, 0.5, -12),
        BackgroundColor3 = Color3.fromRGB(50, 50, 55), Text = "OFF", TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold, TextSize = 10
    }, { Builder.Corner(4) })

    local header = Builder.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1
    }, {
        Builder.Create("TextLabel", {
            Size = UDim2.new(0.75, 0, 1, 0), Position = UDim2.new(0, 10, 0, 0),
            BackgroundTransparency = 1, Text = title, TextColor3 = Config.Theme.TextColor,
            Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left
        }),
        arrow, toggleBtn
    })

    local bodyList = Builder.ListLayout(6, Enum.FillDirection.Vertical)
    local body = Builder.Create("Frame", {
        Name = "Body", Size = UDim2.new(1, 0, 1, -36), Position = UDim2.new(0, 0, 0, 36),
        BackgroundTransparency = 1
    }, { bodyList, Builder.Padding(4, 6, 10, 10) })

    local card = Builder.Create("Frame", {
        Name = title .. "Card", Size = UDim2.new(1, -10, 0, 38),
        BackgroundColor3 = Config.Theme.CardColor, BackgroundTransparency = 0.15,
        LayoutOrder = layoutOrder, ClipsDescendants = true, Parent = parentFrame
    }, { Builder.Corner(7), Builder.Stroke(Config.Theme.AccentColor, 1, 0.75), header, body })

    local expanded = false
    local function recalcHeight()
        if expanded then
            card.Size = UDim2.new(1, -10, 0, bodyList.AbsoluteContentSize.Y + 50)
            arrow.Text = "▲"
        else
            card.Size = UDim2.new(1, -10, 0, 38)
            arrow.Text = "▼"
        end
    end

    bodyList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        if expanded then recalcHeight() end
    end)

    header.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            expanded = not expanded
            recalcHeight()
        end
    end)

    return card, body, toggleBtn
end

local function createDropdown(parent, labelText, options, currentValue, layoutOrder, onChange)
    local ddBtn = Builder.Create("TextButton", {
        Size = UDim2.new(0.48, 0, 0, 24), Position = UDim2.new(0.52, 0, 0.5, -12),
        BackgroundColor3 = Config.Theme.SidebarColor, Text = tostring(currentValue),
        TextColor3 = Config.Theme.TextColor, Font = Enum.Font.GothamMedium, TextSize = 11
    }, { Builder.Corner(4) })

    local row = Builder.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1,
        LayoutOrder = layoutOrder, Parent = parent
    }, {
        Builder.Create("TextLabel", {
            Size = UDim2.new(0.5, 0, 1, 0), BackgroundTransparency = 1,
            Text = labelText, TextColor3 = Config.Theme.SubTextColor,
            Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left
        }),
        ddBtn
    })

    local optionIdx = 1
    for i, v in ipairs(options) do
        if tostring(v) == tostring(currentValue) then optionIdx = i break end
    end

    ddBtn.MouseButton1Click:Connect(function()
        optionIdx = (optionIdx % #options) + 1
        local chosen = options[optionIdx]
        ddBtn.Text = tostring(chosen)
        onChange(chosen)
    end)

    return row, ddBtn
end

local function createStepper(parent, labelText, value, minVal, maxVal, step, fmt, layoutOrder, onChange)
    local valLbl = Builder.Create("TextLabel", {
        Size = UDim2.new(0.22, 0, 1, 0), Position = UDim2.new(0.5, 0, 0, 0),
        BackgroundTransparency = 1, Text = string.format(fmt or "%g", value),
        TextColor3 = Config.Theme.AccentColor, Font = Enum.Font.GothamBold, TextSize = 11
    })

    local minusBtn = Builder.Create("TextButton", {
        Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(0.72, 0, 0.5, -11),
        BackgroundColor3 = Config.Theme.SidebarColor, Text = "−", TextColor3 = Config.Theme.TextColor,
        Font = Enum.Font.GothamBold, TextSize = 13
    }, { Builder.Corner(4) })

    local plusBtn = Builder.Create("TextButton", {
        Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(1, -22, 0.5, -11),
        BackgroundColor3 = Config.Theme.SidebarColor, Text = "+", TextColor3 = Config.Theme.TextColor,
        Font = Enum.Font.GothamBold, TextSize = 13
    }, { Builder.Corner(4) })

    local row = Builder.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1,
        LayoutOrder = layoutOrder, Parent = parent
    }, {
        Builder.Create("TextLabel", {
            Size = UDim2.new(0.48, 0, 1, 0), BackgroundTransparency = 1,
            Text = labelText, TextColor3 = Config.Theme.SubTextColor,
            Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left
        }),
        valLbl, minusBtn, plusBtn
    })

    local cur = value
    local function update(newVal)
        cur = math.clamp(newVal, minVal, maxVal)
        valLbl.Text = string.format(fmt or "%g", cur)
        onChange(cur)
    end
    minusBtn.MouseButton1Click:Connect(function() update(cur - step) end)
    plusBtn.MouseButton1Click:Connect(function()  update(cur + step) end)

    return row
end

function PCUI.Init()
    local screenGui = Builder.Create("ScreenGui", {
        Name = "BloxFruitsHub_PC", ResetOnSpawn = false,
        Parent = CoreGui:FindFirstChild("RobloxGui") or Players.LocalPlayer:WaitForChild("PlayerGui")
    })

    local mainFrame = Builder.Create("Frame", {
        Name = "MainFrame", Size = UDim2.new(0, 620, 0, 380), Position = UDim2.new(0.5, -310, 0.5, -190),
        BackgroundColor3 = Config.Theme.BackgroundColor, BackgroundTransparency = Config.Theme.BackgroundTransparency,
        Active = true, Draggable = true, Parent = screenGui
    }, { Builder.Corner(Config.Theme.CornerRadius.Offset) })

    Builder.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Config.Theme.SidebarColor,
        BackgroundTransparency = 0.2, Parent = mainFrame
    }, {
        Builder.Create("TextLabel", {
            Size = UDim2.new(1, -20, 1, 0), Position = UDim2.new(0, 15, 0, 0),
            BackgroundTransparency = 1, Text = string.format("Blox Fruits Hub | Sea %d (PC)", Config.CurrentSea),
            TextColor3 = Config.Theme.TextColor, TextXAlignment = Enum.TextXAlignment.Left,
            Font = Enum.Font.GothamBold, TextSize = 14
        })
    })

    local sidebar = Builder.Create("Frame", {
        Size = UDim2.new(0, 150, 1, -45), Position = UDim2.new(0, 5, 0, 45),
        BackgroundColor3 = Config.Theme.SidebarColor, BackgroundTransparency = 0.3, Parent = mainFrame
    }, { Builder.ListLayout(6), Builder.Padding(8, 0, 8, 8) })

    local contentArea = Builder.Create("Frame", {
        Size = UDim2.new(1, -165, 1, -45), Position = UDim2.new(0, 160, 0, 45),
        BackgroundTransparency = 1, Parent = mainFrame
    })

    local function createTabButton(name, layoutOrder, buildContentFn)
        local btn = Builder.Create("TextButton", {
            Name = name .. "TabBtn", Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = Config.Theme.CardColor, BackgroundTransparency = 0.5,
            Text = name, TextColor3 = Config.Theme.SubTextColor, Font = Enum.Font.GothamMedium,
            TextSize = 13, LayoutOrder = layoutOrder, Parent = sidebar
        }, { Builder.Corner(6) })

        btn.MouseButton1Click:Connect(function()
            if not loadedTabs[name] then
                local contentFrame = Builder.Create("ScrollingFrame", {
                    Name = name .. "Content", Size = UDim2.new(1, -10, 1, -5), Position = UDim2.new(0, 5, 0, 0),
                    BackgroundTransparency = 1, ScrollBarThickness = 4, ScrollBarImageColor3 = Config.Theme.AccentColor,
                    Visible = false, Parent = contentArea
                }, { Builder.ListLayout(8) })
                buildContentFn(contentFrame)
                loadedTabs[name] = contentFrame
            end

            for tabName, frame in pairs(loadedTabs) do frame.Visible = (tabName == name) end
            for _, child in ipairs(sidebar:GetChildren()) do
                if child:IsA("TextButton") then
                    if child.Name == name .. "TabBtn" then
                        child.TextColor3 = Config.Theme.TextColor
                        child.BackgroundColor3 = Config.Theme.AccentColor
                        child.BackgroundTransparency = 0.2
                    else
                        child.TextColor3 = Config.Theme.SubTextColor
                        child.BackgroundColor3 = Config.Theme.CardColor
                        child.BackgroundTransparency = 0.5
                    end
                end
            end
        end)
    end

    createTabButton("Item List", 1, function(parentFrame)
        local obtained, unobtained = ItemList.GetItemsForSea(Config.CurrentSea)
        Builder.Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 24), Text = string.format("Obtained Items (%d)", #obtained),
            TextColor3 = Config.Theme.TextColor, Font = Enum.Font.GothamBold, TextSize = 13,
            BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Parent = parentFrame
        })
        for _, item in ipairs(obtained) do
            Builder.Create("TextLabel", {
                Size = UDim2.new(1, -10, 0, 26), BackgroundColor3 = Config.Theme.CardColor,
                BackgroundTransparency = 0.3, Text = "  ✓ " .. item, TextColor3 = Color3.fromRGB(120, 220, 140),
                Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = parentFrame
            }, { Builder.Corner(4) })
        end

        Builder.Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 24), Text = string.format("Unobtained Items (%d)", #unobtained),
            TextColor3 = Config.Theme.TextColor, Font = Enum.Font.GothamBold, TextSize = 13,
            BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Parent = parentFrame
        })
        for _, item in ipairs(unobtained) do
            Builder.Create("TextLabel", {
                Size = UDim2.new(1, -10, 0, 26), BackgroundColor3 = Config.Theme.CardColor,
                BackgroundTransparency = 0.5, Text = "  ✗ " .. item, TextColor3 = Config.Theme.SubTextColor,
                Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = parentFrame
            }, { Builder.Corner(4) })
        end
    end)

    createTabButton("Teleport", 2, function(parentFrame)
        Builder.Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 24), Text = string.format("Sea %d Waypoints", Config.CurrentSea),
            TextColor3 = Config.Theme.TextColor, Font = Enum.Font.GothamBold, TextSize = 13,
            BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Parent = parentFrame
        })

        for _, wp in ipairs(Waypoints.GetWaypointsForSea(Config.CurrentSea)) do
            local btn = Builder.Create("TextButton", {
                Size = UDim2.new(1, -10, 0, 32), BackgroundColor3 = Config.Theme.CardColor,
                BackgroundTransparency = 0.3, Text = "  📍 " .. wp.Name, TextColor3 = Config.Theme.TextColor,
                Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = parentFrame
            }, { Builder.Corner(6) })
            btn.MouseButton1Click:Connect(function() TPHandler.TeleportTo(wp.CFrame, Config.Settings.TeleportSpeed) end)
        end

        local cancelBtn = Builder.Create("TextButton", {
            Size = UDim2.new(1, -10, 0, 36), BackgroundColor3 = Color3.fromRGB(180, 60, 60),
            Text = "Cancel Active Teleport", TextColor3 = Color3.fromRGB(255, 255, 255),
            Font = Enum.Font.GothamBold, TextSize = 13, Parent = parentFrame
        }, { Builder.Corner(6) })
        cancelBtn.MouseButton1Click:Connect(function() TPHandler.Cancel() end)
    end)

    createTabButton("Misc & Opt", 3, function(parentFrame)
        local toggleBtn = Builder.Create("TextButton", {
            Size = UDim2.new(0, 60, 0, 26), Position = UDim2.new(1, -70, 0.5, -13),
            BackgroundColor3 = Config.Settings.FPSBooster and Config.Theme.AccentColor or Color3.fromRGB(50, 50, 55),
            Text = Config.Settings.FPSBooster and "ON" or "OFF", TextColor3 = Color3.fromRGB(255, 255, 255),
            Font = Enum.Font.GothamBold, TextSize = 11
        }, { Builder.Corner(4) })

        Builder.Create("Frame", {
            Size = UDim2.new(1, -10, 0, 42), BackgroundColor3 = Config.Theme.CardColor,
            BackgroundTransparency = 0.3, Parent = parentFrame
        }, {
            Builder.Corner(6),
            Builder.Create("TextLabel", {
                Size = UDim2.new(0.7, 0, 1, 0), Position = UDim2.new(0, 10, 0, 0),
                Text = "FPS Booster (Graphics Optimizations)", TextColor3 = Config.Theme.TextColor,
                Font = Enum.Font.GothamMedium, TextSize = 12, BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left
            }),
            toggleBtn
        })

        toggleBtn.MouseButton1Click:Connect(function()
            local newState = not Config.Settings.FPSBooster
            Config.SetSetting("FPSBooster", newState)
            toggleBtn.Text = newState and "ON" or "OFF"
            toggleBtn.BackgroundColor3 = newState and Config.Theme.AccentColor or Color3.fromRGB(50, 50, 55)
        end)
    end)

    createTabButton("Auto Farm", 4, function(parentFrame)
        local masterToggle = Builder.Create("TextButton", {
            Size = UDim2.new(0, 66, 0, 28), Position = UDim2.new(1, -78, 0.5, -14),
            BackgroundColor3 = AutoFarmCore.GetState().autoFarmEnabled and Config.Theme.AccentColor or Color3.fromRGB(50, 50, 55),
            Text = AutoFarmCore.GetState().autoFarmEnabled and "ON" or "OFF", TextColor3 = Color3.fromRGB(255, 255, 255),
            Font = Enum.Font.GothamBold, TextSize = 12
        }, { Builder.Corner(5) })

        Builder.Create("Frame", {
            Size = UDim2.new(1, -10, 0, 44), BackgroundColor3 = Config.Theme.AccentColor,
            BackgroundTransparency = 0.25, LayoutOrder = 1, Parent = parentFrame
        }, {
            Builder.Corner(7), Builder.Stroke(Config.Theme.AccentColor, 1.5, 0.4),
            Builder.Create("TextLabel", {
                Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.new(0, 12, 0, 0),
                BackgroundTransparency = 1, Text = "⚡  AUTO FARM", TextColor3 = Color3.fromRGB(255, 255, 255),
                Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left
            }),
            masterToggle
        })

        masterToggle.MouseButton1Click:Connect(function()
            local new = not AutoFarmCore.GetState().autoFarmEnabled
            AutoFarmCore.SetAutoFarm(new)
            masterToggle.Text = new and "ON" or "OFF"
            masterToggle.BackgroundColor3 = new and Config.Theme.AccentColor or Color3.fromRGB(50, 50, 55)
        end)

        local attackCard, attackBody, attackToggle = createSectionCard(parentFrame, "⚔  Fast Attack (M1)", 2)
        attackToggle.Text = AutoFarmCore.GetState().fastAttackEnabled and "ON" or "OFF"
        attackToggle.BackgroundColor3 = AutoFarmCore.GetState().fastAttackEnabled and Config.Theme.AccentColor or Color3.fromRGB(50, 50, 55)
        attackToggle.MouseButton1Click:Connect(function()
            local new = not AutoFarmCore.GetState().fastAttackEnabled
            AutoFarmCore.SetFastAttack(new)
            attackToggle.Text = new and "ON" or "OFF"
            attackToggle.BackgroundColor3 = new and Config.Theme.AccentColor or Color3.fromRGB(50, 50, 55)
        end)

        createDropdown(attackBody, "Target", {"NPCs", "Players", "Both"}, Config.Settings.TargetType, 1, function(val)
            AutoFarmCore.SetTargetType(val)
            Config.SetSetting("TargetType", val)
        end)
        createStepper(attackBody, "Speed (s)", Config.Settings.AttackSpeed, 0.05, 1.0, 0.01, "%.2f", 2, function(val)
            AutoFarmCore.SetAttackSpeed(val)
            Config.SetSetting("AttackSpeed", val)
        end)
        createStepper(attackBody, "Range (studs)", Config.Settings.AttackRange, 5, 100, 1, "%g", 3, function(val)
            AutoFarmCore.SetAttackRange(val)
            Config.SetSetting("AttackRange", val)
        end)

        local groupCard, groupBody, groupToggle = createSectionCard(parentFrame, "🧲  NPC Grouping", 3)
        groupToggle.Text = AutoFarmCore.GetState().npcGroupEnabled and "ON" or "OFF"
        groupToggle.BackgroundColor3 = AutoFarmCore.GetState().npcGroupEnabled and Config.Theme.AccentColor or Color3.fromRGB(50, 50, 55)
        groupToggle.MouseButton1Click:Connect(function()
            local new = not AutoFarmCore.GetState().npcGroupEnabled
            AutoFarmCore.SetNPCGroup(new)
            groupToggle.Text = new and "ON" or "OFF"
            groupToggle.BackgroundColor3 = new and Config.Theme.AccentColor or Color3.fromRGB(50, 50, 55)
        end)

        createDropdown(groupBody, "Gather Radius", {"All Map (0)", "50", "100", "200", "500"},
            Config.Settings.GatherRadius == 0 and "All Map (0)" or tostring(Config.Settings.GatherRadius), 1, function(val)
            local n = val == "All Map (0)" and 0 or tonumber(val) or 0
            AutoFarmCore.SetGatherRadius(n)
            Config.SetSetting("GatherRadius", n)
        end)
        createStepper(groupBody, "Spread (studs)", Config.Settings.SpreadRadius, 0, 20, 1, "%g", 2, function(val)
            AutoFarmCore.SetSpreadRadius(val)
            Config.SetSetting("SpreadRadius", val)
        end)
    end)
    
    -- Load default tab
    local defaultTab = sidebar:FindFirstChild("Auto FarmTabBtn")
    if defaultTab then
        -- We can't fire MouseButton1Click from script, so just show the content frame directly
        for _, child in ipairs(contentArea:GetChildren()) do
            child.Visible = (child.Name == "Auto FarmContent")
        end
        defaultTab.TextColor3 = Config.Theme.TextColor
        defaultTab.BackgroundColor3 = Config.Theme.AccentColor
        defaultTab.BackgroundTransparency = 0.2
    end
end

return PCUI
