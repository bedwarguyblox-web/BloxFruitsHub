--[[
    Main.lua
    Entry point for Blox Fruits Script Hub.
    Performs runtime device detection, sea detection, and deferred initialization.
    
    Fixes:
      - Returns Init function so Loader can call it correctly
      - Misc.Init() runs BEFORE Hub.Init() so FPS Booster state is applied
      - Hub.Init() wrapped in pcall for resilience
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
    -- 1. Initialize SaveManager first to load saved settings
    Config.InitSaveManager()

    -- 2. Detect Sea & Device
    Config.CurrentSea = SeaDetector.getSea()
    Config.Device = detectDevice()

    print(string.format("[ScriptHub] Initialized for %s in Sea %d", Config.Device, Config.CurrentSea))

    -- 3. Init Misc module FIRST (connects FPS Booster / RemoveFog listeners
    --    and applies any saved state BEFORE the UI loads)
    Misc.Init()

    -- 4. Load and init Hub UI (wrapped in pcall for resilience)
    local hubOk, hubErr = pcall(function()
        local Hub = require(script.Parent.Parent.UI.Hub)
        Hub.Init()
    end)

    if not hubOk then
        warn("[ScriptHub] Hub UI failed to load: " .. tostring(hubErr))
    end
end

-- Return the Init function for the Loader to call
return Init
