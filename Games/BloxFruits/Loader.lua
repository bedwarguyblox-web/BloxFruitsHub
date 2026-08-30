--[[
    Loader.lua
    Universal loader for Blox Fruits Script Hub.
    Handles repository fetching / local requiring and bootstrapping.
    
    Fixes:
      - Stronger _G guard with unique key + cleanup
      - Handles Main returning a function OR a table with Init
      - Better error reporting
--]]

-- ── Prevent double-loading ────────────────────────────────────────────────────
-- Destroy previous instance completely if re-executed
if _G.BloxFruitsHubLoaded then
    -- Stop any running auto farm
    if _G.BloxFruitsAutoFarmCore then
        pcall(function() _G.BloxFruitsAutoFarmCore.Stop() end)
    end

    -- Clean up old UI
    local CoreGui = game:GetService("CoreGui")
    for _, gui in ipairs(CoreGui:GetChildren()) do
        if gui.Name == "WindUI" or gui.Name == "BloxFruitsHub" then
            pcall(function() gui:Destroy() end)
        end
    end

    -- Clear module cache and UI active flag
    _G.BloxFruitsHubCache = nil
    _G.BloxFruitsHubUIActive = nil

    -- Brief delay to let cleanup finish
    task.wait(0.5)
end
_G.BloxFruitsHubLoaded = true

local BaseURL = "https://raw.githubusercontent.com/bedwarguyblox-web/BloxFruitsHub/main/Games/BloxFruits/"

-- Use a global cache so re-execution can clear it
_G.BloxFruitsHubCache = {}
local Cache = _G.BloxFruitsHubCache

local function loadModule(path)
    if Cache[path] then return Cache[path] end

    -- If running in local studio / place environment with ModuleScripts
    if script and script.Parent and script.Parent:FindFirstChild(path) then
        Cache[path] = require(script.Parent:FindFirstChild(path))
        return Cache[path]
    end
    
    -- If running via HTTP loadstring in an executor environment
    local url = BaseURL .. path .. ".lua"
    local success, code = pcall(game.HttpGet, game, url)
    if success and code then
        local fn, err = loadstring(code)
        if fn then
            -- Build a path-aware virtual script object.
            -- 'currentParts' is a table of path segments representing the current location.
            local function createPathObject(currentParts)
                local obj = {}
                setmetatable(obj, {
                    __index = function(_, key)
                        if key == "Parent" then
                            -- Navigate one folder up by removing the last segment
                            local newParts = {}
                            for i = 1, #currentParts - 1 do newParts[i] = currentParts[i] end
                            return createPathObject(newParts)
                        else
                            -- Navigate into a child folder/module
                            local newParts = {}
                            for i = 1, #currentParts do newParts[i] = currentParts[i] end
                            newParts[#newParts + 1] = key
                            return createPathObject(newParts)
                        end
                    end,
                    __tostring = function()
                        return table.concat(currentParts, "/")
                    end
                })
                return obj
            end

            -- The module lives at 'path' e.g. "Core/Main"
            -- Split path into segments so Parent traversal is accurate.
            local pathParts = {}
            for segment in (path .. "/"):gmatch("([^/]+)/") do
                pathParts[#pathParts + 1] = segment
            end

            local env = setmetatable({}, { __index = getfenv(fn) })

            env.script = {
                Name = pathParts[#pathParts] or path,
                -- script itself is the last segment; script.Parent is everything before it
                Parent = createPathObject({ table.unpack(pathParts, 1, #pathParts - 1) })
            }

            env.require = function(target)
                if type(target) == "table" and getmetatable(target) then
                    local resolvedPath = tostring(target)
                    return loadModule(resolvedPath)
                end
                return require(target)
            end

            setfenv(fn, env)
            local result = fn()
            Cache[path] = result
            return result
        else
            warn("[ScriptHub Loader] Syntax error in " .. path .. ": " .. tostring(err))
        end
    else
        warn("[ScriptHub Loader] Failed to fetch module from " .. url)
    end
end

-- ── Bootstrap ─────────────────────────────────────────────────────────────────
local mainModule = loadModule("Core/Main")

if type(mainModule) == "function" then
    -- Main.lua returns an Init function
    local ok, err = pcall(mainModule)
    if not ok then
        warn("[ScriptHub Loader] Init failed: " .. tostring(err))
    end
elseif type(mainModule) == "table" and type(mainModule.Init) == "function" then
    -- Main.lua returns a table with an Init method
    local ok, err = pcall(mainModule.Init)
    if not ok then
        warn("[ScriptHub Loader] Init failed: " .. tostring(err))
    end
else
    warn("[ScriptHub Loader] Main module returned unexpected type: " .. type(mainModule))
end
