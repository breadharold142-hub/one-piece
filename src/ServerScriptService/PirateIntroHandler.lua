--[[
    PirateIntroHandler.lua
    Type    : Script (server)
    Location: ServerScriptService
    Handles:
      - Creating RemoteEvents used by PirateIntroScreen
      - Teleporting players to the tutorial area
      - Applying character color choices when a player spawns
--]]

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- ============================================================
-- CONFIGURATION — edit these to fit your game
-- ============================================================

-- Where the tutorial area is. Change this Vector3 to wherever
-- you've built your tutorial zone in the workspace.
local TUTORIAL_SPAWN_CFRAME = CFrame.new(Vector3.new(0, 10, 200))

-- Same color palettes as the client — must stay in sync with
-- PirateIntroScreen.lua SKIN_COLORS / SHIRT_COLORS / PANTS_COLORS.
local SKIN_COLORS = {
    Color3.fromRGB(255, 213, 170), -- Fair
    Color3.fromRGB(238, 182, 140), -- Light
    Color3.fromRGB(205, 148, 105), -- Tan
    Color3.fromRGB(158, 103, 68),  -- Brown
    Color3.fromRGB(98,  62,  38),  -- Dark
}
local SHIRT_COLORS = {
    Color3.fromRGB(180, 30,  30),
    Color3.fromRGB(30,  60,  165),
    Color3.fromRGB(30,  105, 40),
    Color3.fromRGB(65,  42,  20),
    Color3.fromRGB(48,  48,  48),
    Color3.fromRGB(205, 192, 152),
    Color3.fromRGB(118, 12,  118),
    Color3.fromRGB(205, 162, 28),
}
local PANTS_COLORS = {
    Color3.fromRGB(38,  38,  82),
    Color3.fromRGB(62,  42,  18),
    Color3.fromRGB(22,  22,  22),
    Color3.fromRGB(130, 102, 60),
    Color3.fromRGB(80,  28,  28),
    Color3.fromRGB(48,  70,  48),
}

-- ============================================================
-- REMOTE SETUP
-- ============================================================
local Remotes = Instance.new("Folder")
Remotes.Name   = "PirateRemotes"
Remotes.Parent = ReplicatedStorage

local TeleportToTutorial = Instance.new("RemoteEvent")
TeleportToTutorial.Name   = "TeleportToTutorial"
TeleportToTutorial.Parent = Remotes

local SaveCharacter = Instance.new("RemoteEvent")
SaveCharacter.Name   = "SaveCharacter"
SaveCharacter.Parent = Remotes

-- ============================================================
-- PER-PLAYER CHARACTER DATA STORE (in-memory this session)
-- Add DataStore persistence here when you're ready.
-- ============================================================
local pendingAppearance = {} -- [player] = { skinIndex, shirtIndex, pantsIndex }

-- ============================================================
-- APPLY APPEARANCE TO A SPAWNED CHARACTER
-- ============================================================
local function applyAppearance(character, data)
    -- Give the character a moment to fully load all parts
    task.wait(0.1)

    local skinColor   = SKIN_COLORS[data.skinIndex]   or SKIN_COLORS[1]
    local shirtColor  = SHIRT_COLORS[data.shirtIndex]  or SHIRT_COLORS[1]
    local pantsColor  = PANTS_COLORS[data.pantsIndex]  or PANTS_COLORS[1]

    -- Skin: set BodyColors
    local bodyColors = character:FindFirstChildOfClass("BodyColors")
    if bodyColors then
        bodyColors.HeadColor3      = skinColor
        bodyColors.TorsoColor3     = skinColor
        bodyColors.LeftArmColor3   = skinColor
        bodyColors.RightArmColor3  = skinColor
        bodyColors.LeftLegColor3   = skinColor
        bodyColors.RightLegColor3  = skinColor
    end

    -- Shirt: remove the default shirt asset, then color the torso/arm parts.
    -- This works for both R6 and R15 characters.
    local shirt = character:FindFirstChildOfClass("Shirt")
    if shirt then shirt:Destroy() end

    local shirtParts = {
        character:FindFirstChild("Torso"),        -- R6
        character:FindFirstChild("UpperTorso"),   -- R15
        character:FindFirstChild("Left Arm"),
        character:FindFirstChild("Right Arm"),
        character:FindFirstChild("LeftUpperArm"),
        character:FindFirstChild("RightUpperArm"),
        character:FindFirstChild("LeftLowerArm"),
        character:FindFirstChild("RightLowerArm"),
        character:FindFirstChild("LeftHand"),
        character:FindFirstChild("RightHand"),
    }
    for _, part in ipairs(shirtParts) do
        if part and part:IsA("BasePart") then
            part.Color = shirtColor
        end
    end

    -- Pants: remove default pants asset, color the leg/lower parts.
    local pants = character:FindFirstChildOfClass("Pants")
    if pants then pants:Destroy() end

    local pantsParts = {
        character:FindFirstChild("Left Leg"),
        character:FindFirstChild("Right Leg"),
        character:FindFirstChild("LowerTorso"),
        character:FindFirstChild("LeftUpperLeg"),
        character:FindFirstChild("RightUpperLeg"),
        character:FindFirstChild("LeftLowerLeg"),
        character:FindFirstChild("RightLowerLeg"),
        character:FindFirstChild("LeftFoot"),
        character:FindFirstChild("RightFoot"),
    }
    for _, part in ipairs(pantsParts) do
        if part and part:IsA("BasePart") then
            part.Color = pantsColor
        end
    end
end

-- ============================================================
-- PLAYER LIFECYCLE
-- ============================================================
local function onPlayerAdded(player)
    player.CharacterAdded:Connect(function(character)
        local data = pendingAppearance[player]
        if data then
            applyAppearance(character, data)
        end
    end)
end

for _, player in ipairs(Players:GetPlayers()) do
    onPlayerAdded(player)
end
Players.PlayerAdded:Connect(onPlayerAdded)

Players.PlayerRemoving:Connect(function(player)
    pendingAppearance[player] = nil
end)

-- ============================================================
-- REMOTE HANDLERS
-- ============================================================

-- Player clicked Tutorial → teleport them to the tutorial spawn
TeleportToTutorial.OnServerEvent:Connect(function(player)
    local character = player.Character
    if not character then return end

    local hrp = character:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.CFrame = TUTORIAL_SPAWN_CFRAME
    end
end)

-- Player confirmed character appearance → store and apply immediately
SaveCharacter.OnServerEvent:Connect(function(player, data)
    -- Validate indices to prevent exploits sending out-of-range values
    if type(data) ~= "table" then return end

    local skinIndex  = math.clamp(math.floor(tonumber(data.skinIndex)  or 1), 1, #SKIN_COLORS)
    local shirtIndex = math.clamp(math.floor(tonumber(data.shirtIndex) or 1), 1, #SHIRT_COLORS)
    local pantsIndex = math.clamp(math.floor(tonumber(data.pantsIndex) or 1), 1, #PANTS_COLORS)

    local cleanData = {
        skinIndex  = skinIndex,
        shirtIndex = shirtIndex,
        pantsIndex = pantsIndex,
    }

    pendingAppearance[player] = cleanData

    -- Apply immediately if the character is already spawned
    if player.Character then
        applyAppearance(player.Character, cleanData)
    end
end)
