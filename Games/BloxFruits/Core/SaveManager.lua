--[[
    SaveManager.lua
    Handles saving and loading user configuration to the executor's workspace.
--]]

local HttpService = game:GetService("HttpService")

local SaveManager = {}
SaveManager.Folder = "BloxFruitsHub"
SaveManager.File = "settings.json"

-- Check for executor file functions safely
local hasFileFunctions = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
local hasFolderFunctions = type(makefolder) == "function" and type(isfolder) == "function"

function SaveManager.Init()
    if not hasFileFunctions then
        warn("[ScriptHub] Executor does not support file saving. Settings will not be saved.")
        return
    end

    if hasFolderFunctions and not isfolder(SaveManager.Folder) then
        makefolder(SaveManager.Folder)
    end
end

function SaveManager.Save(settingsTable)
    if not hasFileFunctions then return end
    
    local path = (hasFolderFunctions and (SaveManager.Folder .. "/") or "") .. SaveManager.File
    local success, err = pcall(function()
        local json = HttpService:JSONEncode(settingsTable)
        writefile(path, json)
    end)
    
    if not success then
        warn("[ScriptHub] Failed to save settings:", err)
    end
end

function SaveManager.Load()
    if not hasFileFunctions then return nil end
    
    local path = (hasFolderFunctions and (SaveManager.Folder .. "/") or "") .. SaveManager.File
    if not isfile(path) then return nil end
    
    local success, result = pcall(function()
        local content = readfile(path)
        return HttpService:JSONDecode(content)
    end)
    
    if success and type(result) == "table" then
        return result
    else
        warn("[ScriptHub] Failed to load settings or file is corrupted.")
        return nil
    end
end

return SaveManager
