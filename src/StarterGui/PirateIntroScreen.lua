--[[
    PirateIntroScreen.lua  (v2 — cinematic overlay style)
    Type    : LocalScript
    Location: StarterGui

    Background  : Full-screen top-down map image (set MAP_IMAGE_ID below)
    Style       : Text floats directly over the scene — no boxes, no panels
    Font        : Rapscallion by Ryan Splint (falls back to Fantasy if
                  the font isn't in Roblox's library yet — see FONT_ASSET_ID)
    Title       : Tales of the Caribbean
--]]

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService      = game:GetService("TweenService")

local player    = Players.LocalPlayer
local playerGui = player.PlayerGui

-- ============================================================
-- CONFIGURATION — edit these two values for your game
-- ============================================================

-- Paste the numeric asset ID of your top-down map screenshot.
-- How to get it: in Studio, aim the Camera straight down at the
-- map, take a screenshot, upload to Roblox, copy the asset ID.
local MAP_IMAGE_ID = "rbxassetid://0"

-- If Rapscallion isn't in Roblox's built-in font library, upload
-- the .ttf file via the Asset Manager and paste its numeric ID
-- here (as a string). Leave blank to use the name-based lookup.
local FONT_ASSET_ID = ""

-- ============================================================
-- FONT RESOLUTION
-- ============================================================
local titleFont, uiFont
do
    if FONT_ASSET_ID ~= "" then
        titleFont = Font.new("rbxassetid://" .. FONT_ASSET_ID)
    else
        local ok, f = pcall(Font.fromName, "Rapscallion")
        titleFont = ok and f or Font.fromEnum(Enum.Font.Fantasy)
    end
    uiFont = Font.fromEnum(Enum.Font.Garamond)
end

-- ============================================================
-- REMOTES
-- ============================================================
local Remotes            = ReplicatedStorage:WaitForChild("PirateRemotes", 10)
local TeleportToTutorial = Remotes and Remotes:WaitForChild("TeleportToTutorial", 5)
local SaveCharacter      = Remotes and Remotes:WaitForChild("SaveCharacter", 5)

-- ============================================================
-- PALETTES  (must match PirateIntroHandler.lua)
-- ============================================================
local SKIN_COLORS = {
    Color3.fromRGB(255, 213, 170),
    Color3.fromRGB(238, 182, 140),
    Color3.fromRGB(205, 148, 105),
    Color3.fromRGB(158, 103, 68),
    Color3.fromRGB(98,  62,  38),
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

local selectedSkin  = 1
local selectedShirt = 1
local selectedPants = 1

-- ============================================================
-- SHARED COLOURS & TWEEN INFO
-- ============================================================
local C_TITLE    = Color3.fromRGB(240, 222, 175)
local C_TAGLINE  = Color3.fromRGB(185, 165, 118)
local C_BTN      = Color3.fromRGB(232, 212, 165)
local C_BTN_HL   = Color3.fromRGB(255, 240, 198)
local C_SEP      = Color3.fromRGB(148, 125, 78)

local FAST = TweenInfo.new(0.14, Enum.EasingStyle.Sine)

-- ============================================================
-- MAIN INTRO GUI
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name           = "PirateIntroScreen"
gui.ResetOnSpawn   = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent         = playerGui

-- ── Map background ──────────────────────────────────────────
local mapBg = Instance.new("ImageLabel")
mapBg.Name                 = "MapBackground"
mapBg.Size                 = UDim2.new(1, 0, 1, 0)
mapBg.Image                = MAP_IMAGE_ID
mapBg.BackgroundColor3     = Color3.fromRGB(6, 14, 28)  -- fallback ocean colour
mapBg.BorderSizePixel      = 0
mapBg.ScaleType            = Enum.ScaleType.Fill
mapBg.ImageTransparency    = 1  -- starts invisible; fades in
mapBg.Parent               = gui

-- ── Top-edge vignette ───────────────────────────────────────
-- Keeps the sky/top of map from being blown out
local topVig = Instance.new("Frame")
topVig.Size             = UDim2.new(1, 0, 0.30, 0)
topVig.Position         = UDim2.new(0, 0, 0, 0)
topVig.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
topVig.BorderSizePixel  = 0
topVig.Parent           = gui
do
    local g = Instance.new("UIGradient")
    -- Rotation 90 → position 0 = top of frame, position 1 = bottom
    g.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.28),  -- top: slightly dark
        NumberSequenceKeypoint.new(1, 1),     -- bottom: fully transparent
    })
    g.Rotation = 90
    g.Parent   = topVig
end

-- ── Bottom gradient for text legibility ─────────────────────
local bottomVig = Instance.new("Frame")
bottomVig.Size              = UDim2.new(1, 0, 0.55, 0)
bottomVig.AnchorPoint       = Vector2.new(0, 1)
bottomVig.Position          = UDim2.new(0, 0, 1, 0)
bottomVig.BackgroundColor3  = Color3.fromRGB(0, 0, 0)
bottomVig.BorderSizePixel   = 0
bottomVig.Parent            = gui
do
    local g = Instance.new("UIGradient")
    -- Rotation 90 → position 0 = top of frame (transparent), 1 = bottom (dark)
    g.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0,    1),     -- top: transparent
        NumberSequenceKeypoint.new(0.50, 0.50),
        NumberSequenceKeypoint.new(1,    0.05),  -- bottom: near-opaque black
    })
    g.Rotation = 90
    g.Parent   = bottomVig
end

-- ── Game title ──────────────────────────────────────────────
local titleLbl = Instance.new("TextLabel")
titleLbl.Size                 = UDim2.new(0.72, 0, 0, 112)
titleLbl.AnchorPoint          = Vector2.new(0, 1)
titleLbl.Position             = UDim2.new(0.05, 0, 1, -188)
titleLbl.BackgroundTransparency = 1
titleLbl.Text                 = "TALES OF THE CARIBBEAN"
titleLbl.TextColor3           = C_TITLE
titleLbl.TextScaled           = true
titleLbl.FontFace             = titleFont
titleLbl.TextXAlignment       = Enum.TextXAlignment.Left
titleLbl.TextTransparency     = 1
titleLbl.Parent               = gui

-- ── Tagline ─────────────────────────────────────────────────
local taglineLbl = Instance.new("TextLabel")
taglineLbl.Size                 = UDim2.new(0.46, 0, 0, 26)
taglineLbl.AnchorPoint          = Vector2.new(0, 1)
taglineLbl.Position             = UDim2.new(0.053, 0, 1, -154)
taglineLbl.BackgroundTransparency = 1
taglineLbl.Text                 = "On these seas, only the boldest leave their mark."
taglineLbl.TextColor3           = C_TAGLINE
taglineLbl.TextScaled           = true
taglineLbl.FontFace             = uiFont
taglineLbl.TextXAlignment       = Enum.TextXAlignment.Left
taglineLbl.TextTransparency     = 1
taglineLbl.Parent               = gui

-- ── Thin rule above buttons ──────────────────────────────────
local rule = Instance.new("Frame")
rule.Size                 = UDim2.new(0.36, 0, 0, 1)
rule.AnchorPoint          = Vector2.new(0, 1)
rule.Position             = UDim2.new(0.053, 0, 1, -112)
rule.BackgroundColor3     = C_SEP
rule.BackgroundTransparency = 1  -- fades in separately
rule.BorderSizePixel      = 0
rule.Parent               = gui

-- ── Text-only buttons with expanding underline on hover ──────
local function makeBtn(label, xOff)
    local btn = Instance.new("TextButton")
    btn.Size                 = UDim2.new(0, 0, 0, 50)
    btn.AutomaticSize        = Enum.AutomaticSize.X
    btn.AnchorPoint          = Vector2.new(0, 1)
    btn.Position             = UDim2.new(0.053, xOff, 1, -50)
    btn.BackgroundTransparency = 1
    btn.Text                 = label
    btn.TextColor3           = C_BTN
    btn.TextSize             = 28
    btn.FontFace             = titleFont
    btn.TextTransparency     = 1
    btn.Parent               = gui

    local underline = Instance.new("Frame")
    underline.Size             = UDim2.new(0, 0, 0, 2)
    underline.AnchorPoint      = Vector2.new(0, 0)
    underline.Position         = UDim2.new(0, 0, 1, 1)
    underline.BackgroundColor3 = C_BTN
    underline.BorderSizePixel  = 0
    underline.Parent           = btn

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn,       FAST,                             { TextColor3 = C_BTN_HL }):Play()
        TweenService:Create(underline, TweenInfo.new(0.2, Enum.EasingStyle.Sine), { Size = UDim2.new(1, 0, 0, 2) }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn,       FAST, { TextColor3 = C_BTN }):Play()
        TweenService:Create(underline, FAST, { Size = UDim2.new(0, 0, 0, 2) }):Play()
    end)
    btn.MouseButton1Down:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.06), { TextTransparency = 0.35 }):Play()
    end)
    btn.MouseButton1Up:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.10), { TextTransparency = 0 }):Play()
    end)

    return btn
end

local createBtn   = makeBtn("Create Character", 0)

local dotLbl = Instance.new("TextLabel")
dotLbl.Size                 = UDim2.new(0, 22, 0, 50)
dotLbl.AnchorPoint          = Vector2.new(0, 1)
dotLbl.Position             = UDim2.new(0.053, 205, 1, -50)
dotLbl.BackgroundTransparency = 1
dotLbl.Text                 = "·"
dotLbl.TextColor3           = C_SEP
dotLbl.TextSize             = 28
dotLbl.FontFace             = uiFont
dotLbl.TextTransparency     = 1
dotLbl.Parent               = gui

local tutorialBtn = makeBtn("Tutorial", 230)

-- ============================================================
-- CHARACTER CUSTOMIZER GUI (minimal card, no heavy wood panels)
-- ============================================================
local custGui = Instance.new("ScreenGui")
custGui.Name           = "PirateCustomizer"
custGui.ResetOnSpawn   = false
custGui.IgnoreGuiInset = true
custGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
custGui.Enabled        = false
custGui.Parent         = playerGui

local dim = Instance.new("Frame")
dim.Size                  = UDim2.new(1, 0, 1, 0)
dim.BackgroundColor3      = Color3.fromRGB(0, 0, 0)
dim.BackgroundTransparency = 0.38
dim.BorderSizePixel       = 0
dim.Parent                = custGui

local card = Instance.new("Frame")
card.Size             = UDim2.new(0, 540, 0, 488)
card.AnchorPoint      = Vector2.new(0.5, 0.5)
card.Position         = UDim2.new(0.5, 0, 0.5, 0)
card.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
card.BackgroundTransparency = 0.06
card.BorderSizePixel  = 0
card.Parent           = dim
do
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = card
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(145, 118, 65)
    s.Thickness = 1
    s.Parent = card
end

local cardTitle = Instance.new("TextLabel")
cardTitle.Size                 = UDim2.new(1, -40, 0, 54)
cardTitle.Position             = UDim2.new(0, 20, 0, 14)
cardTitle.BackgroundTransparency = 1
cardTitle.Text                 = "FORGE YOUR LEGEND"
cardTitle.TextColor3           = C_TITLE
cardTitle.TextScaled           = true
cardTitle.FontFace             = titleFont
cardTitle.TextXAlignment       = Enum.TextXAlignment.Left
cardTitle.Parent               = card

local cardDiv = Instance.new("Frame")
cardDiv.Size                = UDim2.new(1, -40, 0, 1)
cardDiv.Position            = UDim2.new(0, 20, 0, 70)
cardDiv.BackgroundColor3    = Color3.fromRGB(118, 95, 52)
cardDiv.BackgroundTransparency = 0.25
cardDiv.BorderSizePixel     = 0
cardDiv.Parent              = card

local function sectionLbl(text, yPos)
    local lbl = Instance.new("TextLabel")
    lbl.Size                 = UDim2.new(1, -40, 0, 25)
    lbl.Position             = UDim2.new(0, 20, 0, yPos)
    lbl.BackgroundTransparency = 1
    lbl.Text                 = text
    lbl.TextColor3           = Color3.fromRGB(188, 158, 88)
    lbl.TextScaled           = true
    lbl.FontFace             = Font.fromEnum(Enum.Font.GothamBold)
    lbl.TextXAlignment       = Enum.TextXAlignment.Left
    lbl.Parent               = card
end

local function swatchRow(colors, yPos, onSelect)
    local row = Instance.new("Frame")
    row.Size                  = UDim2.new(1, -40, 0, 44)
    row.Position              = UDim2.new(0, 20, 0, yPos)
    row.BackgroundTransparency = 1
    row.BorderSizePixel       = 0
    row.Parent                = card

    local layout = Instance.new("UIListLayout")
    layout.FillDirection     = Enum.FillDirection.Horizontal
    layout.Padding           = UDim.new(0, 6)
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.Parent            = row

    local entries = {}
    for i, c in ipairs(colors) do
        local sw = Instance.new("TextButton")
        sw.Size             = UDim2.new(0, 38, 0, 38)
        sw.BackgroundColor3 = c
        sw.Text             = ""
        sw.BorderSizePixel  = 0
        sw.Parent           = row
        local co = Instance.new("UICorner")
        co.CornerRadius = UDim.new(0, 5)
        co.Parent = sw
        local st = Instance.new("UIStroke")
        st.Color     = Color3.fromRGB(78, 62, 36)
        st.Thickness = 2
        st.Parent    = sw
        entries[i] = { btn = sw, stroke = st }

        sw.MouseButton1Click:Connect(function()
            onSelect(i)
            for j, e in ipairs(entries) do
                e.stroke.Color     = j == i and Color3.fromRGB(252, 215, 70) or Color3.fromRGB(78, 62, 36)
                e.stroke.Thickness = j == i and 3 or 2
            end
        end)
        sw.MouseEnter:Connect(function()
            TweenService:Create(sw, FAST, { Size = UDim2.new(0, 42, 0, 42) }):Play()
        end)
        sw.MouseLeave:Connect(function()
            TweenService:Create(sw, FAST, { Size = UDim2.new(0, 38, 0, 38) }):Play()
        end)
    end
end

sectionLbl("Skin Tone",   82)
swatchRow(SKIN_COLORS,    110, function(i) selectedSkin = i end)
sectionLbl("Shirt Color", 164)
swatchRow(SHIRT_COLORS,   192, function(i) selectedShirt = i end)
sectionLbl("Pants Color", 248)
swatchRow(PANTS_COLORS,   276, function(i) selectedPants = i end)

local noteText = Instance.new("TextLabel")
noteText.Size                 = UDim2.new(1, -40, 0, 46)
noteText.Position             = UDim2.new(0, 20, 0, 336)
noteText.BackgroundTransparency = 1
noteText.Text                 = "Colors apply when you spawn. More options unlock as you progress."
noteText.TextColor3           = Color3.fromRGB(125, 105, 65)
noteText.TextScaled           = true
noteText.TextWrapped          = true
noteText.FontFace             = uiFont
noteText.TextXAlignment       = Enum.TextXAlignment.Left
noteText.Parent               = card

-- Confirm (text-only, same style as main buttons)
local confirmBtn = Instance.new("TextButton")
confirmBtn.Size                 = UDim2.new(0, 0, 0, 46)
confirmBtn.AutomaticSize        = Enum.AutomaticSize.X
confirmBtn.Position             = UDim2.new(0, 20, 0, 400)
confirmBtn.BackgroundTransparency = 1
confirmBtn.Text                 = "Set Sail  →"
confirmBtn.TextColor3           = C_BTN
confirmBtn.TextSize             = 26
confirmBtn.FontFace             = titleFont
confirmBtn.Parent               = card

local confUnder = Instance.new("Frame")
confUnder.Size             = UDim2.new(0, 0, 0, 2)
confUnder.Position         = UDim2.new(0, 0, 1, 1)
confUnder.BackgroundColor3 = C_BTN
confUnder.BorderSizePixel  = 0
confUnder.Parent           = confirmBtn

confirmBtn.MouseEnter:Connect(function()
    TweenService:Create(confirmBtn, FAST, { TextColor3 = C_BTN_HL }):Play()
    TweenService:Create(confUnder, TweenInfo.new(0.2), { Size = UDim2.new(1, 0, 0, 2) }):Play()
end)
confirmBtn.MouseLeave:Connect(function()
    TweenService:Create(confirmBtn, FAST, { TextColor3 = C_BTN }):Play()
    TweenService:Create(confUnder, FAST, { Size = UDim2.new(0, 0, 0, 2) }):Play()
end)

-- Back
local backBtn = Instance.new("TextButton")
backBtn.Size                 = UDim2.new(0, 0, 0, 46)
backBtn.AutomaticSize        = Enum.AutomaticSize.X
backBtn.AnchorPoint          = Vector2.new(1, 0)
backBtn.Position             = UDim2.new(1, -20, 0, 400)
backBtn.BackgroundTransparency = 1
backBtn.Text                 = "← Back"
backBtn.TextColor3           = Color3.fromRGB(152, 128, 70)
backBtn.TextSize             = 22
backBtn.FontFace             = Font.fromEnum(Enum.Font.GothamBold)
backBtn.Parent               = card

backBtn.MouseEnter:Connect(function()
    TweenService:Create(backBtn, FAST, { TextColor3 = Color3.fromRGB(210, 178, 108) }):Play()
end)
backBtn.MouseLeave:Connect(function()
    TweenService:Create(backBtn, FAST, { TextColor3 = Color3.fromRGB(152, 128, 70) }):Play()
end)

-- ============================================================
-- CLOSE / FADE-OUT  (defined after custGui so the closure works)
-- ============================================================
local TEXT_OBJS = { titleLbl, taglineLbl, createBtn, dotLbl, tutorialBtn }

local function closeAll()
    local fadeOut = TweenInfo.new(0.4, Enum.EasingStyle.Sine)
    for _, obj in ipairs(TEXT_OBJS) do
        TweenService:Create(obj, fadeOut, { TextTransparency = 1 }):Play()
    end
    TweenService:Create(rule,  fadeOut, { BackgroundTransparency = 1 }):Play()
    TweenService:Create(mapBg, fadeOut, { ImageTransparency = 1, BackgroundTransparency = 1 }):Play()
    task.delay(0.45, function()
        gui:Destroy()
        custGui:Destroy()
    end)
end

-- ============================================================
-- FADE-IN SEQUENCE
-- ============================================================
task.defer(function()
    TweenService:Create(mapBg, TweenInfo.new(1.4, Enum.EasingStyle.Sine), {
        ImageTransparency = 0,
    }):Play()
    task.wait(0.85)
    TweenService:Create(rule, TweenInfo.new(0.5, Enum.EasingStyle.Sine), {
        BackgroundTransparency = 0.45,
    }):Play()
    task.wait(0.1)
    for _, obj in ipairs(TEXT_OBJS) do
        TweenService:Create(obj, TweenInfo.new(0.65, Enum.EasingStyle.Sine), {
            TextTransparency = 0,
        }):Play()
        task.wait(0.07)
    end
end)

-- ============================================================
-- BUTTON WIRING
-- ============================================================
createBtn.MouseButton1Click:Connect(function()
    gui.Enabled    = false
    custGui.Enabled = true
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
    custGui.Enabled = false
    closeAll()
end)

backBtn.MouseButton1Click:Connect(function()
    custGui.Enabled = false
    gui.Enabled     = true
end)
