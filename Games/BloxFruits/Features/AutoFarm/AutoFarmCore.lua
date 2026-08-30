--[[
    Features/AutoFarm/AutoFarmCore.lua
    Level-based Auto Farm coordinator.

    Core loop:
      1. Read player level
      2. Find the best quest for that level (via QuestData)
      3. Teleport to quest NPC, accept quest
      4. Teleport to enemy area, attack targets until quest complete
      5. Turn in quest → repeat

    Combat enhancements (Fast Attack, NPC Grouping) are optional settings
    that enhance farming when enabled – they are NOT separate farm modes.

    Bosses are excluded from the quest table.
--]]

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local Workspace    = game:GetService("Workspace")

local AttackController = require(script.Parent.AttackController)
local NPCGroup         = require(script.Parent.NPCGroup)
local QuestData        = require(script.Parent.Parent.Parent.Data.QuestData)

local AutoFarmCore = {}
AutoFarmCore.__index = AutoFarmCore

-- ── State event (UI can listen) ───────────────────────────────────────────────
AutoFarmCore.OnStateChanged = Instance.new("BindableEvent")

-- ── Internal State ────────────────────────────────────────────────────────────
local _state = {
    isRunning     = false,
    currentQuest  = nil,   -- reference to QuestData entry
    playerLevel   = 0,
    status        = "Idle", -- "Idle" | "Getting Quest" | "Farming" | "Turning In"

    -- Settings (combat/grouping enhancements)
    fastAttack    = false,
    npcGroup      = false,
    attackSpeed   = 0.12,
    attackRange   = 15,
    targetType    = "NPCs",
    gatherRadius  = 0,
    spreadRadius  = 3,
}

local _farmThread = nil  -- coroutine reference for the main farm loop

-- ── Helpers ───────────────────────────────────────────────────────────────────

local function fireAndForget(key, val)
    _state[key] = val
    AutoFarmCore.OnStateChanged:Fire(key, val)
end

local function getPlayer()
    return Players.LocalPlayer
end

local function getCharacter()
    local p = getPlayer()
    return p and p.Character
end

local function getHRP()
    local char = getCharacter()
    return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart"))
end

local function isAlive()
    local char = getCharacter()
    if not char then return false end
    local h = char:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

--- Read the player's current level from the game's data hierarchy.
--- Blox Fruits stores level in multiple possible paths.
local function getPlayerLevel()
    local p = getPlayer()
    if not p then return 1 end

    -- Try common Blox Fruits level paths
    local data = p:FindFirstChild("Data")
    if data then
        local level = data:FindFirstChild("Level")
        if level and level:IsA("IntValue") or (level and level:IsA("NumberValue")) then
            return level.Value
        end
    end

    -- Fallback: check leaderstats
    local leaderstats = p:FindFirstChild("leaderstats")
    if leaderstats then
        local level = leaderstats:FindFirstChild("Level")
        if level then return level.Value end
    end

    -- Fallback: check stats folder
    local stats = p:FindFirstChild("Stats")
    if stats then
        local level = stats:FindFirstChild("Level")
        if level then return level.Value end
    end

    return 1
end

--- Dynamic resolver for the enemies container in workspace
local function getEnemiesContainer()
    return Workspace:FindFirstChild("Enemies")
        or Workspace:FindFirstChild("NPCs")
        or Workspace:FindFirstChild("Characters")
end

--- Find the nearest alive enemy matching the target name
local function findNearestTarget(targetName, playerPos)
    local container = getEnemiesContainer()
    if not container then return nil end

    local nearest = nil
    local nearestDistSq = math.huge

    for _, obj in ipairs(container:GetChildren()) do
        if obj:IsA("Model") and string.find(obj.Name, targetName, 1, true) then
            local h = obj:FindFirstChildOfClass("Humanoid")
            local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
            if h and h.Health > 0 and root then
                local distSq = (root.Position - playerPos).Magnitude ^ 2
                if distSq < nearestDistSq then
                    nearestDistSq = distSq
                    nearest = root
                end
            end
        end
    end

    return nearest
end

--- Check if any enemies matching the target are alive near the area
local function hasAliveTargets(targetName)
    local container = getEnemiesContainer()
    if not container then return false end

    for _, obj in ipairs(container:GetChildren()) do
        if obj:IsA("Model") and string.find(obj.Name, targetName, 1, true) then
            local h = obj:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 then
                return true
            end
        end
    end
    return false
end

--- Try to interact with a quest NPC (accept or turn in quest).
--- Scans for ProximityPrompts and common RemoteEvents.
local function interactWithQuestNPC(questNPCName)
    -- Search workspace for NPC with matching name
    local container = getEnemiesContainer()
    local searchRoots = {Workspace}
    if container then table.insert(searchRoots, container) end

    -- Also search common NPC containers
    local npcs = Workspace:FindFirstChild("NPCs")
    if npcs then table.insert(searchRoots, npcs) end
    local questGivers = Workspace:FindFirstChild("QuestGivers")
    if questGivers then table.insert(searchRoots, questGivers) end

    for _, root in ipairs(searchRoots) do
        for _, child in ipairs(root:GetDescendants()) do
            if child.Name == questNPCName or string.find(child.Name, questNPCName, 1, true) then
                -- Try ProximityPrompt
                local prompt = child:FindFirstChildOfClass("ProximityPrompt")
                    or child:FindFirstDescendantOfClass("ProximityPrompt")
                if prompt then
                    fireClickDetector(prompt)
                    return true
                end

                -- Try ClickDetector
                local click = child:FindFirstChildOfClass("ClickDetector")
                if click then
                    fireclickdetector(click)
                    return true
                end
            end
        end
    end

    -- Fallback: Try to fire common Blox Fruits quest remotes
    local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
    if remotes then
        local commF = remotes:FindFirstChild("CommF_")
        if commF and commF:IsA("RemoteFunction") then
            pcall(function()
                commF:InvokeServer("StartQuest", questNPCName, 1)
            end)
            return true
        end
    end

    return false
end

--- Teleport player to a CFrame position (instant)
local function teleportTo(targetCFrame)
    local hrp = getHRP()
    if hrp then
        hrp.CFrame = targetCFrame + Vector3.new(0, 5, 0) -- slight Y offset to avoid clipping
        return true
    end
    return false
end

--- Attack the nearest target matching the quest enemy
local function attackTarget(targetRoot)
    local hrp = getHRP()
    if not hrp or not targetRoot or not targetRoot.Parent then return end

    -- Move above target
    hrp.CFrame = targetRoot.CFrame * CFrame.new(0, 7, 0)
    hrp.CFrame = CFrame.lookAt(hrp.Position, targetRoot.Position)

    -- Try tool remote
    local char = getCharacter()
    if char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            local remote = tool:FindFirstChild("RemoteEvent")
                or tool:FindFirstChild("RE")
                or tool:FindFirstChild("Event")
            if remote and remote:IsA("RemoteEvent") then
                pcall(function()
                    remote:FireServer("M1", targetRoot.Parent)
                end)
            end
        end
    end

    -- Simulate click as fallback
    local vInput = game:FindService("VirtualInputManager")
    if vInput then
        pcall(function()
            vInput:SendMouseButtonEvent(0, 0, 0, true,  game, 1)
            task.delay(0.02, function()
                vInput:SendMouseButtonEvent(0, 0, 0, false, game, 1)
            end)
        end)
    end
end

-- ── Enhancement Sync ──────────────────────────────────────────────────────────

local function syncAttackController()
    AttackController.Configure({
        speed      = _state.attackSpeed,
        range      = _state.attackRange,
        targetType = _state.targetType,
    })
end

local function syncNPCGroup()
    NPCGroup.Configure({
        gatherRadius = _state.gatherRadius,
        spreadRadius = _state.spreadRadius,
    })
end

local function startEnhancements()
    if _state.fastAttack then
        syncAttackController()
        AttackController.Start()
    end
    if _state.npcGroup then
        syncNPCGroup()
        NPCGroup.Start()
    end
end

local function stopEnhancements()
    AttackController.Stop()
    NPCGroup.Stop()
end

-- ── Main Farm Loop ────────────────────────────────────────────────────────────

local function farmLoop(seaNumber)
    while _state.isRunning do
        -- Ensure player is alive
        if not isAlive() then
            fireAndForget("status", "Waiting to respawn...")
            repeat task.wait(1) until isAlive() or not _state.isRunning
            if not _state.isRunning then break end
            task.wait(2) -- buffer after respawn
        end

        -- 1. Get current level and find best quest
        local level = getPlayerLevel()
        fireAndForget("playerLevel", level)

        local quest = QuestData.GetQuestForLevel(level, seaNumber)
        if not quest then
            fireAndForget("status", "No quest found for level " .. tostring(level))
            task.wait(3)
            continue
        end

        _state.currentQuest = quest
        AutoFarmCore.OnStateChanged:Fire("currentQuest", quest)

        -- 2. Teleport to quest NPC and accept quest
        fireAndForget("status", "Getting quest: " .. quest.Target .. " (" .. quest.Area .. ")")
        teleportTo(quest.Location)
        task.wait(1)

        -- Try to accept quest
        interactWithQuestNPC(quest.QuestNPC)
        task.wait(0.5)

        -- 3. Start combat enhancements
        startEnhancements()

        -- 4. Farm targets until quest is done or we need to re-accept
        fireAndForget("status", "Farming: " .. quest.Target .. " (Lv " .. quest.Level .. ")")
        local farmTimer = 0
        local maxFarmTime = 120 -- seconds before re-checking quest status

        while _state.isRunning and farmTimer < maxFarmTime do
            if not isAlive() then break end

            local hrp = getHRP()
            if not hrp then break end

            -- Check if level changed (level up → switch quest)
            local newLevel = getPlayerLevel()
            if newLevel > level then
                local newQuest = QuestData.GetQuestForLevel(newLevel, seaNumber)
                if newQuest and newQuest.Level > quest.Level then
                    -- Level up! Switch to better quest
                    fireAndForget("playerLevel", newLevel)
                    break -- exit inner loop to re-pick quest
                end
            end

            -- Find and attack nearest target
            local target = findNearestTarget(quest.Target, hrp.Position)
            if target then
                -- If not using AttackController (fast attack off), do manual attack
                if not _state.fastAttack then
                    attackTarget(target)
                end
                farmTimer = 0 -- reset timer while we have targets
            else
                -- No targets found – either quest complete or enemies respawning
                if not hasAliveTargets(quest.Target) then
                    -- Wait for respawn
                    task.wait(2)
                    farmTimer = farmTimer + 2

                    -- After 10s of no targets, try turning in quest
                    if farmTimer > 10 then
                        fireAndForget("status", "Turning in quest...")
                        teleportTo(quest.Location)
                        task.wait(1)
                        interactWithQuestNPC(quest.QuestNPC)
                        task.wait(0.5)
                        break -- re-start cycle
                    end
                end
            end

            task.wait(_state.fastAttack and _state.attackSpeed or 0.2)
            farmTimer = farmTimer + (_state.fastAttack and _state.attackSpeed or 0.2)
        end

        -- 5. Stop enhancements between quest cycles
        stopEnhancements()

        -- Brief pause before next cycle
        task.wait(0.5)
    end

    -- Cleanup on stop
    stopEnhancements()
    fireAndForget("status", "Idle")
    _state.currentQuest = nil
    AutoFarmCore.OnStateChanged:Fire("currentQuest", nil)
end

-- ── Public API ────────────────────────────────────────────────────────────────

function AutoFarmCore.GetState()
    return _state
end

--- Start level-based auto farming
function AutoFarmCore.Start(seaNumber)
    if _state.isRunning then return end
    fireAndForget("isRunning", true)

    _farmThread = task.spawn(function()
        local ok, err = pcall(farmLoop, seaNumber)
        if not ok then
            warn("[AutoFarm] Error in farm loop: " .. tostring(err))
            fireAndForget("status", "Error: " .. tostring(err))
            fireAndForget("isRunning", false)
        end
    end)
end

--- Stop auto farming
function AutoFarmCore.Stop()
    fireAndForget("isRunning", false)
    stopEnhancements()
    if _farmThread then
        pcall(task.cancel, _farmThread)
        _farmThread = nil
    end
    fireAndForget("status", "Idle")
    _state.currentQuest = nil
end

--- Toggle auto farm on/off
function AutoFarmCore.Toggle(enabled, seaNumber)
    if enabled then
        AutoFarmCore.Start(seaNumber or 1)
    else
        AutoFarmCore.Stop()
    end
end

-- ── Settings API (for UI callbacks) ───────────────────────────────────────────

function AutoFarmCore.SetFastAttack(enabled)
    fireAndForget("fastAttack", enabled)
    if _state.isRunning then
        if enabled then
            syncAttackController()
            AttackController.Start()
        else
            AttackController.Stop()
        end
    end
end

function AutoFarmCore.SetNPCGroup(enabled)
    fireAndForget("npcGroup", enabled)
    if _state.isRunning then
        if enabled then
            syncNPCGroup()
            NPCGroup.Start()
        else
            NPCGroup.Stop()
        end
    end
end

function AutoFarmCore.SetAttackSpeed(speed)
    _state.attackSpeed = math.max(0.05, speed)
    if AttackController.IsActive() then syncAttackController() end
end

function AutoFarmCore.SetAttackRange(range)
    _state.attackRange = math.max(1, range)
    if AttackController.IsActive() then syncAttackController() end
end

function AutoFarmCore.SetTargetType(targetType)
    _state.targetType = targetType
    if AttackController.IsActive() then syncAttackController() end
end

function AutoFarmCore.SetGatherRadius(radius)
    _state.gatherRadius = radius
    if NPCGroup.IsActive() then syncNPCGroup() end
end

function AutoFarmCore.SetSpreadRadius(radius)
    _state.spreadRadius = radius
    if NPCGroup.IsActive() then syncNPCGroup() end
end

--- Get what quest would be selected for a given level + sea (for UI preview)
function AutoFarmCore.PreviewQuest(playerLevel, seaNumber)
    return QuestData.GetQuestForLevel(playerLevel, seaNumber)
end

return AutoFarmCore
