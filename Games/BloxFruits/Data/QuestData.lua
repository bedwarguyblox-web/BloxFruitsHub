--[[
    Data/QuestData.lua
    Comprehensive quest data for level-based auto farming.
    Maps player level → quest NPC, target enemy, location, sea, and area.
    
    IMPORTANT: No boss enemies are included. Boss farming will be a separate feature.
    
    Each entry:
        Level    = minimum player level for this quest
        QuestNPC = name of the quest-giving NPC in workspace
        Target   = name of the enemy Model to kill
        Location = CFrame near the quest NPC / enemy spawn area
        Sea      = which sea this quest belongs to (1, 2, or 3)
        Area     = human-readable area name
--]]

local QuestData = {}

-- ── Sea 1 Quests (Level 1–700) ────────────────────────────────────────────────
-- Ordered by level requirement ascending. No bosses.
QuestData.Sea1 = {
    {
        Level = 1, QuestNPC = "BanditQuest1", Target = "Bandit",
        Location = CFrame.new(1095, 16, 1420), Sea = 1, Area = "Starter Island",
    },
    {
        Level = 10, QuestNPC = "MonkeyQuest1", Target = "Monkey",
        Location = CFrame.new(-1612, 37, 149), Sea = 1, Area = "Jungle",
    },
    {
        Level = 25, QuestNPC = "GorillaQuest1", Target = "Gorilla",
        Location = CFrame.new(-1612, 37, 149), Sea = 1, Area = "Jungle",
    },
    {
        Level = 30, QuestNPC = "PirateQuest1", Target = "Pirate",
        Location = CFrame.new(-1140, 4, 3828), Sea = 1, Area = "Pirate Village",
    },
    {
        Level = 60, QuestNPC = "BruteQuest1", Target = "Brute",
        Location = CFrame.new(-1140, 4, 3828), Sea = 1, Area = "Pirate Village",
    },
    {
        Level = 75, QuestNPC = "DesertBanditQuest1", Target = "Desert Bandit",
        Location = CFrame.new(1094, 6, 4192), Sea = 1, Area = "Desert",
    },
    {
        Level = 90, QuestNPC = "DesertOfficerQuest1", Target = "Desert Officer",
        Location = CFrame.new(1094, 6, 4192), Sea = 1, Area = "Desert",
    },
    {
        Level = 100, QuestNPC = "SnowBanditQuest1", Target = "Snow Bandit",
        Location = CFrame.new(1185, 27, -1325), Sea = 1, Area = "Frozen Village",
    },
    {
        Level = 110, QuestNPC = "SnowmanQuest1", Target = "Snowman",
        Location = CFrame.new(1185, 27, -1325), Sea = 1, Area = "Frozen Village",
    },
    {
        Level = 120, QuestNPC = "ChiefPettyOfficerQuest1", Target = "Chief Petty Officer",
        Location = CFrame.new(-5020, 20, 4320), Sea = 1, Area = "Marine Fortress",
    },
    {
        Level = 150, QuestNPC = "SkyBanditQuest1", Target = "Sky Bandit",
        Location = CFrame.new(-4840, 717, -2620), Sea = 1, Area = "Skylands",
    },
    {
        Level = 175, QuestNPC = "DarkMasterQuest1", Target = "Dark Master",
        Location = CFrame.new(-4840, 717, -2620), Sea = 1, Area = "Skylands",
    },
    {
        Level = 190, QuestNPC = "PrisonWarriorQuest1", Target = "Toga Warrior",
        Location = CFrame.new(4855, 5, 735), Sea = 1, Area = "Prison",
    },
    {
        Level = 225, QuestNPC = "GladiatorQuest1", Target = "Gladiator",
        Location = CFrame.new(-1430, 7, -2750), Sea = 1, Area = "Colosseum",
    },
    {
        Level = 275, QuestNPC = "MilitarySoldierQuest1", Target = "Military Soldier",
        Location = CFrame.new(-5240, 8, 8535), Sea = 1, Area = "Magma Village",
    },
    {
        Level = 300, QuestNPC = "MilitarySpyQuest1", Target = "Military Spy",
        Location = CFrame.new(-5240, 8, 8535), Sea = 1, Area = "Magma Village",
    },
    {
        Level = 375, QuestNPC = "FishmanWarriorQuest1", Target = "Fishman Warrior",
        Location = CFrame.new(3865, 5, -1925), Sea = 1, Area = "Underwater City",
    },
    {
        Level = 400, QuestNPC = "FishmanCommandoQuest1", Target = "Fishman Commando",
        Location = CFrame.new(3865, 5, -1925), Sea = 1, Area = "Underwater City",
    },
    {
        Level = 450, QuestNPC = "GalleyPirateQuest1", Target = "Galley Pirate",
        Location = CFrame.new(5255, 38, 4050), Sea = 1, Area = "Fountain City",
    },
    {
        Level = 525, QuestNPC = "GalleyCaptainQuest1", Target = "Galley Captain",
        Location = CFrame.new(5255, 38, 4050), Sea = 1, Area = "Fountain City",
    },
    {
        Level = 625, QuestNPC = "MarineQuest1", Target = "Marine Commodore",
        Location = CFrame.new(5255, 38, 4050), Sea = 1, Area = "Fountain City",
    },
}

-- ── Sea 2 Quests (Level 700–1500) ─────────────────────────────────────────────
QuestData.Sea2 = {
    {
        Level = 700, QuestNPC = "RaiderQuest2", Target = "Raider",
        Location = CFrame.new(-430, 73, 295), Sea = 2, Area = "Kingdom of Rose",
    },
    {
        Level = 750, QuestNPC = "MercenaryQuest2", Target = "Mercenary",
        Location = CFrame.new(-430, 73, 295), Sea = 2, Area = "Kingdom of Rose",
    },
    {
        Level = 775, QuestNPC = "SwanPirateQuest2", Target = "Swan Pirate",
        Location = CFrame.new(-430, 73, 295), Sea = 2, Area = "Kingdom of Rose",
    },
    {
        Level = 875, QuestNPC = "ForestPirateQuest2", Target = "Forest Pirate",
        Location = CFrame.new(-2400, 73, -3200), Sea = 2, Area = "Green Zone",
    },
    {
        Level = 925, QuestNPC = "GraveyardZombieQuest2", Target = "Graveyard Zombie",
        Location = CFrame.new(-5500, 8, -700), Sea = 2, Area = "Graveyard",
    },
    {
        Level = 950, QuestNPC = "VampireQuest2", Target = "Vampire",
        Location = CFrame.new(-5500, 8, -700), Sea = 2, Area = "Graveyard",
    },
    {
        Level = 1000, QuestNPC = "SnowLurkerQuest2", Target = "Snow Lurker",
        Location = CFrame.new(600, 400, -5300), Sea = 2, Area = "Snow Mountain",
    },
    {
        Level = 1050, QuestNPC = "ArcticWarriorQuest2", Target = "Arctic Warrior",
        Location = CFrame.new(600, 400, -5300), Sea = 2, Area = "Snow Mountain",
    },
    {
        Level = 1100, QuestNPC = "MagmaWarriorQuest2", Target = "Magma Ninja",
        Location = CFrame.new(-6000, 15, -5000), Sea = 2, Area = "Hot and Cold",
    },
    {
        Level = 1125, QuestNPC = "IceNinjaQuest2", Target = "Ice Ninja",
        Location = CFrame.new(-6000, 15, -5000), Sea = 2, Area = "Hot and Cold",
    },
    {
        Level = 1175, QuestNPC = "CursedPirateQuest2", Target = "Cursed Pirate",
        Location = CFrame.new(920, 125, 3280), Sea = 2, Area = "Cursed Ship",
    },
    {
        Level = 1250, QuestNPC = "DragonCrewWarriorQuest2", Target = "Dragon Crew Warrior",
        Location = CFrame.new(920, 125, 3280), Sea = 2, Area = "Cursed Ship",
    },
    {
        Level = 1350, QuestNPC = "IceAdmiralQuest2", Target = "Ice Admiral",
        Location = CFrame.new(5500, 28, -6200), Sea = 2, Area = "Ice Castle",
    },
    {
        Level = 1425, QuestNPC = "ForgottenPirateQuest2", Target = "Forgotten Pirate",
        Location = CFrame.new(-3050, 235, -10140), Sea = 2, Area = "Forgotten Island",
    },
}

-- ── Sea 3 Quests (Level 1500+) ────────────────────────────────────────────────
QuestData.Sea3 = {
    {
        Level = 1500, QuestNPC = "PortTownPirateQuest3", Target = "Pirate Millionaire",
        Location = CFrame.new(-290, 7, 5340), Sea = 3, Area = "Port Town",
    },
    {
        Level = 1525, QuestNPC = "PortTownPirate2Quest3", Target = "Pistol Billionaire",
        Location = CFrame.new(-290, 7, 5340), Sea = 3, Area = "Port Town",
    },
    {
        Level = 1575, QuestNPC = "HydraPirateQuest3", Target = "Dragon Crew Archer",
        Location = CFrame.new(5750, 610, -2800), Sea = 3, Area = "Hydra Island",
    },
    {
        Level = 1625, QuestNPC = "HydraWarriorQuest3", Target = "Dragon Crew Warrior",
        Location = CFrame.new(5750, 610, -2800), Sea = 3, Area = "Hydra Island",
    },
    {
        Level = 1700, QuestNPC = "GreatTreePirateQuest3", Target = "Marine Commodore",
        Location = CFrame.new(2280, 25, -6740), Sea = 3, Area = "Great Tree",
    },
    {
        Level = 1750, QuestNPC = "GreatTreeSoldierQuest3", Target = "Marine Rear Admiral",
        Location = CFrame.new(2280, 25, -6740), Sea = 3, Area = "Great Tree",
    },
    {
        Level = 1775, QuestNPC = "FloatingTurtleQuest3", Target = "Fishman Raider",
        Location = CFrame.new(-13270, 332, -7970), Sea = 3, Area = "Floating Turtle",
    },
    {
        Level = 1825, QuestNPC = "FloatingTurtle2Quest3", Target = "Fishman Captain",
        Location = CFrame.new(-13270, 332, -7970), Sea = 3, Area = "Floating Turtle",
    },
    {
        Level = 1975, QuestNPC = "HauntedCastleQuest3", Target = "Haunted Pirate",
        Location = CFrame.new(-9500, 142, 5500), Sea = 3, Area = "Haunted Castle",
    },
    {
        Level = 2025, QuestNPC = "HauntedSoldierQuest3", Target = "Haunted Soldier",
        Location = CFrame.new(-9500, 142, 5500), Sea = 3, Area = "Haunted Castle",
    },
    {
        Level = 2075, QuestNPC = "TreatsWarriorQuest3", Target = "Cookie Crafter",
        Location = CFrame.new(-2050, 38, -12100), Sea = 3, Area = "Sea of Treats",
    },
    {
        Level = 2125, QuestNPC = "TreatsSoldierQuest3", Target = "Cake Guard",
        Location = CFrame.new(-2050, 38, -12100), Sea = 3, Area = "Sea of Treats",
    },
    {
        Level = 2450, QuestNPC = "TikiOutpostQuest3", Target = "Jungle Pirate",
        Location = CFrame.new(-16200, 9, 400), Sea = 3, Area = "Tiki Outpost",
    },
    {
        Level = 2475, QuestNPC = "TikiWarriorQuest3", Target = "Jungle Warrior",
        Location = CFrame.new(-16200, 9, 400), Sea = 3, Area = "Tiki Outpost",
    },
}

-- ── Public API ────────────────────────────────────────────────────────────────

--- Returns the full quest list for a given sea
function QuestData.GetQuestsForSea(seaNumber)
    if seaNumber == 1 then return QuestData.Sea1
    elseif seaNumber == 2 then return QuestData.Sea2
    elseif seaNumber == 3 then return QuestData.Sea3
    end
    return QuestData.Sea1
end

--- Returns ALL quests across all seas, sorted by level
function QuestData.GetAllQuests()
    local all = {}
    for _, q in ipairs(QuestData.Sea1) do all[#all + 1] = q end
    for _, q in ipairs(QuestData.Sea2) do all[#all + 1] = q end
    for _, q in ipairs(QuestData.Sea3) do all[#all + 1] = q end
    table.sort(all, function(a, b) return a.Level < b.Level end)
    return all
end

--- Returns the best quest for a given player level within their current sea.
--- Picks the highest-level quest the player qualifies for.
--- If the player is above max quest level for their sea, returns the highest quest.
function QuestData.GetQuestForLevel(playerLevel, seaNumber)
    local quests = QuestData.GetQuestsForSea(seaNumber)
    local best = quests[1] -- fallback to first quest in the sea

    for _, quest in ipairs(quests) do
        if playerLevel >= quest.Level then
            best = quest
        else
            break -- quests are sorted ascending, no need to continue
        end
    end

    return best
end

--- Returns the quest after the current one (for preview / "next quest" display)
function QuestData.GetNextQuest(playerLevel, seaNumber)
    local quests = QuestData.GetQuestsForSea(seaNumber)
    for _, quest in ipairs(quests) do
        if quest.Level > playerLevel then
            return quest
        end
    end
    return nil -- player is at or above max quest level
end

return QuestData
