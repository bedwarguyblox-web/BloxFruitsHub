--[[
    UI/Mobile.lua
    Mobile Layout: Compact touch drawer layout, enlarged touch targets,
    and bulletproof touch displacement filtering to prevent accidental activation during scrolling.
--]]

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local Config        = require(script.Parent.Parent.Config)
local ItemList      = require(script.Parent.Parent.Modules.ItemList)
local TPHandler     = require(script.Parent.Parent.Modules.TPHandler)
local Waypoints     = require(script.Parent.Parent.Modules.Waypoints)
local Misc          = require(script.Parent.Parent.Modules.Misc)
local AutoFarmCore  = require(script.Parent.Parent.Modules.AutoFarm.AutoFarmCore)

local MobileUI = {}
MobileUI.__index = MobileUI

local SWIPE_THRESHOLD = 12 -- Pixels movement max to be considered an intentional tap

-- Bulletproof touch helper: prevents scroll glides from firing buttons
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
            local deltaPos = (touchEndPos - touchStartPos).Magnitude
            local deltaTime = os.clock() - touchStartTime

            if deltaPos <= SWIPE_THRESHOLD and deltaTime < 0.8 then
                callback()
            end
        end
    end)
end

function MobileUI.Init()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "BloxFruitsHub_Mobile"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = CoreGui:FindFirstChild("RobloxGui") or Players.LocalPlayer:WaitForChild("PlayerGui")

    -- Mobile Float Button
    local toggleHubBtn = Instance.new("TextButton")
    toggleHubBtn.Size = UDim2.new(0, 48, 0, 48)
    toggleHubBtn.Position = UDim2.new(0, 15, 0.3, 0)
    toggleHubBtn.BackgroundColor3 = Config.Theme.AccentColor
    toggleHubBtn.Text = "HUB"
    toggleHubBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleHubBtn.Font = Enum.Font.GothamBold
    toggleHubBtn.TextSize = 12
    toggleHubBtn.Parent = screenGui

    local thCorner = Instance.new("UICorner")
    thCorner.CornerRadius = UDim.new(1, 0)
    thCorner.Parent = toggleHubBtn

    -- Main Mobile Frame Container
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0.9, 0, 0.65, 0)
    mainFrame.Position = UDim2.new(0.05, 0, 0.18, 0)
    mainFrame.BackgroundColor3 = Config.Theme.BackgroundColor
    mainFrame.BackgroundTransparency = Config.Theme.BackgroundTransparency
    mainFrame.Parent = screenGui

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 12)
    mainCorner.Parent = mainFrame

    attachSafeTouchTap(toggleHubBtn, function()
        mainFrame.Visible = not mainFrame.Visible
    end)

    -- Header Bar
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 44)
    header.BackgroundColor3 = Config.Theme.SidebarColor
    header.BackgroundTransparency = 0.2
    header.Parent = mainFrame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -20, 1, 0)
    titleLabel.Position = UDim2.new(0, 12, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = string.format("Blox Fruits Hub • Sea %d", Config.CurrentSea)
    titleLabel.TextColor3 = Config.Theme.TextColor
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 15
    titleLabel.Parent = header

    -- Mobile Top Tab Navigation
    local tabNav = Instance.new("Frame")
    tabNav.Size = UDim2.new(1, -16, 0, 40)
    tabNav.Position = UDim2.new(0, 8, 0, 48)
    tabNav.BackgroundTransparency = 1
    tabNav.Parent = mainFrame

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 6)
    tabLayout.Parent = tabNav

    local contentArea = Instance.new("Frame")
    contentArea.Size = UDim2.new(1, -16, 1, -96)
    contentArea.Position = UDim2.new(0, 8, 0, 92)
    contentArea.BackgroundTransparency = 1
    contentArea.Parent = mainFrame

    local loadedTabs = {}

    local function createMobileTab(name, buildContentFn)
        local btn = Instance.new("TextButton")
        -- 4 tabs: shrink to 0.23 each
        btn.Size = UDim2.new(0.23, 0, 1, 0)
        btn.BackgroundColor3 = Config.Theme.CardColor
        btn.Text = name
        btn.TextColor3 = Config.Theme.SubTextColor
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 12
        btn.Parent = tabNav

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = btn

        attachSafeTouchTap(btn, function()
            if not loadedTabs[name] then
                local scrollFrame = Instance.new("ScrollingFrame")
                scrollFrame.Size = UDim2.new(1, 0, 1, 0)
                scrollFrame.BackgroundTransparency = 1
                scrollFrame.ScrollBarThickness = 6
                scrollFrame.ScrollBarImageColor3 = Config.Theme.AccentColor
                scrollFrame.Visible = false
                scrollFrame.Parent = contentArea

                local listLayout = Instance.new("UIListLayout")
                listLayout.Padding = UDim.new(0, 10)
                listLayout.Parent = scrollFrame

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

    -- Items Tab
    createMobileTab("Items", function(parentFrame)
        local obtained, unobtained = ItemList.GetItemsForSea(Config.CurrentSea)
        for _, item in ipairs(obtained) do
            local card = Instance.new("TextLabel")
            card.Size = UDim2.new(1, -6, 0, 36)
            card.BackgroundColor3 = Config.Theme.CardColor
            card.Text = "  ✓ " .. item
            card.TextColor3 = Color3.fromRGB(120, 230, 140)
            card.Font = Enum.Font.GothamMedium
            card.TextSize = 13
            card.TextXAlignment = Enum.TextXAlignment.Left
            card.Parent = parentFrame
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 6)
            c.Parent = card
        end

        for _, item in ipairs(unobtained) do
            local card = Instance.new("TextLabel")
            card.Size = UDim2.new(1, -6, 0, 36)
            card.BackgroundColor3 = Config.Theme.CardColor
            card.BackgroundTransparency = 0.5
            card.Text = "  ✗ " .. item
            card.TextColor3 = Config.Theme.SubTextColor
            card.Font = Enum.Font.GothamMedium
            card.TextSize = 13
            card.TextXAlignment = Enum.TextXAlignment.Left
            card.Parent = parentFrame
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 6)
            c.Parent = card
        end
    end)

    -- Teleport Tab
    createMobileTab("Teleport", function(parentFrame)
        local waypoints = Waypoints.GetWaypointsForSea(Config.CurrentSea)

        for _, wp in ipairs(waypoints) do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -6, 0, 40)
            btn.BackgroundColor3 = Config.Theme.CardColor
            btn.Text = "📍 " .. wp.Name
            btn.TextColor3 = Config.Theme.TextColor
            btn.Font = Enum.Font.GothamMedium
            btn.TextSize = 13
            btn.Parent = parentFrame

            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 6)
            c.Parent = btn

            -- Bulletproof touch tap so scrolling down island list doesn't trigger teleport!
            attachSafeTouchTap(btn, function()
                TPHandler.TeleportTo(wp.CFrame, Config.Settings.TeleportSpeed)
            end)
        end

        local cancelBtn = Instance.new("TextButton")
        cancelBtn.Size = UDim2.new(1, -6, 0, 44)
        cancelBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
        cancelBtn.Text = "Cancel Teleport"
        cancelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        cancelBtn.Font = Enum.Font.GothamBold
        cancelBtn.TextSize = 14
        cancelBtn.Parent = parentFrame
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 8)
        c.Parent = cancelBtn

        attachSafeTouchTap(cancelBtn, function()
            TPHandler.Cancel()
        end)
    end)

    -- Misc Tab
    createMobileTab("Misc", function(parentFrame)
        local toggleBtn = Instance.new("TextButton")
        toggleBtn.Size = UDim2.new(1, -6, 0, 44)
        toggleBtn.BackgroundColor3 = Config.Settings.FPSBooster and Config.Theme.AccentColor or Config.Theme.CardColor
        toggleBtn.Text = Config.Settings.FPSBooster and "FPS Booster: ON" or "FPS Booster: OFF"
        toggleBtn.TextColor3 = Config.Theme.TextColor
        toggleBtn.Font = Enum.Font.GothamBold
        toggleBtn.TextSize = 13
        toggleBtn.Parent = parentFrame
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = toggleBtn

        attachSafeTouchTap(toggleBtn, function()
            local newState = not Config.Settings.FPSBooster
            Config.SetSetting("FPSBooster", newState)
            toggleBtn.Text = newState and "FPS Booster: ON" or "FPS Booster: OFF"
            toggleBtn.BackgroundColor3 = newState and Config.Theme.AccentColor or Config.Theme.CardColor
        end)
    end)

    -- ── Auto Farm Tab (Mobile) ────────────────────────────────────────────────
    createMobileTab("Farm", function(parentFrame)

        -- ─── Helpers ─────────────────────────────────────────────────────────

        -- Big touch-friendly toggle button
        local function createToggleRow(labelOff, labelOn, initState, onToggle)
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -6, 0, 48)
            btn.BackgroundColor3 = initState and Config.Theme.AccentColor or Config.Theme.CardColor
            btn.Text = initState and labelOn or labelOff
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 13
            btn.Parent = parentFrame
            local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 8) c.Parent = btn
            local stroke = Instance.new("UIStroke")
            stroke.Color = Config.Theme.AccentColor
            stroke.Transparency = initState and 0.3 or 0.8
            stroke.Thickness = 1.5
            stroke.Parent = btn

            attachSafeTouchTap(btn, function()
                local new = onToggle()
                btn.Text = new and labelOn or labelOff
                btn.BackgroundColor3 = new and Config.Theme.AccentColor or Config.Theme.CardColor
                stroke.Transparency = new and 0.3 or 0.8
            end)
            return btn
        end

        -- Cycle dropdown for mobile (tap to cycle through options)
        local function createCycleRow(label, options, initIdx, onChange)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -6, 0, 44)
            row.BackgroundColor3 = Config.Theme.CardColor
            row.Parent = parentFrame
            local rc = Instance.new("UICorner") rc.CornerRadius = UDim.new(0, 7) rc.Parent = row

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(0.5, 0, 1, 0)
            lbl.Position = UDim2.new(0, 12, 0, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = label
            lbl.TextColor3 = Config.Theme.SubTextColor
            lbl.Font = Enum.Font.Gotham
            lbl.TextSize = 12
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = row

            local valBtn = Instance.new("TextButton")
            valBtn.Size = UDim2.new(0.46, 0, 0, 32)
            valBtn.Position = UDim2.new(0.52, 0, 0.5, -16)
            valBtn.BackgroundColor3 = Config.Theme.SidebarColor
            valBtn.Text = tostring(options[initIdx])
            valBtn.TextColor3 = Config.Theme.AccentColor
            valBtn.Font = Enum.Font.GothamBold
            valBtn.TextSize = 12
            valBtn.Parent = row
            local vc = Instance.new("UICorner") vc.CornerRadius = UDim.new(0, 6) vc.Parent = valBtn

            local idx = initIdx
            attachSafeTouchTap(valBtn, function()
                idx = (idx % #options) + 1
                valBtn.Text = tostring(options[idx])
                onChange(options[idx])
            end)
            return row
        end

        -- Mobile stepper row
        local function createMobileStepper(label, value, minVal, maxVal, step, fmt, onChange)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -6, 0, 44)
            row.BackgroundColor3 = Config.Theme.CardColor
            row.Parent = parentFrame
            local rc = Instance.new("UICorner") rc.CornerRadius = UDim.new(0, 7) rc.Parent = row

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(0.42, 0, 1, 0)
            lbl.Position = UDim2.new(0, 12, 0, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = label
            lbl.TextColor3 = Config.Theme.SubTextColor
            lbl.Font = Enum.Font.Gotham
            lbl.TextSize = 12
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = row

            local valLbl = Instance.new("TextLabel")
            valLbl.Size = UDim2.new(0.2, 0, 1, 0)
            valLbl.Position = UDim2.new(0.44, 0, 0, 0)
            valLbl.BackgroundTransparency = 1
            valLbl.Text = string.format(fmt or "%g", value)
            valLbl.TextColor3 = Config.Theme.AccentColor
            valLbl.Font = Enum.Font.GothamBold
            valLbl.TextSize = 12
            valLbl.Parent = row

            local minusBtn = Instance.new("TextButton")
            minusBtn.Size = UDim2.new(0, 34, 0, 34)
            minusBtn.Position = UDim2.new(0.65, 0, 0.5, -17)
            minusBtn.BackgroundColor3 = Config.Theme.SidebarColor
            minusBtn.Text = "−"
            minusBtn.TextColor3 = Config.Theme.TextColor
            minusBtn.Font = Enum.Font.GothamBold
            minusBtn.TextSize = 16
            minusBtn.Parent = row
            local mc = Instance.new("UICorner") mc.CornerRadius = UDim.new(0, 6) mc.Parent = minusBtn

            local plusBtn = Instance.new("TextButton")
            plusBtn.Size = UDim2.new(0, 34, 0, 34)
            plusBtn.Position = UDim2.new(1, -40, 0.5, -17)
            plusBtn.BackgroundColor3 = Config.Theme.AccentColor
            plusBtn.BackgroundTransparency = 0.4
            plusBtn.Text = "+"
            plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            plusBtn.Font = Enum.Font.GothamBold
            plusBtn.TextSize = 16
            plusBtn.Parent = row
            local pc = Instance.new("UICorner") pc.CornerRadius = UDim.new(0, 6) pc.Parent = plusBtn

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

        -- ─── Section Divider ──────────────────────────────────────────────────
        local function sectionHeader(text)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -6, 0, 22)
            lbl.BackgroundTransparency = 1
            lbl.Text = text
            lbl.TextColor3 = Config.Theme.AccentColor
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 11
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = parentFrame
        end

        -- ─── Master Auto Farm Toggle ──────────────────────────────────────────
        createToggleRow("⚡ AUTO FARM: OFF", "⚡ AUTO FARM: ON",
            AutoFarmCore.GetState().autoFarmEnabled,
            function()
                local new = not AutoFarmCore.GetState().autoFarmEnabled
                AutoFarmCore.SetAutoFarm(new)
                return new
            end)

        -- ─── Fast Attack ──────────────────────────────────────────────────────
        sectionHeader("  ⚔ FAST ATTACK (M1)")

        createToggleRow("Fast Attack: OFF", "Fast Attack: ON",
            AutoFarmCore.GetState().fastAttackEnabled,
            function()
                local new = not AutoFarmCore.GetState().fastAttackEnabled
                AutoFarmCore.SetFastAttack(new)
                return new
            end)

        createCycleRow("Target",
            {"NPCs", "Players", "Both"},
            (function()
                local tt = Config.Settings.TargetType
                if tt == "Players" then return 2
                elseif tt == "Both" then return 3
                else return 1 end
            end)(),
            function(val)
                AutoFarmCore.SetTargetType(val)
                Config.SetSetting("TargetType", val)
            end)

        createMobileStepper("Speed (s)",
            Config.Settings.AttackSpeed, 0.05, 1.0, 0.01, "%.2f",
            function(val)
                AutoFarmCore.SetAttackSpeed(val)
                Config.SetSetting("AttackSpeed", val)
            end)

        createMobileStepper("Range (studs)",
            Config.Settings.AttackRange, 5, 100, 1, "%g",
            function(val)
                AutoFarmCore.SetAttackRange(val)
                Config.SetSetting("AttackRange", val)
            end)

        -- ─── NPC Grouping ─────────────────────────────────────────────────────
        sectionHeader("  🧲 NPC GROUPING")

        createToggleRow("NPC Group: OFF", "NPC Group: ON",
            AutoFarmCore.GetState().npcGroupEnabled,
            function()
                local new = not AutoFarmCore.GetState().npcGroupEnabled
                AutoFarmCore.SetNPCGroup(new)
                return new
            end)

        createCycleRow("Gather Radius",
            {"All Map (0)", "50", "100", "200", "500"},
            1,
            function(val)
                local n = val == "All Map (0)" and 0 or tonumber(val) or 0
                AutoFarmCore.SetGatherRadius(n)
                Config.SetSetting("GatherRadius", n)
            end)

        createMobileStepper("Spread (studs)",
            Config.Settings.SpreadRadius, 0, 20, 1, "%g",
            function(val)
                AutoFarmCore.SetSpreadRadius(val)
                Config.SetSetting("SpreadRadius", val)
            end)
    end)
end

return MobileUI
