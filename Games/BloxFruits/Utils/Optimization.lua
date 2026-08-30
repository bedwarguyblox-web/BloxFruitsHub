--[[
    Utils/Optimization.lua
    Lightweight utilities for connection management, deferred execution, and caching.
--]]

local Optimization = {}
Optimization.__index = Optimization

local connections = {}
local cachedModules = {}

-- Store RBXScriptConnection for automatic cleanup when switching UI or toggling features
function Optimization.connect(id, signal, callback)
    if connections[id] then
        connections[id]:Disconnect()
        connections[id] = nil
    end
    connections[id] = signal:Connect(callback)
    return connections[id]
end

function Optimization.disconnect(id)
    if connections[id] then
        connections[id]:Disconnect()
        connections[id] = nil
    end
end

function Optimization.clearAllConnections()
    for id, conn in pairs(connections) do
        if conn and conn.Connected then
            conn:Disconnect()
        end
    end
    table.clear(connections)
end

-- Lazy Module Loader: Only requires and initializes a module when requested
function Optimization.lazyRequire(moduleScript, ...)
    if cachedModules[moduleScript] then
        return cachedModules[moduleScript]
    end

    local loadedModule = require(moduleScript)
    if type(loadedModule) == "table" and type(loadedModule.Init) == "function" then
        loadedModule:Init(...)
    end
    cachedModules[moduleScript] = loadedModule
    return loadedModule
end

-- Fast frame throttler / task deferred handler
function Optimization.defer(fn, ...)
    local args = {...}
    task.defer(function()
        fn(unpack(args))
    end)
end

return Optimization
