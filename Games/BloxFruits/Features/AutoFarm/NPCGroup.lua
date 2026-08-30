--[[
    Modules/AutoFarm/NPCGroup.lua
    NPC Grouping: teleports all nearby (or all workspace) NPCs to the player.
    Optimised:
      - Caches NPC list, refreshes on interval rather than every frame.
      - Batches CFrame sets in one Heartbeat tick.
      - Spread offset so NPCs don't all stack exactly on player (reduces physics lag).
      - Excludes players and already-dead humanoids.
--]]

local RunService = game:GetService("RunService")
local Players    = game:GetService("Players")
local Workspace  = game:GetService("Workspace")

local NPCGroup = {}
NPCGroup.__index = NPCGroup

-- ── Settings ──────────────────────────────────────────────────────────────────
local DEFAULT_GATHER_RADIUS   = 0      -- 0 = pull ALL NPCs on the map
local DEFAULT_SPREAD_RADIUS   = 3      -- studs spread around the player
local DEFAULT_REFRESH_INTERVAL = 2.5   -- seconds between NPC list refreshes
local DEFAULT_PULL_INTERVAL    = 0.1   -- seconds between pull ticks

-- ── State ─────────────────────────────────────────────────────────────────────
local _active         = false
local _heartbeatConn  = nil
local _cachedNPCs     = {}
local _refreshTimer   = 0
local _pullTimer      = 0

local _settings = {
    gatherRadius    = DEFAULT_GATHER_RADIUS,
    spreadRadius    = DEFAULT_SPREAD_RADIUS,
    refreshInterval = DEFAULT_REFRESH_INTERVAL,
    pullInterval    = DEFAULT_PULL_INTERVAL,
}

-- ── Helpers ───────────────────────────────────────────────────────────────────
local function getLocalRoot()
    local lp = Players.LocalPlayer
    local char = lp and lp.Character
    return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart"))
end

local function spreadOffset(index, total, radius)
    -- Distribute NPCs in a circle around the player
    if total <= 1 then return Vector3.new(0, 0, 0) end
    local angle = (2 * math.pi / total) * index
    return Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
end

-- Dynamic resolver for the enemies container
local function getEnemiesContainer()
    return Workspace:FindFirstChild("Enemies") or Workspace:FindFirstChild("NPCs") or Workspace:FindFirstChild("Characters")
end

-- Rebuild the cached NPC list and precalculate their spread offsets
local function refreshNPCCache(playerPos, gatherRadius, spreadRadius)
    local list = {}
    
    local container = getEnemiesContainer()
    local children = container and container:GetChildren() or {}
    
    for _, obj in ipairs(children) do
        -- O(1) C-side lookup for player characters
        if obj:IsA("Model") and not Players:GetPlayerFromCharacter(obj) then
            local h    = obj:FindFirstChildOfClass("Humanoid")
            local root = obj:FindFirstChild("HumanoidRootPart")
            if h and h.Health > 0 and root then
                if gatherRadius == 0 or (root.Position - playerPos).Magnitude <= gatherRadius then
                    list[#list + 1] = root
                end
            end
        end
    end
    
    -- Precalculate offset vectors to eliminate trig math in the hot loop
    local cache = {}
    local total = #list
    for i, root in ipairs(list) do
        cache[#cache + 1] = {
            root = root,
            offset = spreadOffset(i, total, spreadRadius)
        }
    end
    
    return cache
end

-- ── Public API ────────────────────────────────────────────────────────────────

function NPCGroup.Configure(opts)
    if opts.gatherRadius    ~= nil then _settings.gatherRadius    = opts.gatherRadius    end
    if opts.spreadRadius    ~= nil then _settings.spreadRadius    = opts.spreadRadius    end
    if opts.refreshInterval ~= nil then _settings.refreshInterval = opts.refreshInterval end
    if opts.pullInterval    ~= nil then _settings.pullInterval    = opts.pullInterval    end
end

function NPCGroup.GetSettings()
    return {
        gatherRadius    = _settings.gatherRadius,
        spreadRadius    = _settings.spreadRadius,
        refreshInterval = _settings.refreshInterval,
        pullInterval    = _settings.pullInterval,
    }
end

function NPCGroup.Start()
    if _active then return end
    _active        = true
    _refreshTimer  = _settings.refreshInterval  -- force immediate refresh
    _pullTimer     = 0

    _heartbeatConn = RunService.Heartbeat:Connect(function(dt)
        if not _active then return end

        local root = getLocalRoot()
        if not root then return end

        local playerPos = root.Position

        -- Refresh NPC cache periodically
        _refreshTimer = _refreshTimer + dt
        if _refreshTimer >= _settings.refreshInterval then
            _refreshTimer  = 0
            _cachedNPCs    = refreshNPCCache(playerPos, _settings.gatherRadius, _settings.spreadRadius)
        end

        -- Pull NPCs on pull interval
        _pullTimer = _pullTimer + dt
        if _pullTimer < _settings.pullInterval then return end
        _pullTimer = 0

        for _, npcData in ipairs(_cachedNPCs) do
            local npcRoot = npcData.root
            if npcRoot and npcRoot.Parent then
                npcRoot.CFrame = CFrame.new(playerPos + npcData.offset)
            end
        end
    end)
end

function NPCGroup.Stop()
    _active = false
    _cachedNPCs = {}
    if _heartbeatConn then
        _heartbeatConn:Disconnect()
        _heartbeatConn = nil
    end
end

function NPCGroup.IsActive()
    return _active
end

return NPCGroup
