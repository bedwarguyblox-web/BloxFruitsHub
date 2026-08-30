--[[
    Modules/Waypoints.lua
    Data mapping of island waypoints per Sea for TPHandler.
--]]

local Waypoints = {}

Waypoints[1] = { -- First Sea Islands
    {Name = "Starter Island (Pirates)", CFrame = CFrame.new(1095, 16, 1420)},
    {Name = "Jungle", CFrame = CFrame.new(-1612, 37, 149)},
    {Name = "Pirate Village", CFrame = CFrame.new(-1140, 4, 3828)},
    {Name = "Desert", CFrame = CFrame.new(1094, 6, 4192)},
    {Name = "Middle Town", CFrame = CFrame.new(-650, 7, 1435)},
    {Name = "Frozen Village", CFrame = CFrame.new(1185, 27, -1325)},
    {Name = "Marine Fortress", CFrame = CFrame.new(-5020, 20, 4320)},
    {Name = "Skylands", CFrame = CFrame.new(-4840, 717, -2620)},
    {Name = "Prison", CFrame = CFrame.new(4855, 5, 735)},
    {Name = "Colosseum", CFrame = CFrame.new(-1430, 7, -2750)},
    {Name = "Magma Village", CFrame = CFrame.new(-5240, 8, 8535)},
    {Name = "Underwater City", CFrame = CFrame.new(3865, 5, -1925)},
    {Name = "Fountain City", CFrame = CFrame.new(5255, 38, 4050)},
}

Waypoints[2] = { -- Second Sea Islands
    {Name = "Cafe (Safe Zone)", CFrame = CFrame.new(-380, 73, 295)},
    {Name = "Kingdom of Rose", CFrame = CFrame.new(-430, 73, 295)},
    {Name = "Green Zone", CFrame = CFrame.new(-2400, 73, -3200)},
    {Name = "Graveyard", CFrame = CFrame.new(-5500, 8, -700)},
    {Name = "Snow Mountain", CFrame = CFrame.new(600, 400, -5300)},
    {Name = "Hot and Cold", CFrame = CFrame.new(-6000, 15, -5000)},
    {Name = "Cursed Ship", CFrame = CFrame.new(920, 125, 3280)},
    {Name = "Ice Castle", CFrame = CFrame.new(5500, 28, -6200)},
    {Name = "Forgotten Island", CFrame = CFrame.new(-3050, 235, -10140)},
}

Waypoints[3] = { -- Third Sea Islands
    {Name = "Mansion (Safe Zone)", CFrame = CFrame.new(-12465, 375, -7565)},
    {Name = "Port Town", CFrame = CFrame.new(-290, 7, 5340)},
    {Name = "Great Tree", CFrame = CFrame.new(2280, 25, -6740)},
    {Name = "Castle On The Sea", CFrame = CFrame.new(-5020, 314, -3000)},
    {Name = "Hydra Island", CFrame = CFrame.new(5750, 610, -2800)},
    {Name = "Floating Turtle", CFrame = CFrame.new(-13270, 332, -7970)},
    {Name = "Haunted Castle", CFrame = CFrame.new(-9500, 142, 5500)},
    {Name = "Sea of Treats", CFrame = CFrame.new(-2050, 38, -12100)},
    {Name = "Tiki Outpost", CFrame = CFrame.new(-16200, 9, 400)},
}

function Waypoints.GetWaypointsForSea(seaNumber)
    return Waypoints[seaNumber] or Waypoints[1]
end

return Waypoints
