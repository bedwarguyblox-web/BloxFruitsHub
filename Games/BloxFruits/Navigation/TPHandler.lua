--[[
    Modules/TPHandler.lua
    Modular teleportation handler supporting waypoints and smooth movement.
--]]

local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local TPHandler = {}
TPHandler.__index = TPHandler

local currentTween = nil
local isTeleporting = false

function TPHandler.TeleportTo(targetCFrame, speed, onComplete)
    speed = speed or 350
    TPHandler.Cancel() -- Cancel any active teleport

    local character = LocalPlayer.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then
        return false, "Character or HumanoidRootPart not found"
    end

    local hrp = character.HumanoidRootPart
    local distance = (hrp.Position - targetCFrame.Position).Magnitude
    local duration = distance / speed

    -- Disable character collision temporary to prevent getting stuck during TP
    for _, part in ipairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end

    local tweenInfo = TweenInfo.new(
        duration,
        Enum.EasingStyle.Linear,
        Enum.EasingDirection.Out
    )

    currentTween = TweenService:Create(hrp, tweenInfo, {CFrame = targetCFrame})
    isTeleporting = true

    currentTween.Completed:Connect(function(status)
        isTeleporting = false
        currentTween = nil

        -- Restore collision
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end

        if status == Enum.PlaybackState.Completed and onComplete then
            onComplete()
        end
    end)

    currentTween:Play()
    return true
end

function TPHandler.InstantTeleport(targetCFrame)
    TPHandler.Cancel()
    local character = LocalPlayer.Character
    if character and character:FindFirstChild("HumanoidRootPart") then
        character.HumanoidRootPart.CFrame = targetCFrame
        return true
    end
    return false
end

function TPHandler.Cancel()
    if currentTween then
        currentTween:Cancel()
        currentTween = nil
    end
    isTeleporting = false
end

function TPHandler.IsTeleporting()
    return isTeleporting
end

return TPHandler
