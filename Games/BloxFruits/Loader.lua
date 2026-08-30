--[[
    Loader.lua
    Universal loader for Blox Fruits Script Hub.
    Handles repository fetching / local requiring and bootstrapping.
    Uses _G guard to prevent duplicate UI instances on re-execution.
--]]

-- Prevent double-loading: destroy previous instance if re-executed
if _G.BloxFruitsHubLoaded then
    -- Clean up old WindUI window if it exists
    local CoreGui = game:GetService("CoreGui")
    for _, gui in ipairs(CoreGui:GetChildren()) do
        if gui.Name == "WindUI" or gui.Name == "BloxFruitsHub" then
            gui:Destroy()
        end
    end
    -- Clear the old module cache so fresh code loads
    _G.BloxFruitsHubCache = nil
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

-- Bootstrap Main script
local mainModule = loadModule("Core/Main")
if type(mainModule) == "function" then
    mainModule()
end
