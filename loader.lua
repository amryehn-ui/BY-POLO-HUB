--[[
    BY POLO HUB V3.2
    Flight | Fast Run | High Jump | Noclip | Draggable | Minimize | Themes
    Created by POLO
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("BY_POLO_HUB")
if old then old:Destroy() end

-- STATE
local flying = false
local flySpeed = 65
local keys = {}

local WalkSpeed = 16
local SprintSpeed = 48
local sprintEnabled = false
local sprintHeld = false

local JumpPower = 50
local noclipEnabled = false

local flyConn
local noclipConn
local attachment
local velocity
local orientation
local humanoid
local root
local savedCollide = {}

local ThemePalette = {
	{
		Name = "Violet Pulse",
		Accent = Color3.fromRGB(145, 75, 255),
		AccentEnd = Color3.fromRGB(196, 77, 255),
		Soft = Color3.fromRGB(62, 34, 118),
	},
	{
		Name = "Cyber Blue",
		Accent = Color3.fromRGB(0, 170, 255),
		AccentEnd = Color3.fromRGB(92, 110, 255),
		Soft = Color3.fromRGB(22, 62, 112),
	},
	{
		Name = "Neon Rose",
		Accent = Color3.fromRGB(255, 70, 130),
		AccentEnd = Color3.fromRGB(168, 65, 255),
		Soft = Color3.fromRGB(108, 28, 72),
	},
	{
		Name = "Emerald Mint",
		Accent = Color3.fromRGB(0, 210, 150),
		AccentEnd = Color3.fromRGB(0, 165, 215),
		Soft = Color3.fromRGB(18, 86, 74),
	},
	{
		Name = "Amber Sunset",
		Accent = Color3.fromRGB(255, 160, 50),
		AccentEnd = Color3.fromRGB(255, 78, 120),
		Soft = Color3.fromRGB(106, 62, 22),
	},
}

local ThemeIndex = 1
local CurrentTheme = ThemePalette[ThemeIndex]
local Accent = CurrentTheme.Accent

local Gui = Instance.new("ScreenGui")
Gui.Name = "BY_POLO_HUB"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PlayerGui

-- HELPERS
local function Corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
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

local function Gradient(parent, c1, c2, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1),
		ColorSequenceKeypoint.new(1, c2),
	})
	g.Rotation = rotation or 0
	g.Parent = parent
	return g
end

local function GetCharacterParts()
	local char = Player.Character
	if not char then return nil, nil, nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	return char, hum, hrp
end

-- MAIN WINDOW
local MAIN_SIZE = UDim2.fromOffset(780, 460)

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = MAIN_SIZE
Main.Position = UDim2.new(0.5, -390, 0.5, -230)
Main.BackgroundColor3 = Color3.fromRGB(15, 13, 28)
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = Gui
Corner(Main, 18)
local MainStroke = Stroke(Main, CurrentTheme.Accent, 1.5, 0.25)

-- TOP BAR
local Top = Instance.new("Frame")
Top.Name = "Top"
Top.Size = UDim2.new(1, 0, 0, 62)
Top.BackgroundColor3 = Color3.fromRGB(22, 19, 39)
Top.BorderSizePixel = 0
Top.ZIndex = 2
Top.Parent = Main
Corner(Top, 18)

local TopMask = Instance.new("Frame")
TopMask.Size = UDim2.new(1, 0, 0, 18)
TopMask.Position = UDim2.new(0, 0, 1, -18)
TopMask.BackgroundColor3 = Color3.fromRGB(22, 19, 39)
TopMask.BorderSizePixel = 0
TopMask.ZIndex = 2
TopMask.Parent = Top

local TopLine = Instance.new("Frame")
TopLine.Size = UDim2.new(1, 0, 0, 1)
TopLine.Position = UDim2.new(0, 0, 1, -1)
TopLine.BackgroundColor3 = Color3.fromRGB(52, 42, 88)
TopLine.BorderSizePixel = 0
TopLine.ZIndex = 3
TopLine.Parent = Top

local BrandBadge = Instance.new("Frame")
BrandBadge.Size = UDim2.fromOffset(36, 36)
BrandBadge.Position = UDim2.fromOffset(16, 13)
BrandBadge.BackgroundColor3 = Color3.new(1, 1, 1)
BrandBadge.BorderSizePixel = 0
BrandBadge.ZIndex = 3
BrandBadge.Parent = Top
Corner(BrandBadge, 10)
local BrandGrad = Gradient(BrandBadge, CurrentTheme.Accent, CurrentTheme.AccentEnd, 135)

local BrandIcon = Instance.new("TextLabel")
BrandIcon.Size = UDim2.fromScale(1, 1)
BrandIcon.BackgroundTransparency = 1
BrandIcon.Text = "✦"
BrandIcon.TextColor3 = Color3.new(1, 1, 1)
BrandIcon.Font = Enum.Font.GothamBlack
BrandIcon.TextSize = 18
BrandIcon.ZIndex = 4
BrandIcon.Parent = BrandBadge

local Title = Instance.new("TextLabel")
Title.Size = UDim2.fromOffset(190, 26)
Title.Position = UDim2.fromOffset(62, 9)
Title.BackgroundTransparency = 1
Title.Text = "BY POLO"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 20
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 3
Title.Parent = Top

local Sub = Instance.new("TextLabel")
Sub.Size = UDim2.fromOffset(240, 16)
Sub.Position = UDim2.fromOffset(63, 35)
Sub.BackgroundTransparency = 1
Sub.Text = "PREMIUM HUB  •  VERSION 3.2"
Sub.TextColor3 = CurrentTheme.Accent
Sub.Font = Enum.Font.GothamBold
Sub.TextSize = 10
Sub.TextXAlignment = Enum.TextXAlignment.Left
Sub.ZIndex = 3
Sub.Parent = Top

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.fromOffset(195, 34)
SearchBox.Position = UDim2.new(0.5, -60, 0.5, -17)
SearchBox.BackgroundColor3 = Color3.fromRGB(32, 28, 54)
SearchBox.PlaceholderText = "Jump to tab..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(145, 138, 178)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.new(1, 1, 1)
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 12
SearchBox.ClearTextOnFocus = false
SearchBox.ZIndex = 3
SearchBox.Parent = Top
Corner(SearchBox, 17)
Stroke(SearchBox, Color3.fromRGB(66, 55, 108), 1, 0.35)

local function MakeTopAction(text, offsetX, bg, textColor)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(36, 34)
	btn.Position = UDim2.new(1, offsetX, 0.5, -17)
	btn.BackgroundColor3 = bg
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 4
	btn.Parent = Top
	Corner(btn, 10)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = textColor
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 14
	lbl.ZIndex = 5
	lbl.Parent = btn
	return btn
end

local QuickPill = Instance.new("TextButton")
QuickPill.Size = UDim2.fromOffset(112, 34)
QuickPill.Position = UDim2.new(1, -206, 0.5, -17)
QuickPill.BackgroundColor3 = Color3.new(1, 1, 1)
QuickPill.Text = ""
QuickPill.AutoButtonColor = false
QuickPill.ZIndex = 4
QuickPill.Parent = Top
Corner(QuickPill, 17)
local QuickGrad = Gradient(QuickPill, CurrentTheme.Accent, CurrentTheme.AccentEnd, 0)

local QuickPillText = Instance.new("TextLabel")
QuickPillText.Size = UDim2.fromScale(1, 1)
QuickPillText.BackgroundTransparency = 1
QuickPillText.Text = "✦ Theme"
QuickPillText.TextColor3 = Color3.new(1, 1, 1)
QuickPillText.Font = Enum.Font.GothamBold
QuickPillText.TextSize = 12
QuickPillText.ZIndex = 5
QuickPillText.Parent = QuickPill

local MiniTop = MakeTopAction("—", -90, Color3.fromRGB(35, 31, 58), Color3.fromRGB(225, 222, 245))
local CloseTop = MakeTopAction("✕", -48, Color3.fromRGB(54, 28, 52), Color3.fromRGB(255, 140, 175))

-- MINIMIZED BUTTON (explicit text layer so never blank)
local Mini = Instance.new("TextButton")
Mini.Name = "BYPOLO_MINI"
Mini.Size = UDim2.fromOffset(152, 42)
Mini.Position = UDim2.new(0.5, -76, 0, 14)
Mini.BackgroundColor3 = Color3.new(1, 1, 1)
Mini.Text = ""
Mini.Visible = false
Mini.AutoButtonColor = false
Mini.ZIndex = 20
Mini.Parent = Gui
Corner(Mini, 14)
local MiniGrad = Gradient(Mini, CurrentTheme.Accent, CurrentTheme.AccentEnd, 90)
Stroke(Mini, Color3.fromRGB(235, 215, 255), 1.2, 0.45)

local MiniText = Instance.new("TextLabel")
MiniText.Size = UDim2.fromScale(1, 1)
MiniText.BackgroundTransparency = 1
MiniText.Text = "✦ BY POLO"
MiniText.TextColor3 = Color3.new(1, 1, 1)
MiniText.Font = Enum.Font.GothamBlack
MiniText.TextSize = 14
MiniText.ZIndex = 21
MiniText.Parent = Mini

-- SIDEBAR
local Side = Instance.new("Frame")
Side.Size = UDim2.new(0, 192, 1, -78)
Side.Position = UDim2.fromOffset(12, 70)
Side.BackgroundColor3 = Color3.fromRGB(20, 17, 36)
Side.BorderSizePixel = 0
Side.Parent = Main
Corner(Side, 14)
Stroke(Side, Color3.fromRGB(48, 39, 82), 1, 0.4)

local SideTitle = Instance.new("TextLabel")
SideTitle.Size = UDim2.new(1, -24, 0, 22)
SideTitle.Position = UDim2.fromOffset(14, 12)
SideTitle.BackgroundTransparency = 1
SideTitle.Text = "NAVIGATION"
SideTitle.TextColor3 = Color3.fromRGB(132, 124, 168)
SideTitle.Font = Enum.Font.GothamBold
SideTitle.TextSize = 10
SideTitle.TextXAlignment = Enum.TextXAlignment.Left
SideTitle.Parent = Side

local SideCard = Instance.new("Frame")
SideCard.Size = UDim2.new(1, -20, 0, 112)
SideCard.Position = UDim2.new(0, 10, 1, -122)
SideCard.BackgroundColor3 = Color3.new(1, 1, 1)
SideCard.BorderSizePixel = 0
SideCard.Parent = Side
Corner(SideCard, 12)
Gradient(SideCard, CurrentTheme.Soft, Color3.fromRGB(28, 22, 52), 135)
local SideCardStroke = Stroke(SideCard, CurrentTheme.Accent, 1, 0.45)

local SideCardTitle = Instance.new("TextLabel")
SideCardTitle.Size = UDim2.new(1, -16, 0, 22)
SideCardTitle.Position = UDim2.fromOffset(10, 10)
SideCardTitle.BackgroundTransparency = 1
SideCardTitle.Text = "LIVE TELEMETRY"
SideCardTitle.TextColor3 = Color3.new(1, 1, 1)
SideCardTitle.Font = Enum.Font.GothamBlack
SideCardTitle.TextSize = 12
SideCardTitle.TextXAlignment = Enum.TextXAlignment.Left
SideCardTitle.ZIndex = 3
SideCardTitle.Parent = SideCard

local SideTelemetry = Instance.new("TextLabel")
SideTelemetry.Size = UDim2.new(1, -16, 0, 68)
SideTelemetry.Position = UDim2.fromOffset(10, 34)
SideTelemetry.BackgroundTransparency = 1
SideTelemetry.Text = "Fly: OFF  •  Noclip: OFF\nRun: 16  •  Jump: 50"
SideTelemetry.TextColor3 = Color3.fromRGB(228, 222, 255)
SideTelemetry.Font = Enum.Font.GothamMedium
SideTelemetry.TextSize = 11
SideTelemetry.TextXAlignment = Enum.TextXAlignment.Left
SideTelemetry.TextYAlignment = Enum.TextYAlignment.Top
SideTelemetry.ZIndex = 3
SideTelemetry.Parent = SideCard

-- CONTENT
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -224, 1, -78)
Content.Position = UDim2.fromOffset(214, 70)
Content.BackgroundTransparency = 1
Content.Parent = Main

-- UI BUILDERS
local function CreateCard(parent, pos, size)
	local card = Instance.new("Frame")
	card.Size = size
	card.Position = pos
	card.BackgroundColor3 = Color3.fromRGB(24, 21, 43)
	card.BorderSizePixel = 0
	card.Parent = parent
	Corner(card, 14)
	Stroke(card, Color3.fromRGB(56, 45, 96), 1, 0.35)
	return card
end

local function Button(parent, text, pos, size, isPrimary)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = pos
	b.BackgroundColor3 = isPrimary and Color3.new(1, 1, 1) or Color3.fromRGB(36, 31, 62)
	b.Text = ""
	b.AutoButtonColor = false
	b.ZIndex = 2
	b.Parent = parent
	Corner(b, 10)

	local grad
	if isPrimary then
		grad = Gradient(b, CurrentTheme.Accent, CurrentTheme.AccentEnd, 0)
	else
		Stroke(b, Color3.fromRGB(70, 58, 118), 1, 0.45)
	end

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 13
	lbl.ZIndex = 3
	lbl.Parent = b

	b.MouseEnter:Connect(function()
		if not isPrimary then
			TweenService:Create(b, TweenInfo.new(0.16), {
				BackgroundColor3 = CurrentTheme.Soft
			}):Play()
		end
	end)

	b.MouseLeave:Connect(function()
		if not isPrimary then
			TweenService:Create(b, TweenInfo.new(0.16), {
				BackgroundColor3 = Color3.fromRGB(36, 31, 62)
			}):Play()
		end
	end)

	return b, grad, lbl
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
	l.ZIndex = 3
	l.Parent = parent
	return l
end

-- PAGES & TABS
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
local VisualPage = CreatePage("VISUALS")
local SettingsPage = CreatePage("SETTINGS")

local function Switch(name)
	for n, p in pairs(Pages) do
		p.Visible = (n == name)
	end
	for n, info in pairs(TabButtons) do
		local active = (n == name)
		info.Button.BackgroundColor3 = active and Color3.new(1, 1, 1) or Color3.fromRGB(27, 23, 47)
		info.Gradient.Enabled = active
		info.Stroke.Enabled = not active
		info.Label.TextColor3 = active and Color3.new(1, 1, 1) or Color3.fromRGB(185, 180, 215)
	end
end

local TabIcons = {
	PLAYER = "⚡",
	FLY = "🕊️",
	VISUALS = "🎨",
	SETTINGS = "⚙️",
}

local function Tab(name, y)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -20, 0, 40)
	b.Position = UDim2.fromOffset(10, y)
	b.BackgroundColor3 = Color3.fromRGB(27, 23, 47)
	b.Text = ""
	b.AutoButtonColor = false
	b.ZIndex = 2
	b.Parent = Side
	Corner(b, 10)

	local grad = Gradient(b, CurrentTheme.Accent, CurrentTheme.AccentEnd, 0)
	grad.Enabled = false
	local st = Stroke(b, Color3.fromRGB(60, 49, 100), 1, 0.5)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -14, 1, 0)
	lbl.Position = UDim2.fromOffset(14, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = (TabIcons[name] or "•") .. "  " .. name
	lbl.TextColor3 = Color3.fromRGB(185, 180, 215)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 3
	lbl.Parent = b

	TabButtons[name] = {
		Button = b,
		Gradient = grad,
		Stroke = st,
		Label = lbl,
	}

	b.MouseButton1Click:Connect(function()
		Switch(name)
	end)
end

Tab("PLAYER", 40)
Tab("FLY", 88)
Tab("VISUALS", 136)
Tab("SETTINGS", 184)

SearchBox.FocusLost:Connect(function()
	local q = string.upper(SearchBox.Text)
	for name in pairs(Pages) do
		if q ~= "" and string.find(name, q, 1, true) then
			Switch(name)
			break
		end
	end
end)

-- TELEMETRY & MOVEMENT APPLY
local function GetActiveWalkSpeed()
	if sprintEnabled or sprintHeld then
		return math.max(WalkSpeed, SprintSpeed)
	end
	return WalkSpeed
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
		"Fly: %s  •  Noclip: %s\nRun: %d  •  Jump: %d",
		flying and "ON" or "OFF",
		noclipEnabled and "ON" or "OFF",
		GetActiveWalkSpeed(),
		JumpPower
	)
end

-- PLAYER PAGE (Fast Run, High Jump, Noclip)
local PlayerHero = CreateCard(PlayerPage, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 68))
Gradient(PlayerHero, CurrentTheme.Soft, Color3.fromRGB(29, 23, 56), 90)
Label(PlayerHero, "PLAYER CONTROL", UDim2.fromOffset(18, 10), UDim2.fromOffset(320, 26), Color3.new(1, 1, 1), 18)
Label(PlayerHero, "Fast run, high jump & wall noclip (Shift = Sprint).", UDim2.fromOffset(18, 36), UDim2.fromOffset(480, 20), Color3.fromRGB(205, 198, 238), 12)

local SpeedCard = CreateCard(PlayerPage, UDim2.fromOffset(0, 80), UDim2.new(0.5, -6, 0, 146))
local JumpCard = CreateCard(PlayerPage, UDim2.new(0.5, 6, 0, 80), UDim2.new(0.5, -6, 0, 146))

local SpeedText = Label(SpeedCard, "WALK SPEED: 16", UDim2.fromOffset(16, 14), UDim2.fromOffset(220, 26), Color3.new(1, 1, 1), 15)
local SprintSub = Label(SpeedCard, "SPRINT: 48 (OFF)", UDim2.fromOffset(16, 40), UDim2.fromOffset(220, 20), Color3.fromRGB(185, 180, 225), 11)
local SpeedMinus = Button(SpeedCard, "- SPEED", UDim2.fromOffset(14, 86), UDim2.new(0.33, -12, 0, 44), false)
local SpeedPlus = Button(SpeedCard, "+ SPEED", UDim2.new(0.33, 2, 0, 86), UDim2.new(0.33, -12, 0, 44), false)
local SprintBtn, _, SprintLbl = Button(SpeedCard, "SPRINT", UDim2.new(0.66, 4, 0, 86), UDim2.new(0.34, -18, 0, 44), false)

local JumpText = Label(JumpCard, "JUMP POWER: 50", UDim2.fromOffset(16, 14), UDim2.fromOffset(220, 26), Color3.new(1, 1, 1), 15)
local JumpSub = Label(JumpCard, "HIGH JUMP READY", UDim2.fromOffset(16, 40), UDim2.fromOffset(220, 20), Color3.fromRGB(185, 180, 225), 11)
local JumpMinus = Button(JumpCard, "- JUMP", UDim2.fromOffset(14, 86), UDim2.new(0.33, -12, 0, 44), false)
local JumpPlus = Button(JumpCard, "+ JUMP", UDim2.new(0.33, 2, 0, 86), UDim2.new(0.33, -12, 0, 44), false)
local MegaJumpBtn = Button(JumpCard, "120", UDim2.new(0.66, 4, 0, 86), UDim2.new(0.34, -18, 0, 44), false)

local ActionsCard = CreateCard(PlayerPage, UDim2.fromOffset(0, 238), UDim2.new(1, 0, 0, 134))
local NoclipBtn, NoclipGrad, NoclipLbl = Button(ActionsCard, "NOCLIP (WALLS): OFF", UDim2.fromOffset(16, 16), UDim2.new(1, -32, 0, 46), false)
local Reset, ResetGrad = Button(ActionsCard, "RESET DEFAULTS", UDim2.fromOffset(16, 72), UDim2.new(1, -32, 0, 46), true)

local function RefreshSpeedUI()
	SpeedText.Text = "WALK SPEED: " .. WalkSpeed
	SprintSub.Text = string.format("SPRINT: %d (%s)", SprintSpeed, sprintEnabled and "ON" or "OFF")
	SprintLbl.Text = sprintEnabled and "SPRINT: ON" or "SPRINT"
	ApplyCharacterStats()
	UpdateTelemetry()
end

SpeedMinus.MouseButton1Click:Connect(function()
	WalkSpeed = math.max(0, WalkSpeed - 5)
	RefreshSpeedUI()
end)

SpeedPlus.MouseButton1Click:Connect(function()
	WalkSpeed = math.min(150, WalkSpeed + 5)
	RefreshSpeedUI()
end)

SprintBtn.MouseButton1Click:Connect(function()
	sprintEnabled = not sprintEnabled
	RefreshSpeedUI()
end)

local function RefreshJumpUI()
	JumpText.Text = "JUMP POWER: " .. JumpPower
	ApplyCharacterStats()
	UpdateTelemetry()
end

JumpMinus.MouseButton1Click:Connect(function()
	JumpPower = math.max(0, JumpPower - 15)
	RefreshJumpUI()
end)

JumpPlus.MouseButton1Click:Connect(function()
	JumpPower = math.min(350, JumpPower + 15)
	RefreshJumpUI()
end)

MegaJumpBtn.MouseButton1Click:Connect(function()
	JumpPower = (JumpPower == 120) and 50 or 120
	RefreshJumpUI()
end)

-- NOCLIP (PASS THROUGH WALLS)
local function StopNoclip()
	noclipEnabled = false
	if noclipConn then
		noclipConn:Disconnect()
		noclipConn = nil
	end
	local char = Player.Character
	if char then
		for part, wasCollide in pairs(savedCollide) do
			if part and part.Parent and part:IsA("BasePart") then
				part.CanCollide = wasCollide
			end
		end
	end
	table.clear(savedCollide)
	NoclipLbl.Text = "NOCLIP (WALLS): OFF"
	UpdateTelemetry()
end

local function StartNoclip()
	StopNoclip()
	noclipEnabled = true
	NoclipLbl.Text = "NOCLIP (WALLS): ON"
	UpdateTelemetry()

	noclipConn = RunService.Stepped:Connect(function()
		if not noclipEnabled then return end
		local char = Player.Character
		if not char then return end
		for _, obj in ipairs(char:GetDescendants()) do
			if obj:IsA("BasePart") then
				if savedCollide[obj] == nil then
					savedCollide[obj] = obj.CanCollide
				end
				obj.CanCollide = false
			end
		end
	end)
end

NoclipBtn.MouseButton1Click:Connect(function()
	if noclipEnabled then
		StopNoclip()
	else
		StartNoclip()
	end
end)

Reset.MouseButton1Click:Connect(function()
	WalkSpeed = 16
	JumpPower = 50
	sprintEnabled = false
	StopNoclip()
	RefreshSpeedUI()
	RefreshJumpUI()
end)

-- FLIGHT PAGE
local FlyHero = CreateCard(FlyPage, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 74))
Gradient(FlyHero, CurrentTheme.Soft, Color3.fromRGB(29, 23, 56), 90)
Label(FlyHero, "FLIGHT CONTROL", UDim2.fromOffset(18, 12), UDim2.fromOffset(320, 26), Color3.new(1, 1, 1), 18)
local Status = Label(FlyHero, "STATUS: FLIGHT OFF", UDim2.fromOffset(18, 40), UDim2.fromOffset(360, 20), Color3.fromRGB(205, 198, 238), 12)

local FlyMainCard = CreateCard(FlyPage, UDim2.fromOffset(0, 88), UDim2.new(1, 0, 0, 140))
local FlyButton, FlyGrad, FlyLbl = Button(FlyMainCard, "FLY: OFF", UDim2.fromOffset(16, 18), UDim2.new(1, -32, 0, 48), true)
local SpeedValue = Label(FlyMainCard, "FLY SPEED: 65", UDim2.fromOffset(16, 78), UDim2.fromOffset(220, 24), Color3.new(1, 1, 1), 15)
local FlyMinus = Button(FlyMainCard, "- SPEED", UDim2.new(1, -216, 0, 76), UDim2.fromOffset(96, 42), false)
local FlyPlus = Button(FlyMainCard, "+ SPEED", UDim2.new(1, -112, 0, 76), UDim2.fromOffset(96, 42), false)

local ControlsCard = CreateCard(FlyPage, UDim2.fromOffset(0, 242), UDim2.new(1, 0, 0, 100))
Label(ControlsCard, "KEYBINDS & CAMERA", UDim2.fromOffset(16, 14), UDim2.fromOffset(260, 22), CurrentTheme.Accent, 12)
Label(ControlsCard, "WASD: MOVE  |  SPACE: UP  |  SHIFT: SPRINT", UDim2.fromOffset(16, 40), UDim2.fromOffset(460, 22), Color3.fromRGB(235, 233, 248), 13)
Label(ControlsCard, "CTRL: DOWN  |  CAMERA: DIRECTION", UDim2.fromOffset(16, 64), UDim2.fromOffset(440, 22), Color3.fromRGB(185, 180, 215), 12)

local function StopFly()
	flying = false

	if flyConn then
		flyConn:Disconnect()
		flyConn = nil
	end

	if velocity then velocity:Destroy() velocity = nil end
	if orientation then orientation:Destroy() orientation = nil end
	if attachment then attachment:Destroy() attachment = nil end

	if humanoid and humanoid.Parent then
		humanoid.PlatformStand = false
		humanoid.AutoRotate = true
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end

	FlyLbl.Text = "FLY: OFF"
	Status.Text = "STATUS: FLIGHT OFF"
	UpdateTelemetry()
end

local function StartFly()
	local character, hum, hrp = GetCharacterParts()
	if not character or not hum or not hrp then return end

	humanoid = hum
	root = hrp

	StopFly()

	flying = true
	humanoid.PlatformStand = true
	humanoid.AutoRotate = false

	attachment = Instance.new("Attachment")
	attachment.Parent = root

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

	FlyLbl.Text = "FLY: ON"
	Status.Text = "STATUS: FLIGHT ACTIVE"
	UpdateTelemetry()

	flyConn = RunService.RenderStepped:Connect(function()
		if not flying or not root or not root.Parent then
			StopFly()
			return
		end

		local cam = workspace.CurrentCamera
		local look = cam.CFrame.LookVector
		local right = cam.CFrame.RightVector

		local direction = Vector3.zero
		if keys.W then direction += look end
		if keys.S then direction -= look end
		if keys.D then direction += right end
		if keys.A then direction -= right end
		if keys.Space then direction += Vector3.yAxis end
		if keys.LeftControl then direction -= Vector3.yAxis end

		if direction.Magnitude > 0 then
			direction = direction.Unit
		end

		local speedMult = (sprintEnabled or sprintHeld) and 1.5 or 1
		velocity.VectorVelocity = direction * (flySpeed * speedMult)

		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude > 0.01 then
			orientation.CFrame = CFrame.lookAt(Vector3.zero, flat.Unit)
		end
	end)
end

FlyButton.MouseButton1Click:Connect(function()
	if flying then StopFly() else StartFly() end
end)

FlyMinus.MouseButton1Click:Connect(function()
	flySpeed = math.max(10, flySpeed - 10)
	SpeedValue.Text = "FLY SPEED: " .. flySpeed
end)

FlyPlus.MouseButton1Click:Connect(function()
	flySpeed = math.min(250, flySpeed + 10)
	SpeedValue.Text = "FLY SPEED: " .. flySpeed
end)

-- KEYBOARD
UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.UserInputType == Enum.UserInputType.Keyboard then
		if input.KeyCode == Enum.KeyCode.W then keys.W = true end
		if input.KeyCode == Enum.KeyCode.S then keys.S = true end
		if input.KeyCode == Enum.KeyCode.A then keys.A = true end
		if input.KeyCode == Enum.KeyCode.D then keys.D = true end
		if input.KeyCode == Enum.KeyCode.Space then keys.Space = true end
		if input.KeyCode == Enum.KeyCode.LeftControl then keys.LeftControl = true end
		if input.KeyCode == Enum.KeyCode.LeftShift then
			sprintHeld = true
			ApplyCharacterStats()
			UpdateTelemetry()
		end
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.W then keys.W = false end
	if input.KeyCode == Enum.KeyCode.S then keys.S = false end
	if input.KeyCode == Enum.KeyCode.A then keys.A = false end
	if input.KeyCode == Enum.KeyCode.D then keys.D = false end
	if input.KeyCode == Enum.KeyCode.Space then keys.Space = false end
	if input.KeyCode == Enum.KeyCode.LeftControl then keys.LeftControl = false end
	if input.KeyCode == Enum.KeyCode.LeftShift then
		sprintHeld = false
		ApplyCharacterStats()
		UpdateTelemetry()
	end
end)

-- VISUAL THEMES
local VisualCard = CreateCard(VisualPage, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 210))
Label(VisualCard, "CUSTOMIZE YOUR HUB", UDim2.fromOffset(18, 16), UDim2.fromOffset(320, 28), Color3.new(1, 1, 1), 18)
local ThemeNameLabel = Label(VisualCard, "ACTIVE THEME: " .. CurrentTheme.Name, UDim2.fromOffset(18, 46), UDim2.fromOffset(360, 22), CurrentTheme.Accent, 13)
local ThemeButton, ThemeBtnGrad = Button(VisualCard, "CHANGE THEME", UDim2.fromOffset(18, 86), UDim2.fromOffset(250, 48), true)

local SwatchRow = Instance.new("Frame")
SwatchRow.Size = UDim2.new(1, -36, 0, 36)
SwatchRow.Position = UDim2.fromOffset(18, 152)
SwatchRow.BackgroundTransparency = 1
SwatchRow.Parent = VisualCard

local function ApplyTheme(index)
	ThemeIndex = index
	CurrentTheme = ThemePalette[ThemeIndex]
	Accent = CurrentTheme.Accent

	Sub.TextColor3 = Accent
	MainStroke.Color = Accent
	SideCardStroke.Color = Accent
	ThemeNameLabel.Text = "ACTIVE THEME: " .. CurrentTheme.Name
	ThemeNameLabel.TextColor3 = Accent

	local seq = ColorSequence.new({
		ColorSequenceKeypoint.new(0, CurrentTheme.Accent),
		ColorSequenceKeypoint.new(1, CurrentTheme.AccentEnd),
	})

	BrandGrad.Color = seq
	QuickGrad.Color = seq
	MiniGrad.Color = seq
	ResetGrad.Color = seq
	FlyGrad.Color = seq
	ThemeBtnGrad.Color = seq

	for _, info in pairs(TabButtons) do
		info.Gradient.Color = seq
	end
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
	Stroke(dot, Color3.new(1, 1, 1), 1.5, 0.6)

	dot.MouseButton1Click:Connect(function()
		ApplyTheme(i)
	end)
end

local function CycleTheme()
	ApplyTheme(ThemeIndex % #ThemePalette + 1)
end

ThemeButton.MouseButton1Click:Connect(CycleTheme)
QuickPill.MouseButton1Click:Connect(CycleTheme)

-- SETTINGS PAGE
local SettingsCard = CreateCard(SettingsPage, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 230))
Label(SettingsCard, "HUB SETTINGS", UDim2.fromOffset(18, 16), UDim2.fromOffset(320, 28), Color3.new(1, 1, 1), 18)
local Minimize = Button(SettingsCard, "MINIMIZE HUB", UDim2.fromOffset(18, 64), UDim2.new(1, -36, 0, 46), false)
local Exit = Button(SettingsCard, "EXIT HUB", UDim2.fromOffset(18, 120), UDim2.new(1, -36, 0, 46), false)
Label(SettingsCard, "BY POLO  •  V3.2", UDim2.fromOffset(18, 182), UDim2.fromOffset(320, 26), Color3.fromRGB(165, 160, 200), 13)

-- MINIMIZE / RESTORE
local function MinimizeHub()
	Main.Visible = false
	Mini.Visible = true
end

local function RestoreHub()
	Mini.Visible = false
	Main.Visible = true
end

Minimize.MouseButton1Click:Connect(MinimizeHub)
MiniTop.MouseButton1Click:Connect(MinimizeHub)
CloseTop.MouseButton1Click:Connect(MinimizeHub)
Mini.MouseButton1Click:Connect(RestoreHub)

Exit.MouseButton1Click:Connect(function()
	StopFly()
	StopNoclip()
	Gui:Destroy()
end)

-- DRAG PANEL
local dragging = false
local dragStart
local startPosition

Top.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPosition = Main.Position
	end
end)

UIS.InputChanged:Connect(function(input)
	if dragging and (
		input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
	) then
		local delta = input.Position - dragStart
		Main.Position = UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset + delta.X,
			startPosition.Y.Scale,
			startPosition.Y.Offset + delta.Y
		)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- RESPAWN
Player.CharacterAdded:Connect(function()
	StopFly()
	StopNoclip()
	task.wait(0.5)
	ApplyCharacterStats()
	UpdateTelemetry()
end)

-- OPEN ANIMATION
Main.Size = UDim2.fromOffset(0, 0)
TweenService:Create(
	Main,
	TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	{ Size = MAIN_SIZE }
):Play()

RefreshSpeedUI()
RefreshJumpUI()
Switch("PLAYER")

print("BY POLO HUB V3.2 LOADED!")
