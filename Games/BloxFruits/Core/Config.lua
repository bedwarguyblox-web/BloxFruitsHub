--[[
    Config.lua
    Shared settings, color themes, device mode, and state management.
--]]

local Config = {
    -- Runtime Info
    Device = "PC", -- "PC" or "Mobile"
    CurrentSea = 1,

    -- Theme Configuration (Dark Gray base, slight transparency)
    Theme = {
        BackgroundColor = Color3.fromRGB(24, 24, 28),
        BackgroundTransparency = 0.15,
        SidebarColor = Color3.fromRGB(18, 18, 22),
        CardColor = Color3.fromRGB(32, 32, 38),
        AccentColor = Color3.fromRGB(90, 140, 255),
        TextColor = Color3.fromRGB(240, 240, 245),
        SubTextColor = Color3.fromRGB(150, 150, 160),
        BorderColor = Color3.fromRGB(45, 45, 52),
        CornerRadius = UDim.new(0, 8),
    },

    -- Feature Settings
    Settings = {
        -- Performance
        FPSBooster = false,
        RemoveFog = false,

        -- Auto Farm (level-based)
        AutoFarmLevel = false, -- master toggle for level-based auto farming

        -- Combat Customization (settings, not farm modes)
        FastAttack     = false,
        AttackSpeed    = 0.12,  -- seconds between attacks (lower = faster)
        AttackRange    = 15,    -- studs
        TargetType     = "NPCs",-- "NPCs" | "Players" | "Both"

        -- NPC Grouping Customization (settings, not farm modes)
        NPCGroup       = false,
        GatherRadius   = 0,     -- 0 = pull ALL, >0 = pull within N studs
        SpreadRadius   = 3,     -- studs spread around player when grouped

        -- Teleportation
        TeleportSpeed  = 350,
    },

    -- Event Signal for Config updates
    OnSettingChanged = Instance.new("BindableEvent")
}

local SaveManager = require(script.Parent.SaveManager)

function Config.InitSaveManager()
    SaveManager.Init()
    local saved = SaveManager.Load()
    if saved then
        for k, v in pairs(saved) do
            if Config.Settings[k] ~= nil then
                Config.Settings[k] = v
            end
        end
    end
end

function Config.SetSetting(key, val)
    if Config.Settings[key] ~= val then
        Config.Settings[key] = val
        Config.OnSettingChanged:Fire(key, val)
        SaveManager.Save(Config.Settings)
    end
end

function Config.GetSetting(key)
    return Config.Settings[key]
end

return Config
