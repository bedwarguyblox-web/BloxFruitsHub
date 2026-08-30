--[[
    UI/PC.lua
    PC Layout: Minimalistic, dark gray palette, sidebar navigation, clean dropdowns & toggles.
--]]

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local Config        = require(script.Parent.Parent.Config)
local ItemList      = require(script.Parent.Parent.Modules.ItemList)
local TPHandler     = require(script.Parent.Parent.Modules.TPHandler)
local Waypoints     = require(script.Parent.Parent.Modules.Waypoints)
local Misc          = require(script.Parent.Parent.Modules.Misc)
local AutoFarmCore  = require(script.Parent.Parent.Modules.AutoFarm.AutoFarmCore)

local PCUI = {}
PCUI.__index = PCUI

local loadedTabs = {}

function PCUI.Init()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "BloxFruitsHub_PC"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = CoreGui:FindFirstChild("RobloxGui") or Players.LocalPlayer:WaitForChild("PlayerGui")

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 620, 0, 380)
    mainFrame.Position = UDim2.new(0.5, -310, 0.5, -190)
    mainFrame.BackgroundColor3 = Config.Theme.BackgroundColor
    mainFrame.BackgroundTransparency = Config.Theme.BackgroundTransparency
    mainFrame.Active = true
    mainFrame.Draggable = true
    mainFrame.Parent = screenGui

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = Config.Theme.CornerRadius
    mainCorner.Parent = mainFrame

    -- Header Bar
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundColor3 = Config.Theme.SidebarColor
    header.BackgroundTransparency = 0.2
    header.Parent = mainFrame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -20, 1, 0)
    titleLabel.Position = UDim2.new(0, 15, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = string.format("Blox Fruits Hub | Sea %d (PC)", Config.CurrentSea)
    titleLabel.TextColor3 = Config.Theme.TextColor
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 14
    titleLabel.Parent = header

    -- Sidebar Area
    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 150, 1, -45)
    sidebar.Position = UDim2.new(0, 5, 0, 45)
    sidebar.BackgroundColor3 = Config.Theme.SidebarColor
    sidebar.BackgroundTransparency = 0.3
    sidebar.Parent = mainFrame

    local sidebarList = Instance.new("UIListLayout")
    sidebarList.SortOrder = Enum.SortOrder.LayoutOrder
    sidebarList.Padding = UDim.new(0, 6)
    sidebarList.Parent = sidebar

    local sidebarPadding = Instance.new("UIPadding")
    sidebarPadding.PaddingTop = UDim.new(0, 8)
    sidebarPadding.PaddingLeft = UDim.new(0, 8)
    sidebarPadding.PaddingRight = UDim.new(0, 8)
    sidebarPadding.Parent = sidebar

    local contentArea = Instance.new("Frame")
    contentArea.Size = UDim2.new(1, -165, 1, -45)
    contentArea.Position = UDim2.new(0, 160, 0, 45)
    contentArea.BackgroundTransparency = 1
    contentArea.Parent = mainFrame

    local function createTabButton(name, layoutOrder, buildContentFn)
        local btn = Instance.new("TextButton")
        btn.Name = name .. "TabBtn"
        btn.Size = UDim2.new(1, 0, 0, 34)
        btn.BackgroundColor3 = Config.Theme.CardColor
        btn.BackgroundTransparency = 0.5
        btn.Text = name
        btn.TextColor3 = Config.Theme.SubTextColor
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 13
        btn.LayoutOrder = layoutOrder
        btn.Parent = sidebar

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 6)
        btnCorner.Parent = btn

        btn.MouseButton1Click:Connect(function()
            if not loadedTabs[name] then
                local contentFrame = Instance.new("ScrollingFrame")
                contentFrame.Name = name .. "Content"
                contentFrame.Size = UDim2.new(1, -10, 1, -5)
                contentFrame.Position = UDim2.new(0, 5, 0, 0)
                contentFrame.BackgroundTransparency = 1
                contentFrame.ScrollBarThickness = 4
                contentFrame.ScrollBarImageColor3 = Config.Theme.AccentColor
                contentFrame.Visible = false
                contentFrame.Parent = contentArea

                local contentList = Instance.new("UIListLayout")
                contentList.SortOrder = Enum.SortOrder.LayoutOrder
                contentList.Padding = UDim.new(0, 8)
                contentList.Parent = contentFrame

                buildContentFn(contentFrame)
                loadedTabs[name] = contentFrame
            end

            for tabName, frame in pairs(loadedTabs) do
                frame.Visible = (tabName == name)
            end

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

    -- Tab 1: Item List
    createTabButton("Item List", 1, function(parentFrame)
        local obtained, unobtained = ItemList.GetItemsForSea(Config.CurrentSea)

        local obtHeader = Instance.new("TextLabel")
        obtHeader.Size = UDim2.new(1, 0, 0, 24)
        obtHeader.Text = string.format("Obtained Items (%d)", #obtained)
        obtHeader.TextColor3 = Config.Theme.TextColor
        obtHeader.Font = Enum.Font.GothamBold
        obtHeader.TextSize = 13
        obtHeader.BackgroundTransparency = 1
        obtHeader.TextXAlignment = Enum.TextXAlignment.Left
        obtHeader.Parent = parentFrame

        for _, item in ipairs(obtained) do
            local itemLabel = Instance.new("TextLabel")
            itemLabel.Size = UDim2.new(1, -10, 0, 26)
            itemLabel.BackgroundColor3 = Config.Theme.CardColor
            itemLabel.BackgroundTransparency = 0.3
            itemLabel.Text = "  ✓ " .. item
            itemLabel.TextColor3 = Color3.fromRGB(120, 220, 140)
            itemLabel.Font = Enum.Font.Gotham
            itemLabel.TextSize = 12
            itemLabel.TextXAlignment = Enum.TextXAlignment.Left
            itemLabel.Parent = parentFrame
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 4)
            c.Parent = itemLabel
        end

        local unobtHeader = Instance.new("TextLabel")
        unobtHeader.Size = UDim2.new(1, 0, 0, 24)
        unobtHeader.Text = string.format("Unobtained Items (%d)", #unobtained)
        unobtHeader.TextColor3 = Config.Theme.TextColor
        unobtHeader.Font = Enum.Font.GothamBold
        unobtHeader.TextSize = 13
        unobtHeader.BackgroundTransparency = 1
        unobtHeader.TextXAlignment = Enum.TextXAlignment.Left
        unobtHeader.Parent = parentFrame

        for _, item in ipairs(unobtained) do
            local itemLabel = Instance.new("TextLabel")
            itemLabel.Size = UDim2.new(1, -10, 0, 26)
            itemLabel.BackgroundColor3 = Config.Theme.CardColor
            itemLabel.BackgroundTransparency = 0.5
            itemLabel.Text = "  ✗ " .. item
            itemLabel.TextColor3 = Config.Theme.SubTextColor
            itemLabel.Font = Enum.Font.Gotham
            itemLabel.TextSize = 12
            itemLabel.TextXAlignment = Enum.TextXAlignment.Left
            itemLabel.Parent = parentFrame
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 4)
            c.Parent = itemLabel
        end
    end)

    -- Tab 2: TP Handler (Sea Waypoints)
    createTabButton("Teleport", 2, function(parentFrame)
        local waypoints = Waypoints.GetWaypointsForSea(Config.CurrentSea)

        local tpHeader = Instance.new("TextLabel")
        tpHeader.Size = UDim2.new(1, 0, 0, 24)
        tpHeader.Text = string.format("Sea %d Waypoints", Config.CurrentSea)
        tpHeader.TextColor3 = Config.Theme.TextColor
        tpHeader.Font = Enum.Font.GothamBold
        tpHeader.TextSize = 13
        tpHeader.BackgroundTransparency = 1
        tpHeader.TextXAlignment = Enum.TextXAlignment.Left
        tpHeader.Parent = parentFrame

        for _, wp in ipairs(waypoints) do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -10, 0, 32)
            btn.BackgroundColor3 = Config.Theme.CardColor
            btn.BackgroundTransparency = 0.3
            btn.Text = "  📍 " .. wp.Name
            btn.TextColor3 = Config.Theme.TextColor
            btn.Font = Enum.Font.GothamMedium
            btn.TextSize = 12
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.Parent = parentFrame

            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 6)
            c.Parent = btn

            btn.MouseButton1Click:Connect(function()
                TPHandler.TeleportTo(wp.CFrame, Config.Settings.TeleportSpeed)
            end)
        end

        local cancelBtn = Instance.new("TextButton")
        cancelBtn.Size = UDim2.new(1, -10, 0, 36)
        cancelBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
        cancelBtn.Text = "Cancel Active Teleport"
        cancelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        cancelBtn.Font = Enum.Font.GothamBold
        cancelBtn.TextSize = 13
        cancelBtn.Parent = parentFrame
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = cancelBtn

        cancelBtn.MouseButton1Click:Connect(function()
            TPHandler.Cancel()
        end)
    end)

    -- Tab 3: Misc
    createTabButton("Misc & Opt", 3, function(parentFrame)
        local toggleFrame = Instance.new("Frame")
        toggleFrame.Size = UDim2.new(1, -10, 0, 42)
        toggleFrame.BackgroundColor3 = Config.Theme.CardColor
        toggleFrame.BackgroundTransparency = 0.3
        toggleFrame.Parent = parentFrame

        local tfCorner = Instance.new("UICorner")
        tfCorner.CornerRadius = UDim.new(0, 6)
        tfCorner.Parent = toggleFrame

        local toggleLabel = Instance.new("TextLabel")
        toggleLabel.Size = UDim2.new(0.7, 0, 1, 0)
        toggleLabel.Position = UDim2.new(0, 10, 0, 0)
        toggleLabel.Text = "FPS Booster (Graphics Optimizations)"
        toggleLabel.TextColor3 = Config.Theme.TextColor
        toggleLabel.Font = Enum.Font.GothamMedium
        toggleLabel.TextSize = 12
        toggleLabel.BackgroundTransparency = 1
        toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
        toggleLabel.Parent = toggleFrame

        local toggleBtn = Instance.new("TextButton")
        toggleBtn.Size = UDim2.new(0, 60, 0, 26)
        toggleBtn.Position = UDim2.new(1, -70, 0.5, -13)
        toggleBtn.BackgroundColor3 = Config.Settings.FPSBooster and Config.Theme.AccentColor or Color3.fromRGB(50, 50, 55)
        toggleBtn.Text = Config.Settings.FPSBooster and "ON" or "OFF"
        toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        toggleBtn.Font = Enum.Font.GothamBold
        toggleBtn.TextSize = 11
        toggleBtn.Parent = toggleFrame

        local tbCorner = Instance.new("UICorner")
        tbCorner.CornerRadius = UDim.new(0, 4)
        tbCorner.Parent = toggleBtn

        toggleBtn.MouseButton1Click:Connect(function()
            local newState = not Config.Settings.FPSBooster
            Config.SetSetting("FPSBooster", newState)
            toggleBtn.Text = newState and "ON" or "OFF"
            toggleBtn.BackgroundColor3 = newState and Config.Theme.AccentColor or Color3.fromRGB(50, 50, 55)
        end)
    end)

    -- ── Tab 4: Auto Farm ──────────────────────────────────────────────────────
    createTabButton("Auto Farm", 4, function(parentFrame)

        -- ─── Shared UI Helpers ────────────────────────────────────────────────

        -- Creates a section card with a title and collapsible body
        local function createSectionCard(title, layoutOrder)
            local card = Instance.new("Frame")
            card.Name = title .. "Card"
            card.Size = UDim2.new(1, -10, 0, 38)
            card.BackgroundColor3 = Config.Theme.CardColor
            card.BackgroundTransparency = 0.15
            card.LayoutOrder = layoutOrder
            card.ClipsDescendants = true
            card.Parent = parentFrame

            local cardCorner = Instance.new("UICorner")
            cardCorner.CornerRadius = UDim.new(0, 7)
            cardCorner.Parent = card

            local cardStroke = Instance.new("UIStroke")
            cardStroke.Color = Config.Theme.AccentColor
            cardStroke.Transparency = 0.75
            cardStroke.Thickness = 1
            cardStroke.Parent = card

            -- Header row
            local header = Instance.new("Frame")
            header.Size = UDim2.new(1, 0, 0, 36)
            header.BackgroundTransparency = 1
            header.Parent = card

            local titleLbl = Instance.new("TextLabel")
            titleLbl.Size = UDim2.new(0.75, 0, 1, 0)
            titleLbl.Position = UDim2.new(0, 10, 0, 0)
            titleLbl.BackgroundTransparency = 1
            titleLbl.Text = title
            titleLbl.TextColor3 = Config.Theme.TextColor
            titleLbl.Font = Enum.Font.GothamBold
            titleLbl.TextSize = 12
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left
            titleLbl.Parent = header

            local arrow = Instance.new("TextLabel")
            arrow.Size = UDim2.new(0, 22, 0, 22)
            arrow.Position = UDim2.new(1, -28, 0.5, -11)
            arrow.BackgroundTransparency = 1
            arrow.Text = "▼"
            arrow.TextColor3 = Config.Theme.AccentColor
            arrow.Font = Enum.Font.GothamBold
            arrow.TextSize = 11
            arrow.Parent = header

            -- Toggle (ON/OFF) on right
            local toggleBtn = Instance.new("TextButton")
            toggleBtn.Size = UDim2.new(0, 50, 0, 24)
            toggleBtn.Position = UDim2.new(1, -82, 0.5, -12)
            toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
            toggleBtn.Text = "OFF"
            toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            toggleBtn.Font = Enum.Font.GothamBold
            toggleBtn.TextSize = 10
            toggleBtn.Parent = header
            local tbC = Instance.new("UICorner") tbC.CornerRadius = UDim.new(0, 4) tbC.Parent = toggleBtn

            -- Body container (shown when expanded)
            local body = Instance.new("Frame")
            body.Name = "Body"
            body.Size = UDim2.new(1, 0, 1, -36)
            body.Position = UDim2.new(0, 0, 0, 36)
            body.BackgroundTransparency = 1
            body.Parent = card

            local bodyList = Instance.new("UIListLayout")
            bodyList.SortOrder = Enum.SortOrder.LayoutOrder
            bodyList.Padding = UDim.new(0, 6)
            bodyList.Parent = body

            local bodyPad = Instance.new("UIPadding")
            bodyPad.PaddingLeft  = UDim.new(0, 10)
            bodyPad.PaddingRight = UDim.new(0, 10)
            bodyPad.PaddingTop   = UDim.new(0, 4)
            bodyPad.PaddingBottom = UDim.new(0, 6)
            bodyPad.Parent = body

            -- Expand / collapse on header click
            local expanded = false
            local function recalcHeight()
                if expanded then
                    local contentH = bodyList.AbsoluteContentSize.Y + 50
                    card.Size = UDim2.new(1, -10, 0, contentH)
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

        -- Creates a labeled dropdown selector
        local function createDropdown(parent, labelText, options, currentValue, layoutOrder, onChange)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 28)
            row.BackgroundTransparency = 1
            row.LayoutOrder = layoutOrder
            row.Parent = parent

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(0.5, 0, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = labelText
            lbl.TextColor3 = Config.Theme.SubTextColor
            lbl.Font = Enum.Font.Gotham
            lbl.TextSize = 11
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = row

            local ddBtn = Instance.new("TextButton")
            ddBtn.Size = UDim2.new(0.48, 0, 0, 24)
            ddBtn.Position = UDim2.new(0.52, 0, 0.5, -12)
            ddBtn.BackgroundColor3 = Config.Theme.SidebarColor
            ddBtn.Text = tostring(currentValue)
            ddBtn.TextColor3 = Config.Theme.TextColor
            ddBtn.Font = Enum.Font.GothamMedium
            ddBtn.TextSize = 11
            ddBtn.Parent = row
            local ddC = Instance.new("UICorner") ddC.CornerRadius = UDim.new(0, 4) ddC.Parent = ddBtn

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

        -- Creates a labeled value stepper (- / value / +)
        local function createStepper(parent, labelText, value, minVal, maxVal, step, fmt, layoutOrder, onChange)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 28)
            row.BackgroundTransparency = 1
            row.LayoutOrder = layoutOrder
            row.Parent = parent

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(0.48, 0, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = labelText
            lbl.TextColor3 = Config.Theme.SubTextColor
            lbl.Font = Enum.Font.Gotham
            lbl.TextSize = 11
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = row

            local valLbl = Instance.new("TextLabel")
            valLbl.Size = UDim2.new(0.22, 0, 1, 0)
            valLbl.Position = UDim2.new(0.5, 0, 0, 0)
            valLbl.BackgroundTransparency = 1
            valLbl.Text = string.format(fmt or "%g", value)
            valLbl.TextColor3 = Config.Theme.AccentColor
            valLbl.Font = Enum.Font.GothamBold
            valLbl.TextSize = 11
            valLbl.Parent = row

            local minusBtn = Instance.new("TextButton")
            minusBtn.Size = UDim2.new(0, 22, 0, 22)
            minusBtn.Position = UDim2.new(0.72, 0, 0.5, -11)
            minusBtn.BackgroundColor3 = Config.Theme.SidebarColor
            minusBtn.Text = "−"
            minusBtn.TextColor3 = Config.Theme.TextColor
            minusBtn.Font = Enum.Font.GothamBold
            minusBtn.TextSize = 13
            minusBtn.Parent = row
            local mC = Instance.new("UICorner") mC.CornerRadius = UDim.new(0, 4) mC.Parent = minusBtn

            local plusBtn = Instance.new("TextButton")
            plusBtn.Size = UDim2.new(0, 22, 0, 22)
            plusBtn.Position = UDim2.new(1, -22, 0.5, -11)
            plusBtn.BackgroundColor3 = Config.Theme.SidebarColor
            plusBtn.Text = "+"
            plusBtn.TextColor3 = Config.Theme.TextColor
            plusBtn.Font = Enum.Font.GothamBold
            plusBtn.TextSize = 13
            plusBtn.Parent = row
            local pC = Instance.new("UICorner") pC.CornerRadius = UDim.new(0, 4) pC.Parent = plusBtn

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

        -- ─── Master On/Off ────────────────────────────────────────────────────
        local masterRow = Instance.new("Frame")
        masterRow.Size = UDim2.new(1, -10, 0, 44)
        masterRow.BackgroundColor3 = Config.Theme.AccentColor
        masterRow.BackgroundTransparency = 0.25
        masterRow.LayoutOrder = 1
        masterRow.Parent = parentFrame
        local mrC = Instance.new("UICorner") mrC.CornerRadius = UDim.new(0, 7) mrC.Parent = masterRow
        local mrStroke = Instance.new("UIStroke")
        mrStroke.Color = Config.Theme.AccentColor
        mrStroke.Transparency = 0.4
        mrStroke.Thickness = 1.5
        mrStroke.Parent = masterRow

        local masterLbl = Instance.new("TextLabel")
        masterLbl.Size = UDim2.new(0.6, 0, 1, 0)
        masterLbl.Position = UDim2.new(0, 12, 0, 0)
        masterLbl.BackgroundTransparency = 1
        masterLbl.Text = "⚡  AUTO FARM"
        masterLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        masterLbl.Font = Enum.Font.GothamBold
        masterLbl.TextSize = 14
        masterLbl.TextXAlignment = Enum.TextXAlignment.Left
        masterLbl.Parent = masterRow

        local masterToggle = Instance.new("TextButton")
        masterToggle.Size = UDim2.new(0, 66, 0, 28)
        masterToggle.Position = UDim2.new(1, -78, 0.5, -14)
        masterToggle.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
        masterToggle.Text = "OFF"
        masterToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
        masterToggle.Font = Enum.Font.GothamBold
        masterToggle.TextSize = 12
        masterToggle.Parent = masterRow
        local mtC = Instance.new("UICorner") mtC.CornerRadius = UDim.new(0, 5) mtC.Parent = masterToggle

        masterToggle.MouseButton1Click:Connect(function()
            local state = AutoFarmCore.GetState()
            local new = not state.autoFarmEnabled
            AutoFarmCore.SetAutoFarm(new)
            masterToggle.Text = new and "ON" or "OFF"
            masterToggle.BackgroundColor3 = new and Config.Theme.AccentColor or Color3.fromRGB(50, 50, 55)
        end)

        -- ─── Fast Attack Card ─────────────────────────────────────────────────
        local attackCard, attackBody, attackToggle = createSectionCard("⚔  Fast Attack (M1)", 2)

        attackToggle.MouseButton1Click:Connect(function()
            local state = AutoFarmCore.GetState()
            local new = not state.fastAttackEnabled
            AutoFarmCore.SetFastAttack(new)
            attackToggle.Text = new and "ON" or "OFF"
            attackToggle.BackgroundColor3 = new and Config.Theme.AccentColor or Color3.fromRGB(50, 50, 55)
        end)

        -- Target type dropdown
        createDropdown(attackBody, "Target", {"NPCs", "Players", "Both"},
            Config.Settings.TargetType, 1,
            function(val)
                AutoFarmCore.SetTargetType(val)
                Config.SetSetting("TargetType", val)
            end)

        -- Attack speed stepper
        createStepper(attackBody, "Speed (s)", Config.Settings.AttackSpeed,
            0.05, 1.0, 0.01, "%.2f", 2,
            function(val)
                AutoFarmCore.SetAttackSpeed(val)
                Config.SetSetting("AttackSpeed", val)
            end)

        -- Attack range stepper
        createStepper(attackBody, "Range (studs)", Config.Settings.AttackRange,
            5, 100, 1, "%g", 3,
            function(val)
                AutoFarmCore.SetAttackRange(val)
                Config.SetSetting("AttackRange", val)
            end)

        -- ─── NPC Grouping Card ────────────────────────────────────────────────
        local groupCard, groupBody, groupToggle = createSectionCard("🧲  NPC Grouping", 3)

        groupToggle.MouseButton1Click:Connect(function()
            local state = AutoFarmCore.GetState()
            local new = not state.npcGroupEnabled
            AutoFarmCore.SetNPCGroup(new)
            groupToggle.Text = new and "ON" or "OFF"
            groupToggle.BackgroundColor3 = new and Config.Theme.AccentColor or Color3.fromRGB(50, 50, 55)
        end)

        -- Gather radius (0 = all map)
        createDropdown(groupBody, "Gather Radius", {"All Map (0)", "50", "100", "200", "500"},
            Config.Settings.GatherRadius == 0 and "All Map (0)" or tostring(Config.Settings.GatherRadius), 1,
            function(val)
                local n = val == "All Map (0)" and 0 or tonumber(val) or 0
                AutoFarmCore.SetGatherRadius(n)
                Config.SetSetting("GatherRadius", n)
            end)

        -- Spread radius stepper
        createStepper(groupBody, "Spread (studs)", Config.Settings.SpreadRadius,
            0, 20, 1, "%g", 2,
            function(val)
                AutoFarmCore.SetSpreadRadius(val)
                Config.SetSetting("SpreadRadius", val)
            end)
    end)
end

return PCUI
