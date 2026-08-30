--[[
    Modules/AutoFarm/AutoFarmCore.lua
    Master coordinator for the Auto Farm system.
    Wires together AttackController and NPCGroup, exposes a single API,
    and fires a BindableEvent when any state changes so the UI can react.
--]]

local AttackController = require(script.Parent.AttackController)
local NPCGroup         = require(script.Parent.NPCGroup)

local AutoFarmCore = {}
AutoFarmCore.__index = AutoFarmCore

-- ── State event (UI can listen) ───────────────────────────────────────────────
AutoFarmCore.OnStateChanged = Instance.new("BindableEvent")

-- ── Unified settings (mirrors sub-module settings) ────────────────────────────
local _state = {
    autoFarmEnabled  = false,
    npcGroupEnabled  = false,
    fastAttackEnabled = false,

    -- AttackController settings
    attackSpeed      = 0.12,
    attackRange      = 15,
    targetType       = "NPCs",  -- "NPCs" | "Players" | "Both"

    -- NPCGroup settings
    gatherRadius     = 0,
    spreadRadius     = 3,
}

-- ── Helpers ───────────────────────────────────────────────────────────────────
local function applyAndFire(key, val)
    _state[key] = val
    AutoFarmCore.OnStateChanged:Fire(key, val)
end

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

local function updateSubModules()
    -- AttackController
    if _state.autoFarmEnabled and _state.fastAttackEnabled then
        syncAttackController()
        AttackController.Start()
    else
        AttackController.Stop()
    end

    -- NPC Grouping
    if _state.autoFarmEnabled and _state.npcGroupEnabled then
        syncNPCGroup()
        NPCGroup.Start()
    else
        NPCGroup.Stop()
    end
end

-- ── Public API ────────────────────────────────────────────────────────────────

function AutoFarmCore.GetState()
    return _state
end

-- Master toggle
function AutoFarmCore.SetAutoFarm(enabled)
    applyAndFire("autoFarmEnabled", enabled)
    updateSubModules()
end

-- Sub-feature toggles
function AutoFarmCore.SetNPCGroup(enabled)
    applyAndFire("npcGroupEnabled", enabled)
    updateSubModules()
end

function AutoFarmCore.SetFastAttack(enabled)
    applyAndFire("fastAttackEnabled", enabled)
    updateSubModules()
end

-- Attack settings
function AutoFarmCore.SetAttackSpeed(speed)
    applyAndFire("attackSpeed", speed)
    if AttackController.IsActive() then
        syncAttackController()
    end
end

function AutoFarmCore.SetAttackRange(range)
    applyAndFire("attackRange", range)
    if AttackController.IsActive() then
        syncAttackController()
    end
end

function AutoFarmCore.SetTargetType(targetType)
    applyAndFire("targetType", targetType)
    if AttackController.IsActive() then
        syncAttackController()
    end
end

-- NPC Group settings
function AutoFarmCore.SetGatherRadius(radius)
    applyAndFire("gatherRadius", radius)
    if NPCGroup.IsActive() then
        syncNPCGroup()
    end
end

function AutoFarmCore.SetSpreadRadius(radius)
    applyAndFire("spreadRadius", radius)
    if NPCGroup.IsActive() then
        syncNPCGroup()
    end
end

-- Stop everything cleanly
function AutoFarmCore.StopAll()
    AttackController.Stop()
    NPCGroup.Stop()
    _state.autoFarmEnabled   = false
    _state.npcGroupEnabled   = false
    _state.fastAttackEnabled = false
    AutoFarmCore.OnStateChanged:Fire("all_stopped", true)
end

return AutoFarmCore
