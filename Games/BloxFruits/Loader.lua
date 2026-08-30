--[[
    Loader.lua
    Universal loader for Blox Fruits Script Hub.
    Handles repository fetching / local requiring and bootstrapping.
--]]

local BaseURL = "https://raw.githubusercontent.com/bedwarguyblox-web/BloxFruitsHub/main/Games/BloxFruits/"

local Cache = {}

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
            -- Inject custom environment to fake script.Parent behavior
            local env = setmetatable({}, { __index = getfenv(fn) })
            
            local function createPathObject(currentPath)
                local obj = {}
                setmetatable(obj, {
                    __index = function(_, key)
                        local newPath = currentPath == "" and key or (currentPath .. "/" .. key)
                        return createPathObject(newPath)
                    end,
                    __tostring = function() return currentPath end
                })
                return obj
            end
            
            env.script = {
                Name = path:match("([^/]+)$") or path,
                Parent = createPathObject("")
            }
            
            env.require = function(target)
                if type(target) == "table" and getmetatable(target) then
                    return loadModule(tostring(target))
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
