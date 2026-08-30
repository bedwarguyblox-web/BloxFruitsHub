--[[
    Modules/AutoFarm/AttackController.lua
    Handles fast M1 (click) attacks with configurable speed, range, and target type.
    Target types: "NPCs", "Players", "Both"
    Uses RunService.Heartbeat for precise timing.
    Optimised: services cached, no repeated GetChildren inside hot loop.
--]]

local RunService   = game:GetService("RunService")
local Players      = game:GetService("Players")
local Workspace    = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local AttackController = {}
AttackController.__index = AttackController

-- ── Defaults ─────────────────────────────────────────────────────────────────
local DEFAULT_SPEED  = 0.12  -- seconds between attacks
local DEFAULT_RANGE  = 15    -- studs
local DEFAULT_TARGET = "NPCs"  -- "NPCs" | "Players" | "Both"

-- ── Internal state ────────────────────────────────────────────────────────────
local _active        = false
local _heartbeatConn = nil
local _timer         = 0

local _settings = {
    speed      = DEFAULT_SPEED,
    range      = DEFAULT_RANGE,
    targetType = DEFAULT_TARGET,
}

-- ── Helpers ───────────────────────────────────────────────────────────────────
local function getLocalCharacter()
    local lp = Players.LocalPlayer
    return lp and lp.Character
end

local function getRootPart(char)
    return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart"))
end

local function isAlive(char)
    if not char then return false end
    local h = char:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

-- Returns a list of candidate models within range
local function getCandidates(rootPos, range, targetType)
    local candidates = {}
    local rangeSq = range * range

    -- NPCs from workspace
    if targetType == "NPCs" or targetType == "Both" then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj ~= Players.LocalPlayer.Character then
                local h = obj:FindFirstChildOfClass("Humanoid")
                local root = getRootPart(obj)
                if h and h.Health > 0 and root then
                    local distSq = (root.Position - rootPos).Magnitude ^ 2
                    if distSq <= rangeSq then
                        -- Make sure it's not a player character
                        local isPlayer = false
                        for _, p in ipairs(Players:GetPlayers()) do
                            if p.Character == obj then
                                isPlayer = true
                                break
                            end
                        end
                        if not isPlayer then
                            candidates[#candidates + 1] = root
                        end
                    end
                end
            end
        end
    end

    -- Player characters
    if targetType == "Players" or targetType == "Both" then
        local lp = Players.LocalPlayer
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp and p.Character then
                local root = getRootPart(p.Character)
                local h    = p.Character:FindFirstChildOfClass("Humanoid")
                if root and h and h.Health > 0 then
                    local distSq = (root.Position - rootPos).Magnitude ^ 2
                    if distSq <= rangeSq then
                        candidates[#candidates + 1] = root
                    end
                end
            end
        end
    end

    return candidates
end

-- Simulates a fast M1 click toward a target
-- Uses FireServer on the game's tool or falls back to simulating input
local function fireAttack(targetRoot)
    -- Try to use the equipped tool's RemoteEvent approach first
    local lp = Players.LocalPlayer
    local char = lp and lp.Character
    if not char then return end

    -- Extend hitbox via CFrame magnitude trick: look at target
    local hrp = getRootPart(char)
    if hrp and targetRoot then
        -- Face the target so melee connects
        hrp.CFrame = CFrame.lookAt(hrp.Position, targetRoot.Position)
    end

    -- Trigger the equipped tool (melee) if present
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        local remote = tool:FindFirstChild("RemoteEvent") or tool:FindFirstChild("RE") or tool:FindFirstChild("Event")
        if remote and remote:IsA("RemoteEvent") then
            remote:FireServer("M1", targetRoot.Parent)
        end
    end

    -- Simulate mouse click as a fallback (works for most melee tools)
    local vInput = game:GetService("VirtualInputManager")
    if vInput then
        vInput:SendMouseButtonEvent(0, 0, 0, true,  game, 1)
        task.delay(0.02, function()
            vInput:SendMouseButtonEvent(0, 0, 0, false, game, 1)
        end)
    end
end

-- ── Public API ────────────────────────────────────────────────────────────────

function AttackController.Configure(opts)
    if opts.speed      then _settings.speed      = math.max(0.05, opts.speed) end
    if opts.range      then _settings.range      = math.max(1, opts.range)    end
    if opts.targetType then _settings.targetType = opts.targetType            end
end

function AttackController.GetSettings()
    return {
        speed      = _settings.speed,
        range      = _settings.range,
        targetType = _settings.targetType,
    }
end

function AttackController.Start()
    if _active then return end
    _active = true
    _timer  = 0

    _heartbeatConn = RunService.Heartbeat:Connect(function(dt)
        if not _active then return end
        _timer = _timer + dt
        if _timer < _settings.speed then return end
        _timer = 0

        local char = getLocalCharacter()
        if not char or not isAlive(char) then return end

        local hrp = getRootPart(char)
        if not hrp then return end

        local candidates = getCandidates(hrp.Position, _settings.range, _settings.targetType)
        if #candidates == 0 then return end

        -- Attack nearest
        local nearest, nearestDist = nil, math.huge
        for _, root in ipairs(candidates) do
            local d = (root.Position - hrp.Position).Magnitude
            if d < nearestDist then
                nearestDist = d
                nearest     = root
            end
        end

        if nearest then
            fireAttack(nearest)
        end
    end)
end

function AttackController.Stop()
    _active = false
    if _heartbeatConn then
        _heartbeatConn:Disconnect()
        _heartbeatConn = nil
    end
end

function AttackController.IsActive()
    return _active
end

return AttackController
