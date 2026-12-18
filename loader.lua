--[[
	BY POLO HUB V3.10.1 (Single-File GitHub Build)
	Warp Tunnel | BY POLO World | Moving Rainbow | Flight | Fast Run | High Jump | Noclip | Heal-on-Damage + F9 Diag
	Created by POLO
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

for _, name in ipairs({ "BY_POLO_HUB", "BY_POLO_FLIGHT_HUB" }) do
	local old = PlayerGui:FindFirstChild(name)
	if old then old:Destroy() end
end

local BADGE_IMAGE_ID = ""

local flying = false
local flySpeed = 65
local keys = {}

local WalkSpeed = 16
local SprintSpeed = 48
local sprintEnabled = false
local sprintHeld = false

local JumpPower = 50
local noclipEnabled = false
local rainbowEnabled = true
local warping = false

local godEnabled = false
local autoReviveEnabled = false
local serverGodConfirmed = false
local godModeSource = "OFF"
local godConns = {}
local savedMaxHealth = nil
local lastReviveClick = 0
local lastHealPing = 0

local flyConn, noclipConn, rainbowConn, godRemoteConn, reviveLoopConn
local attachment, velocity, orientation, humanoid, root
local savedCollide = {}

local savedReturnCFrame = nil
local poloWorldFolder = nil
local poloSpawnCFrame = CFrame.new(0, 5000, 0)

local ThemePalette = {
	{ Name = "Violet Pulse", Accent = Color3.fromRGB(145, 75, 255), Soft = Color3.fromRGB(44, 28, 78) },
	{ Name = "Cyber Blue",   Accent = Color3.fromRGB(0, 170, 255),  Soft = Color3.fromRGB(18, 52, 82) },
	{ Name = "Neon Rose",    Accent = Color3.fromRGB(255, 70, 130), Soft = Color3.fromRGB(76, 24, 54) },
	{ Name = "Emerald Mint", Accent = Color3.fromRGB(0, 210, 150),  Soft = Color3.fromRGB(16, 66, 58) },
	{ Name = "Amber Sunset", Accent = Color3.fromRGB(255, 160, 50), Soft = Color3.fromRGB(76, 48, 20) },
}

local ThemeIndex = 1
local Accent = ThemePalette[ThemeIndex].Accent
local Soft = ThemePalette[ThemeIndex].Soft

local Gui = Instance.new("ScreenGui")
Gui.Name = "BY_POLO_HUB"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PlayerGui

local function Corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
	return c
end

local function Stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function GetCharacterParts()
	local char = Player.Character
	if not char then return nil, nil, nil end
	return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
end

local MAIN_SIZE = UDim2.fromOffset(780, 460)

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = MAIN_SIZE
Main.Position = UDim2.new(0.5, -390, 0.5, -230)
Main.BackgroundColor3 = Color3.fromRGB(15, 14, 24)
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = Gui
Corner(Main, 16)
local MainStroke = Stroke(Main, Accent, 1.6, 0.2)
local MainRainbow = Instance.new("UIGradient")
MainRainbow.Enabled = false
MainRainbow.Parent = MainStroke

local Top = Instance.new("Frame")
Top.Size = UDim2.new(1, 0, 0, 60)
Top.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
Top.BorderSizePixel = 0
Top.Parent = Main
Corner(Top, 16)

local TopMask = Instance.new("Frame")
TopMask.Size = UDim2.new(1, 0, 0, 16)
TopMask.Position = UDim2.new(0, 0, 1, -16)
TopMask.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
TopMask.BorderSizePixel = 0
TopMask.Parent = Top

local TopLine = Instance.new("Frame")
TopLine.Size = UDim2.new(1, 0, 0, 1)
TopLine.Position = UDim2.new(0, 0, 1, -1)
TopLine.BackgroundColor3 = Color3.fromRGB(45, 40, 72)
TopLine.BorderSizePixel = 0
TopLine.Parent = Top

local Badge = Instance.new("Frame")
Badge.Size = UDim2.fromOffset(38, 38)
Badge.Position = UDim2.fromOffset(16, 11)
Badge.BackgroundColor3 = Soft
Badge.BorderSizePixel = 0
Badge.ClipsDescendants = true
Badge.Parent = Top
Corner(Badge, 10)
local BadgeStroke = Stroke(Badge, Accent, 1.3, 0.2)

local BadgeImg = Instance.new("ImageLabel")
BadgeImg.Size = UDim2.fromScale(1, 1)
BadgeImg.BackgroundTransparency = 1
BadgeImg.ScaleType = Enum.ScaleType.Crop
BadgeImg.Visible = (BADGE_IMAGE_ID ~= "")
BadgeImg.Image = (BADGE_IMAGE_ID ~= "") and ("rbxassetid://" .. BADGE_IMAGE_ID) or ""
BadgeImg.Parent = Badge
Corner(BadgeImg, 10)

local BadgeIcon = Instance.new("TextLabel")
BadgeIcon.Size = UDim2.fromScale(1, 1)
BadgeIcon.BackgroundTransparency = 1
BadgeIcon.Text = "P"
BadgeIcon.TextColor3 = Accent
BadgeIcon.Font = Enum.Font.GothamBlack
BadgeIcon.TextSize = 18
BadgeIcon.Visible = (BADGE_IMAGE_ID == "")
BadgeIcon.Parent = Badge

local Title = Instance.new("TextLabel")
Title.Size = UDim2.fromOffset(180, 24)
Title.Position = UDim2.fromOffset(64, 9)
Title.BackgroundTransparency = 1
Title.Text = "BY POLO"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 19
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Top

local Sub = Instance.new("TextLabel")
Sub.Size = UDim2.fromOffset(220, 16)
Sub.Position = UDim2.fromOffset(65, 34)
Sub.BackgroundTransparency = 1
Sub.Text = "PREMIUM HUB  •  VERSION 3.10.1"
Sub.TextColor3 = Accent
Sub.Font = Enum.Font.GothamBold
Sub.TextSize = 10
Sub.TextXAlignment = Enum.TextXAlignment.Left
Sub.Parent = Top

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.fromOffset(185, 34)
SearchBox.Position = UDim2.new(0.5, -55, 0.5, -17)
SearchBox.BackgroundColor3 = Color3.fromRGB(30, 27, 46)
SearchBox.PlaceholderText = "Jump to tab..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(145, 140, 175)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.new(1, 1, 1)
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 12
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = Top
Corner(SearchBox, 10)
Stroke(SearchBox, Color3.fromRGB(58, 52, 90), 1, 0.35)

local function MakeTopBtn(text, offsetX, bg, fg, strokeColor)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(34, 34)
	b.Position = UDim2.new(1, offsetX, 0.5, -17)
	b.BackgroundColor3 = bg
	b.Text = text
	b.TextColor3 = fg
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.AutoButtonColor = false
	b.Parent = Top
	Corner(b, 10)
	if strokeColor then Stroke(b, strokeColor, 1, 0.35) end
	return b
end

local QuickThemeBtn = Instance.new("TextButton")
QuickThemeBtn.Size = UDim2.fromOffset(102, 34)
QuickThemeBtn.Position = UDim2.new(1, -206, 0.5, -17)
QuickThemeBtn.BackgroundColor3 = Soft
QuickThemeBtn.Text = "✦ Theme"
QuickThemeBtn.TextColor3 = Color3.new(1, 1, 1)
QuickThemeBtn.Font = Enum.Font.GothamBold
QuickThemeBtn.TextSize = 12
QuickThemeBtn.AutoButtonColor = false
QuickThemeBtn.Parent = Top
Corner(QuickThemeBtn, 10)
local QuickStroke = Stroke(QuickThemeBtn, Accent, 1.2, 0.25)

local MiniTop = MakeTopBtn("—", -90, Color3.fromRGB(32, 29, 48), Color3.fromRGB(225, 222, 245), Color3.fromRGB(60, 54, 92))
local CloseTop = MakeTopBtn("✕", -48, Color3.fromRGB(48, 25, 42), Color3.fromRGB(255, 135, 170), Color3.fromRGB(115, 50, 75))

local Mini = Instance.new("TextButton")
Mini.Name = "BYPOLO_MINI"
Mini.Size = UDim2.fromOffset(162, 44)
Mini.Position = UDim2.new(0.5, -81, 0, 14)
Mini.BackgroundColor3 = Color3.fromRGB(18, 17, 26)
Mini.Text = "✦ BY POLO"
Mini.TextColor3 = Color3.new(1, 1, 1)
Mini.Font = Enum.Font.GothamBlack
Mini.TextSize = 14
Mini.Visible = false
Mini.AutoButtonColor = false
Mini.ZIndex = 20
Mini.Parent = Gui
Corner(Mini, 14)
local MiniStroke = Stroke(Mini, Color3.new(1, 1, 1), 2.2, 0)
local MiniRainbow = Instance.new("UIGradient")
MiniRainbow.Parent = MiniStroke

local Side = Instance.new("Frame")
Side.Size = UDim2.new(0, 192, 1, -76)
Side.Position = UDim2.fromOffset(12, 68)
Side.BackgroundColor3 = Color3.fromRGB(20, 18, 31)
Side.BorderSizePixel = 0
Side.Parent = Main
Corner(Side, 14)
Stroke(Side, Color3.fromRGB(44, 39, 68), 1, 0.4)

local SideTitle = Instance.new("TextLabel")
SideTitle.Size = UDim2.new(1, -24, 0, 22)
SideTitle.Position = UDim2.fromOffset(14, 12)
SideTitle.BackgroundTransparency = 1
SideTitle.Text = "NAVIGATION"
SideTitle.TextColor3 = Color3.fromRGB(130, 124, 162)
SideTitle.Font = Enum.Font.GothamBold
SideTitle.TextSize = 10
SideTitle.TextXAlignment = Enum.TextXAlignment.Left
SideTitle.Parent = Side

local SideCard = Instance.new("Frame")
SideCard.Size = UDim2.new(1, -20, 0, 118)
SideCard.Position = UDim2.new(0, 10, 1, -128)
SideCard.BackgroundColor3 = Soft
SideCard.BorderSizePixel = 0
SideCard.Parent = Side
Corner(SideCard, 12)
local SideCardStroke = Stroke(SideCard, Accent, 1, 0.35)

local SideCardTitle = Instance.new("TextLabel")
SideCardTitle.Size = UDim2.new(1, -16, 0, 20)
SideCardTitle.Position = UDim2.fromOffset(12, 10)
SideCardTitle.BackgroundTransparency = 1
SideCardTitle.Text = "LIVE TELEMETRY"
SideCardTitle.TextColor3 = Color3.new(1, 1, 1)
SideCardTitle.Font = Enum.Font.GothamBlack
SideCardTitle.TextSize = 12
SideCardTitle.TextXAlignment = Enum.TextXAlignment.Left
SideCardTitle.Parent = SideCard

local SideTelemetry = Instance.new("TextLabel")
SideTelemetry.Size = UDim2.new(1, -24, 0, 74)
SideTelemetry.Position = UDim2.fromOffset(12, 34)
SideTelemetry.BackgroundTransparency = 1
SideTelemetry.Text = "Fly: OFF  •  Noclip: OFF\nGod: OFF  •  Rev: OFF\nRun: 16  •  Jump: 50"
SideTelemetry.TextColor3 = Color3.fromRGB(228, 224, 248)
SideTelemetry.Font = Enum.Font.GothamMedium
SideTelemetry.TextSize = 11
SideTelemetry.TextXAlignment = Enum.TextXAlignment.Left
SideTelemetry.TextYAlignment = Enum.TextYAlignment.Top
SideTelemetry.Parent = SideCard

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -224, 1, -76)
Content.Position = UDim2.fromOffset(214, 68)
Content.BackgroundTransparency = 1
Content.Parent = Main

local function CreateCard(parent, pos, size)
	local card = Instance.new("Frame")
	card.Size = size
	card.Position = pos
	card.BackgroundColor3 = Color3.fromRGB(23, 21, 36)
	card.BorderSizePixel = 0
	card.Parent = parent
	Corner(card, 14)
	Stroke(card, Color3.fromRGB(48, 43, 74), 1, 0.35)
	return card
end

local PrimaryStrokes = {}

local function Button(parent, text, pos, size, isPrimary)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = pos
	b.BackgroundColor3 = isPrimary and Soft or Color3.fromRGB(33, 30, 50)
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.AutoButtonColor = false
	b.Parent = parent
	Corner(b, 10)

	local st = Stroke(b, isPrimary and Accent or Color3.fromRGB(64, 58, 96), isPrimary and 1.4 or 1, isPrimary and 0.15 or 0.45)
	if isPrimary then table.insert(PrimaryStrokes, { Button = b, Stroke = st }) end

	b.MouseEnter:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = isPrimary and Accent or Soft }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = isPrimary and Soft or Color3.fromRGB(33, 30, 50) }):Play()
	end)
	return b
end

local function Label(parent, text, pos, size, color, fontSize)
	local l = Instance.new("TextLabel")
	l.Size = size
	l.Position = pos
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = color or Color3.fromRGB(238, 236, 250)
	l.Font = Enum.Font.GothamBold
	l.TextSize = fontSize or 14
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = parent
	return l
end

local Pages = {}
local TabButtons = {}

local function CreatePage(name)
	local p = Instance.new("Frame")
	p.Name = name
	p.Size = UDim2.fromScale(1, 1)
	p.BackgroundTransparency = 1
	p.Visible = false
	p.Parent = Content
	Pages[name] = p
	return p
end

local PlayerPage = CreatePage("PLAYER")
local FlyPage = CreatePage("FLY")
local WorldPage = CreatePage("WORLD")
local VisualPage = CreatePage("VISUALS")
local SettingsPage = CreatePage("SETTINGS")

local function Switch(name)
	for n, p in pairs(Pages) do p.Visible = (n == name) end
	for n, info in pairs(TabButtons) do
		local active = (n == name)
		info.Button.BackgroundColor3 = active and Soft or Color3.fromRGB(26, 24, 40)
		info.Button.TextColor3 = active and Color3.new(1, 1, 1) or Color3.fromRGB(178, 174, 206)
		info.Bar.Visible = active
		info.Bar.BackgroundColor3 = Accent
		info.Stroke.Color = active and Accent or Color3.fromRGB(52, 47, 80)
	end
end

local TabIcons = { PLAYER = "⚡", FLY = "🕊️", WORLD = "🌌", VISUALS = "🎨", SETTINGS = "⚙️" }

local function Tab(name, y)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -20, 0, 38)
	b.Position = UDim2.fromOffset(10, y)
	b.BackgroundColor3 = Color3.fromRGB(26, 24, 40)
	b.Text = "    " .. (TabIcons[name] or "•") .. "  " .. name
	b.TextColor3 = Color3.fromRGB(178, 174, 206)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.AutoButtonColor = false
	b.Parent = Side
	Corner(b, 10)

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 0.6, 0)
	bar.Position = UDim2.new(0, 6, 0.2, 0)
	bar.BackgroundColor3 = Accent
	bar.BorderSizePixel = 0
	bar.Visible = false
	bar.Parent = b
	Corner(bar, 2)

	local st = Stroke(b, Color3.fromRGB(52, 47, 80), 1, 0.45)
	TabButtons[name] = { Button = b, Bar = bar, Stroke = st }

	b.MouseButton1Click:Connect(function() Switch(name) end)
end

Tab("PLAYER", 38)
Tab("FLY", 82)
Tab("WORLD", 126)
Tab("VISUALS", 170)
Tab("SETTINGS", 214)

SearchBox.FocusLost:Connect(function()
	local q = string.upper(SearchBox.Text)
	for name in pairs(Pages) do
		if q ~= "" and string.find(name, q, 1, true) then
			Switch(name)
			break
		end
	end
end)

local function GetActiveWalkSpeed()
	return (sprintEnabled or sprintHeld) and math.max(WalkSpeed, SprintSpeed) or WalkSpeed
end

local function ApplyCharacterStats()
	local _, hum = GetCharacterParts()
	if hum then
		hum.WalkSpeed = GetActiveWalkSpeed()
		hum.UseJumpPower = true
		hum.JumpPower = JumpPower
	end
end

local function UpdateTelemetry()
	SideTelemetry.Text = string.format(
		"Fly: %s  •  Noclip: %s\nGod: %s  •  Rev: %s\nRun: %d  •  Jump: %d",
		flying and "ON" or "OFF",
		noclipEnabled and "ON" or "OFF",
		godEnabled and godModeSource or "OFF",
		autoReviveEnabled and "ON" or "OFF",
		GetActiveWalkSpeed(),
		JumpPower
	)
end

-- PLAYER PAGE
local PlayerHero = CreateCard(PlayerPage, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 64))
Label(PlayerHero, "PLAYER CONTROL", UDim2.fromOffset(18, 9), UDim2.fromOffset(320, 24), Color3.new(1, 1, 1), 18)
Label(PlayerHero, "Fast run, high jump, noclip, Heal-on-Damage & F9 Diag.", UDim2.fromOffset(18, 34), UDim2.fromOffset(480, 20), Color3.fromRGB(190, 186, 222), 12)

local SpeedCard = CreateCard(PlayerPage, UDim2.fromOffset(0, 74), UDim2.new(0.5, -6, 0, 128))
local JumpCard = CreateCard(PlayerPage, UDim2.new(0.5, 6, 0, 74), UDim2.new(0.5, -6, 0, 128))

local SpeedText = Label(SpeedCard, "WALK SPEED: 16", UDim2.fromOffset(16, 10), UDim2.fromOffset(220, 24), Color3.new(1, 1, 1), 15)
local SprintSub = Label(SpeedCard, "SPRINT: 48 (OFF)", UDim2.fromOffset(16, 34), UDim2.fromOffset(220, 18), Color3.fromRGB(175, 170, 210), 11)
local SpeedMinus = Button(SpeedCard, "- SPEED", UDim2.fromOffset(14, 74), UDim2.new(0.33, -12, 0, 42), false)
local SpeedPlus = Button(SpeedCard, "+ SPEED", UDim2.new(0.33, 2, 0, 74), UDim2.new(0.33, -12, 0, 42), false)
local SprintBtn = Button(SpeedCard, "SPRINT", UDim2.new(0.66, 4, 0, 74), UDim2.new(0.34, -18, 0, 42), false)

local JumpText = Label(JumpCard, "JUMP POWER: 50", UDim2.fromOffset(16, 10), UDim2.fromOffset(220, 24), Color3.new(1, 1, 1), 15)
local JumpSub = Label(JumpCard, "HIGH JUMP READY", UDim2.fromOffset(16, 34), UDim2.fromOffset(220, 18), Color3.fromRGB(175, 170, 210), 11)
local JumpMinus = Button(JumpCard, "- JUMP", UDim2.fromOffset(14, 74), UDim2.new(0.33, -12, 0, 42), false)
local JumpPlus = Button(JumpCard, "+ JUMP", UDim2.new(0.33, 2, 0, 74), UDim2.new(0.33, -12, 0, 42), false)
local MegaJumpBtn = Button(JumpCard, "120", UDim2.new(0.66, 4, 0, 74), UDim2.new(0.34, -18, 0, 42), false)

local ActionsCard = CreateCard(PlayerPage, UDim2.fromOffset(0, 212), UDim2.new(1, 0, 0, 182))
local NoclipBtn = Button(ActionsCard, "NOCLIP: OFF", UDim2.fromOffset(16, 14), UDim2.new(0.5, -22, 0, 40), false)
local GodBtn = Button(ActionsCard, "GOD MODE: OFF", UDim2.new(0.5, 6, 0, 14), UDim2.new(0.5, -22, 0, 40), false)
local AutoReviveBtn = Button(ActionsCard, "AUTO-REVIVE: OFF", UDim2.fromOffset(16, 62), UDim2.new(0.34, -14, 0, 38), false)
local DiagBtn = Button(ActionsCard, "F9 DIAG", UDim2.new(0.34, 4, 0, 62), UDim2.new(0.32, -8, 0, 38), false)
local Reset = Button(ActionsCard, "RESET", UDim2.new(0.66, 4, 0, 62), UDim2.new(0.34, -18, 0, 38), true)
local GodStatusLabel = Label(ActionsCard, "GOD: OFF  •  SERVER WIPE IS AUTHORITATIVE", UDim2.fromOffset(16, 114), UDim2.new(1, -32, 0, 52), Color3.fromRGB(175, 170, 210), 11)
GodStatusLabel.TextWrapped = true

local function RefreshSpeedUI()
	SpeedText.Text = "WALK SPEED: " .. WalkSpeed
	SprintSub.Text = string.format("SPRINT: %d (%s)", SprintSpeed, sprintEnabled and "ON" or "OFF")
	SprintBtn.Text = sprintEnabled and "SPRINT: ON" or "SPRINT"
	ApplyCharacterStats()
	UpdateTelemetry()
end

SpeedMinus.MouseButton1Click:Connect(function() WalkSpeed = math.max(0, WalkSpeed - 5); RefreshSpeedUI() end)
SpeedPlus.MouseButton1Click:Connect(function() WalkSpeed = math.min(150, WalkSpeed + 5); RefreshSpeedUI() end)
SprintBtn.MouseButton1Click:Connect(function() sprintEnabled = not sprintEnabled; RefreshSpeedUI() end)

local function RefreshJumpUI()
	JumpText.Text = "JUMP POWER: " .. JumpPower
	ApplyCharacterStats()
	UpdateTelemetry()
end

JumpMinus.MouseButton1Click:Connect(function() JumpPower = math.max(0, JumpPower - 15); RefreshJumpUI() end)
JumpPlus.MouseButton1Click:Connect(function() JumpPower = math.min(350, JumpPower + 15); RefreshJumpUI() end)
MegaJumpBtn.MouseButton1Click:Connect(function() JumpPower = (JumpPower == 120) and 50 or 120; RefreshJumpUI() end)

local function StopNoclip()
	noclipEnabled = false
	if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
	local char = Player.Character
	if char then
		for part, wasCollide in pairs(savedCollide) do
			if part and part.Parent and part:IsA("BasePart") then part.CanCollide = wasCollide end
		end
	end
	table.clear(savedCollide)
	NoclipBtn.Text = "NOCLIP: OFF"
	UpdateTelemetry()
end

local function StartNoclip()
	StopNoclip()
	noclipEnabled = true
	NoclipBtn.Text = "NOCLIP: ON"
	UpdateTelemetry()
	noclipConn = RunService.Stepped:Connect(function()
		if not noclipEnabled then return end
		local char = Player.Character
		if not char then return end
		for _, obj in ipairs(char:GetDescendants()) do
			if obj:IsA("BasePart") then
				if savedCollide[obj] == nil then savedCollide[obj] = obj.CanCollide end
				obj.CanCollide = false
			end
		end
	end)
end

local function clearGodConns()
	for _, c in ipairs(godConns) do
		if c and c.Connected then c:Disconnect() end
	end
	table.clear(godConns)
end

local function getGodRemote()
	local remotes = ReplicatedStorage:FindFirstChild("PoloRemotes")
	return remotes and remotes:FindFirstChild("ToggleGodMode")
end

local function healClientHumanoid(hum, forceServerPing)
	if not godEnabled or serverGodConfirmed or not hum or not hum.Parent then return end
	pcall(function()
		if hum.MaxHealth ~= math.huge then hum.MaxHealth = math.huge end
		if hum.Health < hum.MaxHealth then
			hum.Health = hum.MaxHealth
			if forceServerPing and os.clock() - lastHealPing > 0.6 then
				lastHealPing = os.clock()
				local remote = getGodRemote()
				if remote then remote:FireServer(true) end
			end
		end
	end)
end

local function protectClientHumanoid(hum)
	if not hum or not hum.Parent then return end
	if savedMaxHealth == nil then savedMaxHealth = hum.MaxHealth end
	healClientHumanoid(hum, false)

	table.insert(godConns, hum.HealthChanged:Connect(function(hp)
		if not godEnabled or serverGodConfirmed then return end
		if hp < hum.MaxHealth then healClientHumanoid(hum, true) end
	end))
	table.insert(godConns, hum:GetPropertyChangedSignal("MaxHealth"):Connect(function()
		healClientHumanoid(hum, false)
	end))
	table.insert(godConns, hum.StateChanged:Connect(function(_, newState)
		if not godEnabled or serverGodConfirmed then return end
		if newState == Enum.HumanoidStateType.Dead then
			pcall(function()
				hum:ChangeState(Enum.HumanoidStateType.Physics)
				task.defer(function()
					if godEnabled and not serverGodConfirmed and hum.Parent then
						hum:ChangeState(Enum.HumanoidStateType.Running)
						healClientHumanoid(hum, true)
					end
				end)
			end)
		end
	end))
end

local function setClientGodLock(state)
	clearGodConns()
	local _, hum = GetCharacterParts()
	if state then
		if hum then protectClientHumanoid(hum) end
		table.insert(godConns, Player.CharacterAdded:Connect(function(newChar)
			local h = newChar:WaitForChild("Humanoid", 5)
			if godEnabled and not serverGodConfirmed and h then protectClientHumanoid(h) end
		end))
		table.insert(godConns, RunService.Heartbeat:Connect(function()
			if not godEnabled or serverGodConfirmed then return end
			local _, h = GetCharacterParts()
			if h and h.Health < h.MaxHealth then healClientHumanoid(h, false) end
		end))
	elseif hum then
		pcall(function()
			hum.MaxHealth = savedMaxHealth or 100
			hum.Health = savedMaxHealth or 100
		end)
		savedMaxHealth = nil
	end
end

local function tryClickReviveButton()
	if os.clock() - lastReviveClick < 2.5 then return false end
	for _, gui in ipairs(PlayerGui:GetChildren()) do
		if gui ~= Gui and gui:IsA("ScreenGui") and gui.Enabled then
			for _, desc in ipairs(gui:GetDescendants()) do
				if desc:IsA("TextButton") and desc.Visible and desc.Active then
					local txt = string.upper(desc.Text or "")
					if string.find(txt, "REVIVE", 1, true) then
						lastReviveClick = os.clock()
						local ok = pcall(function()
							if typeof(firesignal) == "function" then
								firesignal(desc.MouseButton1Click)
							end
						end)
						return ok
					end
				end
			end
		end
	end
	return false
end

local function setAutoRevive(state)
	autoReviveEnabled = state
	AutoReviveBtn.Text = state and "AUTO-REVIVE: ON" or "AUTO-REVIVE: OFF"
	if reviveLoopConn then reviveLoopConn:Disconnect(); reviveLoopConn = nil end
	if state then
		reviveLoopConn = RunService.Heartbeat:Connect(function()
			local _, hum = GetCharacterParts()
			if hum and hum.Health <= 0 then tryClickReviveButton() end
		end)
	end
	UpdateTelemetry()
end

local function syncGodUI()
	if not godEnabled then
		GodBtn.Text = "GOD MODE: OFF"
		GodStatusLabel.Text = "GOD: OFF  •  SERVER WIPE IS AUTHORITATIVE"
	elseif serverGodConfirmed then
		GodBtn.Text = "GOD MODE: SERVER ON"
		GodStatusLabel.Text = "GOD: SERVER AUTO-HEAL ACTIVE"
	else
		GodBtn.Text = "GOD MODE: CLIENT ON"
		GodStatusLabel.Text = "GOD: CLIENT LOCK (CANNOT BLOCK SERVER PARTY WIPE)"
	end
	UpdateTelemetry()
end

local function setGodMode(desiredState)
	local remote = getGodRemote()
	if remote then
		pcall(function() remote:FireServer(desiredState) end)
		task.delay(0.45, function()
			if not serverGodConfirmed then
				godEnabled = desiredState
				godModeSource = desiredState and "CLIENT" or "OFF"
				setClientGodLock(desiredState)
				syncGodUI()
			end
		end)
	else
		serverGodConfirmed = false
		godEnabled = desiredState
		godModeSource = desiredState and "CLIENT" or "OFF"
		setClientGodLock(desiredState)
		syncGodUI()
	end
end

DiagBtn.MouseButton1Click:Connect(function()
	local hasRemote = getGodRemote() ~= nil
	local hasFiresignal = (typeof(firesignal) == "function")
	local _, hum = GetCharacterParts()
	local reviveCount = 0
	for _, gui in ipairs(PlayerGui:GetChildren()) do
		if gui ~= Gui and gui:IsA("ScreenGui") and gui.Enabled then
			for _, desc in ipairs(gui:GetDescendants()) do
				if desc:IsA("TextButton") and string.find(string.upper(desc.Text or ""), "REVIVE", 1, true) then
					reviveCount += 1
				end
			end
		end
	end
	print(string.format("[BY POLO DIAG] PoloRemote=%s | firesignal=%s | ReviveBtns=%d | HP=%s/%s",
		tostring(hasRemote), tostring(hasFiresignal), reviveCount,
		hum and tostring(hum.Health) or "nil", hum and tostring(hum.MaxHealth) or "nil"))
	GodStatusLabel.Text = string.format("DIAG: Remote=%s | firesignal=%s | Revive=%d",
		tostring(hasRemote), tostring(hasFiresignal), reviveCount)
end)

task.spawn(function()
	local remotes = ReplicatedStorage:WaitForChild("PoloRemotes", 8)
	local remote = remotes and remotes:WaitForChild("ToggleGodMode", 8)
	if remote then
		godRemoteConn = remote.OnClientEvent:Connect(function(serverState)
			serverGodConfirmed = (serverState == true)
			godEnabled = serverGodConfirmed
			godModeSource = serverGodConfirmed and "SERVER" or "OFF"
			if serverGodConfirmed then clearGodConns() end
			syncGodUI()
		end)
	end
end)

NoclipBtn.MouseButton1Click:Connect(function() if noclipEnabled then StopNoclip() else StartNoclip() end end)
GodBtn.MouseButton1Click:Connect(function() setGodMode(not godEnabled) end)
AutoReviveBtn.MouseButton1Click:Connect(function() setAutoRevive(not autoReviveEnabled) end)
Reset.MouseButton1Click:Connect(function()
	WalkSpeed = 16; JumpPower = 50; sprintEnabled = false
	StopNoclip(); setGodMode(false); setAutoRevive(false); RefreshSpeedUI(); RefreshJumpUI()
end)

-- FLIGHT PAGE
local FlyHero = CreateCard(FlyPage, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 74))
Label(FlyHero, "FLIGHT CONTROL", UDim2.fromOffset(18, 12), UDim2.fromOffset(320, 26), Color3.new(1, 1, 1), 18)
local Status = Label(FlyHero, "STATUS: FLIGHT OFF", UDim2.fromOffset(18, 40), UDim2.fromOffset(360, 20), Color3.fromRGB(190, 186, 222), 12)

local FlyMainCard = CreateCard(FlyPage, UDim2.fromOffset(0, 88), UDim2.new(1, 0, 0, 140))
local FlyButton = Button(FlyMainCard, "FLY: OFF", UDim2.fromOffset(16, 18), UDim2.new(1, -32, 0, 48), true)
local SpeedValue = Label(FlyMainCard, "FLY SPEED: 65", UDim2.fromOffset(16, 78), UDim2.fromOffset(220, 24), Color3.new(1, 1, 1), 15)
local FlyMinus = Button(FlyMainCard, "- SPEED", UDim2.new(1, -216, 0, 76), UDim2.fromOffset(96, 42), false)
local FlyPlus = Button(FlyMainCard, "+ SPEED", UDim2.new(1, -112, 0, 76), UDim2.fromOffset(96, 42), false)

local ControlsCard = CreateCard(FlyPage, UDim2.fromOffset(0, 242), UDim2.new(1, 0, 0, 100))
Label(ControlsCard, "KEYBINDS & CAMERA", UDim2.fromOffset(16, 14), UDim2.fromOffset(260, 22), Accent, 12)
Label(ControlsCard, "WASD: MOVE  |  SPACE: UP  |  SHIFT: SPRINT", UDim2.fromOffset(16, 40), UDim2.fromOffset(460, 22), Color3.fromRGB(235, 233, 248), 13)
Label(ControlsCard, "CTRL: DOWN  |  CAMERA: DIRECTION", UDim2.fromOffset(16, 64), UDim2.fromOffset(440, 22), Color3.fromRGB(175, 170, 210), 12)

local function StopFly()
	flying = false
	if flyConn then flyConn:Disconnect(); flyConn = nil end
	if velocity then velocity:Destroy(); velocity = nil end
	if orientation then orientation:Destroy(); orientation = nil end
	if attachment then attachment:Destroy(); attachment = nil end
	if humanoid and humanoid.Parent then
		humanoid.PlatformStand = false
		humanoid.AutoRotate = true
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
	FlyButton.Text = "FLY: OFF"
	Status.Text = "STATUS: FLIGHT OFF"
	UpdateTelemetry()
end

local function StartFly()
	local character, hum, hrp = GetCharacterParts()
	if not character or not hum or not hrp then return end
	humanoid, root = hum, hrp
	StopFly()

	flying = true
	humanoid.PlatformStand = true
	humanoid.AutoRotate = false

	attachment = Instance.new("Attachment"); attachment.Parent = root
	velocity = Instance.new("LinearVelocity")
	velocity.Attachment0 = attachment
	velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	velocity.MaxForce = 1000000
	velocity.VectorVelocity = Vector3.zero
	velocity.Parent = root

	orientation = Instance.new("AlignOrientation")
	orientation.Attachment0 = attachment
	orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
	orientation.MaxTorque = 1000000
	orientation.Responsiveness = 20
	orientation.Parent = root

	FlyButton.Text = "FLY: ON"
	Status.Text = "STATUS: FLIGHT ACTIVE"
	UpdateTelemetry()

	flyConn = RunService.RenderStepped:Connect(function()
		if not flying or not root or not root.Parent then StopFly(); return end
		local cam = workspace.CurrentCamera
		local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
		local dir = Vector3.zero
		if keys.W then dir += look end
		if keys.S then dir -= look end
		if keys.D then dir += right end
		if keys.A then dir -= right end
		if keys.Space then dir += Vector3.yAxis end
		if keys.LeftControl then dir -= Vector3.yAxis end
		if dir.Magnitude > 0 then dir = dir.Unit end
		local mult = (sprintEnabled or sprintHeld) and 1.5 or 1
		velocity.VectorVelocity = dir * (flySpeed * mult)
		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude > 0.01 then orientation.CFrame = CFrame.lookAt(Vector3.zero, flat.Unit) end
	end)
end

FlyButton.MouseButton1Click:Connect(function() if flying then StopFly() else StartFly() end end)
FlyMinus.MouseButton1Click:Connect(function() flySpeed = math.max(10, flySpeed - 10); SpeedValue.Text = "FLY SPEED: " .. flySpeed end)
FlyPlus.MouseButton1Click:Connect(function() flySpeed = math.min(250, flySpeed + 10); SpeedValue.Text = "FLY SPEED: " .. flySpeed end)

-- WORLD PAGE
local WorldHero = CreateCard(WorldPage, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 82))
Label(WorldHero, "BY POLO WORLD", UDim2.fromOffset(18, 12), UDim2.fromOffset(360, 28), Color3.new(1, 1, 1), 19)
Label(WorldHero, "Warp through a neon tunnel into BY POLO's sky arena.", UDim2.fromOffset(18, 44), UDim2.fromOffset(480, 22), Color3.fromRGB(195, 190, 228), 12)

local WorldCard = CreateCard(WorldPage, UDim2.fromOffset(0, 96), UDim2.new(1, 0, 0, 184))
local WorldStatus = Label(WorldCard, "LOCATION: MAIN MAP", UDim2.fromOffset(18, 18), UDim2.fromOffset(420, 24), Accent, 14)
local TpWorldBtn = Button(WorldCard, "✦ WARP TUNNEL TO BY POLO WORLD", UDim2.fromOffset(18, 56), UDim2.new(1, -36, 0, 50), true)
local ReturnBtn = Button(WorldCard, "RETURN TO PREVIOUS SPOT", UDim2.fromOffset(18, 118), UDim2.new(1, -36, 0, 46), false)

local function BuildPoloWorld()
	if poloWorldFolder and poloWorldFolder.Parent then return poloWorldFolder end
	local folder = Instance.new("Folder")
	folder.Name = "BY_POLO_WORLD"
	folder.Parent = workspace

	local base = Instance.new("Part")
	base.Name = "PoloFloor"
	base.Size = Vector3.new(180, 4, 180)
	base.Position = poloSpawnCFrame.Position - Vector3.new(0, 4, 0)
	base.Anchored = true
	base.Material = Enum.Material.Neon
	base.Color = Color3.fromRGB(24, 16, 48)
	base.Parent = folder

	local ring = Instance.new("Part")
	ring.Name = "PoloRing"
	ring.Size = Vector3.new(120, 1, 120)
	ring.Position = poloSpawnCFrame.Position - Vector3.new(0, 1.8, 0)
	ring.Anchored = true
	ring.Material = Enum.Material.ForceField
	ring.Color = Accent
	ring.Parent = folder

	for i = 1, 6 do
		local angle = (i / 6) * math.pi * 2
		local pillar = Instance.new("Part")
		pillar.Size = Vector3.new(5, 42, 5)
		pillar.Position = poloSpawnCFrame.Position + Vector3.new(math.cos(angle) * 56, 19, math.sin(angle) * 56)
		pillar.Anchored = true
		pillar.Material = Enum.Material.Neon
		pillar.Color = Color3.fromHSV((i - 1) / 6, 0.75, 1)
		pillar.Parent = folder
	end

	poloWorldFolder = folder
	return folder
end

local function PlayWarpTunnel(targetCFrame, onComplete)
	if warping then return end
	local _, hum, hrp = GetCharacterParts()
	if not hum or not hrp then return end

	warping = true
	local cam = workspace.CurrentCamera
	local origFov = cam.FieldOfView
	local startPos = hrp.Position
	local forward = hrp.CFrame.LookVector
	if forward.Magnitude < 0.1 then forward = Vector3.new(0, 0, -1) end

	local tunnel = Instance.new("Folder")
	tunnel.Name = "BY_POLO_WARP_TUNNEL"
	tunnel.Parent = workspace

	local rings = {}
	for i = 1, 10 do
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(6, 22, 22)
		p.Anchored = true
		p.CanCollide = false
		p.Material = Enum.Material.Neon
		p.Color = Color3.fromHSV((i - 1) / 10, 0.85, 1)
		p.Transparency = 0.25
		local dist = 16 + (i * 14)
		p.CFrame = CFrame.lookAt(startPos + forward * dist, startPos + forward * (dist + 10)) * CFrame.Angles(0, 0, math.rad(90))
		p.Parent = tunnel
		table.insert(rings, { part = p, dist = dist })
	end

	local wasAnchored = hrp.Anchored
	hrp.Anchored = true
	TweenService:Create(cam, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = 105 }):Play()

	local elapsed = 0
	local warpConn
	warpConn = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		local t = math.clamp(elapsed / 1.15, 0, 1)
		for idx, item in ipairs(rings) do
			local pull = item.dist - (t * 150)
			local pos = startPos + forward * math.max(4, pull)
			item.part.CFrame = CFrame.lookAt(pos, pos + forward) * CFrame.Angles(0, 0, math.rad(90) + elapsed * 3 + idx * 0.25)
		end
		if t >= 1 then
			warpConn:Disconnect()
			hrp.CFrame = targetCFrame
			hrp.Anchored = wasAnchored
			TweenService:Create(cam, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = origFov }):Play()
			tunnel:Destroy()
			warping = false
			if onComplete then onComplete() end
		end
	end)
end

TpWorldBtn.MouseButton1Click:Connect(function()
	local _, _, hrp = GetCharacterParts()
	if not hrp or warping then return end
	if not savedReturnCFrame then savedReturnCFrame = hrp.CFrame end
	BuildPoloWorld()
	WorldStatus.Text = "LOCATION: WARPING..."
	PlayWarpTunnel(poloSpawnCFrame + Vector3.new(0, 3, 0), function()
		WorldStatus.Text = "LOCATION: BY POLO WORLD"
	end)
end)

ReturnBtn.MouseButton1Click:Connect(function()
	local _, _, hrp = GetCharacterParts()
	if not hrp or not savedReturnCFrame or warping then return end
	WorldStatus.Text = "LOCATION: WARPING..."
	PlayWarpTunnel(savedReturnCFrame, function()
		WorldStatus.Text = "LOCATION: MAIN MAP"
	end)
end)

UIS.InputBegan:Connect(function(input, processed)
	if processed or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	if input.KeyCode == Enum.KeyCode.W then keys.W = true end
	if input.KeyCode == Enum.KeyCode.S then keys.S = true end
	if input.KeyCode == Enum.KeyCode.A then keys.A = true end
	if input.KeyCode == Enum.KeyCode.D then keys.D = true end
	if input.KeyCode == Enum.KeyCode.Space then keys.Space = true end
	if input.KeyCode == Enum.KeyCode.LeftControl then keys.LeftControl = true end
	if input.KeyCode == Enum.KeyCode.LeftShift then sprintHeld = true; ApplyCharacterStats(); UpdateTelemetry() end
end)

UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.W then keys.W = false end
	if input.KeyCode == Enum.KeyCode.S then keys.S = false end
	if input.KeyCode == Enum.KeyCode.A then keys.A = false end
	if input.KeyCode == Enum.KeyCode.D then keys.D = false end
	if input.KeyCode == Enum.KeyCode.Space then keys.Space = false end
	if input.KeyCode == Enum.KeyCode.LeftControl then keys.LeftControl = false end
	if input.KeyCode == Enum.KeyCode.LeftShift then sprintHeld = false; ApplyCharacterStats(); UpdateTelemetry() end
end)

local VisualCard = CreateCard(VisualPage, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 260))
Label(VisualCard, "CUSTOMIZE YOUR HUB", UDim2.fromOffset(18, 16), UDim2.fromOffset(320, 28), Color3.new(1, 1, 1), 18)
local ThemeNameLabel = Label(VisualCard, "ACTIVE THEME: " .. ThemePalette[ThemeIndex].Name, UDim2.fromOffset(18, 46), UDim2.fromOffset(360, 22), Accent, 13)
local ThemeButton = Button(VisualCard, "CHANGE THEME", UDim2.fromOffset(18, 86), UDim2.new(0.5, -24, 0, 46), true)
local RainbowBtn = Button(VisualCard, "RAINBOW: ON", UDim2.new(0.5, 6, 0, 86), UDim2.new(0.5, -24, 0, 46), false)

local SwatchRow = Instance.new("Frame")
SwatchRow.Size = UDim2.new(1, -36, 0, 36)
SwatchRow.Position = UDim2.fromOffset(18, 152)
SwatchRow.BackgroundTransparency = 1
SwatchRow.Parent = VisualCard

local function SetRainbow(state)
	rainbowEnabled = state
	RainbowBtn.Text = state and "RAINBOW: ON" or "RAINBOW: OFF"
	MainRainbow.Enabled = state
	MiniRainbow.Enabled = state
	if not state then
		MainStroke.Color = Accent
		MiniStroke.Color = Accent
	end
end

local RainbowSeq = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 70, 130)),
	ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 175, 50)),
	ColorSequenceKeypoint.new(0.40, Color3.fromRGB(70, 255, 165)),
	ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 195, 255)),
	ColorSequenceKeypoint.new(0.80, Color3.fromRGB(155, 85, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 70, 130)),
})
MainRainbow.Color = RainbowSeq
MiniRainbow.Color = RainbowSeq

rainbowConn = RunService.RenderStepped:Connect(function(dt)
	if not rainbowEnabled then return end
	local rot = (MainRainbow.Rotation + dt * 110) % 360
	MainRainbow.Rotation = rot
	MiniRainbow.Rotation = rot
end)

local function ApplyTheme(index)
	ThemeIndex = index
	Accent = ThemePalette[ThemeIndex].Accent
	Soft = ThemePalette[ThemeIndex].Soft

	if not rainbowEnabled then MainStroke.Color = Accent end
	Badge.BackgroundColor3 = Soft; BadgeStroke.Color = Accent; BadgeIcon.TextColor3 = Accent
	Sub.TextColor3 = Accent; QuickThemeBtn.BackgroundColor3 = Soft; QuickStroke.Color = Accent
	SideCard.BackgroundColor3 = Soft; SideCardStroke.Color = Accent
	ThemeNameLabel.Text = "ACTIVE THEME: " .. ThemePalette[ThemeIndex].Name
	ThemeNameLabel.TextColor3 = Accent
	WorldStatus.TextColor3 = Accent

	for _, item in ipairs(PrimaryStrokes) do
		item.Button.BackgroundColor3 = Soft
		item.Stroke.Color = Accent
	end
	for _, info in pairs(TabButtons) do info.Bar.BackgroundColor3 = Accent end
	for name, page in pairs(Pages) do if page.Visible then Switch(name) end end
end

for i, palette in ipairs(ThemePalette) do
	local dot = Instance.new("TextButton")
	dot.Size = UDim2.fromOffset(34, 34)
	dot.Position = UDim2.fromOffset((i - 1) * 44, 0)
	dot.BackgroundColor3 = palette.Accent
	dot.Text = ""
	dot.AutoButtonColor = false
	dot.Parent = SwatchRow
	Corner(dot, 17)
	Stroke(dot, Color3.new(1, 1, 1), 1.5, 0.55)
	dot.MouseButton1Click:Connect(function() ApplyTheme(i) end)
end

local function CycleTheme() ApplyTheme(ThemeIndex % #ThemePalette + 1) end
ThemeButton.MouseButton1Click:Connect(CycleTheme)
QuickThemeBtn.MouseButton1Click:Connect(CycleTheme)
RainbowBtn.MouseButton1Click:Connect(function() SetRainbow(not rainbowEnabled) end)

local SettingsCard = CreateCard(SettingsPage, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 230))
Label(SettingsCard, "HUB SETTINGS", UDim2.fromOffset(18, 16), UDim2.fromOffset(320, 28), Color3.new(1, 1, 1), 18)
local Minimize = Button(SettingsCard, "MINIMIZE HUB", UDim2.fromOffset(18, 64), UDim2.new(1, -36, 0, 46), false)
local Exit = Button(SettingsCard, "EXIT HUB", UDim2.fromOffset(18, 120), UDim2.new(1, -36, 0, 46), false)
Label(SettingsCard, "BY POLO  •  V3.10.1", UDim2.fromOffset(18, 182), UDim2.fromOffset(320, 26), Color3.fromRGB(165, 160, 200), 13)

local function MinimizeHub() Main.Visible = false; Mini.Visible = true end
local function RestoreHub() Mini.Visible = false; Main.Visible = true end

Minimize.MouseButton1Click:Connect(MinimizeHub)
MiniTop.MouseButton1Click:Connect(MinimizeHub)
CloseTop.MouseButton1Click:Connect(MinimizeHub)
Mini.MouseButton1Click:Connect(RestoreHub)

Exit.MouseButton1Click:Connect(function()
	StopFly(); StopNoclip(); clearGodConns(); setAutoRevive(false)
	if rainbowConn then rainbowConn:Disconnect() end
	if godRemoteConn then godRemoteConn:Disconnect() end
	if poloWorldFolder then poloWorldFolder:Destroy() end
	local tunnel = workspace:FindFirstChild("BY_POLO_WARP_TUNNEL")
	if tunnel then tunnel:Destroy() end
	Gui:Destroy()
end)

local dragging, dragStart, startPosition
Top.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true; dragStart = input.Position; startPosition = Main.Position
	end
end)
UIS.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		Main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
	end
end)
UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

Player.CharacterAdded:Connect(function()
	StopFly(); StopNoclip()
	task.wait(0.5)
	ApplyCharacterStats(); UpdateTelemetry()
end)

SetRainbow(true)
Main.Size = UDim2.fromOffset(0, 0)
TweenService:Create(Main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = MAIN_SIZE }):Play()

RefreshSpeedUI(); RefreshJumpUI(); syncGodUI(); Switch("PLAYER")
print("BY POLO HUB V3.10.1 LOADED!")
