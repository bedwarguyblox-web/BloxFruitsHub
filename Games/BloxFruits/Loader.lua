--[[
    Loader.lua
    Universal loader for Blox Fruits Script Hub.
    Handles repository fetching / local requiring and bootstrapping.
--]]

local BaseURL = "https://raw.githubusercontent.com/bedwarguyblox-web/BloxFruitsHub/main/Games/BloxFruits/"

local function loadModule(path)
    -- If running in local studio / place environment with ModuleScripts
    if script and script.Parent and script.Parent:FindFirstChild(path) then
        return require(script.Parent:FindFirstChild(path))
    end
    
    -- If running via HTTP loadstring in an executor environment
    local url = BaseURL .. path .. ".lua"
    local success, code = pcall(game.HttpGet, game, url)
    if success and code then
        local fn, err = loadstring(code)
        if fn then
            return fn()
        else
            warn("[ScriptHub Loader] Syntax error in " .. path .. ": " .. tostring(err))
        end
    else
        warn("[ScriptHub Loader] Failed to fetch module from " .. url)
    end
end

-- Bootstrap Main script
local mainModule = loadModule("Main")
if type(mainModule) == "function" then
    mainModule()
end
