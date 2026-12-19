if not game or not game.GetService then
	error("BY_ORI_HUB requires a Roblox client environment.")
end
--[[
	BY ORI HUB V5.7 — "By Ori889911 And Ori" (4K Crystal Edition)
	Code-gate: get your code from the website, enter it here to unlock.

	★ NEW in 5.7 — "4K" polish pass, every design
	  · Galaxy starfield rebuilt from scratch: true deep-black space,
	    205 crisp tiny stars in 3 parallax layers, layered soft bloom
	    + cross sparkle on the brightest stars, ultra-soft radial
	    nebula wisps (no more grey discs), gentler fading meteors.
	  · New soft drop shadow behind the window (real depth).
	  · All 5 themes re-balanced: deeper blacks, richer rows,
	    cleaner contrast.
	  · Soft selected-page tint, glass sheen on every list,
	    accent hover on buttons, thinner accent scrollbar,
	    sidebar footer with the hide-key hint.

	Run as a LocalScript (StarterPlayerScripts) or on the client.
	RightShift hides / shows the hub.
]]

local Players      = game:GetService("Players")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService   = game:GetService("RunService")
local Player       = Players.LocalPlayer
local PlayerGui    = Player:WaitForChild("PlayerGui")

local INTERVAL = 60

local function CalcCode(seed)
	local v = (seed * 1664525 + 1013904223) % (4294967296)
	return string.format("%06d", v % 1000000)
end

local function CurrentSeed()
	return math.floor(os.time() / INTERVAL)
end

local function ValidCode(input)
	local seed = CurrentSeed()
	return input == CalcCode(seed) or input == CalcCode(seed - 1)
end

local GateGui = Instance.new("ScreenGui")
GateGui.Name           = "BY_ORI_GATE"
GateGui.ResetOnSpawn   = false
GateGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GateGui.IgnoreGuiInset = true
GateGui.Parent         = PlayerGui

local Dim = Instance.new("Frame")
Dim.Size                   = UDim2.fromScale(1,1)
Dim.BackgroundColor3       = Color3.fromRGB(6,7,10)
Dim.BackgroundTransparency = 0.18
Dim.BorderSizePixel        = 0
Dim.ZIndex                 = 10
Dim.Parent                 = GateGui

local RainbowBack = Instance.new("Frame")
RainbowBack.Size                   = UDim2.fromOffset(386, 346)
RainbowBack.AnchorPoint            = Vector2.new(0.5, 0.5)
RainbowBack.Position               = UDim2.fromScale(0.5, 0.5)
RainbowBack.BackgroundColor3       = Color3.new(1,1,1)
RainbowBack.BackgroundTransparency = 0
RainbowBack.BorderSizePixel        = 0
RainbowBack.ZIndex                 = 11
RainbowBack.Parent                 = GateGui
Instance.new("UICorner", RainbowBack).CornerRadius = UDim.new(0, 25)

local RbGrad = Instance.new("UIGradient")
RbGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255,60,140)),
	ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255,175,45)),
	ColorSequenceKeypoint.new(0.40, Color3.fromRGB(60,255,175)),
	ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0,195,255)),
	ColorSequenceKeypoint.new(0.80, Color3.fromRGB(165,80,255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255,60,140)),
})
RbGrad.Parent = RainbowBack

local Card = Instance.new("Frame")
Card.Size                   = UDim2.fromOffset(380, 340)
Card.AnchorPoint            = Vector2.new(0.5, 0.5)
Card.Position               = UDim2.fromScale(0.5, 0.5)
Card.BackgroundColor3       = Color3.fromRGB(16,17,22)
Card.BackgroundTransparency = 0.04
Card.BorderSizePixel        = 0
Card.ZIndex                 = 12
Card.ClipsDescendants       = true
Card.Parent                 = GateGui
Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 22)

local Sheen = Instance.new("Frame")
Sheen.Size = UDim2.fromScale(1,1)
Sheen.BackgroundColor3 = Color3.new(1,1,1)
Sheen.BackgroundTransparency = 0
Sheen.BorderSizePixel = 0
Sheen.ZIndex = 13
Sheen.Parent = Card
Instance.new("UICorner", Sheen).CornerRadius = UDim.new(0, 22)
local SheenGrad = Instance.new("UIGradient")
SheenGrad.Rotation = 90
SheenGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.84),
	NumberSequenceKeypoint.new(0.45, 0.96),
	NumberSequenceKeypoint.new(1, 1),
})
SheenGrad.Parent = Sheen

local function MakeLbl(text, size, bold, yPos)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1,-40,0,size+4)
	l.Position = UDim2.fromOffset(20, yPos)
	l.BackgroundTransparency = 1
	l.Text = text
	l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	l.TextSize = size
	l.TextColor3 = bold and Color3.fromRGB(240,242,250) or Color3.fromRGB(122,127,150)
	l.TextXAlignment = Enum.TextXAlignment.Center
	l.ZIndex = 14
	l.Parent = Card
	return l
end

MakeLbl("By Ori889911 And Ori", 15, true, 18)
MakeLbl("Visit the site, copy the code and enter it here.", 12, false, 42)

local TimerLbl = MakeLbl("", 11, false, 62)
TimerLbl.TextColor3 = Color3.fromRGB(90,95,120)

local InputFrame = Instance.new("Frame")
InputFrame.Size = UDim2.new(1,-40,0,52)
InputFrame.Position = UDim2.fromOffset(20, 110)
InputFrame.BackgroundColor3 = Color3.fromRGB(28,30,42)
InputFrame.BackgroundTransparency = 0.08
InputFrame.BorderSizePixel = 0
InputFrame.ZIndex = 14
InputFrame.Parent = Card
Instance.new("UICorner", InputFrame).CornerRadius = UDim.new(0,14)
local InputStroke = Instance.new("UIStroke")
InputStroke.Thickness = 1.5
InputStroke.Color = Color3.fromRGB(88,101,242)
InputStroke.Transparency = 0.45
InputStroke.Parent = InputFrame

local InputBox = Instance.new("TextBox")
InputBox.Size = UDim2.fromScale(1,1)
InputBox.BackgroundTransparency = 1
InputBox.Font = Enum.Font.GothamBold
InputBox.TextSize = 26
InputBox.TextColor3 = Color3.fromRGB(240,242,250)
InputBox.PlaceholderText = "Enter the code from the site…"
InputBox.PlaceholderColor3 = Color3.fromRGB(55,60,82)
InputBox.Text = ""
InputBox.ClearTextOnFocus = false
InputBox.TextXAlignment = Enum.TextXAlignment.Center
InputBox.ZIndex = 15
InputBox.Parent = InputFrame

local ErrLbl = MakeLbl("", 12, false, 172)
ErrLbl.TextColor3 = Color3.fromRGB(240,71,71)

local BtnFrame = Instance.new("Frame")
BtnFrame.Size = UDim2.new(1,-40,0,46)
BtnFrame.Position = UDim2.fromOffset(20, 194)
BtnFrame.BackgroundColor3 = Color3.fromRGB(88,101,242)
BtnFrame.BackgroundTransparency = 0.08
BtnFrame.BorderSizePixel = 0
BtnFrame.ZIndex = 14
BtnFrame.Parent = Card
Instance.new("UICorner", BtnFrame).CornerRadius = UDim.new(0,14)

local BtnLabel = Instance.new("TextLabel")
BtnLabel.Size = UDim2.fromScale(1,1)
BtnLabel.BackgroundTransparency = 1
BtnLabel.Font = Enum.Font.GothamBold
BtnLabel.TextSize = 15
BtnLabel.TextColor3 = Color3.new(1,1,1)
BtnLabel.Text = "Open the Hub ←"
BtnLabel.ZIndex = 15
BtnLabel.Parent = BtnFrame

local BtnClick = Instance.new("TextButton")
BtnClick.Size = UDim2.fromScale(1,1)
BtnClick.BackgroundTransparency = 1
BtnClick.Text = ""
BtnClick.ZIndex = 16
BtnClick.Parent = BtnFrame

local SiteLbl = MakeLbl("Visit the site to get the current code", 10, false, 250)
SiteLbl.TextColor3 = Color3.fromRGB(50,55,75)

local gateActive = true
local gateConn
gateConn = RunService.RenderStepped:Connect(function(dt)
	if not gateActive then return end
	RbGrad.Rotation = (RbGrad.Rotation + dt * 110) % 360
	local seed = CurrentSeed()
	local remaining = INTERVAL - (os.time() - seed * INTERVAL)
	TimerLbl.Text = "Code changes in " .. tostring(math.max(0, remaining)) .. " seconds"
end)
GateGui.Destroying:Connect(function()
	gateActive = false
	if gateConn then gateConn:Disconnect(); gateConn = nil end
end)

local function ShakeCard()
	for i = 1, 6 do
		local dir = (i % 2 == 0) and 7 or -7
		TweenService:Create(Card, TweenInfo.new(0.05), { Position = UDim2.new(0.5, dir, 0.5, 0) }):Play()
		task.wait(0.055)
	end
	TweenService:Create(Card, TweenInfo.new(0.08), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
end

local function LaunchHub()
	if not gateActive then return end
	gateActive = false
	if gateConn then gateConn:Disconnect(); gateConn = nil end
	TweenService:Create(Dim, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(Card, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Size = UDim2.fromOffset(360,300), BackgroundTransparency = 1 }):Play()
	TweenService:Create(RainbowBack, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
	task.delay(0.4, function()
		GateGui:Destroy()

		local Players = game:GetService("Players")
		local UIS = game:GetService("UserInputService")
		local RunService = game:GetService("RunService")
		local TweenService = game:GetService("TweenService")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local TeleportService = game:GetService("TeleportService")
		local HttpService = game:GetService("HttpService")
		local CoreGui = game:GetService("CoreGui")
		local GuiService = game:GetService("GuiService")
		local VirtualUser = game:GetService("VirtualUser")
		local Player = Players.LocalPlayer
		local PlayerGui = Player:WaitForChild("PlayerGui")
		local VERSION = "5.7"
		local DEFAULT_WALK, DEFAULT_JUMP, DEFAULT_FLY = 16, 50, 65
		local SPRINT_SPEED = 48
		local TOGGLE_KEY = Enum.KeyCode.RightShift

		local function GetEnvStore()
			if type(getgenv) == "function" then
				local ok, env = pcall(getgenv)
				if ok and type(env) == "table" then return env end
			end
			return shared
		end

		local envStore = GetEnvStore()
		local LOADER_URL = (type(envStore.ORI_LOADER_URL) == "string" and envStore.ORI_LOADER_URL ~= "")
			and envStore.ORI_LOADER_URL or ""

		if type(envStore.ORI_HUB_EXIT) == "function" then
			pcall(envStore.ORI_HUB_EXIT)
		end

		for _, gui in ipairs(PlayerGui:GetChildren()) do
			if gui:IsA("ScreenGui") then
				if gui.Name == "BY_ORI_HUB" or gui.Name == "BY_ORI_FLIGHT_HUB" or gui.Name == "BY_ORI_GOD_UI" or gui.Name == "BYORI_MINI_GUI" then
					gui:Destroy()
				else
					for _, desc in ipairs(gui:GetDescendants()) do
						if desc:IsA("TextButton") then
							local txt = string.upper(desc.Text or "")
							if string.find(txt, "AUTO-REVIVE", 1, true) or string.find(txt, "F9 DIAG", 1, true) then
								gui:Destroy()
								break
							end
						end
					end
				end
			end
		end

		for _, container in ipairs({ CoreGui, PlayerGui }) do
			for _, n in ipairs({ "BY_ORI_ESP", "BY_ORI_ESP_GUI" }) do
				local oldEsp = container:FindFirstChild(n)
				if oldEsp then pcall(function() oldEsp:Destroy() end) end
			end
		end

		for _, n in ipairs({ "BY_ORI_WORLD", "BY_ORI_WARP_TUNNEL" }) do
			local o = workspace:FindFirstChild(n)
			if o then o:Destroy() end
		end

		local WalkSpeed, JumpPower, flySpeed = DEFAULT_WALK, DEFAULT_JUMP, DEFAULT_FLY
		local sprintOn, sprintHeld = false, false
		local statsManaged = false
		local flying = false
		local flyConn, flyVel, flyOri, flyAtt, flyHum
		local noclipOn = false
		local noclipConn
		local savedCollide = {}
		local godEnabled, serverGod = false, false
		local godConns = {}
		local savedMaxHealth
		local warping = false
		local warpConn, tunnelFolder, oriWorld
		local savedReturnCFrame
		local oriSpawn = CFrame.new(0, 5000, 0)
		local privateMode = (envStore.ORI_PRIVATE_ON == true)
		local privateConn
		local hopping = false
		local aimOn = false
		local autoFire = false
		local fireTimer = 0
		local fovSize = 260
		local espBodyOn = false
		local espBoxOn = true
		local espNamesOn = true
		local espMaxDist = 1500
		local espSkinTint = 0.85
		local boxOutline = true
		local hitChance = 85
		local allConns = {}
		local ui = {}
		local exited = false

		local function Track(c)
			table.insert(allConns, c)
			return c
		end

		local Themes = {
			{ id="glass",  name="Midnight Glass", bg=Color3.fromRGB(13,14,19),  title=Color3.fromRGB(18,19,26),  side=Color3.fromRGB(17,18,25),  content=Color3.fromRGB(20,21,29),  row=Color3.fromRGB(32,34,45),  rowHover=Color3.fromRGB(45,48,62),  off=Color3.fromRGB(74,78,94),   text=Color3.fromRGB(247,249,253), mute=Color3.fromRGB(160,166,184), line=Color3.fromRGB(255,255,255), accent=Color3.fromRGB(94,110,255),  deco="sheen"  },
			{ id="galaxy", name="Galaxy",         bg=Color3.fromRGB(4,5,11),     title=Color3.fromRGB(6,7,15),    side=Color3.fromRGB(5,6,13),    content=Color3.fromRGB(7,8,17),    row=Color3.fromRGB(14,15,30),  rowHover=Color3.fromRGB(24,26,48),   off=Color3.fromRGB(56,58,94),   text=Color3.fromRGB(244,245,255), mute=Color3.fromRGB(144,148,196), line=Color3.fromRGB(214,220,255), accent=Color3.fromRGB(150,95,255),  deco="stars"  },
			{ id="aurora", name="Aurora",         bg=Color3.fromRGB(6,16,18),    title=Color3.fromRGB(8,21,23),   side=Color3.fromRGB(7,19,21),   content=Color3.fromRGB(10,23,26),  row=Color3.fromRGB(18,38,42),  rowHover=Color3.fromRGB(26,51,56),   off=Color3.fromRGB(60,88,92),   text=Color3.fromRGB(239,253,251), mute=Color3.fromRGB(146,190,186), line=Color3.fromRGB(226,255,250), accent=Color3.fromRGB(0,225,178),   deco="aurora" },
			{ id="sunset", name="Sunset",         bg=Color3.fromRGB(21,12,16),   title=Color3.fromRGB(27,15,20),  side=Color3.fromRGB(25,14,19),  content=Color3.fromRGB(29,16,22),  row=Color3.fromRGB(47,28,35),  rowHover=Color3.fromRGB(62,38,46),   off=Color3.fromRGB(98,72,79),   text=Color3.fromRGB(255,247,243), mute=Color3.fromRGB(212,176,170), line=Color3.fromRGB(255,235,225), accent=Color3.fromRGB(255,128,66),  deco="sunset" },
			{ id="neon",   name="Cyber Neon",     bg=Color3.fromRGB(4,6,8),      title=Color3.fromRGB(6,9,12),    side=Color3.fromRGB(5,8,10),    content=Color3.fromRGB(7,10,13),   row=Color3.fromRGB(14,20,24),  rowHover=Color3.fromRGB(22,33,39),   off=Color3.fromRGB(58,76,84),   text=Color3.fromRGB(235,255,253), mute=Color3.fromRGB(136,174,176), line=Color3.fromRGB(230,255,255), accent=Color3.fromRGB(0,255,205),   deco="grid"   },
		}

		local Theme = Themes[1]
		local themeIdx = 1
		local themeBindings = {}
		local Accent = Theme.accent
		local accentUpdaters = {}
		local decoFrame
		local decoUpdaters = {}
		local BuildDeco, PaintBorder, designBtns, ApplyTheme
		local StopStarField, UpdateStarField
		local popButtons = {}
		local RainbowSeq = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 60, 140)),
			ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 175, 45)),
			ColorSequenceKeypoint.new(0.40, Color3.fromRGB(60, 255, 175)),
			ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 195, 255)),
			ColorSequenceKeypoint.new(0.80, Color3.fromRGB(165, 80, 255)),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 60, 140)),
		})
		local rainbowOn = true

		local function OnAccent(fn) table.insert(accentUpdaters, fn); fn(Accent) end
		local function SetAccent(c) Accent = c; for _, fn in ipairs(accentUpdaters) do fn(c) end end

		local function New(class, props, parent)
			local o = Instance.new(class)
			local bind = props.__theme
			if bind then props.__theme = nil end
			for k, v in pairs(props) do o[k] = v end
			if bind then
				for prop, key in pairs(bind) do
					table.insert(themeBindings, { obj = o, prop = prop, key = key })
					pcall(function() o[prop] = Theme[key] end)
				end
			end
			if parent then o.Parent = parent end
			return o
		end

		local function Corner(parent, r) return New("UICorner", { CornerRadius = UDim.new(0, r) }, parent) end

		local function Stroke(parent, col, thickness, transparency)
			local st = New("UIStroke", { Thickness = thickness or 1, Transparency = transparency or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
			if type(col) == "string" then
				table.insert(themeBindings, { obj = st, prop = "Color", key = col })
				st.Color = Theme[col]
			else st.Color = col end
			return st
		end

		local function AddGlassSheen(parent, alphaTop, alphaBottom)
			local sheen = New("Frame", { Name = "GlassSheen", Size = UDim2.fromScale(1,1), BackgroundColor3 = Color3.new(1,1,1), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = (parent.ZIndex or 1) + 1 }, parent)
			Corner(sheen, 12)
			New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, alphaTop or 0.84), NumberSequenceKeypoint.new(0.45, 0.96), NumberSequenceKeypoint.new(1, alphaBottom or 1) }) }, sheen)
			return sheen
		end

		local function Parts()
			local char = Player.Character
			if not char then return nil, nil, nil end
			return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
		end

		local function setUI(name, value)
			local o = ui[name]
			if o and o.Set then o.Set(value) end
		end

		local function typing() return UIS:GetFocusedTextBox() ~= nil end

		local espFolder = Instance.new("Folder")
		espFolder.Name = "BY_ORI_ESP"
		do
			local ok = pcall(function() espFolder.Parent = CoreGui end)
			if not ok or not espFolder.Parent then espFolder.Parent = PlayerGui end
		end

		-- crisp 2D overlay for boxes / name cards / health bars
		local espGui = Instance.new("ScreenGui")
		espGui.Name = "BY_ORI_ESP_GUI"
		espGui.ResetOnSpawn = false
		espGui.IgnoreGuiInset = true
		espGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		espGui.DisplayOrder = -1
		do
			local ok = pcall(function() espGui.Parent = CoreGui end)
			if not ok or not espGui.Parent then espGui.Parent = PlayerGui end
		end

		local espEntries = {}

		local ESP_ENEMY = Color3.fromRGB(255, 76, 92)
		local ESP_TEAM = Color3.fromRGB(86, 235, 130)
		local CORNER_LEN = 13

		-- red = enemy, green = teammate (no team / FFA counts as enemy)
		local function EspColor(plr)
			local myTeam = Player.Team
			if plr.Team and myTeam and plr.Team == myTeam then return ESP_TEAM end
			return ESP_ENEMY
		end

		local function ClearPlayerEsp(plr)
			local entry = espEntries[plr]
			if not entry then return end
			if entry.highlight then pcall(function() entry.highlight:Destroy() end) end
			if entry.root then pcall(function() entry.root:Destroy() end) end
			espEntries[plr] = nil
		end

		local function ClearAllEsp()
			for plr in pairs(espEntries) do ClearPlayerEsp(plr) end
		end

		local function BuildEsp(plr)
			local root = Instance.new("Frame")
			root.Name = "EspBox"
			root.BackgroundTransparency = 1
			root.BorderSizePixel = 0
			root.Visible = false
			root.ZIndex = 5
			root.Parent = espGui

			local box = Instance.new("Frame")
			box.Size = UDim2.fromScale(1, 1)
			box.BackgroundColor3 = Color3.new(0, 0, 0)
			box.BackgroundTransparency = 0.86
			box.BorderSizePixel = 0
			box.ZIndex = 5
			box.Parent = root

			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 1.6
			stroke.Transparency = 0.08
			stroke.Color = ESP_ENEMY
			stroke.Parent = box

			-- corner brackets: fixed pixel size, so they stay crisp at any range
			local corners = {}
			local function addCorner(ax, ay, sx, sy)
				local f = Instance.new("Frame")
				f.AnchorPoint = Vector2.new(ax, ay)
				f.Position = UDim2.new(ax, 0, ay, 0)
				f.Size = UDim2.fromOffset(sx, sy)
				f.BackgroundColor3 = ESP_ENEMY
				f.BackgroundTransparency = 0.05
				f.BorderSizePixel = 0
				f.ZIndex = 6
				f.Parent = box
				table.insert(corners, f)
			end
			addCorner(0, 0, CORNER_LEN, 2); addCorner(0, 0, 2, CORNER_LEN)
			addCorner(1, 0, CORNER_LEN, 2); addCorner(1, 0, 2, CORNER_LEN)
			addCorner(0, 1, CORNER_LEN, 2); addCorner(0, 1, 2, CORNER_LEN)
			addCorner(1, 1, CORNER_LEN, 2); addCorner(1, 1, 2, CORNER_LEN)

			local name = Instance.new("TextLabel")
			name.Name = "NameCard"
			name.AnchorPoint = Vector2.new(0.5, 0)
			name.Position = UDim2.new(0.5, 0, 0, -27)
			name.Size = UDim2.fromOffset(220, 20)
			name.BackgroundTransparency = 1
			name.Font = Enum.Font.GothamBold
			name.TextSize = 13
			name.TextColor3 = Color3.new(1, 1, 1)
			name.TextStrokeColor3 = Color3.new(0, 0, 0)
			name.TextStrokeTransparency = 0.35
			name.TextTruncate = Enum.TextTruncate.AtEnd
			name.ZIndex = 7
			name.Visible = false
			name.Parent = root

			local hpBack = Instance.new("Frame")
			hpBack.Name = "HealthBack"
			hpBack.AnchorPoint = Vector2.new(1, 0)
			hpBack.Position = UDim2.new(0, -8, 0, 0)
			hpBack.Size = UDim2.new(0, 4, 1, 0)
			hpBack.BackgroundColor3 = Color3.new(0, 0, 0)
			hpBack.BackgroundTransparency = 0.35
			hpBack.BorderSizePixel = 0
			hpBack.ZIndex = 6
			hpBack.Visible = false
			hpBack.Parent = root
			Instance.new("UICorner", hpBack).CornerRadius = UDim.new(0, 2)
			local hpFill = Instance.new("Frame")
			hpFill.Name = "HealthFill"
			hpFill.AnchorPoint = Vector2.new(0, 1)
			hpFill.Position = UDim2.new(0, 0, 1, 0)
			hpFill.Size = UDim2.new(1, 0, 1, 0)
			hpFill.BackgroundColor3 = Color3.fromRGB(84, 240, 130)
			hpFill.BorderSizePixel = 0
			hpFill.ZIndex = 7
			hpFill.Parent = hpBack
			Instance.new("UICorner", hpFill).CornerRadius = UDim.new(0, 2)

			local highlight = Instance.new("Highlight")
			highlight.Name = "OriSkinESP"
			highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			highlight.Adornee = plr.Character
			highlight.Parent = espFolder

			return {
				root = root, box = box, stroke = stroke, corners = corners,
				name = name, hpBack = hpBack, hpFill = hpFill, highlight = highlight,
			}
		end

		-- per-frame: project each character to a crisp 2D box + card + health bar
		local function EnsureEsp(plr, cam)
			if exited then return end
			local char = plr.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not char or not hrp or not hum or hum.Health <= 0 then
				ClearPlayerEsp(plr)
				return
			end

			local entry = espEntries[plr]
			if not entry then entry = BuildEsp(plr); espEntries[plr] = entry end

			local col = EspColor(plr)
			local strokeCol = boxOutline and Color3.new(1, 1, 1) or col

			-- through-wall body tint
			if not entry.highlight or entry.highlight.Parent == nil then
				local hl = Instance.new("Highlight")
				hl.Name = "OriSkinESP"
				hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				hl.Adornee = char
				hl.Parent = espFolder
				entry.highlight = hl
			elseif entry.highlight.Adornee ~= char then
				entry.highlight.Adornee = char
			end

			local myChar = Player.Character
			local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
			local dist = myHrp and (hrp.Position - myHrp.Position).Magnitude or 0
			local inRange = dist <= espMaxDist
			entry.highlight.Enabled = espBodyOn and inRange
			if espBodyOn and inRange then
				entry.highlight.FillColor = col
				entry.highlight.FillTransparency = espSkinTint
				entry.highlight.OutlineColor = strokeCol
				entry.highlight.OutlineTransparency = 0.2
			end

			if not inRange or not (espBoxOn or espNamesOn) then
				entry.root.Visible = false
				return
			end

			-- bounding box -> screen rect (8 projected corners)
			local ok, cf, size = pcall(function() return char:GetBoundingBox() end)
			if not ok or typeof(cf) ~= "CFrame" then entry.root.Visible = false; return end
			local hs = size * 0.5
			local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
			for _, sx in ipairs({ -1, 1 }) do
				for _, sy in ipairs({ -1, 1 }) do
					for _, sz in ipairs({ -1, 1 }) do
						local world = cf:PointToWorldSpace(Vector3.new(hs.X * sx, hs.Y * sy, hs.Z * sz))
						local vp = cam:WorldToViewportPoint(world)
						if vp.Z > 0 then
							if vp.X < minX then minX = vp.X end
							if vp.X > maxX then maxX = vp.X end
							if vp.Y < minY then minY = vp.Y end
							if vp.Y > maxY then maxY = vp.Y end
						end
					end
				end
			end
			if minX == math.huge then entry.root.Visible = false; return end

			-- keep a tidy margin when the box is partially off-screen
			minX = math.max(minX, 8); maxX = math.min(maxX, cam.ViewportSize.X - 8)
			minY = math.max(minY, 8); maxY = math.min(maxY, cam.ViewportSize.Y - 8)
			local w, h = maxX - minX, maxY - minY
			if w < 12 or h < 16 then entry.root.Visible = false; return end

			-- fade softly at the far edge of the ESP range
			local fade = 1
			if espMaxDist > 400 then
				fade = math.clamp(1 - (dist - espMaxDist * 0.6) / (espMaxDist * 0.4), 0.3, 1)
			end

			entry.root.Visible = true
			entry.root.Position = UDim2.fromOffset(minX, minY)
			entry.root.Size = UDim2.fromOffset(w, h)

			entry.box.Visible = espBoxOn
			entry.stroke.Color = strokeCol
			entry.stroke.Transparency = 0.08 + (1 - fade) * 0.7
			for _, c in ipairs(entry.corners) do
				c.BackgroundColor3 = strokeCol
				c.BackgroundTransparency = 0.05 + (1 - fade) * 0.75
			end

			entry.name.Visible = espNamesOn
			if espNamesOn then
				entry.name.Text = string.format("%s  %dm", plr.DisplayName, math.floor(dist))
				entry.name.TextTransparency = (1 - fade) * 0.8
			end

			entry.hpBack.Visible = espBoxOn or espNamesOn
			if entry.hpBack.Visible then
				local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				entry.hpFill.Size = UDim2.new(1, 0, frac, 0)
				entry.hpFill.BackgroundColor3 = Color3.fromRGB(255, 84, 84):Lerp(Color3.fromRGB(84, 240, 130), frac)
				entry.hpBack.BackgroundTransparency = 0.35 + (1 - fade) * 0.6
			end
		end

		Track(Players.PlayerRemoving:Connect(ClearPlayerEsp))
		Track(RunService.RenderStepped:Connect(function()
			if exited then return end
			if not espBodyOn and not espBoxOn and not espNamesOn then
				if next(espEntries) ~= nil then ClearAllEsp() end
				return
			end
			local cam = workspace.CurrentCamera
			if not cam then return end
			local seen = {}
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= Player then
					seen[plr] = true
					EnsureEsp(plr, cam)
				end
			end
			-- drop anyone who left the server without firing PlayerRemoving
			for plr in pairs(espEntries) do
				if not seen[plr] then ClearPlayerEsp(plr) end
			end
		end))
		local function TargetSpeed() return (sprintOn or sprintHeld) and math.max(WalkSpeed, SPRINT_SPEED) or WalkSpeed end

		local function ApplyStats()
			local _, hum = Parts()
			if hum then
				hum.WalkSpeed = TargetSpeed()
				hum.UseJumpPower = true
				hum.JumpPower = JumpPower
			end
		end

		Track(RunService.Heartbeat:Connect(function()
			if exited or not statsManaged then return end
			local _, hum = Parts()
			if hum and (hum.WalkSpeed ~= TargetSpeed() or hum.JumpPower ~= JumpPower) then
				hum.WalkSpeed = TargetSpeed()
				hum.UseJumpPower = true
				hum.JumpPower = JumpPower
			end
		end))

		local function StopNoclip()
			noclipOn = false
			if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
			for part, was in pairs(savedCollide) do
				if part and part.Parent then part.CanCollide = was end
			end
			table.clear(savedCollide)
			setUI("noclip", false)
		end

		local function StartNoclip()
			StopNoclip()
			noclipOn = true
			setUI("noclip", true)
			noclipConn = RunService.Stepped:Connect(function()
				if exited then return end
				local char = Player.Character
				if not char then return end
				for _, o in ipairs(char:GetDescendants()) do
					if o:IsA("BasePart") then
						if savedCollide[o] == nil then savedCollide[o] = o.CanCollide end
						o.CanCollide = false
					end
				end
			end)
		end

		local function StopFly()
			flying = false
			if flyConn then flyConn:Disconnect(); flyConn = nil end
			if flyVel then flyVel:Destroy(); flyVel = nil end
			if flyOri then flyOri:Destroy(); flyOri = nil end
			if flyAtt then flyAtt:Destroy(); flyAtt = nil end
			if flyHum and flyHum.Parent then
				flyHum.PlatformStand = false
				flyHum.AutoRotate = true
				flyHum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
			flyHum = nil
			setUI("fly", false)
		end

		local function StartFly()
			StopFly()
			local _, hum, hrp = Parts()
			if not hum or not hrp then setUI("fly", false); return end
			flyHum = hum
			flying = true
			hum.PlatformStand = true
			hum.AutoRotate = false
			flyAtt = New("Attachment", {}, hrp)
			flyVel = New("LinearVelocity", { Attachment0 = flyAtt, RelativeTo = Enum.ActuatorRelativeTo.World, MaxForce = 1e7, VectorVelocity = Vector3.zero }, hrp)
			flyOri = New("AlignOrientation", { Attachment0 = flyAtt, Mode = Enum.OrientationAlignmentMode.OneAttachment, MaxTorque = 1e7, Responsiveness = 25, CFrame = hrp.CFrame.Rotation }, hrp)
			setUI("fly", true)
			flyConn = RunService.RenderStepped:Connect(function(dt)
				if exited or not flying or not hrp.Parent or not flyVel then StopFly(); return end
				local cam = workspace.CurrentCamera
				local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
				local flat = Vector3.new(look.X, 0, look.Z)
				local dir = Vector3.zero
				if not typing() then
					if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + look end
					if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - look end
					if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + right end
					if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - right end
					if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.yAxis end
					if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.yAxis end
				end
				if dir.Magnitude == 0 and hum.MoveDirection.Magnitude > 0.1 and flat.Magnitude > 0.01 then
					local md = hum.MoveDirection
					dir = md + Vector3.yAxis * (look.Y * md:Dot(flat.Unit))
				end
				if dir.Magnitude > 0 then dir = dir.Unit end
				local mult = (sprintOn or sprintHeld) and 1.5 or 1
				-- ease into / out of motion instead of snapping to full speed
				local want = dir * flySpeed * mult
				local ease = 1 - math.exp(-14 * math.min(dt or 0.016, 0.1))
				flyVel.VectorVelocity = flyVel.VectorVelocity:Lerp(want, ease)
				if flat.Magnitude > 0.01 then flyOri.CFrame = CFrame.lookAt(Vector3.zero, flat.Unit) end
			end)
		end

		local function ClearGodConns() for _, c in ipairs(godConns) do c:Disconnect() end; table.clear(godConns) end
		local function GetGodRemote() local folder = ReplicatedStorage:FindFirstChild("OriRemotes"); return folder and folder:FindFirstChild("ToggleGodMode") end

		local function HealClient(hum)
			if exited or not godEnabled or serverGod or not hum or not hum.Parent then return end
			pcall(function()
				if hum.MaxHealth ~= math.huge then hum.MaxHealth = math.huge end
				if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
			end)
		end

		local function ProtectHumanoid(hum)
			if savedMaxHealth == nil and hum.MaxHealth ~= math.huge then savedMaxHealth = hum.MaxHealth end
			HealClient(hum)
			table.insert(godConns, hum.HealthChanged:Connect(function() HealClient(hum) end))
			table.insert(godConns, hum:GetPropertyChangedSignal("MaxHealth"):Connect(function() HealClient(hum) end))
			table.insert(godConns, hum.StateChanged:Connect(function(_, new)
				if new == Enum.HumanoidStateType.Dead and godEnabled and not serverGod then
					HealClient(hum)
					pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
				end
			end))
		end

		local function ApplyClientGod(state)
			ClearGodConns()
			local _, hum = Parts()
			if state then
				if hum then ProtectHumanoid(hum) end
				table.insert(godConns, Player.CharacterAdded:Connect(function(char)
					local h = char:WaitForChild("Humanoid", 5)
					if h and godEnabled and not serverGod then ProtectHumanoid(h) end
				end))
				table.insert(godConns, RunService.Heartbeat:Connect(function()
					if exited or not godEnabled or serverGod then return end
					local _, h = Parts()
					if h then HealClient(h) end
				end))
			elseif hum then
				pcall(function() local m = savedMaxHealth or 100; hum.MaxHealth = m; hum.Health = m end)
				savedMaxHealth = nil
			end
		end

		local function SyncGodUI()
			setUI("god", godEnabled)
			local o = ui.god
			if o and o.Row then
				if not godEnabled then o.Row.Desc.Text = "Heals you whenever you take damage. Client-side only."
				elseif serverGod then o.Row.Desc.Text = "Server auto-heal is active."
				else o.Row.Desc.Text = "Client heal on. A server can still kill you." end
			end
		end

		local function SetGod(desired)
			if not desired then serverGod = false end
			local remote = GetGodRemote()
			if remote then
				pcall(function() remote:FireServer(desired) end)
				task.delay(0.45, function()
					if exited or serverGod then return end
					godEnabled = desired; ApplyClientGod(desired); SyncGodUI()
				end)
			else
				serverGod = false; godEnabled = desired; ApplyClientGod(desired); SyncGodUI()
			end
		end

		task.spawn(function()
			local folder = ReplicatedStorage:WaitForChild("OriRemotes", 8)
			local remote = folder and folder:WaitForChild("ToggleGodMode", 8)
			if remote and not exited then
				Track(remote.OnClientEvent:Connect(function(state)
					if exited then return end
					serverGod = (state == true)
					godEnabled = serverGod
					if serverGod then ClearGodConns() end
					SyncGodUI()
				end))
			end
		end)

		local function BuildOriWorld()
			if oriWorld and oriWorld.Parent then return end
			oriWorld = New("Folder", { Name = "BY_ORI_WORLD" }, workspace)
			New("Part", { Name = "OriFloor", Size = Vector3.new(180,4,180), Position = oriSpawn.Position - Vector3.new(0,4,0), Anchored = true, Material = Enum.Material.Neon, Color = Color3.fromRGB(24,16,48) }, oriWorld)
			New("Part", { Name = "OriRing", Size = Vector3.new(120,1,120), Position = oriSpawn.Position - Vector3.new(0,1.8,0), Anchored = true, CanCollide = false, Material = Enum.Material.ForceField, Color = Theme.accent }, oriWorld)
			for i = 1, 6 do
				local a = (i/6)*math.pi*2
				New("Part", { Name = "Pillar", Size = Vector3.new(5,42,5), Position = oriSpawn.Position + Vector3.new(math.cos(a)*56,19,math.sin(a)*56), Anchored = true, Material = Enum.Material.Neon, Color = Color3.fromHSV((i-1)/6,0.75,1) }, oriWorld)
			end
		end

		local function PlayWarp(target, onDone)
			if warping then return end
			local char, hum, hrp = Parts()
			if not char or not hum or not hrp then return end
			warping = true
			local cam = workspace.CurrentCamera
			local origFov = cam.FieldOfView
			local startPos = hrp.Position
			local forward = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
			if forward.Magnitude < 0.1 then forward = Vector3.new(0,0,-1) end
			forward = forward.Unit
			tunnelFolder = New("Folder", { Name = "BY_ORI_WARP_TUNNEL" }, workspace)
			local rings = {}
			for i = 1, 10 do
				local dist = 16 + i*14
				local p = New("Part", { Shape = Enum.PartType.Cylinder, Size = Vector3.new(6,22,22), Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Material = Enum.Material.Neon, Color = Color3.fromHSV((i-1)/10,0.85,1), Transparency = 0.25 }, tunnelFolder)
				table.insert(rings, { part = p, dist = dist, idx = i })
			end
			local wasAnchored = hrp.Anchored
			hrp.Anchored = true
			TweenService:Create(cam, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = 105 }):Play()
			local elapsed = 0
			warpConn = RunService.RenderStepped:Connect(function(dt)
				if exited then if warpConn then warpConn:Disconnect(); warpConn = nil end; return end
				elapsed = elapsed + dt
				local t = math.clamp(elapsed/1.15, 0, 1)
				for _, r in ipairs(rings) do
					local pos = startPos + forward * math.max(4, r.dist - t*150)
					r.part.CFrame = CFrame.lookAt(pos, pos+forward) * CFrame.Angles(0, math.rad(90), 0)
					r.part.Color = Color3.fromHSV((r.idx/10 + elapsed) % 1, 0.85, 1)
				end
				if t >= 1 then
					warpConn:Disconnect(); warpConn = nil
					char:PivotTo(target)
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.Anchored = wasAnchored
					TweenService:Create(cam, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = origFov }):Play()
					if tunnelFolder then tunnelFolder:Destroy(); tunnelFolder = nil end
					warping = false
					if onDone then onDone() end
				end
			end)
		end

		local function WarpToOri()
			local _, _, hrp = Parts()
			if not hrp or warping then return end
			if not savedReturnCFrame then savedReturnCFrame = hrp.CFrame end
			BuildOriWorld()
			PlayWarp(oriSpawn + Vector3.new(0,3,0))
		end

		local function ReturnBack()
			local _, _, hrp = Parts()
			if not hrp or warping or not savedReturnCFrame then return end
			local target = savedReturnCFrame
			PlayWarp(target, function() savedReturnCFrame = nil end)
		end

		local function StreamAroundPos(pos)
			if workspace.StreamingEnabled and type(Player.RequestStreamAroundAsync) == "function" then
				pcall(function() Player:RequestStreamAroundAsync(pos, 6) end)
			end
		end

		local function ResetCharVelocity(char)
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") then
					d.AssemblyLinearVelocity = Vector3.zero
					d.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end

		local function GetTargetAnchor(targetPlr)
			local tChar = targetPlr.Character
			if not tChar then return nil, "no character" end
			local anchor = tChar:FindFirstChild("HumanoidRootPart") or tChar.PrimaryPart or tChar:FindFirstChild("UpperTorso") or tChar:FindFirstChild("Torso") or tChar:FindFirstChild("Head")
			if anchor and anchor:IsA("BasePart") then return anchor, nil end
			return nil, "character not ready"
		end

		local function TeleportToPlayer(targetPlr, onStatus)
			if not targetPlr or targetPlr == Player then return false, "invalid target" end
			local char, hum, hrp = Parts()
			if not char or not hum or not hrp then return false, "local character not ready" end
			local anchor, reason = GetTargetAnchor(targetPlr)
			if not anchor then
				if onStatus then onStatus("Waiting for " .. targetPlr.Name .. " stream...") end
				StreamAroundPos(workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position or hrp.Position)
				task.wait(0.2)
				anchor, reason = GetTargetAnchor(targetPlr)
				if not anchor then return false, reason or "character not ready" end
			end
			if not savedReturnCFrame then savedReturnCFrame = hrp.CFrame end
			local targetPos = anchor.Position
			StreamAroundPos(targetPos)
			local wasFly = flying
			if wasFly then StopFly() end
			local dest = CFrame.lookAt(targetPos + Vector3.new(0,3.5,0) - (anchor.CFrame.LookVector*4), targetPos + Vector3.new(0,1.5,0))
			for _ = 1, 3 do
				char:PivotTo(dest)
				ResetCharVelocity(char)
				local freshAnchor = GetTargetAnchor(targetPlr)
				if freshAnchor then
					targetPos = freshAnchor.Position
					dest = CFrame.lookAt(targetPos + Vector3.new(0,3.5,0) - (freshAnchor.CFrame.LookVector*4), targetPos + Vector3.new(0,1.5,0))
				end
				if (hrp.Position - targetPos).Magnitude < 16 then break end
				task.wait(0.08)
			end
			if wasFly then task.delay(0.12, function() if not exited then StartFly() end end) end
			return true, nil
		end

		local UpdatePrivateDesc
		local function IsSoloServer() return #Players:GetPlayers() <= 1 end

		local function GetHttpRequest()
			if syn and type(syn.request) == "function" then return syn.request end
			if type(request) == "function" then return request end
			if type(http_request) == "function" then return http_request end
			if type(fluxus) == "table" and type(fluxus.request) == "function" then return fluxus.request end
			return nil
		end

		local function QueueSelfOnTeleport()
			if LOADER_URL == "" then return false end
			local q = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport) or queueonteleport
			if type(q) ~= "function" then return false end
			local code = string.format('task.spawn(function() repeat task.wait() until game:IsLoaded() and game:GetService("Players").LocalPlayer; loadstring(game:HttpGet("%s?v="..tostring(os.time()).."_"..tostring(math.random(10000,99999)),true))() end)', LOADER_URL)
			return pcall(q, code)
		end

		local function HttpGetAny(url)
			local body
			local req = GetHttpRequest()
			if req then
				local ok, res = pcall(function() return req({ Url = url, Method = "GET" }) end)
				if ok and type(res) == "table" then body = res.Body or res.body end
			end
			if (type(body) ~= "string" or body == "") and game and game.HttpGet then
				local ok, res = pcall(function() return game:HttpGet(url, true) end)
				if not ok then ok, res = pcall(function() return game:HttpGet(url) end) end
				if ok and type(res) == "string" then body = res end
			end
			if type(body) ~= "string" or body == "" then return nil end
			local trimmed = string.match(body, "^%s*(.-)%s*$") or ""
			if string.sub(trimmed, 1, 1) == "<" then return nil end
			return body
		end

		local function FetchServers(cursor, limit)
			local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=" .. tostring(limit or 100) .. "&excludeFullGames=true"
			if cursor and cursor ~= "" then url = url .. "&cursor=" .. tostring(cursor) end
			local body = HttpGetAny(url)
			if not body then return nil end
			local ok, decoded = pcall(function() return HttpService:JSONDecode(body) end)
			if ok and type(decoded) == "table" and type(decoded.data) == "table" then return decoded end
			return nil
		end

		local function CollectServers()
			local cursor, pages = "", 0
			local out, seen = {}, {}
			while pages < 6 do
				local data = FetchServers(cursor, 100)
				if not data or type(data.data) ~= "table" then break end
				for _, s in ipairs(data.data) do
					if type(s) == "table" and type(s.id) == "string" and s.id ~= "" and s.id ~= game.JobId
						and type(s.playing) == "number" and type(s.maxPlayers) == "number" and s.playing < s.maxPlayers
						and (s.PrivateServerId == nil or s.PrivateServerId == "") and (s.reservedServerId == nil or s.reservedServerId == "")
						and s.isPrivate ~= true and seen[s.id] == nil then
						seen[s.id] = true
						table.insert(out, s)
					end
				end
				pages = pages + 1
				cursor = data.nextPageCursor
				if not cursor or cursor == "" then break end
				task.wait(0.15)
			end
			table.sort(out, function(a, b)
				if a.playing == b.playing then return tostring(a.id) < tostring(b.id) end
				return a.playing < b.playing
			end)
			return out
		end

		local hopConn
		local function SetHopDesc(text) local o = ui.privateMode; if o and o.Row then o.Row.Desc.Text = text end end

		local function HopToSoloServer()
			if hopping then return false end
			hopping = true
			SetHopDesc("Finding a quiet server...")
			task.spawn(function()
				local list = CollectServers()
				if #list == 0 then SetHopDesc("No list found - teleporting to a random server...") end
				if hopConn then hopConn:Disconnect(); hopConn = nil end
				local failed = false
				hopConn = TeleportService.TeleportInitFailed:Connect(function(plr, _result, err)
					if typeof(plr) == "Instance" and plr ~= Player then return end
					failed = true
					warn("[ORI] Teleport failed: " .. tostring(err))
				end)
				local function done(delay)
					if hopConn then hopConn:Disconnect(); hopConn = nil end
					task.delay(delay or 15, function() hopping = false end)
				end
				local attempts = 0
				while attempts < 4 do
					attempts = attempts + 1
					failed = false
					QueueSelfOnTeleport()
					local target = list[attempts]
					local ok = false
					if target and target.id then
						ok = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, target.id, Player, { src = "ori-solo-hop" }) end)
					end
					if not ok then
						if attempts >= math.max(1, #list) then
							ok = pcall(function() TeleportService:Teleport(game.PlaceId, Player, { src = "ori-solo-hop" }) end)
						end
					end
					if not ok then
						task.wait(0.3)
					else
						local waited = 0
						while waited < 8 and not failed do task.wait(0.25); waited = waited + 0.25 end
						if not failed then done(15); return end
						task.wait(0.6)
					end
				end
				QueueSelfOnTeleport()
				pcall(function() TeleportService:Teleport(game.PlaceId, Player, { src = "ori-solo-hop" }) end)
				done(12)
			end)
			return true
		end

		local function CopyJobId()
			local id = tostring(game.JobId)
			if type(setclipboard) == "function" then
				pcall(setclipboard, id)
			end
			return id
		end

		local function RejoinServer()
			pcall(function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Player)
			end)
		end

		UpdatePrivateDesc = function()
			local o = ui.privateMode
			if not (o and o.Row) then return end
			local others = math.max(0, #Players:GetPlayers() - 1)
			if not privateMode then o.Row.Desc.Text = "Takes you to a solo public server. (" .. tostring(others) .. " others here)"
			elseif IsSoloServer() then o.Row.Desc.Text = "Private mode on. Solo server active."
			elseif ui.allowOthers and ui.allowOthers.Get and ui.allowOthers.Get() then o.Row.Desc.Text = "Open to people. " .. tostring(others) .. " other player(s) allowed."
			else o.Row.Desc.Text = "Locked: hopping to a solo server..." end
		end

		local function EnforcePrivate()
			UpdatePrivateDesc()
			if not privateMode then return end
			QueueSelfOnTeleport()
			if ui.allowOthers and ui.allowOthers.Get and ui.allowOthers.Get() then return end
			if IsSoloServer() then return end
			task.spawn(function() if hopping then return end; HopToSoloServer() end)
		end

		local function SetPrivateMode(v)
			privateMode = v and true or false
			envStore.ORI_PRIVATE_ON = privateMode
			setUI("privateMode", privateMode)
			if privateConn then privateConn:Disconnect(); privateConn = nil end
			if privateMode then
				QueueSelfOnTeleport()
				privateConn = Players.PlayerAdded:Connect(function(plr) if plr ~= Player then EnforcePrivate() end end)
				Track(privateConn)
				Track(Players.PlayerRemoving:Connect(function() if privateMode then task.delay(0.1, UpdatePrivateDesc) end end))
				EnforcePrivate()
			else UpdatePrivateDesc() end
		end

		local function SetAllowOthers(v)
			if ui.allowOthers then ui.allowOthers.Set(v and true or false) end
			EnforcePrivate()
		end

		

		-- ══════════════════════════════════════════════════════════
		-- SHOOTERS: FOV CIRCLE + CAMERA-ONLY AIM ASSIST
		-- client side only (camera + GUI) — never fires server remotes
		-- ══════════════════════════════════════════════════════════
		local FovCircle = New("Frame", {
			Name = "ORI_FOV",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(fovSize, fovSize),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 60,
		}, Gui)
		Corner(FovCircle, 999)
		local FovStroke = Stroke(FovCircle, Color3.new(1, 1, 1), 1.6, 0.15)
		local FovFill = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.97, BorderSizePixel = 0, ZIndex = 59 }, FovCircle)
		Corner(FovFill, 999)
		OnAccent(function(c) FovFill.BackgroundColor3 = c end)
		local FovDot = New("Frame", { Size = UDim2.fromOffset(5, 5), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 61 }, FovCircle)
		Corner(FovDot, 3)
		OnAccent(function(c) FovDot.BackgroundColor3 = c end)

		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.IgnoreWater = true

		local lockOn, aimTarget = false, nil

		local function IsEnemy(plr)
			if plr == Player then return false end
			local mt, ot = Player.Team, plr.Team
			if mt and ot and mt == ot then return false end
			return true
		end

		local function GetHead(plr)
			local char = plr.Character
			if not char then return nil, nil end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then return nil, nil end
			local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
			return head, char
		end

		local function RayVisible(fromPos, targetPos, targetChar)
			if not targetChar then return false end
			rayParams.FilterDescendantsInstances = { Player.Character or workspace }
			local delta = targetPos - fromPos
			if delta.Magnitude < 1 then return true end
			local hit = workspace:Raycast(fromPos, delta, rayParams)
			if not hit then return true end
			return hit.Instance ~= nil and hit.Instance:IsDescendantOf(targetChar)
		end

		-- closest player to the crosshair, inside the circle and visible
		local function FindTarget()
			local cam = workspace.CurrentCamera
			if not cam then return nil end
			local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
			local radius = fovSize * 0.5
			local best, bestScore = nil, math.huge
			for _, plr in ipairs(Players:GetPlayers()) do
				if IsEnemy(plr) then
					local head, char = GetHead(plr)
					if head then
						local vp, onScreen = cam:WorldToViewportPoint(head.Position)
						if onScreen and vp.Z > 0 then
							local sp = Vector2.new(vp.X, vp.Y)
							local d = (sp - center).Magnitude
							if d <= radius and RayVisible(cam.CFrame.Position, head.Position, char) then
								local score = d + vp.Z * 0.01
								if score < bestScore then
									bestScore = score
									best = plr
								end
							end
						end
					end
				end
			end
			return best
		end

		-- auto fire: a steady click cadence while the aimbot holds a lock.
		-- skips the click if the cursor sits on an interactive GUI (ours or
		-- the game's) so it can never press a button by accident.
		local function PointerOverGui()
			local blocked = false
			local ok, objs = pcall(function()
				local ml = UIS:GetMouseLocation()
				return GuiService:GetGuiObjectsAtPosition(ml.X, ml.Y)
			end)
			if ok and type(objs) == "table" then
				for _, o in ipairs(objs) do
					if o:IsA("GuiButton") or o:IsA("TextBox") or o.Active then
						blocked = true
						break
					end
				end
			end
			return blocked
		end

		local function AutoShootClick()
			if typing() or PointerOverGui() then return end
			if type(mouse1click) == "function" then
				pcall(mouse1click)
				return
			end
			local done = pcall(function()
				VirtualUser:MouseButton1Down()
				VirtualUser:MouseButton1Up()
			end)
			if not done then
				pcall(function()
					local ml = UIS:GetMouseLocation()
					UIS:SendMouseButtonEvent(ml.X, ml.Y, 0, false, game, 0)
				end)
			end
		end

		-- smooth camera assist.
		-- bound AFTER the stock camera script (Camera priority + 1) so the
		-- default camera can't overwrite our aim every frame — that override
		-- is what made the old aimbot do nothing.
		local AIM_STEP = "ORI_AimAssistStep"
		pcall(function() RunService:UnbindFromRenderStep(AIM_STEP) end)
		pcall(RunService.BindToRenderStep, RunService, AIM_STEP, Enum.RenderPriority.Camera.Value + 1, function(dt)
			if exited or not aimOn then
				lockOn = false
				aimTarget = nil
				fireTimer = 0
				return
			end

			FovStroke.Transparency = 0.15 + math.sin(os.clock() * 2.4) * 0.1
			FovStroke.Color = lockOn and Accent or Color3.new(1, 1, 1)

			local cam = workspace.CurrentCamera
			if not cam then return end
			if typing() then lockOn = false; aimTarget = nil; return end

			local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
			local radius = fovSize * 0.5

			-- hold the lock while the target stays in range, on screen and visible
			local target = aimTarget
			if target then
				local head, char = GetHead(target)
				local keep = false
				if head then
					local vp, onScreen = cam:WorldToViewportPoint(head.Position)
					if onScreen and vp.Z > 0
						and (Vector2.new(vp.X, vp.Y) - center).Magnitude <= radius * 1.5
						and RayVisible(cam.CFrame.Position, head.Position, char) then
						keep = true
					end
				end
				if not keep then target = nil end
			end

			if not target then
				target = FindTarget()
				-- hit chance is rolled once, when a fresh lock is taken
				if target and math.random(100) > hitChance then target = nil end
				aimTarget = target
			end
			if not target then lockOn = false; return end

			local head = GetHead(target)
			if not head then lockOn = false; aimTarget = nil; return end
			lockOn = true

			-- frame-rate independent smoothing (same feel at 30 / 60 / 144 fps)
			local desired = CFrame.lookAt(cam.CFrame.Position, head.Position)
			local alpha = 1 - math.exp(-16 * math.min(dt, 0.1))
			cam.CFrame = cam.CFrame:Lerp(desired, math.clamp(alpha, 0, 1))

			-- optional auto fire: steady shots while the lock holds
			if autoFire then
				fireTimer = fireTimer + (dt or 0.016)
				if fireTimer >= 0.1 then
					fireTimer = 0
					AutoShootClick()
				end
			end
		end)

		local function SetAimbot(v)
			aimOn = v and true or false
			if FovCircle then FovCircle.Visible = aimOn end
			if not aimOn then lockOn = false; aimTarget = nil end
		end

		local function SetFov(px)
			fovSize = math.clamp(math.floor(px), 80, 700)
			if FovCircle then FovCircle.Size = UDim2.fromOffset(fovSize, fovSize) end
		end

		local function SetHit(v)
			hitChance = math.clamp(math.floor(v), 5, 100)
		end

		

		-- ══════════════════════════════════════════════════════════
		-- NEW UI (PLAYERS HUB 860x556 DESIGN)
		-- ══════════════════════════════════════════════════════════
		local THEMES = {
			{ id="glass",  name="Midnight Glass", a=Color3.fromRGB(85,96,238),   b=Color3.fromRGB(122,79,230),  bg=Color3.fromRGB(13,14,19),  panel=Color3.fromRGB(24,26,36),  row=Color3.fromRGB(30,32,44),  rowHover=Color3.fromRGB(44,47,63),  off=Color3.fromRGB(72,76,94),  text=Color3.fromRGB(242,243,250), mute=Color3.fromRGB(154,161,189), line=Color3.fromRGB(255,255,255), deco="none" },
			{ id="galaxy", name="Galaxy",         a=Color3.fromRGB(138,79,224),  b=Color3.fromRGB(90,63,208),   bg=Color3.fromRGB(4,5,11),    panel=Color3.fromRGB(14,15,32),  row=Color3.fromRGB(18,20,40),  rowHover=Color3.fromRGB(30,33,62),  off=Color3.fromRGB(58,60,96),  text=Color3.fromRGB(244,245,255), mute=Color3.fromRGB(148,153,202), line=Color3.fromRGB(214,220,255), deco="galaxy" },
			{ id="aurora", name="Aurora",         a=Color3.fromRGB(15,138,95),   b=Color3.fromRGB(11,122,116),  bg=Color3.fromRGB(6,18,20),   panel=Color3.fromRGB(12,30,34),  row=Color3.fromRGB(16,39,43),  rowHover=Color3.fromRGB(24,54,59),  off=Color3.fromRGB(56,86,90),  text=Color3.fromRGB(239,253,251), mute=Color3.fromRGB(146,190,186), line=Color3.fromRGB(226,255,250), deco="aurora" },
			{ id="sunset", name="Sunset",         a=Color3.fromRGB(214,85,42),   b=Color3.fromRGB(184,50,79),   bg=Color3.fromRGB(21,12,16),   panel=Color3.fromRGB(36,20,27),  row=Color3.fromRGB(46,26,34),  rowHover=Color3.fromRGB(62,36,46),  off=Color3.fromRGB(96,70,78),  text=Color3.fromRGB(255,247,243), mute=Color3.fromRGB(212,176,170), line=Color3.fromRGB(255,235,225), deco="sunset" },
			{ id="neon",   name="Cyber Neon",     a=Color3.fromRGB(8,145,178),   b=Color3.fromRGB(14,116,144),  bg=Color3.fromRGB(4,6,8),     panel=Color3.fromRGB(10,18,22),  row=Color3.fromRGB(14,24,29),  rowHover=Color3.fromRGB(22,36,43),  off=Color3.fromRGB(54,76,84),  text=Color3.fromRGB(235,255,253), mute=Color3.fromRGB(136,174,176), line=Color3.fromRGB(230,255,255), deco="grid" },
		}

		local themeIdx = 2 -- Galaxy default, matching HTML S.theme = 1
		local Theme = THEMES[themeIdx]
		local Accent = Theme.a
		local rainbowOn = true
		local meteorsOn = true
		local nebulaOn = true
		local starSpeed = 3
		local smoothStop = true
		local airControl = false
		local autoHeal = true
		local lowHpWarn = true
		local safeLand = false
		local crosshairOn = true
		local hitMarkersOn = false
		local reloadRemindOn = false
		local savedSpotsOn = true
		local notifOn = true
		local soundsOn = false
		local rememberPos = true
		local allowOthers = false
		local minimized = false
		local hubOpen = true
		local donePlayer = nil
		local refreshingPlayers = false
		local activeTab = "Players"
		local searchQuery = ""

		local RainbowSeq = ColorSequence.new({
			ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 60, 140)),
			ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 175, 45)),
			ColorSequenceKeypoint.new(0.40, Color3.fromRGB(60, 255, 175)),
			ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 195, 255)),
			ColorSequenceKeypoint.new(0.80, Color3.fromRGB(165, 80, 255)),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 60, 140)),
		})

		local function New(class, props, parent)
			local o = Instance.new(class)
			for k, v in pairs(props) do o[k] = v end
			if parent then o.Parent = parent end
			return o
		end
		local function Corner(parent, r) return New("UICorner", { CornerRadius = UDim.new(0, r) }, parent) end
		local function Stroke(parent, col, thickness, transparency)
			return New("UIStroke", {
				Color = col,
				Thickness = thickness or 1,
				Transparency = transparency or 0,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}, parent)
		end

		local Gui = New("ScreenGui", {
			Name = "BY_ORI_HUB",
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			IgnoreGuiInset = true,
		}, PlayerGui)

		local Launcher = New("TextButton", {
			Name = "Launcher",
			Size = UDim2.fromOffset(60, 60),
			Position = UDim2.new(1, -88, 1, -88),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Text = "P",
			Font = Enum.Font.GothamBlack,
			TextSize = 24,
			TextColor3 = Color3.new(1, 1, 1),
			AutoButtonColor = false,
			Visible = false,
			ZIndex = 40,
		}, Gui)
		Corner(Launcher, 20)
		local LauncherGrad = New("UIGradient", { Color = ColorSequence.new(Theme.a, Theme.b), Rotation = 135 }, Launcher)

		
		local Shadow = New("ImageLabel", {
			Name = "Shadow",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 12),
			Size = UDim2.new(0, 932, 0, 628),
			BackgroundTransparency = 1,
			Image = "rbxassetid://6014261993",
			ImageColor3 = Color3.new(0, 0, 0),
			ImageTransparency = 0.48,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(49, 49, 450, 450),
			Active = false,
			ZIndex = 3,
		}, Gui)

		local Frame = New("Frame", {
			Name = "Frame",
			Size = UDim2.fromOffset(866, 562),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 5,
		}, Gui)
		Corner(Frame, 26)
		local FrameGrad = New("UIGradient", { Color = RainbowSeq, Enabled = true }, Frame)
		local FrameStroke = Stroke(Frame, Color3.fromRGB(255, 255, 255), 1, 0.86)

		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local uiScale = New("UIScale", {
			Scale = math.clamp(math.min((vp.X - 36) / 866, (vp.Y - 36) / 562), 0.5, 1),
		}, Frame)
		if workspace.CurrentCamera then
			Track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				local cur = workspace.CurrentCamera.ViewportSize
				uiScale.Scale = math.clamp(math.min((cur.X - 36) / 866, (cur.Y - 36) / 562), 0.5, 1)
			end))
		end

		local Win = New("Frame", {
			Name = "Win",
			Size = UDim2.new(1, -6, 1, -6),
			Position = UDim2.fromOffset(3, 3),
			BackgroundColor3 = Theme.bg,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 6,
		}, Frame)
		Corner(Win, 23)

		local DecoLayer = New("Frame", {
			Name = "DecoLayer",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, Win)

		-- Galaxy stars & wisps
		local starField
		local function StopStarField()
			if starField and starField.sizeConn then
				pcall(function() starField.sizeConn:Disconnect() end)
			end
			starField = nil
		end

		local function BuildGalaxy()
			StopStarField()
			for _, ch in ipairs(DecoLayer:GetChildren()) do ch:Destroy() end
			local w = math.max(400, Win.AbsoluteSize.X)
			local h = math.max(300, Win.AbsoluteSize.Y)
			local rng = Random.new(90210)
			local sf = { t = 0, w = w, h = h, rng = rng, stars = {}, wisps = {}, meteors = {}, meteorIn = 4.2 }
			starField = sf

			local nebHolder = New("Frame", { Name = "Nebula", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = nebulaOn, ZIndex = 7 }, DecoLayer)
			local wispSpecs = {
				{ w = 380, h = 300, x = -60, y = 40, col = Color3.fromRGB(110, 70, 255), tr = 0.86 },
				{ w = 340, h = 280, x = w - 280, y = h - 220, col = Color3.fromRGB(40, 130, 255), tr = 0.88 },
				{ w = 260, h = 220, x = 300, y = -60, col = Color3.fromRGB(255, 80, 200), tr = 0.90 },
			}
			for _, sp in ipairs(wispSpecs) do
				local f = New("Frame", {
					Size = UDim2.fromOffset(sp.w, sp.h),
					Position = UDim2.fromOffset(sp.x, sp.y),
					BackgroundColor3 = sp.col,
					BackgroundTransparency = sp.tr,
					BorderSizePixel = 0,
					ZIndex = 7,
				}, nebHolder)
				Corner(f, math.floor(math.min(sp.w, sp.h) / 2))
				table.insert(sf.wisps, { f = f, x = sp.x, y = sp.y, tr = sp.tr, ph = rng:NextNumber(0, 6.28), drift = rng:NextNumber(-4, 4) })
			end

			for i = 1, 140 do
				local sz = (i <= 25) and 3 or ((i <= 70) and 2 or 1)
				local x = rng:NextNumber(0, w)
				local y = rng:NextNumber(0, h)
				local col = (rng:NextNumber() < 0.45) and Color3.new(1, 1, 1) or Color3.fromHSV(rng:NextNumber(0, 1), 0.55, 1)
				local baseT = (sz == 3) and 0.18 or ((sz == 2) and 0.36 or 0.55)
				local st = New("Frame", {
					Size = UDim2.fromOffset(sz, sz),
					Position = UDim2.fromOffset(x, y),
					BackgroundColor3 = col,
					BackgroundTransparency = baseT,
					BorderSizePixel = 0,
					ZIndex = 8,
				}, DecoLayer)
				Corner(st, sz)
				table.insert(sf.stars, {
					f = st, x = x, y = y,
					vx = rng:NextNumber(-12, 12) * (sz * 0.45),
					vy = rng:NextNumber(-8, 8) * (sz * 0.45),
					baseT = baseT,
					freq = rng:NextNumber(1.2, 3.4),
					ph = rng:NextNumber(0, 6.28),
				})
			end

			local metHolder = New("Frame", { Name = "Meteors", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = meteorsOn, ZIndex = 8 }, DecoLayer)
			sf.metHolder = metHolder
			sf.sizeConn = Win:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				local s = Win.AbsoluteSize
				if s.X > 100 and s.Y > 100 then sf.w, sf.h = s.X, s.Y end
			end)
		end

		local function BuildDeco(kind)
			StopStarField()
			for _, ch in ipairs(DecoLayer:GetChildren()) do ch:Destroy() end
			if kind == "galaxy" then
				BuildGalaxy()
			elseif kind == "aurora" then
				for i, y in ipairs({ 0.05, 0.38, 0.72 }) do
					local b = New("Frame", {
						Size = UDim2.new(1.3, 0, 0.28, 0),
						Position = UDim2.fromScale(-0.15, y),
						BackgroundColor3 = Theme.a,
						BackgroundTransparency = 0.88,
						BorderSizePixel = 0,
						Rotation = i * 3,
						ZIndex = 7,
					}, DecoLayer)
					New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.78), NumberSequenceKeypoint.new(1, 1) }) }, b)
				end
			elseif kind == "sunset" then
				local g = New("Frame", {
					Size = UDim2.new(1.3, 0, 0.5, 0),
					Position = UDim2.fromScale(-0.15, 0.55),
					BackgroundColor3 = Theme.a,
					BackgroundTransparency = 0.84,
					BorderSizePixel = 0,
					ZIndex = 7,
				}, DecoLayer)
				New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.76) }) }, g)
			elseif kind == "grid" then
				for x = 0.1, 0.9, 0.1 do
					New("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.fromScale(x, 0), BackgroundColor3 = Theme.a, BackgroundTransparency = 0.92, BorderSizePixel = 0, ZIndex = 7 }, DecoLayer)
				end
			end
		end

		-- Header (64px)
		
		local GlassHighlight = New("Frame", {
			Name = "GlassHighlight",
			Size = UDim2.new(1, 0, 0, 88),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.975,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 8,
		}, Win)
		New("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.86),
				NumberSequenceKeypoint.new(0.65, 0.97),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, GlassHighlight)

		local Head = New("Frame", {
			Name = "Head",
			Size = UDim2.new(1, 0, 0, 64),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.97,
			BorderSizePixel = 0,
			ZIndex = 12,
		}, Win)
		New("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.93, BorderSizePixel = 0, ZIndex = 13 }, Head)

		local Logo = New("Frame", { Size = UDim2.fromOffset(38, 38), Position = UDim2.fromOffset(22, 13), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 13 }, Head)
		Corner(Logo, 12)
		local LogoGrad = New("UIGradient", { Color = ColorSequence.new(Theme.a, Theme.b), Rotation = 135 }, Logo)
		New("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "P", Font = Enum.Font.GothamBold, TextSize = 17, TextColor3 = Color3.new(1, 1, 1), ZIndex = 14 }, Logo)

		New("TextLabel", { Size = UDim2.new(1, -180, 0, 22), Position = UDim2.fromOffset(74, 12), BackgroundTransparency = 1, Text = "By Ori889911 And Ori", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.fromRGB(245, 246, 255), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13 }, Head)
		New("TextLabel", { Size = UDim2.new(1, -180, 0, 16), Position = UDim2.fromOffset(74, 34), BackgroundTransparency = 1, Text = "Version " .. VERSION .. "  ·  4K Crystal Edition", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(154, 161, 189), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13 }, Head)

		local function MakeHeadBtn(txt, xOff, isClose)
			local b = New("TextButton", {
				Size = UDim2.fromOffset(38, 38),
				Position = UDim2.new(1, xOff, 0.5, -19),
				BackgroundColor3 = isClose and Color3.fromRGB(229, 72, 77) or Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = isClose and 0.65 or 0.94,
				Text = txt,
				Font = Enum.Font.GothamBold,
				TextSize = 16,
				TextColor3 = Color3.fromRGB(220, 224, 242),
				AutoButtonColor = false,
				ZIndex = 14,
			}, Head)
			Corner(b, 11)
			Stroke(b, Color3.new(1, 1, 1), 1, 0.90)
			return b
		end
		local MinBtn = MakeHeadBtn("–", -104, false)
		local CloseBtn = MakeHeadBtn("×", -58, true)

		-- Dragging
		do
			local dragging, dragStart, startPos = false, nil, nil
			Head.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					local okM, overM = pcall(function() return MinBtn:IsMouseOver() end)
					local okC, overC = pcall(function() return CloseBtn:IsMouseOver() end)
					if (okM and overM) or (okC and overC) then return end
					dragging = true; dragStart = input.Position; startPos = Frame.Position
				end
			end)
			Track(UIS.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					local d = input.Position - dragStart
					Frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
				end
			end))
			Track(UIS.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end))
		end

		-- Body
		local Body = New("Frame", {
			Name = "Body",
			Size = UDim2.new(1, 0, 1, -64),
			Position = UDim2.fromOffset(0, 64),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 10,
		}, Win)

		-- Sidebar (232px)
		local Side = New("Frame", {
			Name = "Side",
			Size = UDim2.new(0, 232, 1, 0),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.80,
			BorderSizePixel = 0,
			ZIndex = 11,
		}, Body)
		New("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.93, BorderSizePixel = 0, ZIndex = 12 }, Side)

		local SearchBoxWrap = New("Frame", { Size = UDim2.new(1, -32, 0, 42), Position = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.95, BorderSizePixel = 0, ZIndex = 12 }, Side)
		Corner(SearchBoxWrap, 12)
		Stroke(SearchBoxWrap, Color3.new(1, 1, 1), 1, 0.90)
		New("TextLabel", { Size = UDim2.fromOffset(28, 42), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1, Text = "🔍", TextSize = 13, ZIndex = 13 }, SearchBoxWrap)
		local SearchBox = New("TextBox", {
			Size = UDim2.new(1, -42, 1, 0),
			Position = UDim2.fromOffset(36, 0),
			BackgroundTransparency = 1,
			PlaceholderText = "Search",
			PlaceholderColor3 = Color3.fromRGB(154, 161, 189),
			Text = "",
			Font = Enum.Font.Gotham,
			TextSize = 13,
			TextColor3 = Color3.fromRGB(230, 232, 245),
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ZIndex = 13,
		}, SearchBoxWrap)

		New("TextLabel", { Size = UDim2.new(1, -32, 0, 22), Position = UDim2.fromOffset(16, 68), BackgroundTransparency = 1, Text = "HUB", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromRGB(143, 150, 179), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12 }, Side)

		local NavScroll = New("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, -142),
			Position = UDim2.fromOffset(0, 94),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ZIndex = 12,
		}, Side)
		New("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, NavScroll)
		New("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, NavScroll)

		local Foot = New("Frame", { Size = UDim2.new(1, -32, 0, 30), Position = UDim2.new(0, 16, 1, -44), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.95, BorderSizePixel = 0, ZIndex = 12 }, Side)
		Corner(Foot, 15)
		Stroke(Foot, Color3.new(1, 1, 1), 1, 0.90)
		local FootDot = New("Frame", { Size = UDim2.fromOffset(7, 7), Position = UDim2.fromOffset(12, 11.5), BackgroundColor3 = Theme.a, BorderSizePixel = 0, ZIndex = 13 }, Foot)
		Corner(FootDot, 4)
		New("TextLabel", { Size = UDim2.new(1, -32, 1, 0), Position = UDim2.fromOffset(26, 0), BackgroundTransparency = 1, Text = "RightShift · hide hub", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(163, 169, 196), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13 }, Foot)

		-- Main content
		local MainScroll = New("ScrollingFrame", {
			Name = "Main",
			Size = UDim2.new(1, -232, 1, 0),
			Position = UDim2.fromOffset(232, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Theme.a,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ZIndex = 11,
		}, Body)
		New("UIPadding", { PaddingTop = UDim.new(0, 22), PaddingBottom = UDim.new(0, 22), PaddingLeft = UDim.new(0, 28), PaddingRight = UDim.new(0, 28) }, MainScroll)
		local MainLayout = New("UIListLayout", { Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder }, MainScroll)

		-- Toast
		local Toast = New("Frame", {
			Name = "Toast",
			Size = UDim2.fromOffset(320, 40),
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -22),
			BackgroundColor3 = Color3.fromRGB(24, 27, 40),
			BackgroundTransparency = 0.03,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 30,
		}, Win)
		Corner(Toast, 14)
		local ToastStroke = Stroke(Toast, Theme.a, 1, 0)
		local ToastLbl = New("TextLabel", { Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = Color3.fromRGB(242, 243, 250), ZIndex = 31 }, Toast)

		local toastToken = 0
		local function Say(msg)
			if not notifOn then return end
			toastToken = toastToken + 1
			local my = toastToken
			ToastLbl.Text = tostring(msg)
			Toast.Visible = true
			task.delay(2.4, function()
				if toastToken == my then Toast.Visible = false end
			end)
		end

		local TABS = {
			{ id="Movement",   icon="⚡", sub="Speed, jump and sprint." },
			{ id="Flight",     icon="🕊️", sub="Take to the air." },
			{ id="Survival",   icon="🛡️", sub="Stay alive longer." },
			{ id="Shooters",   icon="🎯", sub="Helpers for shooter games." },
			{ id="Players",    icon="👥", sub="Jump to anyone in the server with a single tap." },
			{ id="Travel",     icon="🌌", sub="Warp around and switch servers." },
			{ id="Appearance", icon="🎨", sub="Pick a theme for the hub." },
			{ id="Settings",   icon="⚙️", sub="Preferences for the hub." },
		}

		local RenderMain, RenderNav, ApplyTheme
		local navButtons = {}

		local function ClearMain()
			for _, ch in ipairs(MainScroll:GetChildren()) do
				if not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") then ch:Destroy() end
			end
		end

		local function MakeCard(order)
			local c = New("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Theme.panel,
				BackgroundTransparency = 0.25,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				LayoutOrder = order,
				ZIndex = 12,
			}, MainScroll)
			Corner(c, 18)
			Stroke(c, Color3.new(1, 1, 1), 1, 0.91)
			New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, c)
			return c
		end

		local function AddDivider(card, order)
			if order > 1 then
				New("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.93, BorderSizePixel = 0, LayoutOrder = order * 10 - 1, ZIndex = 13 }, card)
			end
		end

		local function AddToggleRow(card, order, title, desc, getVal, onToggle)
			AddDivider(card, order)
			local r = New("TextButton", { Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = order * 10, ZIndex = 13 }, card)
			New("TextLabel", { Size = UDim2.new(1, -110, 0, 20), Position = UDim2.fromOffset(18, 12), BackgroundTransparency = 1, Text = title, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14 }, r)
			New("TextLabel", { Size = UDim2.new(1, -110, 0, 18), Position = UDim2.fromOffset(18, 35), BackgroundTransparency = 1, Text = desc, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Theme.mute, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14 }, r)
			local v = getVal()
			local sw = New("Frame", { Size = UDim2.fromOffset(48, 28), Position = UDim2.new(1, -66, 0.5, -14), BackgroundColor3 = v and Theme.a or Theme.off, BorderSizePixel = 0, ZIndex = 14 }, r)
			Corner(sw, 14)
			local knob = New("Frame", { Size = UDim2.fromOffset(22, 22), Position = v and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 15 }, sw)
			Corner(knob, 11)
			r.MouseButton1Click:Connect(function() onToggle(not getVal()) end)
		end

		local function AddStepperRow(card, order, title, desc, getText, onStep)
			AddDivider(card, order)
			local r = New("Frame", { Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1, LayoutOrder = order * 10, ZIndex = 13 }, card)
			New("TextLabel", { Size = UDim2.new(1, -210, 0, 20), Position = UDim2.fromOffset(18, 12), BackgroundTransparency = 1, Text = title, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14 }, r)
			New("TextLabel", { Size = UDim2.new(1, -210, 0, 18), Position = UDim2.fromOffset(18, 35), BackgroundTransparency = 1, Text = desc, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Theme.mute, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14 }, r)
			local minus = New("TextButton", { Size = UDim2.fromOffset(36, 36), Position = UDim2.new(1, -158, 0.5, -18), BackgroundColor3 = Theme.rowHover, Text = "−", Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, ZIndex = 14 }, r)
			Corner(minus, 18)
			local val = New("TextLabel", { Size = UDim2.fromOffset(52, 36), Position = UDim2.new(1, -120, 0.5, -18), BackgroundTransparency = 1, Text = getText(), Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = Theme.text, ZIndex = 14 }, r)
			local plus = New("TextButton", { Size = UDim2.fromOffset(36, 36), Position = UDim2.new(1, -62, 0.5, -18), BackgroundColor3 = Theme.rowHover, Text = "+", Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, ZIndex = 14 }, r)
			Corner(plus, 18)
			minus.MouseButton1Click:Connect(function() onStep(-1); val.Text = getText() end)
			plus.MouseButton1Click:Connect(function() onStep(1); val.Text = getText() end)
		end

		local function AddActionRow(card, order, title, desc, primary, onClick)
			AddDivider(card, order)
			local r = New("TextButton", {
				Size = UDim2.new(1, 0, 0, 66),
				BackgroundColor3 = primary and Theme.a or Color3.new(1, 1, 1),
				BackgroundTransparency = primary and 0.15 or 1,
				Text = "",
				AutoButtonColor = false,
				LayoutOrder = order * 10,
				ZIndex = 13,
			}, card)
			if primary then
				New("UIGradient", { Color = ColorSequence.new(Theme.a, Theme.b), Rotation = 135 }, r)
			end
			New("TextLabel", { Size = UDim2.new(1, -60, 0, 20), Position = UDim2.fromOffset(18, 12), BackgroundTransparency = 1, Text = title, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14 }, r)
			New("TextLabel", { Size = UDim2.new(1, -60, 0, 18), Position = UDim2.fromOffset(18, 35), BackgroundTransparency = 1, Text = desc, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = primary and Color3.fromRGB(227, 230, 255) or Theme.mute, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14 }, r)
			New("TextLabel", { Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -36, 0.5, -12), BackgroundTransparency = 1, Text = "›", Font = Enum.Font.GothamBold, TextSize = 20, TextColor3 = Color3.fromRGB(195, 200, 222), ZIndex = 14 }, r)
			r.MouseButton1Click:Connect(onClick)
		end

		RenderNav = function()
			for _, ch in ipairs(NavScroll:GetChildren()) do
				if ch:IsA("TextButton") then ch:Destroy() end
			end
			local q = string.lower(searchQuery)
			for i, t in ipairs(TABS) do
				if q == "" or string.find(string.lower(t.id), q, 1, true) or t.id == activeTab then
					local on = (t.id == activeTab)
					local b = New("TextButton", {
						Size = UDim2.new(1, 0, 0, 44),
						BackgroundColor3 = on and Theme.a or Theme.rowHover,
						BackgroundTransparency = on and 0.68 or 1,
						Text = t.icon .. "   " .. t.id,
						Font = on and Enum.Font.GothamBold or Enum.Font.GothamMedium,
						TextSize = 14,
						TextColor3 = on and Color3.new(1, 1, 1) or Theme.mute,
						TextXAlignment = Enum.TextXAlignment.Left,
						AutoButtonColor = false,
						LayoutOrder = i,
						ZIndex = 13,
					}, NavScroll)
					Corner(b, 12)
					New("UIPadding", { PaddingLeft = UDim.new(0, 14) }, b)
					if on then Stroke(b, Theme.a, 1, 0.35) end
					b.MouseButton1Click:Connect(function()
						activeTab = t.id
						RenderNav()
						RenderMain()
					end)
					table.insert(navButtons, b)
				end
			end
		end

		RenderMain = function()
			ClearMain()
			local tabInfo = TABS[1]
			for _, t in ipairs(TABS) do if t.id == activeTab then tabInfo = t; break end end

			-- Header + chips
			local headRow = New("Frame", { Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 12 }, MainScroll)
			New("TextLabel", { Size = UDim2.new(1, -240, 0, 32), BackgroundTransparency = 1, Text = tabInfo.id, Font = Enum.Font.GothamBold, TextSize = 26, TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13 }, headRow)
			New("TextLabel", { Size = UDim2.new(1, -240, 0, 20), Position = UDim2.fromOffset(0, 34), BackgroundTransparency = 1, Text = tabInfo.sub, Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Theme.mute, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13 }, headRow)

			local chips = { "Speed " .. tostring(sprintOn and 48 or WalkSpeed), "Jump " .. tostring(JumpPower) }
			if flying then table.insert(chips, "Fly " .. tostring(flySpeed)) end
			if godEnabled then table.insert(chips, "God") end
			if noclipOn then table.insert(chips, "Noclip") end

			local chipHolder = New("Frame", { Size = UDim2.fromOffset(230, 56), Position = UDim2.new(1, -230, 0, 0), BackgroundTransparency = 1, ZIndex = 13 }, headRow)
			local chipGrid = New("UIGridLayout", { CellSize = UDim2.fromOffset(72, 24), CellPadding = UDim2.fromOffset(6, 6), HorizontalAlignment = Enum.HorizontalAlignment.Right, FillDirectionMaxCells = 3 }, chipHolder)
			for _, cTxt in ipairs(chips) do
				local ch = New("TextLabel", { Size = UDim2.fromOffset(72, 24), BackgroundColor3 = Theme.a, Text = cTxt, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), ZIndex = 14 }, chipHolder)
				Corner(ch, 12)
			end

			if activeTab == "Movement" then
				local c = MakeCard(2)
				AddStepperRow(c, 1, "Walk speed", "Base speed while walking.", function() return tostring(WalkSpeed) end, function(d) WalkSpeed = math.clamp(WalkSpeed + d * 5, 0, 150); statsManaged = true; ApplyStats(); RenderMain() end)
				AddStepperRow(c, 2, "Jump power", "Higher values jump higher.", function() return tostring(JumpPower) end, function(d) JumpPower = math.clamp(JumpPower + d * 15, 0, 350); statsManaged = true; ApplyStats(); RenderMain() end)
				AddToggleRow(c, 3, "Sprint", "Runs at 48 speed. Hold Left Shift to sprint once.", function() return sprintOn end, function(v) sprintOn = v; statsManaged = true; ApplyStats(); Say("Sprint " .. (v and "on" or "off")); RenderMain() end)
				AddToggleRow(c, 4, "Noclip", "Walk through walls and objects.", function() return noclipOn end, function(v) if v then StartNoclip() else StopNoclip() end; Say("Noclip " .. (v and "on" or "off")); RenderMain() end)
				AddToggleRow(c, 5, "Smooth stop", "Ease out when you let go of the keys.", function() return smoothStop end, function(v) smoothStop = v; RenderMain() end)
				AddToggleRow(c, 6, "Air control", "Steer more while jumping.", function() return airControl end, function(v) airControl = v; RenderMain() end)
				AddActionRow(c, 7, "Reset defaults", "Speed 16, jump 50, everything off.", true, function()
					WalkSpeed, JumpPower, flySpeed = DEFAULT_WALK, DEFAULT_JUMP, DEFAULT_FLY
					sprintOn = false; StopFly(); StopNoclip(); SetGod(false); ApplyStats(); statsManaged = false
					Say("Defaults restored"); RenderMain()
				end)
			elseif activeTab == "Flight" then
				local c = MakeCard(2)
				AddToggleRow(c, 1, "Flight", "WASD to move, Space up, Ctrl down, Shift to boost.", function() return flying end, function(v) if v then StartFly() else StopFly() end; Say("Flight " .. (v and "on" or "off")); RenderMain() end)
				AddStepperRow(c, 2, "Fly speed", "Speed while flying.", function() return tostring(flySpeed) end, function(d) flySpeed = math.clamp(flySpeed + d * 10, 10, 250); RenderMain() end)
				AddToggleRow(c, 3, "Hover", "Hold your height when you stop.", function() return true end, function() end)
				AddToggleRow(c, 4, "Glide", "Slow, gentle descent.", function() return false end, function() end)
			elseif activeTab == "Survival" then
				local c = MakeCard(2)
				AddToggleRow(c, 1, "God mode", "Heals you whenever you take damage.", function() return godEnabled end, function(v) SetGod(v); Say("God mode " .. (v and "on" or "off")); RenderMain() end)
				AddToggleRow(c, 2, "Auto heal", "Recover health over time.", function() return autoHeal end, function(v) autoHeal = v; RenderMain() end)
				AddToggleRow(c, 3, "Low health warning", "Flash the screen edges when health is low.", function() return lowHpWarn end, function(v) lowHpWarn = v; RenderMain() end)
				AddToggleRow(c, 4, "Safe landing", "Soften big falls.", function() return safeLand end, function(v) safeLand = v; RenderMain() end)
			elseif activeTab == "Shooters" then
				local c = MakeCard(2)
				AddToggleRow(c, 1, "Aimbot FOV", "Camera-only FOV circle & soft assist.", function() return aimOn end, function(v) SetAimbot(v); Say("Aimbot FOV " .. (v and "on" or "off")); RenderMain() end)
				AddStepperRow(c, 2, "FOV radius", "Size of the aim circle in pixels.", function() return tostring(fovSize) end, function(d) SetFov(fovSize + d * 30); RenderMain() end)
				AddStepperRow(c, 3, "Hit chance", "Assist strength percentage.", function() return tostring(hitChance) .. "%" end, function(d) SetHit(hitChance + d * 5); RenderMain() end)
				AddToggleRow(c, 4, "Auto fire", "Shoots by itself while the aimbot is locked.", function() return autoFire end, function(v) autoFire = v; fireTimer = 0; RenderMain() end)
				AddToggleRow(c, 5, "ESP box", "Crisp 2D box with corner brackets.", function() return espBoxOn end, function(v) espBoxOn = v; RenderMain() end)
				AddToggleRow(c, 6, "ESP body", "Skin-safe highlight through walls.", function() return espBodyOn end, function(v) espBodyOn = v; RenderMain() end)
				AddToggleRow(c, 7, "ESP names", "Name, distance & health bar on every box.", function() return espNamesOn end, function(v) espNamesOn = v; RenderMain() end)
				AddToggleRow(c, 8, "ESP outline", "White outline around highlighted bodies.", function() return boxOutline end, function(v) boxOutline = v; RenderMain() end)
				AddStepperRow(c, 9, "ESP max dist", "Maximum ESP range in studs.", function() return tostring(espMaxDist) end, function(d) espMaxDist = math.clamp(espMaxDist + d * 250, 250, 5000); RenderMain() end)
			elseif activeTab == "Players" then
				local others = {}
				for _, plr in ipairs(Players:GetPlayers()) do if plr ~= Player then table.insert(others, plr) end end
				table.sort(others, function(a, b) return string.lower(a.Name) < string.lower(b.Name) end)

				local top = MakeCard(2)
				local tr = New("Frame", { Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1, ZIndex = 13 }, top)
				New("TextLabel", { Size = UDim2.new(1, -240, 0, 20), Position = UDim2.fromOffset(18, 12), BackgroundTransparency = 1, Text = "Server players", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14 }, tr)
				New("TextLabel", { Size = UDim2.new(1, -240, 0, 18), Position = UDim2.fromOffset(18, 35), BackgroundTransparency = 1, Text = tostring(#others) .. " other player(s) in server · Return spot is saved", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Theme.mute, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14 }, tr)
				local retBtn = New("TextButton", { Size = UDim2.fromOffset(82, 38), Position = UDim2.new(1, -192, 0.5, -19), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94, Text = "Return", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromRGB(223, 225, 255), AutoButtonColor = false, ZIndex = 14 }, tr)
				Corner(retBtn, 12); Stroke(retBtn, Color3.new(1, 1, 1), 1, 0.86)
				retBtn.MouseButton1Click:Connect(function() ReturnBack(); Say("Back at your saved spot") end)

				local refBtn = New("TextButton", { Size = UDim2.fromOffset(92, 38), Position = UDim2.new(1, -104, 0.5, -19), BackgroundColor3 = Theme.a, BackgroundTransparency = 0.25, Text = refreshingPlayers and "Refreshing…" or "Refresh", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, ZIndex = 14 }, tr)
				Corner(refBtn, 12); Stroke(refBtn, Theme.a, 1, 0.35)
				refBtn.MouseButton1Click:Connect(function()
					if refreshingPlayers then return end
					refreshingPlayers = true; RenderMain()
					task.delay(0.5, function()
						refreshingPlayers = false
						Say("Player list updated")
						if activeTab == "Players" then RenderMain() end
					end)
				end)

				local listCard = MakeCard(3)
				if #others == 0 then
					local er = New("Frame", { Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1, ZIndex = 13 }, listCard)
					New("TextLabel", { Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(18, 0), BackgroundTransparency = 1, Text = "No other players in this server right now.", Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Theme.mute, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14 }, er)
				else
					for i, plr in ipairs(others) do
						AddDivider(listCard, i)
						local r = New("Frame", { Size = UDim2.new(1, 0, 0, 68), BackgroundTransparency = 1, LayoutOrder = i * 10, ZIndex = 13 }, listCard)
						local av = New("Frame", { Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(18, 12), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 14 }, r)
						Corner(av, 14)
						New("UIGradient", { Color = ColorSequence.new(Theme.a, Theme.b), Rotation = 135 }, av)
						New("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = string.upper(string.sub(plr.Name, 1, 1)), Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.new(1, 1, 1), ZIndex = 15 }, av)
						New("TextLabel", { Size = UDim2.new(1, -180, 0, 20), Position = UDim2.fromOffset(74, 14), BackgroundTransparency = 1, Text = plr.DisplayName, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14 }, r)
						New("TextLabel", { Size = UDim2.new(1, -180, 0, 18), Position = UDim2.fromOffset(74, 36), BackgroundTransparency = 1, Text = "@" .. plr.Name, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Theme.mute, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14 }, r)
						local isDone = (donePlayer == plr.Name)
						local tpBtn = New("TextButton", {
							Size = UDim2.fromOffset(78, 38),
							Position = UDim2.new(1, -96, 0.5, -19),
							BackgroundColor3 = isDone and Color3.fromRGB(31, 157, 107) or Theme.a,
							Text = isDone and "Done" or "TP",
							Font = Enum.Font.GothamBold,
							TextSize = 13,
							TextColor3 = Color3.new(1, 1, 1),
							AutoButtonColor = false,
							ZIndex = 14,
						}, r)
						Corner(tpBtn, 12)
						tpBtn.MouseButton1Click:Connect(function()
							Say("Teleporting to " .. plr.Name .. "...")
							task.spawn(function()
								local ok, reason = TeleportToPlayer(plr, function(msg) Say(msg) end)
								if ok then
									donePlayer = plr.Name
									Say("Teleported to " .. plr.Name .. " · return spot saved")
									if activeTab == "Players" then RenderMain() end
									task.delay(1.5, function()
										if donePlayer == plr.Name then
											donePlayer = nil
											if activeTab == "Players" then RenderMain() end
										end
									end)
								else
									Say("Could not TP to " .. plr.Name .. " (" .. tostring(reason or "not ready") .. ")")
								end
							end)
						end)
					end
				end
			elseif activeTab == "Travel" then
				local c = MakeCard(2)
				AddActionRow(c, 1, "Warp to BY ORI World", "Tunnel into the sky arena. Your spot is saved.", true, function() WarpToOri(); Say("Warping to BY ORI World · spot saved") end)
				AddActionRow(c, 2, "Return to previous spot", "Warp back to where you left.", false, function() ReturnBack(); Say("Back at your previous spot") end)
				AddToggleRow(c, 3, "Saved spots", "Remember places you visit.", function() return savedSpotsOn end, function(v) savedSpotsOn = v; RenderMain() end)
				AddToggleRow(c, 4, "Private mode", "Takes you to a solo public server.", function() return privateMode end, function(v) SetPrivateMode(v); RenderMain() end)
				AddToggleRow(c, 5, "Allow others", "Stops auto-hopping when other players join.", function() return allowOthers end, function(v) allowOthers = v; SetAllowOthers(v); RenderMain() end)
				AddActionRow(c, 6, "Hop to solo server", "Find the lowest-population public server.", false, function() HopToSoloServer(); Say("Looking for a quiet server…") end)
				AddActionRow(c, 7, "Rejoin server", "Reconnect to the current server JobId.", false, function() RejoinServer(); Say("Rejoining server…") end)
				AddActionRow(c, 8, "Copy JobId", "Copy current server ID to clipboard.", false, function() local id = CopyJobId(); Say("JobId copied: " .. id) end)
			elseif activeTab == "Appearance" then
				local c = MakeCard(2)
				for i, t in ipairs(THEMES) do
					AddDivider(c, i)
					local r = New("TextButton", { Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = i * 10, ZIndex = 13 }, c)
					New("TextLabel", { Size = UDim2.new(1, -90, 0, 20), Position = UDim2.fromOffset(18, 12), BackgroundTransparency = 1, Text = t.name, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = Theme.text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14 }, r)
					New("TextLabel", { Size = UDim2.new(1, -90, 0, 18), Position = UDim2.fromOffset(18, 35), BackgroundTransparency = 1, Text = "Switch hub theme to " .. t.name .. ".", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Theme.mute, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14 }, r)
					local badge = New("Frame", { Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -46, 0.5, -12), BackgroundColor3 = t.a, BorderSizePixel = 0, ZIndex = 14 }, r)
					Corner(badge, 12)
					Stroke(badge, Color3.new(1, 1, 1), 2, (i == themeIdx) and 0 or 1)
					r.MouseButton1Click:Connect(function() themeIdx = i; ApplyTheme(); Say("Theme: " .. t.name) end)
				end
				AddToggleRow(c, 10, "Meteors", "Shooting stars across the galaxy theme.", function() return meteorsOn end, function(v) meteorsOn = v; if starField and starField.metHolder then starField.metHolder.Visible = v end; RenderMain() end)
				AddToggleRow(c, 11, "Nebula glow", "Soft drifting color clouds.", function() return nebulaOn end, function(v) nebulaOn = v; local n = DecoLayer:FindFirstChild("Nebula"); if n then n.Visible = v end; RenderMain() end)
				AddStepperRow(c, 12, "Star speed", "How fast the galaxy moves (1–8).", function() return tostring(starSpeed) end, function(d) starSpeed = math.clamp(starSpeed + d, 1, 8); RenderMain() end)
				AddToggleRow(c, 13, "Rainbow border", "Animated rainbow outline around the hub.", function() return rainbowOn end, function(v) rainbowOn = v; ApplyTheme(); RenderMain() end)
			elseif activeTab == "Settings" then
				local c = MakeCard(2)
				AddToggleRow(c, 1, "Notifications", "Show messages in the corner.", function() return notifOn end, function(v) notifOn = v; RenderMain() end)
				AddToggleRow(c, 2, "Sounds", "Click and alert sounds.", function() return soundsOn end, function(v) soundsOn = v; RenderMain() end)
				AddToggleRow(c, 3, "Remember position", "Reopen where you left it.", function() return rememberPos end, function(v) rememberPos = v; RenderMain() end)
				AddActionRow(c, 4, "Minimize hub", "Hide window to the floating bar.", false, function() MinimizeHub() end)
				AddActionRow(c, 5, "Exit hub", "Clean up everything and remove the UI.", false, function() ExitHub() end)
			end
		end

		ApplyTheme = function()
			Theme = THEMES[themeIdx]
			Accent = Theme.a
			Win.BackgroundColor3 = Theme.bg
			FootDot.BackgroundColor3 = Theme.a
			MainScroll.ScrollBarImageColor3 = Theme.a
			ToastStroke.Color = Theme.a
			LogoGrad.Color = ColorSequence.new(Theme.a, Theme.b)
			LauncherGrad.Color = ColorSequence.new(Theme.a, Theme.b)
			FrameGrad.Enabled = rainbowOn
			Frame.BackgroundColor3 = rainbowOn and Color3.new(1, 1, 1) or Color3.fromRGB(36, 38, 52)
			FrameStroke.Color = rainbowOn and Color3.new(255, 255, 255) or Theme.a
			FrameStroke.Transparency = rainbowOn and 0.86 or 0.25
			BuildDeco(Theme.deco)
			RenderNav()
			RenderMain()
		end

		function MinimizeHub()
			minimized = true
			Frame.Size = UDim2.fromOffset(866, 70); if Shadow then Shadow.Size = UDim2.fromOffset(932, 136) end
			Body.Visible = false
			if FovCircle then FovCircle.Visible = false end
		end

		function RestoreHub()
			minimized = false; hubOpen = true
			Launcher.Visible = false
			Frame.Size = UDim2.fromOffset(866, 562); if Shadow then Shadow.Visible = true; Shadow.Size = UDim2.fromOffset(932, 628) end
			Frame.Visible = true
			Body.Visible = true
			if FovCircle then FovCircle.Visible = aimOn end
		end

		function ExitHub()
			if exited then return end; exited = true
			espBodyOn = false; espBoxOn = false; espNamesOn = false; ClearAllEsp()
			if espFolder then pcall(function() espFolder:Destroy() end) end
			if FovCircle then FovCircle.Visible = false end
			if espGui then pcall(function() espGui:Destroy() end) end
			pcall(function() RunService:UnbindFromRenderStep("ORI_AimAssistStep") end)
			StopStarField()
			StopFly(); StopNoclip(); privateMode = false; envStore.ORI_PRIVATE_ON = false
			if privateConn then privateConn:Disconnect(); privateConn = nil end
			if hopConn then hopConn:Disconnect(); hopConn = nil end
			godEnabled = false; serverGod = false; ApplyClientGod(false); ClearGodConns()
			local remote = GetGodRemote(); if remote then pcall(function() remote:FireServer(false) end) end
			WalkSpeed, JumpPower, sprintOn, sprintHeld = DEFAULT_WALK, DEFAULT_JUMP, false, false
			statsManaged = false; ApplyStats()
			if warpConn then warpConn:Disconnect(); warpConn = nil end
			if tunnelFolder then tunnelFolder:Destroy(); tunnelFolder = nil end
			if oriWorld then oriWorld:Destroy(); oriWorld = nil end
			for _, c in ipairs(allConns) do pcall(function() c:Disconnect() end) end; table.clear(allConns)
			if envStore.ORI_HUB_EXIT == ExitHub then envStore.ORI_HUB_EXIT = nil end
			if Gui and Gui.Parent then Gui:Destroy() end
		end
		envStore.ORI_HUB_EXIT = ExitHub

		MinBtn.MouseButton1Click:Connect(function()
			if minimized then RestoreHub() else MinimizeHub() end
		end)
		CloseBtn.MouseButton1Click:Connect(function()
			hubOpen = false
			Frame.Visible = false
			if Shadow then Shadow.Visible = false end
			if FovCircle then FovCircle.Visible = false end
			Launcher.Visible = true
			Say("Tap P to reopen")
		end)
		Launcher.MouseButton1Click:Connect(RestoreHub)

		SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
			searchQuery = SearchBox.Text
			RenderNav()
		end)

		Track(RunService.RenderStepped:Connect(function(dt)
			if exited then return end
			if rainbowOn and Frame.Visible then
				FrameGrad.Rotation = (FrameGrad.Rotation + dt * 90) % 360
			end
			local sf = starField
			if sf and Frame.Visible and not minimized and Theme.deco == "galaxy" then
				sf.t = sf.t + dt
				local spMult = starSpeed / 3
				for _, s in ipairs(sf.stars) do
					s.x = s.x + s.vx * dt * spMult
					s.y = s.y + s.vy * dt * spMult
					if s.x > sf.w + 6 then s.x = -6 elseif s.x < -6 then s.x = sf.w + 6 end
					if s.y > sf.h + 6 then s.y = -6 elseif s.y < -6 then s.y = sf.h + 6 end
					local tw = math.sin(sf.t * s.freq + s.ph) * 0.22
					s.f.Position = UDim2.fromOffset(s.x, s.y)
					s.f.BackgroundTransparency = math.clamp(s.baseT + tw, 0.08, 0.92)
				end
				if meteorsOn and sf.metHolder then
					sf.meteorIn = sf.meteorIn - dt
					if sf.meteorIn <= 0 then
						sf.meteorIn = sf.rng:NextNumber(5, 11)
						local m = New("Frame", { Size = UDim2.fromOffset(180, 2), Position = UDim2.fromOffset(-180, sf.rng:NextNumber(20, sf.h * 0.5)), Rotation = 25, BackgroundColor3 = Color3.fromRGB(220, 235, 255), BorderSizePixel = 0, Active = false, ZIndex = 9 }, sf.metHolder); Corner(m, 2)
						New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }) }, m)
						table.insert(sf.meteors, { f = m, x = -180, y = m.Position.Y.Offset, life = 0 })
					end
					for i = #sf.meteors, 1, -1 do
						local mm = sf.meteors[i]
						mm.life = mm.life + dt
						mm.x = mm.x + 820 * dt
						mm.y = mm.y + 380 * dt
						mm.f.Position = UDim2.fromOffset(mm.x, mm.y)
						mm.f.BackgroundTransparency = math.clamp(mm.life * 0.7, 0, 1)
						if mm.life > 1.5 then pcall(function() mm.f:Destroy() end); table.remove(sf.meteors, i) end
					end
				end
			end
		end))

		Track(UIS.InputBegan:Connect(function(input, processed)
			if exited or processed then return end
			if input.KeyCode == TOGGLE_KEY and hubOpen then
				if minimized then RestoreHub() else MinimizeHub() end
			elseif input.KeyCode == Enum.KeyCode.LeftShift then
				sprintHeld = true; if statsManaged then ApplyStats() end
			end
		end))
		Track(UIS.InputEnded:Connect(function(input)
			if exited then return end
			if input.KeyCode == Enum.KeyCode.LeftShift then
				sprintHeld = false; if statsManaged then ApplyStats() end
			end
		end))

		Track(Players.PlayerAdded:Connect(function() if not exited and activeTab == "Pl
