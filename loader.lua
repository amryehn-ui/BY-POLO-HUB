--[[
    BY POLO HUB V3.1 (WinSphere-Inspired UI)
    Flight | Draggable | Minimize | Themes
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

local flying = false
local flySpeed = 65
local keys = {}

local connection
local attachment
local velocity
local orientation
local humanoid
local root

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

-- Helpers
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

-- MAIN WINDOW
local MAIN_SIZE = UDim2.fromOffset(760, 450)

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = MAIN_SIZE
Main.Position = UDim2.new(0.5, -380, 0.5, -225)
Main.BackgroundColor3 = Color3.fromRGB(15, 13, 28)
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = Gui
Corner(Main, 18)
local MainStroke = Stroke(Main, Color3.fromRGB(68, 52, 118), 1.5, 0.25)

-- TOP BAR
local Top = Instance.new("Frame")
Top.Name = "Top"
Top.Size = UDim2.new(1, 0, 0, 62)
Top.BackgroundColor3 = Color3.fromRGB(22, 19, 39)
Top.BorderSizePixel = 0
Top.Parent = Main
Corner(Top, 18)

-- Cover bottom corners of Top bar
local TopMask = Instance.new("Frame")
TopMask.Size = UDim2.new(1, 0, 0, 18)
TopMask.Position = UDim2.new(0, 0, 1, -18)
TopMask.BackgroundColor3 = Color3.fromRGB(22, 19, 39)
TopMask.BorderSizePixel = 0
TopMask.Parent = Top

local TopLine = Instance.new("Frame")
TopLine.Size = UDim2.new(1, 0, 0, 1)
TopLine.Position = UDim2.new(0, 0, 1, -1)
TopLine.BackgroundColor3 = Color3.fromRGB(52, 42, 88)
TopLine.BorderSizePixel = 0
TopLine.Parent = Top

local BrandBadge = Instance.new("Frame")
BrandBadge.Size = UDim2.fromOffset(36, 36)
BrandBadge.Position = UDim2.fromOffset(16, 13)
BrandBadge.BackgroundColor3 = Color3.new(1, 1, 1)
BrandBadge.BorderSizePixel = 0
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
BrandIcon.Parent = BrandBadge

local Title = Instance.new("TextLabel")
Title.Size = UDim2.fromOffset(220, 26)
Title.Position = UDim2.fromOffset(62, 9)
Title.BackgroundTransparency = 1
Title.Text = "BY POLO"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 20
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Top

local Sub = Instance.new("TextLabel")
Sub.Size = UDim2.fromOffset(260, 16)
Sub.Position = UDim2.fromOffset(63, 35)
Sub.BackgroundTransparency = 1
Sub.Text = "PREMIUM HUB  •  VERSION 3.1"
Sub.TextColor3 = CurrentTheme.Accent
Sub.Font = Enum.Font.GothamBold
Sub.TextSize = 10
Sub.TextXAlignment = Enum.TextXAlignment.Left
Sub.Parent = Top

-- Top quick pill (like Free Spin / Theme pill)
local QuickPill = Instance.new("TextButton")
QuickPill.Size = UDim2.fromOffset(124, 34)
QuickPill.Position = UDim2.new(1, -184, 0.5, -17)
QuickPill.BackgroundColor3 = Color3.new(1, 1, 1)
QuickPill.Text = "✦ Quick Theme"
QuickPill.TextColor3 = Color3.new(1, 1, 1)
QuickPill.Font = Enum.Font.GothamBold
QuickPill.TextSize = 12
QuickPill.AutoButtonColor = false
QuickPill.Parent = Top
Corner(QuickPill, 17)
local QuickGrad = Gradient(QuickPill, CurrentTheme.Accent, CurrentTheme.AccentEnd, 0)

-- Search / Filter pill (visual match to top search bar)
local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.fromOffset(210, 34)
SearchBox.Position = UDim2.new(0.5, -45, 0.5, -17)
SearchBox.BackgroundColor3 = Color3.fromRGB(32, 28, 54)
SearchBox.PlaceholderText = "Jump to tab (player, fly...)"
SearchBox.PlaceholderColor3 = Color3.fromRGB(145, 138, 178)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.new(1, 1, 1)
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 12
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = Top
Corner(SearchBox, 17)
Stroke(SearchBox, Color3.fromRGB(66, 55, 108), 1, 0.35)

-- Top window buttons
local MiniTop = Instance.new("TextButton")
MiniTop.Size = UDim2.fromOffset(34, 34)
MiniTop.Position = UDim2.new(1, -92, 0.5, -17)
MiniTop.BackgroundColor3 = Color3.fromRGB(35, 31, 58)
MiniTop.Text = "—"
MiniTop.TextColor3 = Color3.fromRGB(225, 222, 245)
MiniTop.Font = Enum.Font.GothamBold
MiniTop.TextSize = 14
MiniTop.AutoButtonColor = false
MiniTop.Parent = Top
Corner(MiniTop, 10)

local CloseTop = Instance.new("TextButton")
CloseTop.Size = UDim2.fromOffset(34, 34)
CloseTop.Position = UDim2.new(1, -50, 0.5, -17)
CloseTop.BackgroundColor3 = Color3.fromRGB(48, 28, 48)
CloseTop.Text = "✕"
CloseTop.TextColor3 = Color3.fromRGB(255, 140, 175)
CloseTop.Font = Enum.Font.GothamBold
CloseTop.TextSize = 14
CloseTop.AutoButtonColor = false
CloseTop.Parent = Top
Corner(CloseTop, 10)

-- SMALL MINIMIZED BUTTON
local Mini = Instance.new("TextButton")
Mini.Name = "BYPOLO_MINI"
Mini.Size = UDim2.fromOffset(146, 40)
Mini.Position = UDim2.new(0.5, -73, 0, 14)
Mini.BackgroundColor3 = Color3.new(1, 1, 1)
Mini.Text = "✦ BY POLO"
Mini.TextColor3 = Color3.new(1, 1, 1)
Mini.Font = Enum.Font.GothamBlack
Mini.TextSize = 14
Mini.Visible = false
Mini.AutoButtonColor = false
Mini.Parent = Gui
Corner(Mini, 14)
local MiniGrad = Gradient(Mini, CurrentTheme.Accent, CurrentTheme.AccentEnd, 90)
local MiniStroke = Stroke(Mini, Color3.fromRGB(235, 215, 255), 1.2, 0.45)

-- SIDEBAR
local Side = Instance.new("Frame")
Side.Size = UDim2.new(0, 185, 1, -76)
Side.Position = UDim2.fromOffset(12, 68)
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

-- Bottom mini card inside Sidebar (inspired by bottom promo card)
local SideCard = Instance.new("Frame")
SideCard.Size = UDim2.new(1, -20, 0, 96)
SideCard.Position = UDim2.new(0, 10, 1, -106)
SideCard.BackgroundColor3 = Color3.new(1, 1, 1)
SideCard.BorderSizePixel = 0
SideCard.Parent = Side
Corner(SideCard, 12)
local SideCardGrad = Gradient(SideCard, CurrentTheme.Soft, Color3.fromRGB(28, 22, 52), 135)
Stroke(SideCard, CurrentTheme.Accent, 1, 0.45)

local SideCardTitle = Instance.new("TextLabel")
SideCardTitle.Size = UDim2.new(1, -16, 0, 22)
SideCardTitle.Position = UDim2.fromOffset(10, 10)
SideCardTitle.BackgroundTransparency = 1
SideCardTitle.Text = "LIVE TELEMETRY"
SideCardTitle.TextColor3 = Color3.new(1, 1, 1)
SideCardTitle.Font = Enum.Font.GothamBlack
SideCardTitle.TextSize = 12
SideCardTitle.TextXAlignment = Enum.TextXAlignment.Left
SideCardTitle.Parent = SideCard

local SideTelemetry = Instance.new("TextLabel")
SideTelemetry.Size = UDim2.new(1, -16, 0, 52)
SideTelemetry.Position = UDim2.fromOffset(10, 34)
SideTelemetry.BackgroundTransparency = 1
SideTelemetry.Text = "Flight: OFF\nSpeed: 65  •  Walk: 16"
SideTelemetry.TextColor3 = Color3.fromRGB(228, 222, 255)
SideTelemetry.Font = Enum.Font.GothamMedium
SideTelemetry.TextSize = 11
SideTelemetry.TextXAlignment = Enum.TextXAlignment.Left
SideTelemetry.TextYAlignment = Enum.TextYAlignment.Top
SideTelemetry.Parent = SideCard

-- CONTENT AREA
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -217, 1, -76)
Content.Position = UDim2.fromOffset(207, 68)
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
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.AutoButtonColor = false
	b.Parent = parent
	Corner(b, 10)

	local grad
	if isPrimary then
		grad = Gradient(b, CurrentTheme.Accent, CurrentTheme.AccentEnd, 0)
	else
		Stroke(b, Color3.fromRGB(70, 58, 118), 1, 0.45)
	end

	b.MouseEnter:Connect(function()
		if not isPrimary then
			TweenService:Create(b, TweenInfo.new(0.18), {
				BackgroundColor3 = CurrentTheme.Soft
			}):Play()
		end
	end)

	b.MouseLeave:Connect(function()
		if not isPrimary then
			TweenService:Create(b, TweenInfo.new(0.18), {
				BackgroundColor3 = Color3.fromRGB(36, 31, 62)
			}):Play()
		end
	end)

	return b, grad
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
		info.Button.TextColor3 = active and Color3.new(1, 1, 1) or Color3.fromRGB(185, 180, 215)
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
	b.Text = "  " .. (TabIcons[name] or "•") .. "  " .. name
	b.TextColor3 = Color3.fromRGB(185, 180, 215)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.AutoButtonColor = false
	b.Parent = Side
	Corner(b, 10)

	local grad = Gradient(b, CurrentTheme.Accent, CurrentTheme.AccentEnd, 0)
	grad.Enabled = false
	local st = Stroke(b, Color3.fromRGB(60, 49, 100), 1, 0.5)

	TabButtons[name] = {
		Button = b,
		Gradient = grad,
		Stroke = st,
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

-- TELEMETRY UPDATER
local WalkSpeed = 16
local JumpPower = 50

local function UpdateTelemetry()
	SideTelemetry.Text = string.format(
		"Flight: %s\nSpeed: %d  •  Walk: %d",
		flying and "ON" or "OFF",
		flySpeed,
		WalkSpeed
	)
end

-- PLAYER PAGE
local PlayerHero = CreateCard(PlayerPage, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 74))
Gradient(PlayerHero, CurrentTheme.Soft, Color3.fromRGB(29, 23, 56), 90)
Label(PlayerHero, "PLAYER CONTROL", UDim2.fromOffset(18, 12), UDim2.fromOffset(320, 26), Color3.new(1, 1, 1), 18)
Label(PlayerHero, "Tune movement speed, jump power and instant resets.", UDim2.fromOffset(18, 40), UDim2.fromOffset(420, 20), Color3.fromRGB(205, 198, 238), 12)

local SpeedCard = CreateCard(PlayerPage, UDim2.fromOffset(0, 88), UDim2.new(0.5, -6, 0, 156))
local JumpCard = CreateCard(PlayerPage, UDim2.new(0.5, 6, 0, 88), UDim2.new(0.5, -6, 0, 156))

local function GetHumanoid()
	local c = Player.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

local SpeedText = Label(SpeedCard, "WALK SPEED: 16", UDim2.fromOffset(16, 16), UDim2.fromOffset(220, 28), Color3.new(1, 1, 1), 16)
local SpeedMinus = Button(SpeedCard, "- SPEED", UDim2.fromOffset(16, 86), UDim2.new(0.5, -22, 0, 46), false)
local SpeedPlus = Button(SpeedCard, "+ SPEED", UDim2.new(0.5, 6, 0, 86), UDim2.new(0.5, -22, 0, 46), false)

local JumpText = Label(JumpCard, "JUMP POWER: 50", UDim2.fromOffset(16, 16), UDim2.fromOffset(220, 28), Color3.new(1, 1, 1), 16)
local JumpMinus = Button(JumpCard, "- JUMP", UDim2.fromOffset(16, 86), UDim2.new(0.5, -22, 0, 46), false)
local JumpPlus = Button(JumpCard, "+ JUMP", UDim2.new(0.5, 6, 0, 86), UDim2.new(0.5, -22, 0, 46), false)

local ResetCard = CreateCard(PlayerPage, UDim2.fromOffset(0, 258), UDim2.new(1, 0, 0, 84))
local Reset, ResetGrad = Button(ResetCard, "RESET DEFAULTS", UDim2.fromOffset(16, 19), UDim2.new(1, -32, 0, 46), true)

SpeedMinus.MouseButton1Click:Connect(function()
	WalkSpeed = math.max(0, WalkSpeed - 5)
	SpeedText.Text = "WALK SPEED: " .. WalkSpeed
	local h = GetHumanoid()
	if h then h.WalkSpeed = WalkSpeed end
	UpdateTelemetry()
end)

SpeedPlus.MouseButton1Click:Connect(function()
	WalkSpeed = math.min(100, WalkSpeed + 5)
	SpeedText.Text = "WALK SPEED: " .. WalkSpeed
	local h = GetHumanoid()
	if h then h.WalkSpeed = WalkSpeed end
	UpdateTelemetry()
end)

JumpMinus.MouseButton1Click:Connect(function()
	JumpPower = math.max(0, JumpPower - 10)
	JumpText.Text = "JUMP POWER: " .. JumpPower
	local h = GetHumanoid()
	if h then
		h.UseJumpPower = true
		h.JumpPower = JumpPower
	end
end)

JumpPlus.MouseButton1Click:Connect(function()
	JumpPower = math.min(200, JumpPower + 10)
	JumpText.Text = "JUMP POWER: " .. JumpPower
	local h = GetHumanoid()
	if h then
		h.UseJumpPower = true
		h.JumpPower = JumpPower
	end
end)

Reset.MouseButton1Click:Connect(function()
	WalkSpeed = 16
	JumpPower = 50
	SpeedText.Text = "WALK SPEED: 16"
	JumpText.Text = "JUMP POWER: 50"
	local h = GetHumanoid()
	if h then
		h.WalkSpeed = 16
		h.UseJumpPower = true
		h.JumpPower = 50
	end
	UpdateTelemetry()
end)

-- FLIGHT PAGE
local FlyHero = CreateCard(FlyPage, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 74))
Gradient(FlyHero, CurrentTheme.Soft, Color3.fromRGB(29, 23, 56), 90)
Label(FlyHero, "FLIGHT CONTROL", UDim2.fromOffset(18, 12), UDim2.fromOffset(320, 26), Color3.new(1, 1, 1), 18)
local Status = Label(FlyHero, "STATUS: FLIGHT OFF", UDim2.fromOffset(18, 40), UDim2.fromOffset(360, 20), Color3.fromRGB(205, 198, 238), 12)

local FlyMainCard = CreateCard(FlyPage, UDim2.fromOffset(0, 88), UDim2.new(1, 0, 0, 140))
local FlyButton, FlyGrad = Button(FlyMainCard, "FLY: OFF", UDim2.fromOffset(16, 18), UDim2.new(1, -32, 0, 48), true)
local SpeedValue = Label(FlyMainCard, "FLY SPEED: 65", UDim2.fromOffset(16, 76), UDim2.fromOffset(220, 24), Color3.new(1, 1, 1), 15)
local FlyMinus = Button(FlyMainCard, "- SPEED", UDim2.new(1, -216, 0, 76), UDim2.fromOffset(96, 42), false)
local FlyPlus = Button(FlyMainCard, "+ SPEED", UDim2.new(1, -112, 0, 76), UDim2.fromOffset(96, 42), false)

local ControlsCard = CreateCard(FlyPage, UDim2.fromOffset(0, 242), UDim2.new(1, 0, 0, 100))
Label(ControlsCard, "KEYBINDS & CAMERA", UDim2.fromOffset(16, 14), UDim2.fromOffset(260, 22), CurrentTheme.Accent, 12)
Label(ControlsCard, "WASD: MOVE  |  SPACE: UP", UDim2.fromOffset(16, 40), UDim2.fromOffset(420, 22), Color3.fromRGB(235, 233, 248), 13)
Label(ControlsCard, "CTRL: DOWN  |  CAMERA: DIRECTION", UDim2.fromOffset(16, 64), UDim2.fromOffset(440, 22), Color3.fromRGB(185, 180, 215), 12)

local function StopFly()
	flying = false

	if connection then
		connection:Disconnect()
		connection = nil
	end

	if velocity then velocity:Destroy() velocity = nil end
	if orientation then orientation:Destroy() orientation = nil end
	if attachment then attachment:Destroy() attachment = nil end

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
	local character = Player.Character
	if not character then return end

	humanoid = character:FindFirstChildOfClass("Humanoid")
	root = character:FindFirstChild("HumanoidRootPart")

	if not humanoid or not root then return end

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

	FlyButton.Text = "FLY: ON"
	Status.Text = "STATUS: FLIGHT ACTIVE"
	UpdateTelemetry()

	connection = RunService.RenderStepped:Connect(function()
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

		velocity.VectorVelocity = direction * flySpeed

		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude > 0.01 then
			orientation.CFrame = CFrame.lookAt(Vector3.zero, flat.Unit)
		end
	end)
end

FlyButton.MouseButton1Click:Connect(function()
	if flying then
		StopFly()
	else
		StartFly()
	end
end)

FlyMinus.MouseButton1Click:Connect(function()
	flySpeed = math.max(10, flySpeed - 10)
	SpeedValue.Text = "FLY SPEED: " .. flySpeed
	UpdateTelemetry()
end)

FlyPlus.MouseButton1Click:Connect(function()
	flySpeed = math.min(200, flySpeed + 10)
	SpeedValue.Text = "FLY SPEED: " .. flySpeed
	UpdateTelemetry()
end)

-- KEYBOARD
UIS.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Keyboard then
		if input.KeyCode == Enum.KeyCode.W then keys.W = true end
		if input.KeyCode == Enum.KeyCode.S then keys.S = true end
		if input.KeyCode == Enum.KeyCode.A then keys.A = true end
		if input.KeyCode == Enum.KeyCode.D then keys.D = true end
		if input.KeyCode == Enum.KeyCode.Space then keys.Space = true end
		if input.KeyCode == Enum.KeyCode.LeftControl then keys.LeftControl = true end
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.W then keys.W = false end
	if input.KeyCode == Enum.KeyCode.S then keys.S = false end
	if input.KeyCode == Enum.KeyCode.A then keys.A = false end
	if input.KeyCode == Enum.KeyCode.D then keys.D = false end
	if input.KeyCode == Enum.KeyCode.Space then keys.Space = false end
	if input.KeyCode == Enum.KeyCode.LeftControl then keys.LeftControl = false end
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
	Stroke(SideCard, Accent, 1, 0.45)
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
Label(SettingsCard, "BY POLO  •  V3.1", UDim2.fromOffset(18, 182), UDim2.fromOffset(320, 26), Color3.fromRGB(165, 160, 200), 13)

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
	task.wait(0.5)

	local h = GetHumanoid()
	if h then
		h.WalkSpeed = WalkSpeed
		h.UseJumpPower = true
		h.JumpPower = JumpPower
	end
end)

-- OPEN ANIMATION
Main.Size = UDim2.fromOffset(0, 0)
TweenService:Create(
	Main,
	TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	{ Size = MAIN_SIZE }
):Play()

UpdateTelemetry()
Switch("PLAYER")

print("BY POLO HUB V3.1 LOADED!")
