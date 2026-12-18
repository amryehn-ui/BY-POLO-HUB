--[[
	BY POLO HUB V4.0 (iOS Glass Edition)
	Flat/Glass dark UI: Movement, Flight, Survival, Travel, Appearance, Settings.
	Run as a LocalScript (StarterPlayerScripts) or on the client.
	RightShift hides / shows the hub.
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local VERSION = "4.0"
local DEFAULT_WALK, DEFAULT_JUMP, DEFAULT_FLY = 16, 50, 65
local SPRINT_SPEED = 48
local TOGGLE_KEY = Enum.KeyCode.RightShift

-- cleanup of older copies & legacy revive/diag GUIs
for _, gui in ipairs(PlayerGui:GetChildren()) do
	if gui:IsA("ScreenGui") then
		if gui.Name == "BY_POLO_HUB" or gui.Name == "BY_POLO_FLIGHT_HUB" or gui.Name == "BY_POLO_GOD_UI" or gui.Name == "BYPOLO_MINI_GUI" then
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

for _, n in ipairs({ "BY_POLO_WORLD", "BY_POLO_WARP_TUNNEL" }) do
	local o = workspace:FindFirstChild(n)
	if o then o:Destroy() end
end

---------------------------------------------------------------------
-- STATE
---------------------------------------------------------------------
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
local warpConn, tunnelFolder, poloWorld
local savedReturnCFrame
local poloSpawn = CFrame.new(0, 5000, 0)

local allConns = {}
local ui = {}

local function Track(c)
	table.insert(allConns, c)
	return c
end

---------------------------------------------------------------------
-- IOS GLASS THEME & BORDER RAINBOW
---------------------------------------------------------------------
local BG = Color3.fromRGB(16, 17, 22)
local TITLEBG = Color3.fromRGB(20, 21, 28)
local SIDEBG = Color3.fromRGB(22, 23, 30)
local CONTENTBG = Color3.fromRGB(24, 25, 33)
local ROW = Color3.fromRGB(36, 38, 48)
local ROWHOVER = Color3.fromRGB(48, 51, 64)
local OFFC = Color3.fromRGB(70, 74, 88)
local LINE = Color3.fromRGB(255, 255, 255)
local TEXT = Color3.fromRGB(246, 248, 252)
local MUTE = Color3.fromRGB(165, 170, 186)

local Accents = {
	Color3.fromRGB(88, 101, 242),
	Color3.fromRGB(10, 166, 255),
	Color3.fromRGB(255, 70, 130),
	Color3.fromRGB(0, 201, 150),
	Color3.fromRGB(255, 154, 50),
}
local Accent = Accents[1]
local accentUpdaters = {}

local RainbowSeq = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 60, 140)),
	ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 175, 45)),
	ColorSequenceKeypoint.new(0.40, Color3.fromRGB(60, 255, 175)),
	ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 195, 255)),
	ColorSequenceKeypoint.new(0.80, Color3.fromRGB(165, 80, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 60, 140)),
})
local rainbowOn = true

local function OnAccent(fn)
	table.insert(accentUpdaters, fn)
	fn(Accent)
end

local function SetAccent(c)
	Accent = c
	for _, fn in ipairs(accentUpdaters) do fn(c) end
end

---------------------------------------------------------------------
-- HELPERS
---------------------------------------------------------------------
local function New(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function Corner(parent, r)
	return New("UICorner", { CornerRadius = UDim.new(0, r) }, parent)
end

local function Stroke(parent, color, thickness, transparency)
	return New("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function AddGlassSheen(parent, alphaTop, alphaBottom)
	local sheen = New("Frame", {
		Name = "GlassSheen",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = (parent.ZIndex or 1) + 1,
	}, parent)
	Corner(sheen, 12)
	New("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, alphaTop or 0.84),
			NumberSequenceKeypoint.new(0.45, 0.96),
			NumberSequenceKeypoint.new(1, alphaBottom or 1),
		}),
	}, sheen)
	return sheen
end

local function StripGradients(inst)
	if not inst then return end
	for _, child in ipairs(inst:GetChildren()) do
		if child:IsA("UIGradient") then
			child:Destroy()
		end
	end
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

local function typing()
	return UIS:GetFocusedTextBox() ~= nil
end

---------------------------------------------------------------------
-- MOVEMENT
---------------------------------------------------------------------
local function TargetSpeed()
	return (sprintOn or sprintHeld) and math.max(WalkSpeed, SPRINT_SPEED) or WalkSpeed
end

local function ApplyStats()
	local _, hum = Parts()
	if hum then
		hum.WalkSpeed = TargetSpeed()
		hum.UseJumpPower = true
		hum.JumpPower = JumpPower
	end
end

Track(RunService.Heartbeat:Connect(function()
	if not statsManaged then return end
	local _, hum = Parts()
	if hum and (hum.WalkSpeed ~= TargetSpeed() or hum.JumpPower ~= JumpPower) then
		hum.WalkSpeed = TargetSpeed()
		hum.UseJumpPower = true
		hum.JumpPower = JumpPower
	end
end))

---------------------------------------------------------------------
-- NOCLIP
---------------------------------------------------------------------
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

---------------------------------------------------------------------
-- FLIGHT
---------------------------------------------------------------------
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
	if not hum or not hrp then
		setUI("fly", false)
		return
	end
	flyHum = hum
	flying = true
	hum.PlatformStand = true
	hum.AutoRotate = false

	flyAtt = New("Attachment", {}, hrp)
	flyVel = New("LinearVelocity", {
		Attachment0 = flyAtt,
		RelativeTo = Enum.ActuatorRelativeTo.World,
		MaxForce = 1e7,
		VectorVelocity = Vector3.zero,
	}, hrp)
	flyOri = New("AlignOrientation", {
		Attachment0 = flyAtt,
		Mode = Enum.OrientationAlignmentMode.OneAttachment,
		MaxTorque = 1e7,
		Responsiveness = 25,
		CFrame = hrp.CFrame.Rotation,
	}, hrp)
	setUI("fly", true)

	flyConn = RunService.RenderStepped:Connect(function()
		if not flying or not hrp.Parent or not flyVel then
			StopFly()
			return
		end
		local cam = workspace.CurrentCamera
		local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
		local flat = Vector3.new(look.X, 0, look.Z)
		local dir = Vector3.zero

		if not typing() then
			if UIS:IsKeyDown(Enum.KeyCode.W) then dir += look end
			if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= look end
			if UIS:IsKeyDown(Enum.KeyCode.D) then dir += right end
			if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= right end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
			if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
		end

		if dir.Magnitude == 0 and hum.MoveDirection.Magnitude > 0.1 and flat.Magnitude > 0.01 then
			local md = hum.MoveDirection
			dir = md + Vector3.yAxis * (look.Y * md:Dot(flat.Unit))
		end

		if dir.Magnitude > 0 then dir = dir.Unit end
		local mult = (sprintOn or sprintHeld) and 1.5 or 1
		flyVel.VectorVelocity = dir * flySpeed * mult

		if flat.Magnitude > 0.01 then
			flyOri.CFrame = CFrame.lookAt(Vector3.zero, flat.Unit)
		end
	end)
end

---------------------------------------------------------------------
-- GOD MODE
---------------------------------------------------------------------
local function ClearGodConns()
	for _, c in ipairs(godConns) do c:Disconnect() end
	table.clear(godConns)
end

local function GetGodRemote()
	local folder = ReplicatedStorage:FindFirstChild("PoloRemotes")
	return folder and folder:FindFirstChild("ToggleGodMode")
end

local function HealClient(hum)
	if not godEnabled or serverGod or not hum or not hum.Parent then return end
	pcall(function()
		if hum.MaxHealth ~= math.huge then hum.MaxHealth = math.huge end
		if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
	end)
end

local function ProtectHumanoid(hum)
	if savedMaxHealth == nil and hum.MaxHealth ~= math.huge then
		savedMaxHealth = hum.MaxHealth
	end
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
			if not godEnabled or serverGod then return end
			local _, h = Parts()
			if h then HealClient(h) end
		end))
	elseif hum then
		pcall(function()
			local m = savedMaxHealth or 100
			hum.MaxHealth = m
			hum.Health = m
		end)
		savedMaxHealth = nil
	end
end

local function SyncGodUI()
	setUI("god", godEnabled)
	local o = ui.god
	if o and o.Row then
		if not godEnabled then
			o.Row.Desc.Text = "Heals you whenever you take damage. Client-side only."
		elseif serverGod then
			o.Row.Desc.Text = "Server auto-heal is active."
		else
			o.Row.Desc.Text = "Client heal on. A server can still kill you."
		end
	end
end

local function SetGod(desired)
	if not desired then serverGod = false end
	local remote = GetGodRemote()
	if remote then
		pcall(function() remote:FireServer(desired) end)
		task.delay(0.45, function()
			if serverGod then return end
			godEnabled = desired
			ApplyClientGod(desired)
			SyncGodUI()
		end)
	else
		serverGod = false
		godEnabled = desired
		ApplyClientGod(desired)
		SyncGodUI()
	end
end

task.spawn(function()
	local folder = ReplicatedStorage:WaitForChild("PoloRemotes", 8)
	local remote = folder and folder:WaitForChild("ToggleGodMode", 8)
	if remote then
		Track(remote.OnClientEvent:Connect(function(state)
			serverGod = (state == true)
			godEnabled = serverGod
			if serverGod then ClearGodConns() end
			SyncGodUI()
		end))
	end
end)

---------------------------------------------------------------------
-- WORLD / WARP
---------------------------------------------------------------------
local function BuildPoloWorld()
	if poloWorld and poloWorld.Parent then return end
	poloWorld = New("Folder", { Name = "BY_POLO_WORLD" }, workspace)

	New("Part", {
		Name = "PoloFloor", Size = Vector3.new(180, 4, 180),
		Position = poloSpawn.Position - Vector3.new(0, 4, 0),
		Anchored = true, Material = Enum.Material.Neon, Color = Color3.fromRGB(24, 16, 48),
	}, poloWorld)

	New("Part", {
		Name = "PoloRing", Size = Vector3.new(120, 1, 120),
		Position = poloSpawn.Position - Vector3.new(0, 1.8, 0),
		Anchored = true, CanCollide = false, Material = Enum.Material.ForceField, Color = Accent,
	}, poloWorld)

	for i = 1, 6 do
		local a = (i / 6) * math.pi * 2
		New("Part", {
			Name = "Pillar", Size = Vector3.new(5, 42, 5),
			Position = poloSpawn.Position + Vector3.new(math.cos(a) * 56, 19, math.sin(a) * 56),
			Anchored = true, Material = Enum.Material.Neon, Color = Color3.fromHSV((i - 1) / 6, 0.75, 1),
		}, poloWorld)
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
	if forward.Magnitude < 0.1 then forward = Vector3.new(0, 0, -1) end
	forward = forward.Unit

	tunnelFolder = New("Folder", { Name = "BY_POLO_WARP_TUNNEL" }, workspace)
	local rings = {}
	for i = 1, 10 do
		local dist = 16 + i * 14
		local p = New("Part", {
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(6, 22, 22),
			Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
			Material = Enum.Material.Neon,
			Color = Color3.fromHSV((i - 1) / 10, 0.85, 1),
			Transparency = 0.25,
		}, tunnelFolder)
		table.insert(rings, { part = p, dist = dist, idx = i })
	end

	local wasAnchored = hrp.Anchored
	hrp.Anchored = true
	TweenService:Create(cam, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = 105 }):Play()

	local elapsed = 0
	warpConn = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		local t = math.clamp(elapsed / 1.15, 0, 1)
		for _, r in ipairs(rings) do
			local pos = startPos + forward * math.max(4, r.dist - t * 150)
			r.part.CFrame = CFrame.lookAt(pos, pos + forward) * CFrame.Angles(0, math.rad(90), 0)
			r.part.Color = Color3.fromHSV((r.idx / 10 + elapsed) % 1, 0.85, 1)
		end
		if t >= 1 then
			warpConn:Disconnect()
			warpConn = nil
			char:PivotTo(target)
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.Anchored = wasAnchored
			TweenService:Create(cam, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = origFov }):Play()
			if tunnelFolder then tunnelFolder:Destroy(); tunnelFolder = nil end
			warping = false
			if onDone then onDone() end
		end
	end)
end

local function WarpToPolo()
	local _, _, hrp = Parts()
	if not hrp or warping then return end
	if not savedReturnCFrame then savedReturnCFrame = hrp.CFrame end
	BuildPoloWorld()
	PlayWarp(poloSpawn + Vector3.new(0, 3, 0))
end

local function ReturnBack()
	local _, _, hrp = Parts()
	if not hrp or warping or not savedReturnCFrame then return end
	local target = savedReturnCFrame
	PlayWarp(target, function() savedReturnCFrame = nil end)
end

---------------------------------------------------------------------
-- GUI SHELL (IOS GLASS)
---------------------------------------------------------------------
local Gui = New("ScreenGui", {
	Name = "BY_POLO_HUB", ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
}, PlayerGui)

local PAD = 4
local Main = New("Frame", {
	Name = "Main",
	Size = UDim2.fromOffset(790, 476),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundColor3 = BG,
	BackgroundTransparency = 0.14,
	BorderSizePixel = 0,
	ClipsDescendants = false,
}, Gui)
Corner(Main, 22)

local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
local uiScale = New("UIScale", {
	Scale = math.clamp(math.min((vp.X - 48) / 790, (vp.Y - 48) / 476), 0.5, 1),
}, Main)

if workspace.CurrentCamera then
	Track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		local cur = workspace.CurrentCamera.ViewportSize
		uiScale.Scale = math.clamp(math.min((cur.X - 48) / 790, (cur.Y - 48) / 476), 0.5, 1)
	end))
end

local MainStroke = Stroke(Main, Color3.new(1, 1, 1), 2.8, 0)
local MainGradient = New("UIGradient", {
	Color = RainbowSeq,
	Enabled = true,
}, MainStroke)

local Inner = New("Frame", {
	Name = "Inner",
	Size = UDim2.new(1, -PAD * 2, 1, -PAD * 2),
	Position = UDim2.fromOffset(PAD, PAD),
	BackgroundColor3 = BG,
	BackgroundTransparency = 0.22,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, Main)
Corner(Inner, 19)
Stroke(Inner, LINE, 1, 0.86)

-- Floating / Minimized iOS Glass BY POLO Button
local Mini = New("TextButton", {
	Name = "BYPOLO_MINI",
	Size = UDim2.fromOffset(154, 46),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 14),
	BackgroundColor3 = TITLEBG,
	BackgroundTransparency = 0.16,
	AutoButtonColor = false,
	Text = "BY POLO",
	TextColor3 = TEXT,
	Font = Enum.Font.GothamBlack,
	TextSize = 14,
	Visible = false,
	ZIndex = 30,
}, Gui)
Corner(Mini, 23)
AddGlassSheen(Mini, 0.78, 1)
local MiniStroke = Stroke(Mini, Color3.new(1, 1, 1), 2.2, 0)
local MiniGradient = New("UIGradient", {
	Color = RainbowSeq,
	Enabled = true,
}, MiniStroke)
StripGradients(Mini)

do
	local dragging, dragStart, startPos = false
	Mini.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true; dragStart = input.Position; startPos = Mini.Position
		end
	end)
	Track(UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			Mini.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	Track(UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

Track(RunService.RenderStepped:Connect(function(dt)
	if not rainbowOn then return end
	local step = dt * 110
	if Main.Visible then
		MainGradient.Rotation = (MainGradient.Rotation + step) % 360
	end
	if Mini.Visible then
		MiniGradient.Rotation = (MiniGradient.Rotation + step) % 360
	end
end))

-- title bar (glass, zero rainbow on Logo & Title)
local TitleBar = New("Frame", {
	Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = TITLEBG, BackgroundTransparency = 0.25, BorderSizePixel = 0,
}, Inner)
New("Frame", {
	Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
	BackgroundColor3 = LINE, BackgroundTransparency = 0.88, BorderSizePixel = 0,
}, TitleBar)

local Logo = New("Frame", {
	Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(16, 11),
	BackgroundColor3 = Accent, BackgroundTransparency = 0.08, BorderSizePixel = 0,
}, TitleBar)
Corner(Logo, 12)
New("TextLabel", {
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "P",
	TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 16,
}, Logo)
local LogoStroke = Stroke(Logo, LINE, 1.2, 0.72)
StripGradients(Logo)
StripGradients(LogoStroke)

local TitleLabel = New("TextLabel", {
	Size = UDim2.fromOffset(300, 20), Position = UDim2.fromOffset(60, 9), BackgroundTransparency = 1,
	Text = "BY POLO Hub", TextColor3 = TEXT, Font = Enum.Font.GothamBlack, TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
}, TitleBar)
StripGradients(TitleLabel)

New("TextLabel", {
	Size = UDim2.fromOffset(300, 16), Position = UDim2.fromOffset(60, 30), BackgroundTransparency = 1,
	Text = "Version " .. VERSION, TextColor3 = MUTE, Font = Enum.Font.Gotham, TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
}, TitleBar)

OnAccent(function(c)
	Logo.BackgroundColor3 = c
	LogoStroke.Color = c:Lerp(Color3.new(1, 1, 1), 0.3)
	TitleLabel.TextColor3 = TEXT
end)

local function TitleBtn(text, offsetX)
	local b = New("TextButton", {
		Size = UDim2.fromOffset(36, 36), Position = UDim2.new(1, offsetX, 0.5, -18),
		BackgroundColor3 = ROW, BackgroundTransparency = 0.55, AutoButtonColor = false,
		Text = text, TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = 16,
	}, TitleBar)
	Corner(b, 18)
	Stroke(b, LINE, 1, 0.86)
	b.MouseEnter:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = 0.25 }):Play() end)
	b.MouseLeave:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = 0.55 }):Play() end)
	return b
end
local MinBtn = TitleBtn("–", -104)
local CloseBtn = TitleBtn("✕", -58)

-- sidebar
local SIDE_W = 228
local Side = New("Frame", {
	Size = UDim2.new(0, SIDE_W, 1, -56), Position = UDim2.fromOffset(0, 56),
	BackgroundColor3 = SIDEBG, BackgroundTransparency = 0.32, BorderSizePixel = 0, ClipsDescendants = true,
}, Inner)

local SearchFrame = New("Frame", {
	Size = UDim2.new(1, -20, 0, 40), Position = UDim2.fromOffset(10, 12),
	BackgroundColor3 = ROW, BackgroundTransparency = 0.35, BorderSizePixel = 0,
}, Side)
Corner(SearchFrame, 14)
Stroke(SearchFrame, LINE, 1, 0.88)
New("TextLabel", {
	Size = UDim2.fromOffset(30, 40), Position = UDim2.fromOffset(6, 0), BackgroundTransparency = 1,
	Text = "🔍", TextColor3 = MUTE, Font = Enum.Font.Gotham, TextSize = 14,
}, SearchFrame)
local SearchBox = New("TextBox", {
	Size = UDim2.new(1, -44, 1, 0), Position = UDim2.fromOffset(36, 0), BackgroundTransparency = 1,
	PlaceholderText = "Search", PlaceholderColor3 = MUTE, Text = "", TextColor3 = TEXT,
	Font = Enum.Font.Gotham, TextSize = 14, ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
}, SearchFrame)

local NavScroll = New("ScrollingFrame", {
	Size = UDim2.new(1, 0, 1, -64), Position = UDim2.fromOffset(0, 64), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, Side)
New("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, NavScroll)
New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, NavScroll)

-- content
local Content = New("ScrollingFrame", {
	Size = UDim2.new(1, -SIDE_W, 1, -56), Position = UDim2.fromOffset(SIDE_W, 56),
	BackgroundColor3 = CONTENTBG, BackgroundTransparency = 0.45, BorderSizePixel = 0, ScrollBarThickness = 4,
	ScrollBarImageColor3 = OFFC, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ClipsDescendants = true,
}, Inner)
New("UIPadding", {
	PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16),
	PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 26),
}, Content)

---------------------------------------------------------------------
-- UI BUILDERS (IOS GLASS CARDS & SAFE RIGHT PADDING)
---------------------------------------------------------------------
local Pages, NavItems, NavGroups = {}, {}, {}
local selectedPage
local navOrder = 0

local function CreatePage(id)
	local p = New("Frame", {
		Name = id, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Visible = false,
	}, Content)
	New("UIListLayout", { Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder }, p)
	Pages[id] = p
	return p
end

local listOrder = 0
local function CreateList(page)
	listOrder += 1
	local l = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = ROW, BackgroundTransparency = 0.45, BorderSizePixel = 0,
		ClipsDescendants = true, LayoutOrder = listOrder,
	}, page)
	Corner(l, 18)
	Stroke(l, LINE, 1, 0.86)
	New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, l)
	return l
end

local rowOrder = 0
local function CreateRow(list, title, desc, clickable, rightW)
	rightW = rightW or 210
	rowOrder += 1
	local r = New(clickable and "TextButton" or "Frame", {
		Size = UDim2.new(1, 0, 0, 68), BackgroundColor3 = ROW, BackgroundTransparency = 0.25,
		BorderSizePixel = 0, LayoutOrder = rowOrder,
	}, list)
	if clickable then
		r.Text = ""
		r.AutoButtonColor = false
	end
	New("TextLabel", {
		Name = "Title", Size = UDim2.new(1, -rightW, 0, 20), Position = UDim2.fromOffset(18, 13),
		BackgroundTransparency = 1, Text = title, TextColor3 = TEXT, Font = Enum.Font.GothamMedium,
		TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, r)
	New("TextLabel", {
		Name = "Desc", Size = UDim2.new(1, -rightW, 0, 18), Position = UDim2.fromOffset(18, 36),
		BackgroundTransparency = 1, Text = desc, TextColor3 = MUTE, Font = Enum.Font.Gotham,
		TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, r)
	if #list:GetChildren() > 3 then
		New("Frame", {
			Size = UDim2.new(1, -36, 0, 1), Position = UDim2.fromOffset(18, 0),
			BackgroundColor3 = LINE, BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 2,
		}, r)
	end
	return r
end

local function Hover(r, base)
	r.MouseEnter:Connect(function()
		TweenService:Create(r, TweenInfo.new(0.14), { BackgroundColor3 = ROWHOVER, BackgroundTransparency = 0.15 }):Play()
	end)
	r.MouseLeave:Connect(function()
		TweenService:Create(r, TweenInfo.new(0.14), { BackgroundColor3 = base, BackgroundTransparency = 0.25 }):Play()
	end)
end

local function ToggleRow(list, title, desc, onChange)
	local r = CreateRow(list, title, desc, true, 120)
	Hover(r, ROW)
	local track = New("Frame", {
		Size = UDim2.fromOffset(48, 26), Position = UDim2.new(1, -74, 0.5, -13),
		BackgroundColor3 = OFFC, BackgroundTransparency = 0.15, BorderSizePixel = 0,
	}, r)
	Corner(track, 13)
	Stroke(track, LINE, 1, 0.85)
	local knob = New("Frame", {
		Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
	}, track)
	Corner(knob, 10)

	local obj = { Row = r }
	local state = false
	local function paint()
		TweenService:Create(track, TweenInfo.new(0.16), { BackgroundColor3 = state and Accent or OFFC }):Play()
		TweenService:Create(knob, TweenInfo.new(0.16), {
			Position = state and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3),
		}):Play()
	end
	function obj.Set(v) state = v and true or false; paint() end
	function obj.Get() return state end
	OnAccent(function(c) if state then track.BackgroundColor3 = c end end)
	r.MouseButton1Click:Connect(function() onChange(not state) end)
	return obj
end

local function BindHold(btn, fn)
	local holdId = 0
	btn.MouseButton1Down:Connect(function()
		holdId += 1
		local my = holdId
		fn()
		task.delay(0.4, function()
			while holdId == my do
				fn()
				task.wait(0.08)
			end
		end)
	end)
	local function stop() holdId += 1 end
	btn.MouseButton1Up:Connect(stop)
	btn.MouseLeave:Connect(stop)
end

local function StepperRow(list, title, desc, getText, onStep)
	local r = CreateRow(list, title, desc, false, 200)
	local holder = New("Frame", {
		Size = UDim2.fromOffset(142, 34), Position = UDim2.new(1, -166, 0.5, -17), BackgroundTransparency = 1,
	}, r)
	local function stepBtn(text, x)
		local b = New("TextButton", {
			Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(x, 0),
			BackgroundColor3 = ROWHOVER, BackgroundTransparency = 0.25, AutoButtonColor = false,
			Text = text, TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = 18,
		}, holder)
		Corner(b, 17)
		Stroke(b, LINE, 1, 0.85)
		b.MouseEnter:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = 0.05 }):Play() end)
		b.MouseLeave:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = 0.25 }):Play() end)
		return b
	end
	local minus = stepBtn("−", 0)
	local plus = stepBtn("+", 108)
	local val = New("TextLabel", {
		Size = UDim2.fromOffset(68, 34), Position = UDim2.fromOffset(37, 0), BackgroundTransparency = 1,
		Text = getText(), TextColor3 = TEXT, Font = Enum.Font.GothamMedium, TextSize = 15,
	}, holder)
	local obj = {}
	function obj.Refresh() val.Text = getText() end
	BindHold(minus, function() onStep(-1); obj.Refresh() end)
	BindHold(plus, function() onStep(1); obj.Refresh() end)
	return obj
end

local function ActionRow(list, title, desc, onClick, primary)
	local r = CreateRow(list, title, desc, true, 36)
	if primary then
		r.BackgroundTransparency = 0.12
		r.Desc.TextColor3 = Color3.fromRGB(232, 236, 255)
		OnAccent(function(c) r.BackgroundColor3 = c end)
		r.MouseEnter:Connect(function() TweenService:Create(r, TweenInfo.new(0.12), { BackgroundTransparency = 0.02 }):Play() end)
		r.MouseLeave:Connect(function() TweenService:Create(r, TweenInfo.new(0.12), { BackgroundTransparency = 0.12 }):Play() end)
	else
		Hover(r, ROW)
	end
	r.MouseButton1Click:Connect(onClick)
	return r
end

---------------------------------------------------------------------
-- NAVIGATION
---------------------------------------------------------------------
local function Switch(id)
	selectedPage = id
	for pid, page in pairs(Pages) do page.Visible = (pid == id) end
	for pid, info in pairs(NavItems) do
		local on = (pid == id)
		info.Button.BackgroundTransparency = on and 0.28 or 1
		info.Button.BackgroundColor3 = ROWHOVER
		info.Button.Font = on and Enum.Font.GothamBold or Enum.Font.GothamMedium
	end
	Content.CanvasPosition = Vector2.zero
end

local function AddGroup(name)
	navOrder += 1
	local header = New("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = name, TextColor3 = MUTE,
		Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = navOrder,
	}, NavScroll)
	New("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 8) }, header)
	local g = { header = header, items = {} }
	table.insert(NavGroups, g)
	return g
end

local function AddNav(group, id, icon, name, keywords)
	navOrder += 1
	local b = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = ROWHOVER, BackgroundTransparency = 1,
		AutoButtonColor = false, Text = icon .. "   " .. name, TextColor3 = TEXT,
		Font = Enum.Font.GothamMedium, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = navOrder,
	}, NavScroll)
	Corner(b, 12)
	New("UIPadding", { PaddingLeft = UDim.new(0, 12) }, b)
	NavItems[id] = { Button = b }
	table.insert(group.items, { id = id, button = b, search = string.lower(name .. " " .. keywords) })
	b.MouseEnter:Connect(function()
		if selectedPage ~= id then TweenService:Create(b, TweenInfo.new(0.1), { BackgroundTransparency = 0.55 }):Play() end
	end)
	b.MouseLeave:Connect(function()
		if selectedPage ~= id then TweenService:Create(b, TweenInfo.new(0.1), { BackgroundTransparency = 1 }):Play() end
	end)
	b.MouseButton1Click:Connect(function() Switch(id) end)
end

local gPlayer = AddGroup("Player")
local gWorld = AddGroup("World")
local gHub = AddGroup("Hub")
AddNav(gPlayer, "move", "⚡", "Movement", "speed jump sprint noclip walk run")
AddNav(gPlayer, "fly", "🕊️", "Flight", "fly flight air")
AddNav(gPlayer, "safe", "🛡️", "Survival", "god mode health heal")
AddNav(gWorld, "world", "🌌", "Travel", "warp teleport polo world return")
AddNav(gHub, "look", "🎨", "Appearance", "theme color accent rainbow")
AddNav(gHub, "set", "⚙️", "Settings", "minimize exit hub close")

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(SearchBox.Text)
	local first
	for _, g in ipairs(NavGroups) do
		local any = false
		for _, it in ipairs(g.items) do
			local m = (q == "") or (string.find(it.search, q, 1, true) ~= nil)
			it.button.Visible = m
			if m then any = true; first = first or it.id end
		end
		g.header.Visible = any
	end
	if q ~= "" and first then Switch(first) end
end)

---------------------------------------------------------------------
-- PAGES
---------------------------------------------------------------------
local pMove = CreatePage("move")
local lMove = CreateList(pMove)
ui.ws = StepperRow(lMove, "Walk speed", "Base speed while walking.",
	function() return tostring(WalkSpeed) end,
	function(d)
		WalkSpeed = math.clamp(WalkSpeed + d * 5, 0, 150)
		statsManaged = true
		ApplyStats()
	end)
ui.jp = StepperRow(lMove, "Jump power", "Higher values jump higher.",
	function() return tostring(JumpPower) end,
	function(d)
		JumpPower = math.clamp(JumpPower + d * 15, 0, 350)
		statsManaged = true
		ApplyStats()
	end)
ui.sprint = ToggleRow(lMove, "Sprint", "Runs at 48 speed. Hold Left Shift to sprint once.", function(v)
	sprintOn = v
	statsManaged = true
	ui.sprint.Set(v)
	ApplyStats()
end)
ui.noclip = ToggleRow(lMove, "Noclip", "Walk through walls and objects.", function(v)
	if v then StartNoclip() else StopNoclip() end
end)

local lReset = CreateList(pMove)
local function ResetDefaults()
	WalkSpeed, JumpPower, flySpeed = DEFAULT_WALK, DEFAULT_JUMP, DEFAULT_FLY
	sprintOn = false
	StopFly()
	StopNoclip()
	SetGod(false)
	ApplyStats()
	statsManaged = false
	setUI("sprint", false)
	ui.ws.Refresh(); ui.jp.Refresh(); ui.fs.Refresh()
end
ActionRow(lReset, "Reset defaults", "Speed 16, jump 50, everything off.", ResetDefaults, true)

local pFly = CreatePage("fly")
local lFly = CreateList(pFly)
ui.fly = ToggleRow(lFly, "Flight", "WASD to move, Space up, Ctrl down, Shift to boost.", function(v)
	if v then StartFly() else StopFly() end
end)
ui.fs = StepperRow(lFly, "Fly speed", "Speed while flying.",
	function() return tostring(flySpeed) end,
	function(d) flySpeed = math.clamp(flySpeed + d * 10, 10, 250) end)

local pSafe = CreatePage("safe")
local lSafe = CreateList(pSafe)
ui.god = ToggleRow(lSafe, "God mode", "Heals you whenever you take damage. Client-side only.", function(v)
	SetGod(v)
end)

local pWorld = CreatePage("world")
local lWorld = CreateList(pWorld)
ActionRow(lWorld, "Warp to BY POLO World", "Tunnel into the sky arena. Your spot is saved.", WarpToPolo, true)
ActionRow(lWorld, "Return to previous spot", "Warp back to where you left.", ReturnBack, false)

local pLook = CreatePage("look")
local lLook = CreateList(pLook)
local accRow = CreateRow(lLook, "Accent color", "Changes buttons, switches and the logo.", false, 240)
local swHolder = New("Frame", {
	Size = UDim2.fromOffset(182, 32), Position = UDim2.new(1, -206, 0.5, -16), BackgroundTransparency = 1,
}, accRow)
New("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10),
	VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Right,
}, swHolder)
local swatches = {}
for i, c in ipairs(Accents) do
	local s = New("TextButton", {
		Size = UDim2.fromOffset(26, 26), BackgroundColor3 = c, AutoButtonColor = false, Text = "", LayoutOrder = i,
	}, swHolder)
	Corner(s, 13)
	local st = Stroke(s, Color3.new(1, 1, 1), 2.2, i == 1 and 0 or 1)
	swatches[i] = st
	s.MouseButton1Click:Connect(function()
		SetAccent(c)
		for j, strk in ipairs(swatches) do strk.Transparency = (j == i) and 0 or 1 end
	end)
end
ui.rainbow = ToggleRow(lLook, "Rainbow border", "Animated rainbow outline around the hub.", function(v)
	rainbowOn = v
	MainGradient.Enabled = v
	MiniGradient.Enabled = v
	MainStroke.Transparency = v and 0 or 1
	MiniStroke.Transparency = v and 0 or 1
	if not v then
		MainStroke.Color = Color3.fromRGB(70, 74, 88)
		MiniStroke.Color = Color3.fromRGB(70, 74, 88)
	else
		MainStroke.Color = Color3.new(1, 1, 1)
		MiniStroke.Color = Color3.new(1, 1, 1)
	end
	ui.rainbow.Set(v)
end)

local pSet = CreatePage("set")
local lSet = CreateList(pSet)

local function MinimizeHub()
	Main.Visible = false
	Mini.Visible = true
end
local function RestoreHub()
	Mini.Visible = false
	Main.Visible = true
end
local function ExitHub()
	StopFly()
	StopNoclip()
	godEnabled = false
	serverGod = false
	ApplyClientGod(false)
	ClearGodConns()
	local remote = GetGodRemote()
	if remote then pcall(function() remote:FireServer(false) end) end
	WalkSpeed, JumpPower, sprintOn, sprintHeld = DEFAULT_WALK, DEFAULT_JUMP, false, false
	statsManaged = false
	ApplyStats()
	if warpConn then warpConn:Disconnect(); warpConn = nil end
	if tunnelFolder then tunnelFolder:Destroy(); tunnelFolder = nil end
	if poloWorld then poloWorld:Destroy(); poloWorld = nil end
	for _, c in ipairs(allConns) do c:Disconnect() end
	table.clear(allConns)
	Gui:Destroy()
end

ActionRow(lSet, "Minimize hub", "Hide window to the floating BY POLO button.", MinimizeHub, false)
ActionRow(lSet, "Exit hub", "Clean up everything and remove the UI.", ExitHub, false)

MinBtn.MouseButton1Click:Connect(MinimizeHub)
CloseBtn.MouseButton1Click:Connect(MinimizeHub)--[[
	BY POLO HUB V4.0 (iOS Glass Edition)
	Flat/Glass dark UI: Movement, Flight, Survival, Travel, Appearance, Settings.
	Run as a LocalScript (StarterPlayerScripts) or on the client.
	RightShift hides / shows the hub.
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local VERSION = "4.0"
local DEFAULT_WALK, DEFAULT_JUMP, DEFAULT_FLY = 16, 50, 65
local SPRINT_SPEED = 48
local TOGGLE_KEY = Enum.KeyCode.RightShift

-- cleanup of older copies & legacy revive/diag GUIs
for _, gui in ipairs(PlayerGui:GetChildren()) do
	if gui:IsA("ScreenGui") then
		if gui.Name == "BY_POLO_HUB" or gui.Name == "BY_POLO_FLIGHT_HUB" or gui.Name == "BY_POLO_GOD_UI" or gui.Name == "BYPOLO_MINI_GUI" then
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

for _, n in ipairs({ "BY_POLO_WORLD", "BY_POLO_WARP_TUNNEL" }) do
	local o = workspace:FindFirstChild(n)
	if o then o:Destroy() end
end

---------------------------------------------------------------------
-- STATE
---------------------------------------------------------------------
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
local warpConn, tunnelFolder, poloWorld
local savedReturnCFrame
local poloSpawn = CFrame.new(0, 5000, 0)

local privateMode = false
local privateConn
local hopping = false

local allConns = {}
local ui = {}

local function Track(c)
	table.insert(allConns, c)
	return c
end

---------------------------------------------------------------------
-- IOS GLASS THEME & BORDER RAINBOW
---------------------------------------------------------------------
local BG = Color3.fromRGB(16, 17, 22)
local TITLEBG = Color3.fromRGB(20, 21, 28)
local SIDEBG = Color3.fromRGB(22, 23, 30)
local CONTENTBG = Color3.fromRGB(24, 25, 33)
local ROW = Color3.fromRGB(36, 38, 48)
local ROWHOVER = Color3.fromRGB(48, 51, 64)
local OFFC = Color3.fromRGB(70, 74, 88)
local LINE = Color3.fromRGB(255, 255, 255)
local TEXT = Color3.fromRGB(246, 248, 252)
local MUTE = Color3.fromRGB(165, 170, 186)

local Accents = {
	Color3.fromRGB(88, 101, 242),
	Color3.fromRGB(10, 166, 255),
	Color3.fromRGB(255, 70, 130),
	Color3.fromRGB(0, 201, 150),
	Color3.fromRGB(255, 154, 50),
}
local Accent = Accents[1]
local accentUpdaters = {}

local RainbowSeq = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 60, 140)),
	ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 175, 45)),
	ColorSequenceKeypoint.new(0.40, Color3.fromRGB(60, 255, 175)),
	ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 195, 255)),
	ColorSequenceKeypoint.new(0.80, Color3.fromRGB(165, 80, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 60, 140)),
})
local rainbowOn = true

local function OnAccent(fn)
	table.insert(accentUpdaters, fn)
	fn(Accent)
end

local function SetAccent(c)
	Accent = c
	for _, fn in ipairs(accentUpdaters) do fn(c) end
end

---------------------------------------------------------------------
-- HELPERS
---------------------------------------------------------------------
local function New(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function Corner(parent, r)
	return New("UICorner", { CornerRadius = UDim.new(0, r) }, parent)
end

local function Stroke(parent, color, thickness, transparency)
	return New("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function AddGlassSheen(parent, alphaTop, alphaBottom)
	local sheen = New("Frame", {
		Name = "GlassSheen",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = (parent.ZIndex or 1) + 1,
	}, parent)
	Corner(sheen, 12)
	New("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, alphaTop or 0.84),
			NumberSequenceKeypoint.new(0.45, 0.96),
			NumberSequenceKeypoint.new(1, alphaBottom or 1),
		}),
	}, sheen)
	return sheen
end

local function StripGradients(inst)
	if not inst then return end
	for _, child in ipairs(inst:GetChildren()) do
		if child:IsA("UIGradient") then
			child:Destroy()
		end
	end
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

local function typing()
	return UIS:GetFocusedTextBox() ~= nil
end

---------------------------------------------------------------------
-- MOVEMENT
---------------------------------------------------------------------
local function TargetSpeed()
	return (sprintOn or sprintHeld) and math.max(WalkSpeed, SPRINT_SPEED) or WalkSpeed
end

local function ApplyStats()
	local _, hum = Parts()
	if hum then
		hum.WalkSpeed = TargetSpeed()
		hum.UseJumpPower = true
		hum.JumpPower = JumpPower
	end
end

Track(RunService.Heartbeat:Connect(function()
	if not statsManaged then return end
	local _, hum = Parts()
	if hum and (hum.WalkSpeed ~= TargetSpeed() or hum.JumpPower ~= JumpPower) then
		hum.WalkSpeed = TargetSpeed()
		hum.UseJumpPower = true
		hum.JumpPower = JumpPower
	end
end))

---------------------------------------------------------------------
-- NOCLIP
---------------------------------------------------------------------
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

---------------------------------------------------------------------
-- FLIGHT
---------------------------------------------------------------------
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
	if not hum or not hrp then
		setUI("fly", false)
		return
	end
	flyHum = hum
	flying = true
	hum.PlatformStand = true
	hum.AutoRotate = false

	flyAtt = New("Attachment", {}, hrp)
	flyVel = New("LinearVelocity", {
		Attachment0 = flyAtt,
		RelativeTo = Enum.ActuatorRelativeTo.World,
		MaxForce = 1e7,
		VectorVelocity = Vector3.zero,
	}, hrp)
	flyOri = New("AlignOrientation", {
		Attachment0 = flyAtt,
		Mode = Enum.OrientationAlignmentMode.OneAttachment,
		MaxTorque = 1e7,
		Responsiveness = 25,
		CFrame = hrp.CFrame.Rotation,
	}, hrp)
	setUI("fly", true)

	flyConn = RunService.RenderStepped:Connect(function()
		if not flying or not hrp.Parent or not flyVel then
			StopFly()
			return
		end
		local cam = workspace.CurrentCamera
		local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
		local flat = Vector3.new(look.X, 0, look.Z)
		local dir = Vector3.zero

		if not typing() then
			if UIS:IsKeyDown(Enum.KeyCode.W) then dir += look end
			if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= look end
			if UIS:IsKeyDown(Enum.KeyCode.D) then dir += right end
			if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= right end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
			if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
		end

		if dir.Magnitude == 0 and hum.MoveDirection.Magnitude > 0.1 and flat.Magnitude > 0.01 then
			local md = hum.MoveDirection
			dir = md + Vector3.yAxis * (look.Y * md:Dot(flat.Unit))
		end

		if dir.Magnitude > 0 then dir = dir.Unit end
		local mult = (sprintOn or sprintHeld) and 1.5 or 1
		flyVel.VectorVelocity = dir * flySpeed * mult

		if flat.Magnitude > 0.01 then
			flyOri.CFrame = CFrame.lookAt(Vector3.zero, flat.Unit)
		end
	end)
end

---------------------------------------------------------------------
-- GOD MODE
---------------------------------------------------------------------
local function ClearGodConns()
	for _, c in ipairs(godConns) do c:Disconnect() end
	table.clear(godConns)
end

local function GetGodRemote()
	local folder = ReplicatedStorage:FindFirstChild("PoloRemotes")
	return folder and folder:FindFirstChild("ToggleGodMode")
end

local function HealClient(hum)
	if not godEnabled or serverGod or not hum or not hum.Parent then return end
	pcall(function()
		if hum.MaxHealth ~= math.huge then hum.MaxHealth = math.huge end
		if hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
	end)
end

local function ProtectHumanoid(hum)
	if savedMaxHealth == nil and hum.MaxHealth ~= math.huge then
		savedMaxHealth = hum.MaxHealth
	end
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
			if not godEnabled or serverGod then return end
			local _, h = Parts()
			if h then HealClient(h) end
		end))
	elseif hum then
		pcall(function()
			local m = savedMaxHealth or 100
			hum.MaxHealth = m
			hum.Health = m
		end)
		savedMaxHealth = nil
	end
end

local function SyncGodUI()
	setUI("god", godEnabled)
	local o = ui.god
	if o and o.Row then
		if not godEnabled then
			o.Row.Desc.Text = "Heals you whenever you take damage. Client-side only."
		elseif serverGod then
			o.Row.Desc.Text = "Server auto-heal is active."
		else
			o.Row.Desc.Text = "Client heal on. A server can still kill you."
		end
	end
end

local function SetGod(desired)
	if not desired then serverGod = false end
	local remote = GetGodRemote()
	if remote then
		pcall(function() remote:FireServer(desired) end)
		task.delay(0.45, function()
			if serverGod then return end
			godEnabled = desired
			ApplyClientGod(desired)
			SyncGodUI()
		end)
	else
		serverGod = false
		godEnabled = desired
		ApplyClientGod(desired)
		SyncGodUI()
	end
end

task.spawn(function()
	local folder = ReplicatedStorage:WaitForChild("PoloRemotes", 8)
	local remote = folder and folder:WaitForChild("ToggleGodMode", 8)
	if remote then
		Track(remote.OnClientEvent:Connect(function(state)
			serverGod = (state == true)
			godEnabled = serverGod
			if serverGod then ClearGodConns() end
			SyncGodUI()
		end))
	end
end)

---------------------------------------------------------------------
-- WORLD / WARP
---------------------------------------------------------------------
local function BuildPoloWorld()
	if poloWorld and poloWorld.Parent then return end
	poloWorld = New("Folder", { Name = "BY_POLO_WORLD" }, workspace)

	New("Part", {
		Name = "PoloFloor", Size = Vector3.new(180, 4, 180),
		Position = poloSpawn.Position - Vector3.new(0, 4, 0),
		Anchored = true, Material = Enum.Material.Neon, Color = Color3.fromRGB(24, 16, 48),
	}, poloWorld)

	New("Part", {
		Name = "PoloRing", Size = Vector3.new(120, 1, 120),
		Position = poloSpawn.Position - Vector3.new(0, 1.8, 0),
		Anchored = true, CanCollide = false, Material = Enum.Material.ForceField, Color = Accent,
	}, poloWorld)

	for i = 1, 6 do
		local a = (i / 6) * math.pi * 2
		New("Part", {
			Name = "Pillar", Size = Vector3.new(5, 42, 5),
			Position = poloSpawn.Position + Vector3.new(math.cos(a) * 56, 19, math.sin(a) * 56),
			Anchored = true, Material = Enum.Material.Neon, Color = Color3.fromHSV((i - 1) / 6, 0.75, 1),
		}, poloWorld)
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
	if forward.Magnitude < 0.1 then forward = Vector3.new(0, 0, -1) end
	forward = forward.Unit

	tunnelFolder = New("Folder", { Name = "BY_POLO_WARP_TUNNEL" }, workspace)
	local rings = {}
	for i = 1, 10 do
		local dist = 16 + i * 14
		local p = New("Part", {
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(6, 22, 22),
			Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
			Material = Enum.Material.Neon,
			Color = Color3.fromHSV((i - 1) / 10, 0.85, 1),
			Transparency = 0.25,
		}, tunnelFolder)
		table.insert(rings, { part = p, dist = dist, idx = i })
	end

	local wasAnchored = hrp.Anchored
	hrp.Anchored = true
	TweenService:Create(cam, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = 105 }):Play()

	local elapsed = 0
	warpConn = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		local t = math.clamp(elapsed / 1.15, 0, 1)
		for _, r in ipairs(rings) do
			local pos = startPos + forward * math.max(4, r.dist - t * 150)
			r.part.CFrame = CFrame.lookAt(pos, pos + forward) * CFrame.Angles(0, math.rad(90), 0)
			r.part.Color = Color3.fromHSV((r.idx / 10 + elapsed) % 1, 0.85, 1)
		end
		if t >= 1 then
			warpConn:Disconnect()
			warpConn = nil
			char:PivotTo(target)
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.Anchored = wasAnchored
			TweenService:Create(cam, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = origFov }):Play()
			if tunnelFolder then tunnelFolder:Destroy(); tunnelFolder = nil end
			warping = false
			if onDone then onDone() end
		end
	end)
end

local function WarpToPolo()
	local _, _, hrp = Parts()
	if not hrp or warping then return end
	if not savedReturnCFrame then savedReturnCFrame = hrp.CFrame end
	BuildPoloWorld()
	PlayWarp(poloSpawn + Vector3.new(0, 3, 0))
end

local function ReturnBack()
	local _, _, hrp = Parts()
	if not hrp or warping or not savedReturnCFrame then return end
	local target = savedReturnCFrame
	PlayWarp(target, function() savedReturnCFrame = nil end)
end

---------------------------------------------------------------------
-- PRIVATE / SOLO SERVER
---------------------------------------------------------------------
local function IsSoloServer()
	return #Players:GetPlayers() <= 1
end

local function GetHttpRequest()
	if syn and type(syn.request) == "function" then return syn.request end
	if type(request) == "function" then return request end
	if type(http_request) == "function" then return http_request end
	if type(fluxus) == "table" and type(fluxus.request) == "function" then return fluxus.request end
	return nil
end

local function FetchServers(cursor)
	local placeId = game.PlaceId
	local url = "https://games.roblox.com/v1/games/" .. tostring(placeId) .. "/servers/Public?sortOrder=Asc&limit=100"
	if cursor and cursor ~= "" then
		url = url .. "&cursor=" .. tostring(cursor)
	end

	local body
	local req = GetHttpRequest()
	if req then
		local res = req({ Url = url, Method = "GET" })
		body = res and (res.Body or res.body)
	end
	if not body then
		local ok, res = pcall(function() return game:HttpGet(url) end)
		if ok then body = res end
	end
	if not body then
		local ok, res = pcall(function() return HttpService:GetAsync(url) end)
		if ok then body = res end
	end
	if type(body) ~= "string" or body == "" then return nil end

	local ok, decoded = pcall(function() return HttpService:JSONDecode(body) end)
	if not ok then return nil end
	return decoded
end

local function HopToSoloServer()
	if hopping then return false end
	hopping = true
	local placeId = game.PlaceId
	local cursor = ""
	local candidates = {}

	for _ = 1, 3 do
		local data = FetchServers(cursor)
		if not data or type(data.data) ~= "table" then break end
		for _, s in ipairs(data.data) do
			if type(s) == "table" and s.id ~= game.JobId and type(s.playing) == "number" and type(s.maxPlayers) == "number" and s.playing < s.maxPlayers then
				table.insert(candidates, s)
			end
		end
		cursor = data.nextPageCursor
		if not cursor or cursor == "" then break end
	end

	table.sort(candidates, function(a, b)
		if a.playing == b.playing then
			return tostring(a.id) < tostring(b.id)
		end
		return a.playing < b.playing
	end)

	local target = candidates[1]
	if target and target.id then
		local ok = pcall(function()
			TeleportService:TeleportToPlaceInstance(placeId, target.id, Player)
		end)
		if ok then
			task.delay(10, function() hopping = false end)
			return true
		end
	end

	local ok = pcall(function()
		TeleportService:Teleport(placeId, Player)
	end)
	if ok then
		task.delay(10, function() hopping = false end)
		return true
	end

	hopping = false
	return false
end

local function UpdatePrivateDesc()
	local o = ui.privateMode
	if not (o and o.Row) then return end
	local others = math.max(0, #Players:GetPlayers() - 1)
	if not privateMode then
		o.Row.Desc.Text = "Takes you to a solo public server and can lock it. (" .. tostring(others) .. " others here)"
	elseif IsSoloServer() then
		o.Row.Desc.Text = "Private mode on. You are alone in this server."
	elseif ui.allowOthers and ui.allowOthers.Get and ui.allowOthers.Get() then
		o.Row.Desc.Text = "Open to people. " .. tostring(others) .. " other player(s) allowed."
	else
		o.Row.Desc.Text = "Locked: " .. tostring(others) .. " other player(s) detected, hopping to a solo server..."
	end
end

local function EnforcePrivate()
	UpdatePrivateDesc()
	if not privateMode then return end
	if ui.allowOthers and ui.allowOthers.Get and ui.allowOthers.Get() then return end
	if IsSoloServer() then return end

	-- "Not open to people": remove others from your private session by moving you to a solo server.
	-- (Client scripts cannot kick other players.)
	task.spawn(function()
		if hopping then return end
		HopToSoloServer()
	end)
end

local function SetPrivateMode(v)
	privateMode = v and true or false
	setUI("privateMode", privateMode)

	if privateConn then privateConn:Disconnect(); privateConn = nil end

	if privateMode then
		privateConn = Players.PlayerAdded:Connect(function(plr)
			if plr ~= Player then
				EnforcePrivate()
			end
		end)
		Track(privateConn)
		Track(Players.PlayerRemoving:Connect(function()
			if privateMode then task.delay(0.1, UpdatePrivateDesc) end
		end))
		EnforcePrivate()
		-- If turned on while others are here and locked, EnforcePrivate() will hop.
		-- If already alone, we stay.
	else
		UpdatePrivateDesc()
	end
end

local function SetAllowOthers(v)
	if ui.allowOthers then ui.allowOthers.Set(v and true or false) end
	EnforcePrivate()
end

---------------------------------------------------------------------
-- GUI SHELL (IOS GLASS)
---------------------------------------------------------------------
local Gui = New("ScreenGui", {
	Name = "BY_POLO_HUB", ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
}, PlayerGui)

local PAD = 4
local Main = New("Frame", {
	Name = "Main",
	Size = UDim2.fromOffset(790, 476),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundColor3 = BG,
	BackgroundTransparency = 0.14,
	BorderSizePixel = 0,
	ClipsDescendants = false,
}, Gui)
Corner(Main, 22)

local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
local uiScale = New("UIScale", {
	Scale = math.clamp(math.min((vp.X - 48) / 790, (vp.Y - 48) / 476), 0.5, 1),
}, Main)

if workspace.CurrentCamera then
	Track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		local cur = workspace.CurrentCamera.ViewportSize
		uiScale.Scale = math.clamp(math.min((cur.X - 48) / 790, (cur.Y - 48) / 476), 0.5, 1)
	end))
end

local MainStroke = Stroke(Main, Color3.new(1, 1, 1), 2.8, 0)
local MainGradient = New("UIGradient", {
	Color = RainbowSeq,
	Enabled = true,
}, MainStroke)

local Inner = New("Frame", {
	Name = "Inner",
	Size = UDim2.new(1, -PAD * 2, 1, -PAD * 2),
	Position = UDim2.fromOffset(PAD, PAD),
	BackgroundColor3 = BG,
	BackgroundTransparency = 0.22,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, Main)
Corner(Inner, 19)
Stroke(Inner, LINE, 1, 0.86)

-- Floating / Minimized iOS Glass BY POLO Button
local Mini = New("TextButton", {
	Name = "BYPOLO_MINI",
	Size = UDim2.fromOffset(154, 46),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 14),
	BackgroundColor3 = TITLEBG,
	BackgroundTransparency = 0.16,
	AutoButtonColor = false,
	Text = "BY POLO",
	TextColor3 = TEXT,
	Font = Enum.Font.GothamBlack,
	TextSize = 14,
	Visible = false,
	ZIndex = 30,
}, Gui)
Corner(Mini, 23)
AddGlassSheen(Mini, 0.78, 1)
local MiniStroke = Stroke(Mini, Color3.new(1, 1, 1), 2.2, 0)
local MiniGradient = New("UIGradient", {
	Color = RainbowSeq,
	Enabled = true,
}, MiniStroke)
StripGradients(Mini)

do
	local dragging, dragStart, startPos = false
	Mini.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true; dragStart = input.Position; startPos = Mini.Position
		end
	end)
	Track(UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			Mini.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	Track(UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

Track(RunService.RenderStepped:Connect(function(dt)
	if not rainbowOn then return end
	local step = dt * 110
	if Main.Visible then
		MainGradient.Rotation = (MainGradient.Rotation + step) % 360
	end
	if Mini.Visible then
		MiniGradient.Rotation = (MiniGradient.Rotation + step) % 360
	end
end))

-- title bar (glass, zero rainbow on Logo & Title)
local TitleBar = New("Frame", {
	Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = TITLEBG, BackgroundTransparency = 0.25, BorderSizePixel = 0,
}, Inner)
New("Frame", {
	Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
	BackgroundColor3 = LINE, BackgroundTransparency = 0.88, BorderSizePixel = 0,
}, TitleBar)

local Logo = New("Frame", {
	Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(16, 11),
	BackgroundColor3 = Accent, BackgroundTransparency = 0.08, BorderSizePixel = 0,
}, TitleBar)
Corner(Logo, 12)
New("TextLabel", {
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "P",
	TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 16,
}, Logo)
local LogoStroke = Stroke(Logo, LINE, 1.2, 0.72)
StripGradients(Logo)
StripGradients(LogoStroke)

local TitleLabel = New("TextLabel", {
	Size = UDim2.fromOffset(300, 20), Position = UDim2.fromOffset(60, 9), BackgroundTransparency = 1,
	Text = "BY POLO Hub", TextColor3 = TEXT, Font = Enum.Font.GothamBlack, TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
}, TitleBar)
StripGradients(TitleLabel)

New("TextLabel", {
	Size = UDim2.fromOffset(300, 16), Position = UDim2.fromOffset(60, 30), BackgroundTransparency = 1,
	Text = "Version " .. VERSION, TextColor3 = MUTE, Font = Enum.Font.Gotham, TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
}, TitleBar)

OnAccent(function(c)
	Logo.BackgroundColor3 = c
	LogoStroke.Color = c:Lerp(Color3.new(1, 1, 1), 0.3)
	TitleLabel.TextColor3 = TEXT
end)

local function TitleBtn(text, offsetX)
	local b = New("TextButton", {
		Size = UDim2.fromOffset(36, 36), Position = UDim2.new(1, offsetX, 0.5, -18),
		BackgroundColor3 = ROW, BackgroundTransparency = 0.55, AutoButtonColor = false,
		Text = text, TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = 16,
	}, TitleBar)
	Corner(b, 18)
	Stroke(b, LINE, 1, 0.86)
	b.MouseEnter:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = 0.25 }):Play() end)
	b.MouseLeave:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = 0.55 }):Play() end)
	return b
end
local MinBtn = TitleBtn("–", -104)
local CloseBtn = TitleBtn("✕", -58)

-- sidebar
local SIDE_W = 228
local Side = New("Frame", {
	Size = UDim2.new(0, SIDE_W, 1, -56), Position = UDim2.fromOffset(0, 56),
	BackgroundColor3 = SIDEBG, BackgroundTransparency = 0.32, BorderSizePixel = 0, ClipsDescendants = true,
}, Inner)

local SearchFrame = New("Frame", {
	Size = UDim2.new(1, -20, 0, 40), Position = UDim2.fromOffset(10, 12),
	BackgroundColor3 = ROW, BackgroundTransparency = 0.35, BorderSizePixel = 0,
}, Side)
Corner(SearchFrame, 14)
Stroke(SearchFrame, LINE, 1, 0.88)
New("TextLabel", {
	Size = UDim2.fromOffset(30, 40), Position = UDim2.fromOffset(6, 0), BackgroundTransparency = 1,
	Text = "🔍", TextColor3 = MUTE, Font = Enum.Font.Gotham, TextSize = 14,
}, SearchFrame)
local SearchBox = New("TextBox", {
	Size = UDim2.new(1, -44, 1, 0), Position = UDim2.fromOffset(36, 0), BackgroundTransparency = 1,
	PlaceholderText = "Search", PlaceholderColor3 = MUTE, Text = "", TextColor3 = TEXT,
	Font = Enum.Font.Gotham, TextSize = 14, ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
}, SearchFrame)

local NavScroll = New("ScrollingFrame", {
	Size = UDim2.new(1, 0, 1, -64), Position = UDim2.fromOffset(0, 64), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, Side)
New("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, NavScroll)
New("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, NavScroll)

-- content
local Content = New("ScrollingFrame", {
	Size = UDim2.new(1, -SIDE_W, 1, -56), Position = UDim2.fromOffset(SIDE_W, 56),
	BackgroundColor3 = CONTENTBG, BackgroundTransparency = 0.45, BorderSizePixel = 0, ScrollBarThickness = 4,
	ScrollBarImageColor3 = OFFC, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ClipsDescendants = true,
}, Inner)
New("UIPadding", {
	PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16),
	PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 26),
}, Content)

---------------------------------------------------------------------
-- UI BUILDERS (IOS GLASS CARDS & SAFE RIGHT PADDING)
---------------------------------------------------------------------
local Pages, NavItems, NavGroups = {}, {}, {}
local selectedPage
local navOrder = 0

local function CreatePage(id)
	local p = New("Frame", {
		Name = id, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Visible = false,
	}, Content)
	New("UIListLayout", { Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder }, p)
	Pages[id] = p
	return p
end

local listOrder = 0
local function CreateList(page)
	listOrder += 1
	local l = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = ROW, BackgroundTransparency = 0.45, BorderSizePixel = 0,
		ClipsDescendants = true, LayoutOrder = listOrder,
	}, page)
	Corner(l, 18)
	Stroke(l, LINE, 1, 0.86)
	New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, l)
	return l
end

local rowOrder = 0
local function CreateRow(list, title, desc, clickable, rightW)
	rightW = rightW or 210
	rowOrder += 1
	local r = New(clickable and "TextButton" or "Frame", {
		Size = UDim2.new(1, 0, 0, 68), BackgroundColor3 = ROW, BackgroundTransparency = 0.25,
		BorderSizePixel = 0, LayoutOrder = rowOrder,
	}, list)
	if clickable then
		r.Text = ""
		r.AutoButtonColor = false
	end
	New("TextLabel", {
		Name = "Title", Size = UDim2.new(1, -rightW, 0, 20), Position = UDim2.fromOffset(18, 13),
		BackgroundTransparency = 1, Text = title, TextColor3 = TEXT, Font = Enum.Font.GothamMedium,
		TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, r)
	New("TextLabel", {
		Name = "Desc", Size = UDim2.new(1, -rightW, 0, 18), Position = UDim2.fromOffset(18, 36),
		BackgroundTransparency = 1, Text = desc, TextColor3 = MUTE, Font = Enum.Font.Gotham,
		TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, r)
	if #list:GetChildren() > 3 then
		New("Frame", {
			Size = UDim2.new(1, -36, 0, 1), Position = UDim2.fromOffset(18, 0),
			BackgroundColor3 = LINE, BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 2,
		}, r)
	end
	return r
end

local function Hover(r, base)
	r.MouseEnter:Connect(function()
		TweenService:Create(r, TweenInfo.new(0.14), { BackgroundColor3 = ROWHOVER, BackgroundTransparency = 0.15 }):Play()
	end)
	r.MouseLeave:Connect(function()
		TweenService:Create(r, TweenInfo.new(0.14), { BackgroundColor3 = base, BackgroundTransparency = 0.25 }):Play()
	end)
end

local function ToggleRow(list, title, desc, onChange)
	local r = CreateRow(list, title, desc, true, 120)
	Hover(r, ROW)
	local track = New("Frame", {
		Size = UDim2.fromOffset(48, 26), Position = UDim2.new(1, -74, 0.5, -13),
		BackgroundColor3 = OFFC, BackgroundTransparency = 0.15, BorderSizePixel = 0,
	}, r)
	Corner(track, 13)
	Stroke(track, LINE, 1, 0.85)
	local knob = New("Frame", {
		Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
	}, track)
	Corner(knob, 10)

	local obj = { Row = r }
	local state = false
	local function paint()
		TweenService:Create(track, TweenInfo.new(0.16), { BackgroundColor3 = state and Accent or OFFC }):Play()
		TweenService:Create(knob, TweenInfo.new(0.16), {
			Position = state and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3),
		}):Play()
	end
	function obj.Set(v) state = v and true or false; paint() end
	function obj.Get() return state end
	OnAccent(function(c) if state then track.BackgroundColor3 = c end end)
	r.MouseButton1Click:Connect(function() onChange(not state) end)
	return obj
end

local function BindHold(btn, fn)
	local holdId = 0
	btn.MouseButton1Down:Connect(function()
		holdId += 1
		local my = holdId
		fn()
		task.delay(0.4, function()
			while holdId == my do
				fn()
				task.wait(0.08)
			end
		end)
	end)
	local function stop() holdId += 1 end
	btn.MouseButton1Up:Connect(stop)
	btn.MouseLeave:Connect(stop)
end

local function StepperRow(list, title, desc, getText, onStep)
	local r = CreateRow(list, title, desc, false, 200)
	local holder = New("Frame", {
		Size = UDim2.fromOffset(142, 34), Position = UDim2.new(1, -166, 0.5, -17), BackgroundTransparency = 1,
	}, r)
	local function stepBtn(text, x)
		local b = New("TextButton", {
			Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(x, 0),
			BackgroundColor3 = ROWHOVER, BackgroundTransparency = 0.25, AutoButtonColor = false,
			Text = text, TextColor3 = TEXT, Font = Enum.Font.GothamBold, TextSize = 18,
		}, holder)
		Corner(b, 17)
		Stroke(b, LINE, 1, 0.85)
		b.MouseEnter:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = 0.05 }):Play() end)
		b.MouseLeave:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = 0.25 }):Play() end)
		return b
	end
	local minus = stepBtn("−", 0)
	local plus = stepBtn("+", 108)
	local val = New("TextLabel", {
		Size = UDim2.fromOffset(68, 34), Position = UDim2.fromOffset(37, 0), BackgroundTransparency = 1,
		Text = getText(), TextColor3 = TEXT, Font = Enum.Font.GothamMedium, TextSize = 15,
	}, holder)
	local obj = {}
	function obj.Refresh() val.Text = getText() end
	BindHold(minus, function() onStep(-1); obj.Refresh() end)
	BindHold(plus, function() onStep(1); obj.Refresh() end)
	return obj
end

local function ActionRow(list, title, desc, onClick, primary)
	local r = CreateRow(list, title, desc, true, 36)
	if primary then
		r.BackgroundTransparency = 0.12
		r.Desc.TextColor3 = Color3.fromRGB(232, 236, 255)
		OnAccent(function(c) r.BackgroundColor3 = c end)
		r.MouseEnter:Connect(function() TweenService:Create(r, TweenInfo.new(0.12), { BackgroundTransparency = 0.02 }):Play() end)
		r.MouseLeave:Connect(function() TweenService:Create(r, TweenInfo.new(0.12), { BackgroundTransparency = 0.12 }):Play() end)
	else
		Hover(r, ROW)
	end
	r.MouseButton1Click:Connect(onClick)
	return r
end

---------------------------------------------------------------------
-- NAVIGATION
---------------------------------------------------------------------
local function Switch(id)
	selectedPage = id
	for pid, page in pairs(Pages) do page.Visible = (pid == id) end
	for pid, info in pairs(NavItems) do
		local on = (pid == id)
		info.Button.BackgroundTransparency = on and 0.28 or 1
		info.Button.BackgroundColor3 = ROWHOVER
		info.Button.Font = on and Enum.Font.GothamBold or Enum.Font.GothamMedium
	end
	Content.CanvasPosition = Vector2.zero
end

local function AddGroup(name)
	navOrder += 1
	local header = New("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = name, TextColor3 = MUTE,
		Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = navOrder,
	}, NavScroll)
	New("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 8) }, header)
	local g = { header = header, items = {} }
	table.insert(NavGroups, g)
	return g
end

local function AddNav(group, id, icon, name, keywords)
	navOrder += 1
	local b = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = ROWHOVER, BackgroundTransparency = 1,
		AutoButtonColor = false, Text = icon .. "   " .. name, TextColor3 = TEXT,
		Font = Enum.Font.GothamMedium, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = navOrder,
	}, NavScroll)
	Corner(b, 12)
	New("UIPadding", { PaddingLeft = UDim.new(0, 12) }, b)
	NavItems[id] = { Button = b }
	table.insert(group.items, { id = id, button = b, search = string.lower(name .. " " .. keywords) })
	b.MouseEnter:Connect(function()
		if selectedPage ~= id then TweenService:Create(b, TweenInfo.new(0.1), { BackgroundTransparency = 0.55 }):Play() end
	end)
	b.MouseLeave:Connect(function()
		if selectedPage ~= id then TweenService:Create(b, TweenInfo.new(0.1), { BackgroundTransparency = 1 }):Play() end
	end)
	b.MouseButton1Click:Connect(function() Switch(id) end)
end

local gPlayer = AddGroup("Player")
local gWorld = AddGroup("World")
local gHub = AddGroup("Hub")
AddNav(gPlayer, "move", "⚡", "Movement", "speed jump sprint noclip walk run")
AddNav(gPlayer, "fly", "🕊️", "Flight", "fly flight air")
AddNav(gPlayer, "safe", "🛡️", "Survival", "god mode health heal")
AddNav(gWorld, "world", "🌌", "Travel", "warp teleport polo world return")
AddNav(gWorld, "server", "🔒", "Private Server", "private solo server lobby alone kick people lock open friends public hop")
AddNav(gHub, "look", "🎨", "Appearance", "theme color accent rainbow")
AddNav(gHub, "set", "⚙️", "Settings", "minimize exit hub close")

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(SearchBox.Text)
	local first
	for _, g in ipairs(NavGroups) do
		local any = false
		for _, it in ipairs(g.items) do
			local m = (q == "") or (string.find(it.search, q, 1, true) ~= nil)
			it.button.Visible = m
			if m then any = true; first = first or it.id end
		end
		g.header.Visible = any
	end
	if q ~= "" and first then Switch(first) end
end)

---------------------------------------------------------------------
-- PAGES
---------------------------------------------------------------------
local pMove = CreatePage("move")
local lMove = CreateList(pMove)
ui.ws = StepperRow(lMove, "Walk speed", "Base speed while walking.",
	function() return tostring(WalkSpeed) end,
	function(d)
		WalkSpeed = math.clamp(WalkSpeed + d * 5, 0, 150)
		statsManaged = true
		ApplyStats()
	end)
ui.jp = StepperRow(lMove, "Jump power", "Higher values jump higher.",
	function() return tostring(JumpPower) end,
	function(d)
		JumpPower = math.clamp(JumpPower + d * 15, 0, 350)
		statsManaged = true
		ApplyStats()
	end)
ui.sprint = ToggleRow(lMove, "Sprint", "Runs at 48 speed. Hold Left Shift to sprint once.", function(v)
	sprintOn = v
	statsManaged = true
	ui.sprint.Set(v)
	ApplyStats()
end)
ui.noclip = ToggleRow(lMove, "Noclip", "Walk through walls and objects.", function(v)
	if v then StartNoclip() else StopNoclip() end
end)

local lReset = CreateList(pMove)
local function ResetDefaults()
	WalkSpeed, JumpPower, flySpeed = DEFAULT_WALK, DEFAULT_JUMP, DEFAULT_FLY
	sprintOn = false
	StopFly()
	StopNoclip()
	SetGod(false)
	SetPrivateMode(false)
	SetAllowOthers(false)
	ApplyStats()
	statsManaged = false
	setUI("sprint", false)
	ui.ws.Refresh(); ui.jp.Refresh(); ui.fs.Refresh()
end
ActionRow(lReset, "Reset defaults", "Speed 16, jump 50, everything off.", ResetDefaults, true)

local pFly = CreatePage("fly")
local lFly = CreateList(pFly)
ui.fly = ToggleRow(lFly, "Flight", "WASD to move, Space up, Ctrl down, Shift to boost.", function(v)
	if v then StartFly() else StopFly() end
end)
ui.fs = StepperRow(lFly, "Fly speed", "Speed while flying.",
	function() return tostring(flySpeed) end,
	function(d) flySpeed = math.clamp(flySpeed + d * 10, 10, 250) end)

local pSafe = CreatePage("safe")
local lSafe = CreateList(pSafe)
ui.god = ToggleRow(lSafe, "God mode", "Heals you whenever you take damage. Client-side only.", function(v)
	SetGod(v)
end)

local pWorld = CreatePage("world")
local lWorld = CreateList(pWorld)
ActionRow(lWorld, "Warp to BY POLO World", "Tunnel into the sky arena. Your spot is saved.", WarpToPolo, true)
ActionRow(lWorld, "Return to previous spot", "Warp back to where you left.", ReturnBack, false)

local pServer = CreatePage("server")
local lServer = CreateList(pServer)
ui.privateMode = ToggleRow(lServer, "Private / solo server", "Takes you to a solo public server and can lock it.", function(v)
	SetPrivateMode(v)
end)
ui.allowOthers = ToggleRow(lServer, "Open to people", "Off = if someone joins, you auto-hop to a solo server. On = others can stay.", function(v)
	SetAllowOthers(v)
end)
local lServer2 = CreateList(pServer)
ActionRow(lServer2, "Hop to solo server now", "Find a public server where you are alone and teleport there.", function()
	local o = ui.privateMode
	if o and o.Row then o.Row.Desc.Text = "Searching for a solo server..." end
	task.spawn(function()
		local ok = HopToSoloServer()
		if not ok and ui.privateMode and ui.privateMode.Row then
			ui.privateMode.Row.Desc.Text = "Could not hop (no free server found or teleport blocked)."
		end
	end)
end, true)
ActionRow(lServer2, "Refresh status", "Update the player count / status text.", function()
	UpdatePrivateDesc()
end, false)

local pLook = CreatePage("look")
local lLook = CreateList(pLook)
local accRow = CreateRow(lLook, "Accent color", "Changes buttons, switches and the logo.", false, 240)
local swHolder = New("Frame", {
	Size = UDim2.fromOffset(182, 32), Position = UDim2.new(1, -206, 0.5, -16), BackgroundTransparency = 1,
}, accRow)
New("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10),
	VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Right,
}, swHolder)
local swatches = {}
for i, c in ipairs(Accents) do
	local s = New("TextButton", {
		Size = UDim2.fromOffset(26, 26), BackgroundColor3 = c, AutoButtonColor = false, Text = "", LayoutOrder = i,
	}, swHolder)
	Corner(s, 13)
	local st = Stroke(s, Color3.new(1, 1, 1), 2.2, i == 1 and 0 or 1)
	swatches[i] = st
	s.MouseButton1Click:Connect(function()
		SetAccent(c)
		for j, strk in ipairs(swatches) do strk.Transparency = (j == i) and 0 or 1 end
	end)
end
ui.rainbow = ToggleRow(lLook, "Rainbow border", "Animated rainbow outline around the hub.", function(v)
	rainbowOn = v
	MainGradient.Enabled = v
	MiniGradient.Enabled = v
	MainStroke.Transparency = v and 0 or 1
	MiniStroke.Transparency = v and 0 or 1
	if not v then
		MainStroke.Color = Color3.fromRGB(70, 74, 88)
		MiniStroke.Color = Color3.fromRGB(70, 74, 88)
	else
		MainStroke.Color = Color3.new(1, 1, 1)
		MiniStroke.Color = Color3.new(1, 1, 1)
	end
	ui.rainbow.Set(v)
end)

local pSet = CreatePage("set")
local lSet = CreateList(pSet)

local function MinimizeHub()
	Main.Visible = false
	Mini.Visible = true
end
local function RestoreHub()
	Mini.Visible = false
	Main.Visible = true
end
local function ExitHub()
	StopFly()
	StopNoclip()
	godEnabled = false
	serverGod = false
	ApplyClientGod(false)
	ClearGodConns()
	local remote = GetGodRemote()
	if remote then pcall(function() remote:FireServer(false) end) end
	WalkSpeed, JumpPower, sprintOn, sprintHeld = DEFAULT_WALK, DEFAULT_JUMP, false, false
	statsManaged = false
	ApplyStats()
	if warpConn then warpConn:Disconnect(); warpConn = nil end
	if tunnelFolder then tunnelFolder:Destroy(); tunnelFolder = nil end
	if poloWorld then poloWorld:Destroy(); poloWorld = nil end
	if privateConn then privateConn:Disconnect(); privateConn = nil end
	for _, c in ipairs(allConns) do c:Disconnect() end
	table.clear(allConns)
	Gui:Destroy()
end

ActionRow(lSet, "Minimize hub", "Hide window to the floating BY POLO button.", MinimizeHub, false)
ActionRow(lSet, "Exit hub", "Clean up everything and remove the UI.", ExitHub, false)

MinBtn.MouseButton1Click:Connect(MinimizeHub)
CloseBtn.MouseButton1Click:Connect(MinimizeHub)
Mini.MouseButton1Click:Connect(RestoreHub)

Track(UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == TOGGLE_KEY then
		if Main.Visible then MinimizeHub() else RestoreHub() end
	elseif input.KeyCode == Enum.KeyCode.LeftShift then
		sprintHeld = true
		if statsManaged then ApplyStats() end
	end
end))

Track(UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift then
		sprintHeld = false
		if statsManaged then ApplyStats() end
	end
end))

ui.rainbow.Set(true)
SyncGodUI()
UpdatePrivateDesc()
Switch("move")
print("BY POLO HUB V4.0 LOADED!")
Mini.MouseButton1Click:Connect(RestoreHub)

Track(UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == TOGGLE_KEY then
		if Main.Visible then MinimizeHub() else RestoreHub() end
	elseif input.KeyCode == Enum.KeyCode.LeftShift then
		sprintHeld = true
		if statsManaged then ApplyStats() end
	end
end))

Track(UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift then
		sprintHeld = false
		if statsManaged then ApplyStats() end
	end
end))

ui.rainbow.Set(true)
SyncGodUI()
Switch("move")
print("BY POLO HUB V4.0 LOADED!")
