--[[
    Main.lua
    Entry point for Blox Fruits Script Hub.
    Performs runtime device detection, sea detection, and deferred initialization.
--]]

local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local Config = require(script.Parent.Config)
local SeaDetector = require(script.Parent.Parent.Navigation.SeaDetector)
local Optimization = require(script.Parent.Parent.Performance.Optimization)
local Misc = require(script.Parent.Parent.Features.Misc)

-- Detect device mode at runtime
local function detectDevice()
    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        return "Mobile"
    elseif GuiService:IsTenFootInterface() then
        return "Console"
    else
        return "PC"
    end
end

local function Init()
    if _G.BloxFruitsHubLoaded then return end
    _G.BloxFruitsHubLoaded = true

    -- 1. Initialize SaveManager first to load settings
    Config.InitSaveManager()

    -- 2. Detect Sea & Device
    Config.CurrentSea = SeaDetector.getSea()
    Config.Device = detectDevice()

    print(string.format("[ScriptHub] Initialized for %s in Sea %d", Config.Device, Config.CurrentSea))

    -- 3. Init Modules
    Misc.Init()

    -- 4. Load Unified UI layout
    local Hub = Optimization.lazyRequire(script.Parent.Parent.UI.Hub)
    Hub.Init()
end

-- Defer execution to prevent main thread blocking
Optimization.defer(Init)
