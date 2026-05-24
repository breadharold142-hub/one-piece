--[[
    PirateIntroScreen.lua
    Type    : LocalScript
    Location: StarterGui
    Shows a pirate-themed intro screen to every player on join.
    - "Create Character" opens the character color customizer.
    - "Tutorial"         fires a RemoteEvent that teleports the player.
--]]

local Players       = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService  = game:GetService("TweenService")

local player    = Players.LocalPlayer
local playerGui = player.PlayerGui

-- Wait for RemoteEvents created by PirateIntroHandler (server)
local Remotes            = ReplicatedStorage:WaitForChild("PirateRemotes", 10)
local TeleportToTutorial = Remotes and Remotes:WaitForChild("TeleportToTutorial", 5)
local SaveCharacter      = Remotes and Remotes:WaitForChild("SaveCharacter", 5)

-- ============================================================
-- PALETTE DATA (shared between intro + customizer)
-- ============================================================
local SKIN_COLORS = {
    Color3.fromRGB(255, 213, 170), -- Fair
    Color3.fromRGB(238, 182, 140), -- Light
    Color3.fromRGB(205, 148, 105), -- Tan
    Color3.fromRGB(158, 103, 68),  -- Brown
    Color3.fromRGB(98,  62,  38),  -- Dark
}
local SHIRT_COLORS = {
    Color3.fromRGB(180, 30,  30),  -- Red
    Color3.fromRGB(30,  60,  165), -- Blue
    Color3.fromRGB(30,  105, 40),  -- Green
    Color3.fromRGB(65,  42,  20),  -- Brown
    Color3.fromRGB(48,  48,  48),  -- Charcoal
    Color3.fromRGB(205, 192, 152), -- Cream
    Color3.fromRGB(118, 12,  118), -- Purple
    Color3.fromRGB(205, 162, 28),  -- Gold
}
local PANTS_COLORS = {
    Color3.fromRGB(38,  38,  82),  -- Navy
    Color3.fromRGB(62,  42,  18),  -- Brown
    Color3.fromRGB(22,  22,  22),  -- Black
    Color3.fromRGB(130, 102, 60),  -- Tan
    Color3.fromRGB(80,  28,  28),  -- Dark Red
    Color3.fromRGB(48,  70,  48),  -- Dark Green
}

local selectedSkin  = 1
local selectedShirt = 1
local selectedPants = 1

-- ============================================================
-- HELPERS
-- ============================================================
local WOOD_DARK  = Color3.fromRGB(25, 18, 10)
local GOLD       = Color3.fromRGB(218, 168, 48)
local GOLD_DIM   = Color3.fromRGB(160, 110, 38)
local GOLD_TEXT  = Color3.fromRGB(240, 215, 140)
local GOLD_MUTED = Color3.fromRGB(175, 145, 80)
local WOOD_BTN   = Color3.fromRGB(88, 54, 18)

local FAST   = TweenInfo.new(0.12, Enum.EasingStyle.Sine)
local MEDIUM = TweenInfo.new(0.35, Enum.EasingStyle.Sine)

local function addCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function addStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or GOLD_DIM
    s.Thickness = thickness or 2
    s.Parent = parent
    return s
end

local function hoverButton(btn, normal, hover)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, FAST, { BackgroundColor3 = hover }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, FAST, { BackgroundColor3 = normal }):Play()
    end)
    btn.MouseButton1Down:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.05), {
            Size = UDim2.new(btn.Size.X.Scale * 0.96, 0, btn.Size.Y.Scale, btn.Size.Y.Offset - 4),
        }):Play()
    end)
    btn.MouseButton1Up:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.08), {
            Size = UDim2.new(btn.Size.X.Scale / 0.96, 0, btn.Size.Y.Scale, btn.Size.Y.Offset + 4),
        }):Play()
    end)
end

-- ============================================================
-- INTRO SCREEN GUI
-- ============================================================
local introGui = Instance.new("ScreenGui")
introGui.Name           = "PirateIntroScreen"
introGui.ResetOnSpawn   = false
introGui.IgnoreGuiInset = true
introGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
introGui.Parent         = playerGui

-- Stormy dark background
local bg = Instance.new("Frame")
bg.Name                 = "Background"
bg.Size                 = UDim2.new(1, 0, 1, 0)
bg.BackgroundColor3     = Color3.fromRGB(12, 20, 38)
bg.BorderSizePixel      = 0
bg.BackgroundTransparency = 1   -- starts invisible for fade-in
bg.Parent               = introGui

local bgGrad = Instance.new("UIGradient")
bgGrad.Color    = ColorSequence.new({
    ColorSequenceKeypoint.new(0,   Color3.fromRGB(4,  8,  22)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(18, 30, 58)),
    ColorSequenceKeypoint.new(1,   Color3.fromRGB(38, 24, 12)),
})
bgGrad.Rotation = 130
bgGrad.Parent   = bg

-- Subtle fog strips at top and bottom
for _, anchor in ipairs({ { UDim2.new(0,0,0,0), UDim2.new(1,0,0,90) }, { UDim2.new(0,0,1,-90), UDim2.new(1,0,0,90) } }) do
    local fog = Instance.new("Frame")
    fog.Position              = anchor[1]
    fog.Size                  = anchor[2]
    fog.BackgroundColor3      = Color3.fromRGB(0, 0, 0)
    fog.BackgroundTransparency = 0.55
    fog.BorderSizePixel       = 0
    fog.Parent                = bg
    local g = Instance.new("UIGradient")
    g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0,0), NumberSequenceKeypoint.new(1,1) })
    g.Rotation = anchor[1] == UDim2.new(0,0,0,0) and 90 or 270
    g.Parent = fog
end

-- Main wooden panel
local panel = Instance.new("Frame")
panel.Name              = "Panel"
panel.Size              = UDim2.new(0, 590, 0, 545)
panel.AnchorPoint       = Vector2.new(0.5, 0.5)
panel.Position          = UDim2.new(0.5, 0, 0.62, 0) -- starts low, will slide up
panel.BackgroundColor3  = WOOD_DARK
panel.BorderSizePixel   = 0
panel.Parent            = bg
addCorner(panel, 14)
addStroke(panel, GOLD, 3)

-- Inner decorative border line
local innerRing = Instance.new("Frame")
innerRing.Size              = UDim2.new(1, -20, 1, -20)
innerRing.AnchorPoint       = Vector2.new(0.5, 0.5)
innerRing.Position          = UDim2.new(0.5, 0, 0.5, 0)
innerRing.BackgroundTransparency = 1
innerRing.BorderSizePixel   = 0
innerRing.Parent            = panel
addCorner(innerRing, 10)
addStroke(innerRing, Color3.fromRGB(110, 72, 22), 1)

-- Corner skull medallions (text art)
local cornerSymbols = { UDim2.new(0,8,0,6), UDim2.new(1,-46,0,6), UDim2.new(0,8,1,-38), UDim2.new(1,-46,1,-38) }
for _, pos in ipairs(cornerSymbols) do
    local corner = Instance.new("TextLabel")
    corner.Size                  = UDim2.new(0, 38, 0, 32)
    corner.Position              = pos
    corner.BackgroundTransparency = 1
    corner.Text                  = "☠"
    corner.TextColor3            = Color3.fromRGB(130, 92, 28)
    corner.TextScaled            = true
    corner.Font                  = Enum.Font.Fantasy
    corner.Parent                = panel
end

-- Top skull row
local skullRow = Instance.new("TextLabel")
skullRow.Size                  = UDim2.new(0.6, 0, 0, 52)
skullRow.AnchorPoint           = Vector2.new(0.5, 0)
skullRow.Position              = UDim2.new(0.5, 0, 0, 14)
skullRow.BackgroundTransparency = 1
skullRow.Text                  = "☠ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ☠"
skullRow.TextColor3            = Color3.fromRGB(155, 108, 32)
skullRow.TextScaled            = true
skullRow.Font                  = Enum.Font.Fantasy
skullRow.Parent                = panel

-- Main title
local title = Instance.new("TextLabel")
title.Name                  = "Title"
title.Size                  = UDim2.new(0.88, 0, 0, 85)
title.AnchorPoint           = Vector2.new(0.5, 0)
title.Position              = UDim2.new(0.5, 0, 0, 66)
title.BackgroundTransparency = 1
title.Text                  = "WELCOME, PIRATE"
title.TextColor3            = GOLD
title.TextScaled            = true
title.Font                  = Enum.Font.Fantasy
title.TextStrokeTransparency = 0.45
title.TextStrokeColor3      = Color3.fromRGB(70, 34, 4)
title.Parent                = panel

-- Gold divider
local divider = Instance.new("Frame")
divider.Size             = UDim2.new(0.78, 0, 0, 2)
divider.AnchorPoint      = Vector2.new(0.5, 0)
divider.Position         = UDim2.new(0.5, 0, 0, 158)
divider.BackgroundColor3 = GOLD_DIM
divider.BorderSizePixel  = 0
divider.Parent           = panel

local diamondLeft = Instance.new("TextLabel")
diamondLeft.Size                  = UDim2.new(0, 20, 0, 18)
diamondLeft.AnchorPoint           = Vector2.new(1, 0.5)
diamondLeft.Position              = UDim2.new(0.11, 0, 0, 159)
diamondLeft.BackgroundTransparency = 1
diamondLeft.Text                  = "◆"
diamondLeft.TextColor3            = GOLD_DIM
diamondLeft.TextScaled            = true
diamondLeft.Font                  = Enum.Font.GothamBold
diamondLeft.Parent                = panel

local diamondRight = diamondLeft:Clone()
diamondRight.AnchorPoint = Vector2.new(0, 0.5)
diamondRight.Position    = UDim2.new(0.89, 0, 0, 159)
diamondRight.Parent      = panel

-- Flavor text
local flavor = Instance.new("TextLabel")
flavor.Size                  = UDim2.new(0.82, 0, 0, 55)
flavor.AnchorPoint           = Vector2.new(0.5, 0)
flavor.Position              = UDim2.new(0.5, 0, 0, 172)
flavor.BackgroundTransparency = 1
flavor.Text                  = "\"The seas are merciless — and fortune favors the bold.\""
flavor.TextColor3            = GOLD_MUTED
flavor.TextScaled            = true
flavor.TextWrapped           = true
flavor.Font                  = Enum.Font.Garamond
flavor.Parent                = panel

-- ── BUTTONS ──────────────────────────────────────────────────

local function makeButton(labelText, yOffset, primaryColor, hoverColor)
    local btn = Instance.new("TextButton")
    btn.Size             = UDim2.new(0.72, 0, 0, 68)
    btn.AnchorPoint      = Vector2.new(0.5, 0)
    btn.Position         = UDim2.new(0.5, 0, 0, yOffset)
    btn.BackgroundColor3 = primaryColor
    btn.BorderSizePixel  = 0
    btn.Text             = labelText
    btn.TextColor3       = GOLD_TEXT
    btn.TextScaled       = true
    btn.Font             = Enum.Font.Fantasy
    btn.TextStrokeTransparency = 0.6
    btn.TextStrokeColor3 = Color3.fromRGB(50, 28, 4)
    btn.Parent           = panel
    addCorner(btn, 8)
    addStroke(btn, GOLD_DIM, 2)
    hoverButton(btn, primaryColor, hoverColor)
    return btn
end

local createBtn  = makeButton("⚓  Create Character",  240, WOOD_BTN,                     Color3.fromRGB(122, 76, 26))
local tutorialBtn = makeButton("🗺  Tutorial",          330, Color3.fromRGB(38, 56, 28),   Color3.fromRGB(60, 88, 42))

-- Button subtitles
local function makeSubtitle(text, yOffset)
    local lbl = Instance.new("TextLabel")
    lbl.Size                  = UDim2.new(0.68, 0, 0, 22)
    lbl.AnchorPoint           = Vector2.new(0.5, 0)
    lbl.Position              = UDim2.new(0.5, 0, 0, yOffset)
    lbl.BackgroundTransparency = 1
    lbl.Text                  = text
    lbl.TextColor3            = Color3.fromRGB(145, 118, 65)
    lbl.TextScaled            = true
    lbl.Font                  = Enum.Font.Garamond
    lbl.Parent                = panel
end
makeSubtitle("Choose your colors and forge your legend", 313)
makeSubtitle("Learn the ropes before setting sail",      403)

-- Bottom divider
local botDiv = Instance.new("Frame")
botDiv.Size             = UDim2.new(0.78, 0, 0, 2)
botDiv.AnchorPoint      = Vector2.new(0.5, 0)
botDiv.Position         = UDim2.new(0.5, 0, 0, 430)
botDiv.BackgroundColor3 = Color3.fromRGB(110, 72, 22)
botDiv.BorderSizePixel  = 0
botDiv.Parent           = panel

-- Player name footer
local footer = Instance.new("TextLabel")
footer.Size                  = UDim2.new(1, 0, 0, 46)
footer.AnchorPoint           = Vector2.new(0.5, 0)
footer.Position              = UDim2.new(0.5, 0, 0, 438)
footer.BackgroundTransparency = 1
footer.Text                  = "⚓  " .. player.Name .. "  ⚓"
footer.TextColor3            = Color3.fromRGB(128, 100, 50)
footer.TextScaled            = true
footer.Font                  = Enum.Font.Garamond
footer.Parent                = panel

-- ============================================================
-- FADE-IN ANIMATION
-- ============================================================
task.defer(function()
    TweenService:Create(bg, TweenInfo.new(1.0, Enum.EasingStyle.Sine), {
        BackgroundTransparency = 0,
    }):Play()
    TweenService:Create(panel, TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0.5, 0),
    }):Play()
end)

-- ============================================================
-- CHARACTER CUSTOMIZER GUI
-- ============================================================
local custGui = Instance.new("ScreenGui")
custGui.Name           = "PirateCustomizer"
custGui.ResetOnSpawn   = false
custGui.IgnoreGuiInset = true
custGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
custGui.Enabled        = false
custGui.Parent         = playerGui

-- Dimmer overlay
local dimmer = Instance.new("Frame")
dimmer.Size                 = UDim2.new(1, 0, 1, 0)
dimmer.BackgroundColor3     = Color3.fromRGB(0, 0, 0)
dimmer.BackgroundTransparency = 0.48
dimmer.BorderSizePixel      = 0
dimmer.Parent               = custGui

-- Customizer panel
local cPanel = Instance.new("Frame")
cPanel.Size             = UDim2.new(0, 560, 0, 510)
cPanel.AnchorPoint      = Vector2.new(0.5, 0.5)
cPanel.Position         = UDim2.new(0.5, 0, 0.5, 0)
cPanel.BackgroundColor3 = WOOD_DARK
cPanel.BorderSizePixel  = 0
cPanel.Parent           = dimmer
addCorner(cPanel, 12)
addStroke(cPanel, GOLD, 3)

-- Customizer title
local cTitle = Instance.new("TextLabel")
cTitle.Size                  = UDim2.new(1, 0, 0, 58)
cTitle.Position              = UDim2.new(0, 0, 0, 10)
cTitle.BackgroundTransparency = 1
cTitle.Text                  = "☠  FORGE YOUR LEGEND  ☠"
cTitle.TextColor3            = GOLD
cTitle.TextScaled            = true
cTitle.Font                  = Enum.Font.Fantasy
cTitle.TextStrokeTransparency = 0.5
cTitle.TextStrokeColor3      = Color3.fromRGB(70, 34, 4)
cTitle.Parent                = cPanel

local cDiv = Instance.new("Frame")
cDiv.Size             = UDim2.new(0.8, 0, 0, 2)
cDiv.AnchorPoint      = Vector2.new(0.5, 0)
cDiv.Position         = UDim2.new(0.5, 0, 0, 70)
cDiv.BackgroundColor3 = GOLD_DIM
cDiv.BorderSizePixel  = 0
cDiv.Parent           = cPanel

-- Section label helper
local function sectionLbl(text, yPos)
    local lbl = Instance.new("TextLabel")
    lbl.Size                  = UDim2.new(0.88, 0, 0, 28)
    lbl.AnchorPoint           = Vector2.new(0.5, 0)
    lbl.Position              = UDim2.new(0.5, 0, 0, yPos)
    lbl.BackgroundTransparency = 1
    lbl.Text                  = text
    lbl.TextColor3            = Color3.fromRGB(200, 162, 78)
    lbl.TextScaled            = true
    lbl.Font                  = Enum.Font.GothamBold
    lbl.TextXAlignment        = Enum.TextXAlignment.Left
    lbl.Parent                = cPanel
    return lbl
end

-- Color swatch row helper; returns table of button refs so we can highlight selection
local function swatchRow(colors, yPos, onSelect)
    local row = Instance.new("Frame")
    row.Size                  = UDim2.new(0.88, 0, 0, 44)
    row.AnchorPoint           = Vector2.new(0.5, 0)
    row.Position              = UDim2.new(0.5, 0, 0, yPos)
    row.BackgroundTransparency = 1
    row.BorderSizePixel       = 0
    row.Parent                = cPanel

    local layout = Instance.new("UIListLayout")
    layout.FillDirection      = Enum.FillDirection.Horizontal
    layout.Padding            = UDim.new(0, 7)
    layout.VerticalAlignment  = Enum.VerticalAlignment.Center
    layout.Parent             = row

    local entries = {}
    for i, c in ipairs(colors) do
        local swatch = Instance.new("TextButton")
        swatch.Size             = UDim2.new(0, 40, 0, 40)
        swatch.BackgroundColor3 = c
        swatch.Text             = ""
        swatch.BorderSizePixel  = 0
        swatch.Parent           = row
        addCorner(swatch, 6)
        local stroke = addStroke(swatch, Color3.fromRGB(95, 70, 28), 2)
        entries[i] = { btn = swatch, stroke = stroke }

        swatch.MouseButton1Click:Connect(function()
            onSelect(i)
            for j, e in ipairs(entries) do
                if j == i then
                    e.stroke.Color     = Color3.fromRGB(255, 218, 75)
                    e.stroke.Thickness = 3
                else
                    e.stroke.Color     = Color3.fromRGB(95, 70, 28)
                    e.stroke.Thickness = 2
                end
            end
        end)

        swatch.MouseEnter:Connect(function()
            TweenService:Create(swatch, FAST, { Size = UDim2.new(0, 44, 0, 44) }):Play()
        end)
        swatch.MouseLeave:Connect(function()
            TweenService:Create(swatch, FAST, { Size = UDim2.new(0, 40, 0, 40) }):Play()
        end)
    end
    return entries
end

sectionLbl("Skin Tone", 82)
swatchRow(SKIN_COLORS, 112, function(i) selectedSkin = i end)

sectionLbl("Shirt Color", 168)
swatchRow(SHIRT_COLORS, 198, function(i) selectedShirt = i end)

sectionLbl("Pants Color", 255)
swatchRow(PANTS_COLORS, 285, function(i) selectedPants = i end)

-- Note
local note = Instance.new("TextLabel")
note.Size                  = UDim2.new(0.84, 0, 0, 52)
note.AnchorPoint           = Vector2.new(0.5, 0)
note.Position              = UDim2.new(0.5, 0, 0, 345)
note.BackgroundTransparency = 1
note.Text                  = "Your appearance will be applied when you spawn.\nMore options unlock as you progress!"
note.TextColor3            = Color3.fromRGB(148, 120, 68)
note.TextScaled            = true
note.TextWrapped           = true
note.Font                  = Enum.Font.Garamond
note.Parent                = cPanel

-- Confirm button
local confirmBtn = Instance.new("TextButton")
confirmBtn.Size             = UDim2.new(0.5, 0, 0, 56)
confirmBtn.AnchorPoint      = Vector2.new(0.5, 0)
confirmBtn.Position         = UDim2.new(0.5, 28, 0, 412)
confirmBtn.BackgroundColor3 = Color3.fromRGB(95, 60, 18)
confirmBtn.BorderSizePixel  = 0
confirmBtn.Text             = "⚓  Set Sail!"
confirmBtn.TextColor3       = GOLD_TEXT
confirmBtn.TextScaled       = true
confirmBtn.Font             = Enum.Font.Fantasy
confirmBtn.Parent           = cPanel
addCorner(confirmBtn, 8)
addStroke(confirmBtn, GOLD_DIM, 2)
hoverButton(confirmBtn, Color3.fromRGB(95, 60, 18), Color3.fromRGB(135, 86, 28))

-- Back button
local backBtn = Instance.new("TextButton")
backBtn.Size             = UDim2.new(0.25, 0, 0, 42)
backBtn.AnchorPoint      = Vector2.new(0, 0)
backBtn.Position         = UDim2.new(0.05, 0, 0, 420)
backBtn.BackgroundColor3 = Color3.fromRGB(45, 32, 14)
backBtn.BorderSizePixel  = 0
backBtn.Text             = "← Back"
backBtn.TextColor3       = Color3.fromRGB(172, 140, 68)
backBtn.TextScaled       = true
backBtn.Font             = Enum.Font.GothamBold
backBtn.Parent           = cPanel
addCorner(backBtn, 6)
hoverButton(backBtn, Color3.fromRGB(45, 32, 14), Color3.fromRGB(68, 48, 20))

-- ============================================================
-- CLOSING HELPERS
-- ============================================================
local function closeAll()
    TweenService:Create(bg, MEDIUM, { BackgroundTransparency = 1 }):Play()
    TweenService:Create(panel, MEDIUM, { Position = UDim2.new(0.5, 0, 0.62, 0) }):Play()
    task.delay(0.4, function()
        introGui:Destroy()
        custGui:Destroy()
    end)
end

-- ============================================================
-- BUTTON WIRING
-- ============================================================
createBtn.MouseButton1Click:Connect(function()
    introGui.Enabled = false
    custGui.Enabled  = true
end)

tutorialBtn.MouseButton1Click:Connect(function()
    if TeleportToTutorial then
        TeleportToTutorial:FireServer()
    end
    closeAll()
end)

confirmBtn.MouseButton1Click:Connect(function()
    if SaveCharacter then
        SaveCharacter:FireServer({
            skinIndex   = selectedSkin,
            shirtIndex  = selectedShirt,
            pantsIndex  = selectedPants,
        })
    end
    closeAll()
end)

backBtn.MouseButton1Click:Connect(function()
    custGui.Enabled  = false
    introGui.Enabled = true
end)
