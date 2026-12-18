--[[
	BY POLO HUB V5.0 — "By Ori889911 And Polo" (iOS Glass Edition)

	* 5 built-in DESIGNS (no color pickers — just switch looks):
	  1. Midnight Glass  2. Galaxy (stars)  3. Aurora  4. Sunset  5. Cyber Neon
	* NEW "Shooters" page: aimbot circle (FOV), avatar+name tags,
	  target outline and hit chance. Camera-only (no server calls).
	* Fixed solo-server hopping: pagination, retries, teleport-failure recovery.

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

local VERSION = "5.0"
local LOADER_URL = "https://raw.githubusercontent.com/amryehn-ui/BY-POLO-HUB/main/loader.lua"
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

-- shooters state
local aimOn = false
local fovSize = 260
local showNames = true
local boxOutline = true
local hitChance = 85
local lockOn, lockUntil = false, 0
local espActive = false

local function GetEnvStore()
	if type(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and type(env) == "table" then return env end
	end
	return shared
end

local envStore = GetEnvStore()
privateMode = (envStore.POLO_PRIVATE_ON == true)

local allConns = {}
local ui = {}

local function Track(c)
	table.insert(allConns, c)
	return c
end

---------------------------------------------------------------------
-- DESIGNS (5 THEMES) & BORDER RAINBOW
---------------------------------------------------------------------
local Themes = {
	{
		id = "glass", name = "Midnight Glass",
		bg = Color3.fromRGB(16, 17, 22),
		title = Color3.fromRGB(20, 21, 28),
		side = Color3.fromRGB(22, 23, 30),
		content = Color3.fromRGB(24, 25, 33),
		row = Color3.fromRGB(36, 38, 48),
		rowHover = Color3.fromRGB(48, 51, 64),
		off = Color3.fromRGB(70, 74, 88),
		text = Color3.fromRGB(246, 248, 252),
		mute = Color3.fromRGB(165, 170, 186),
		line = Color3.fromRGB(255, 255, 255),
		accent = Color3.fromRGB(88, 101, 242),
		deco = "sheen",
	},
	{
		id = "galaxy", name = "Galaxy",
		bg = Color3.fromRGB(12, 10, 26),
		title = Color3.fromRGB(18, 15, 38),
		side = Color3.fromRGB(16, 14, 34),
		content = Color3.fromRGB(20, 17, 42),
		row = Color3.fromRGB(34, 29, 64),
		rowHover = Color3.fromRGB(46, 40, 86),
		off = Color3.fromRGB(82, 76, 120),
		text = Color3.fromRGB(244, 242, 255),
		mute = Color3.fromRGB(168, 162, 205),
		line = Color3.fromRGB(226, 220, 255),
		accent = Color3.fromRGB(165, 80, 255),
		deco = "stars",
	},
	{
		id = "aurora", name = "Aurora",
		bg = Color3.fromRGB(8, 18, 20),
		title = Color3.fromRGB(10, 24, 26),
		side = Color3.fromRGB(10, 22, 24),
		content = Color3.fromRGB(12, 26, 28),
		row = Color3.fromRGB(22, 42, 46),
		rowHover = Color3.fromRGB(30, 56, 60),
		off = Color3.fromRGB(66, 92, 96),
		text = Color3.fromRGB(240, 252, 250),
		mute = Color3.fromRGB(150, 190, 188),
		line = Color3.fromRGB(228, 255, 250),
		accent = Color3.fromRGB(0, 220, 175),
		deco = "aurora",
	},
	{
		id = "sunset", name = "Sunset",
		bg = Color3.fromRGB(24, 14, 18),
		title = Color3.fromRGB(30, 17, 22),
		side = Color3.fromRGB(28, 16, 21),
		content = Color3.fromRGB(32, 18, 24),
		row = Color3.fromRGB(52, 32, 38),
		rowHover = Color3.fromRGB(68, 42, 48),
		off = Color3.fromRGB(104, 78, 84),
		text = Color3.fromRGB(255, 246, 242),
		mute = Color3.fromRGB(214, 178, 172),
		line = Color3.fromRGB(255, 236, 226),
		accent = Color3.fromRGB(255, 130, 70),
		deco = "sunset",
	},
	{
		id = "neon", name = "Cyber Neon",
		bg = Color3.fromRGB(6, 8, 10),
		title = Color3.fromRGB(8, 11, 14),
		side = Color3.fromRGB(8, 11, 14),
		content = Color3.fromRGB(10, 13, 16),
		row = Color3.fromRGB(18, 24, 28),
		rowHover = Color3.fromRGB(26, 36, 42),
		off = Color3.fromRGB(64, 80, 88),
		text = Color3.fromRGB(235, 255, 254),
		mute = Color3.fromRGB(140, 175, 178),
		line = Color3.fromRGB(235, 255, 255),
		accent = Color3.fromRGB(0, 255, 205),
		deco = "grid",
	},
}

local Theme = Themes[1]
local themeIdx = 1
local themeBindings = {}
local Accent = Theme.accent
local accentUpdaters = {}

local decoFrame
local decoUpdaters = {}
local decoKind = "sheen"
local BuildDeco, PaintBorder, designBtns, ApplyTheme
local lShootSub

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

local function Corner(parent, r)
	return New("UICorner", { CornerRadius = UDim.new(0, r) }, parent)
end

-- pass a theme key ("row", "line", ...) to auto-recolor on design switch,
-- or a Color3 to keep a fixed color.
local function Stroke(parent, col, thickness, transparency)
	local st = New("UIStroke", {
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
	if type(col) == "string" then
		table.insert(themeBindings, { obj = st, prop = "Color", key = col })
		st.Color = Theme[col]
	else
		st.Color = col
	end
	return st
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
		Anchored = true, CanCollide = false, Material = Enum.Material.ForceField, Color = Theme.accent,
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
		elapsed = elapsed + dt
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
-- PRIVATE / SOLO SERVER + AUTO-RELOAD ON TELEPORT  (fixed & retried)
---------------------------------------------------------------------
local UpdatePrivateDesc -- forward declaration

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

local function QueueSelfOnTeleport()
	local q = queue_on_teleport
		or (syn and syn.queue_on_teleport)
		or (fluxus and fluxus.queue_on_teleport)
		or queueonteleport
	if type(q) ~= "function" then return false end

	local code = string.format(
		'task.spawn(function() repeat task.wait() until game:IsLoaded() and game:GetService("Players").LocalPlayer; loadstring(game:HttpGet("%s?v=" .. tostring(os.time()) .. "_" .. tostring(math.random(10000,99999)), true))() end)',
		LOADER_URL
	)
	return pcall(q, code)
end

-- tries syn.request -> game:HttpGet -> HttpService:GetAsync
local function HttpGetAny(url)
	local body
	local req = GetHttpRequest()
	if req then
		local ok, res = pcall(function() return req({ Url = url, Method = "GET" }) end)
		if ok and type(res) == "table" then body = res.Body or res.body end
	end
	if type(body) ~= "string" or body == "" then
		local ok, res = pcall(function() return game:HttpGet(url) end)
		if ok and type(res) == "string" then body = res end
	end
	if type(body) ~= "string" or body == "" then
		local ok, res = pcall(function() return HttpService:GetAsync(url) end)
		if ok and type(res) == "string" then body = res end
	end
	if type(body) ~= "string" or body == "" then return nil end
	return body
end

local function FetchServers(cursor, limit)
	local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId)
		.. "/servers/Public?sortOrder=Asc&limit=" .. tostring(limit or 100) .. "&excludeFullGames=true"
	if cursor and cursor ~= "" then
		url = url .. "&cursor=" .. tostring(cursor)
	end
	local body = HttpGetAny(url)
	if not body then return nil end
	local ok, decoded = pcall(function() return HttpService:JSONDecode(body) end)
	if ok and type(decoded) == "table" then return decoded end
	return nil
end

-- walks up to 6 pages, skips reserved/full/own server, sorts emptiest first
local function CollectServers()
	local cursor, pages = "", 0
	local out, seen = {}, {}
	while pages < 6 do
		local data = FetchServers(cursor, 100)
		if not data or type(data.data) ~= "table" then break end
		for _, s in ipairs(data.data) do
			if type(s) == "table" and type(s.id) == "string" and s.id ~= ""
				and s.id ~= game.JobId
				and type(s.playing) == "number"
				and type(s.maxPlayers) == "number"
				and s.playing < s.maxPlayers
				and (s.PrivateServerId == nil or s.PrivateServerId == "")
				and (s.reservedServerId == nil or s.reservedServerId == "")
				and s.isPrivate ~= true
				and seen[s.id] == nil then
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
		if a.playing == b.playing then
			return tostring(a.id) < tostring(b.id)
		end
		return a.playing < b.playing
	end)
	return out
end

local hopConn

local function SetHopDesc(text)
	local o = ui.privateMode
	if o and o.Row then o.Row.Desc.Text = text end
end

local function HopToSoloServer()
	if hopping then return false end
	hopping = true
	SetHopDesc("Finding a quiet server...")

	task.spawn(function()
		local list = CollectServers()
		if #list == 0 then
			SetHopDesc("No list found - teleporting to a random server...")
		end

		if hopConn then hopConn:Disconnect(); hopConn = nil end
		local failed = false
		hopConn = TeleportService.TeleportInitFailed:Connect(function(plr, _result, err)
			if typeof(plr) == "Instance" and plr ~= Player then return end
			failed = true
			warn("[POLO] Teleport failed: " .. tostring(err))
		end)

		local function done(delay)
			if hopConn then hopConn:Disconnect(); hopConn = nil end
			task.delay(delay or 15, function() hopping = false end)
		end

		-- try the emptiest servers one by one, retrying on teleport failure
		local attempts = 0
		while attempts < 4 do
			attempts = attempts + 1
			failed = false
			QueueSelfOnTeleport()

			local target = list[attempts]
			local ok = false
			if target and target.id then
				ok = pcall(function()
					TeleportService:TeleportToPlaceInstance(game.PlaceId, target.id, Player, { src = "polo-solo-hop" })
				end)
			end
			if not ok then
				-- nothing usable in the list: plain teleport as a last resort
				if attempts >= math.max(1, #list) then
					ok = pcall(function()
						TeleportService:Teleport(game.PlaceId, Player, { src = "polo-solo-hop" })
					end)
				end
			end
			if not ok then
				task.wait(0.3)
			else
				local waited = 0
				while waited < 8 and not failed do
					task.wait(0.25)
					waited = waited + 0.25
				end
				if not failed then
					done(15) -- teleport is on its way
					return
				end
				task.wait(0.6)
			end
		end

		-- final fallback
		QueueSelfOnTeleport()
		pcall(function()
			TeleportService:Teleport(game.PlaceId, Player, { src = "polo-solo-hop" })
		end)
		done(12)
	end)
	return true
end

UpdatePrivateDesc = function()
	local o = ui.privateMode
	if not (o and o.Row) then return end
	local others = math.max(0, #Players:GetPlayers() - 1)
	if not privateMode then
		o.Row.Desc.Text = "Takes you to a solo public server and auto-reloads. (" .. tostring(others) .. " others here)"
	elseif IsSoloServer() then
		o.Row.Desc.Text = "Private mode on. Solo server & auto-reload queued."
	elseif ui.allowOthers and ui.allowOthers.Get and ui.allowOthers.Get() then
		o.Row.Desc.Text = "Open to people. " .. tostring(others) .. " other player(s) allowed."
	else
		o.Row.Desc.Text = "Locked: hopping to a solo server & auto-reloading..."
	end
end

local function EnforcePrivate()
	UpdatePrivateDesc()
	if not privateMode then return end
	QueueSelfOnTeleport()
	if ui.allowOthers and ui.allowOthers.Get and ui.allowOthers.Get() then return end
	if IsSoloServer() then return end

	task.spawn(function()
		if hopping then return end
		HopToSoloServer()
	end)
end

local function SetPrivateMode(v)
	privateMode = v and true or false
	envStore.POLO_PRIVATE_ON = privateMode
	setUI("privateMode", privateMode)

	if privateConn then privateConn:Disconnect(); privateConn = nil end

	if privateMode then
		QueueSelfOnTeleport()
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
	else
		UpdatePrivateDesc()
	end
end

local function SetAllowOthers(v)
	if ui.allowOthers then ui.allowOthers.Set(v and true or false) end
	EnforcePrivate()
end

---------------------------------------------------------------------
-- GUI SHELL (IOS GLASS + ROUNDED RAINBOW BACKING + DESIGN DECO)
---------------------------------------------------------------------
local Gui = New("ScreenGui", {
	Name = "BY_POLO_HUB", ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
}, PlayerGui)

local PAD = 3
local Main = New("Frame", {
	Name = "Main",
	Size = UDim2.fromOffset(790, 476),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundTransparency = 0.14,
	BorderSizePixel = 0,
	ClipsDescendants = false,
	ZIndex = 2,
	__theme = { BackgroundColor3 = "bg" },
}, Gui)
Corner(Main, 22)

-- Rounded rainbow backing frame (prevents sharp/square border artifacts)
local RainbowBack = New("Frame", {
	Name = "RainbowBack",
	Size = UDim2.new(1, 6, 1, 6),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	ZIndex = 1,
}, Main)
Corner(RainbowBack, 25)
local RainbowBackGrad = New("UIGradient", {
	Color = RainbowSeq,
	Enabled = true,
}, RainbowBack)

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

local MainStroke = Stroke(Main, "line", 1, 0.85)

local Inner = New("Frame", {
	Name = "Inner",
	Size = UDim2.new(1, -PAD * 2, 1, -PAD * 2),
	Position = UDim2.fromOffset(PAD, PAD),
	BackgroundTransparency = 0.12,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 3,
	__theme = { BackgroundColor3 = "bg" },
}, Main)
Corner(Inner, 19)
Stroke(Inner, "line", 1, 0.90)

-- design backdrop (stars / aurora / sunset / grid) sits behind everything
decoFrame = New("Frame", {
	Name = "DesignDeco",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, Inner)

-- Floating / Minimized iOS Glass button
local Mini = New("TextButton", {
	Name = "BYPOLO_MINI",
	Size = UDim2.fromOffset(218, 46),
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 14),
	BackgroundTransparency = 0.16,
	AutoButtonColor = false,
	Text = "By Ori889911 And Polo",
	Font = Enum.Font.GothamBlack,
	TextSize = 14,
	Visible = false,
	ZIndex = 30,
	__theme = { BackgroundColor3 = "title", TextColor3 = "text" },
}, Gui)
Corner(Mini, 23)
AddGlassSheen(Mini, 0.78, 1)
local MiniStroke = Stroke(Mini, Color3.new(1, 1, 1), 2.2, 0)
local MiniGradient = New("UIGradient", {
	Color = RainbowSeq,
	Enabled = true,
}, MiniStroke)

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
		RainbowBackGrad.Rotation = (RainbowBackGrad.Rotation + step) % 360
	end
	if Mini.Visible then
		MiniGradient.Rotation = (MiniGradient.Rotation + step) % 360
	end
end))

-- title bar (transparent so Inner's rounded corners show cleanly)
local TitleBar = New("Frame", {
	Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, BorderSizePixel = 0,
}, Inner)
New("Frame", {
	Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
	BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88, BorderSizePixel = 0,
}, TitleBar)

local Logo = New("Frame", {
	Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(16, 11),
	BackgroundTransparency = 0.08, BorderSizePixel = 0,
}, TitleBar)
Corner(Logo, 12)
New("TextLabel", {
	Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "P",
	TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 16,
}, Logo)
local LogoStroke = Stroke(Logo, Color3.new(1, 1, 1), 1.2, 0.72)

local TitleLabel = New("TextLabel", {
	Size = UDim2.fromOffset(340, 20), Position = UDim2.fromOffset(60, 9), BackgroundTransparency = 1,
	Text = "By Ori889911 And Polo", Font = Enum.Font.GothamBlack, TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Left,
	__theme = { TextColor3 = "text" },
}, TitleBar)

New("TextLabel", {
	Size = UDim2.fromOffset(300, 16), Position = UDim2.fromOffset(60, 30), BackgroundTransparency = 1,
	Text = "Version " .. VERSION, Font = Enum.Font.Gotham, TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	__theme = { TextColor3 = "mute" },
}, TitleBar)

OnAccent(function(c)
	Logo.BackgroundColor3 = c
	LogoStroke.Color = c:Lerp(Color3.new(1, 1, 1), 0.3)
end)

local function TitleBtn(text, offsetX)
	local b = New("TextButton", {
		Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, offsetX, 0.5, -15),
		BackgroundTransparency = 0.62, AutoButtonColor = false,
		Text = text, Font = Enum.Font.GothamBold, TextSize = 15,
		__theme = { BackgroundColor3 = "row", TextColor3 = "text" },
	}, TitleBar)
	Corner(b, 9)
	Stroke(b, "line", 1, 0.92)
	b.MouseEnter:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = 0.25 }):Play() end)
	b.MouseLeave:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = 0.62 }):Play() end)
	return b
end
local MinBtn = TitleBtn("–", -94)
local CloseBtn = TitleBtn("✕", -52)

PaintBorder = function()
	if not MainStroke then return end
	if rainbowOn then
		MainStroke.Color = Theme.line
		MiniStroke.Color = Color3.new(1, 1, 1)
		MiniStroke.Transparency = 0
	else
		MainStroke.Color = Theme.off
		MiniStroke.Color = Theme.off
		MiniStroke.Transparency = 1
	end
end

-- sidebar
local SIDE_W = 228
local Side = New("Frame", {
	Size = UDim2.new(0, SIDE_W, 1, -56), Position = UDim2.fromOffset(0, 56),
	BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
}, Inner)

local SearchFrame = New("Frame", {
	Size = UDim2.new(1, -20, 0, 40), Position = UDim2.fromOffset(10, 12),
	BackgroundTransparency = 0.35, BorderSizePixel = 0,
	__theme = { BackgroundColor3 = "row" },
}, Side)
Corner(SearchFrame, 14)
Stroke(SearchFrame, "line", 1, 0.88)
New("TextLabel", {
	Size = UDim2.fromOffset(30, 40), Position = UDim2.fromOffset(6, 0), BackgroundTransparency = 1,
	Text = "🔍", Font = Enum.Font.Gotham, TextSize = 14,
	__theme = { TextColor3 = "mute" },
}, SearchFrame)
local SearchBox = New("TextBox", {
	Size = UDim2.new(1, -44, 1, 0), Position = UDim2.fromOffset(36, 0), BackgroundTransparency = 1,
	PlaceholderText = "Search", Text = "",
	Font = Enum.Font.Gotham, TextSize = 14, ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
	__theme = { TextColor3 = "text", PlaceholderColor3 = "mute" },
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
	BackgroundTransparency = 0.45, BorderSizePixel = 0, ScrollBarThickness = 4,
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ClipsDescendants = true,
	__theme = { BackgroundColor3 = "content", ScrollBarImageColor3 = "off" },
}, Inner)
New("UIPadding", {
	PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16),
	PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 22),
}, Content)

---------------------------------------------------------------------
-- DESIGN BACKDROP BUILDER (one per design)
---------------------------------------------------------------------
BuildDeco = function(kind)
	decoKind = kind or "sheen"
	table.clear(decoUpdaters)
	if not decoFrame then return end
	for _, c in ipairs(decoFrame:GetChildren()) do
		c:Destroy()
	end

	if decoKind == "stars" then
		local neb1 = New("Frame", {
			Size = UDim2.fromScale(1.3, 0.85),
			Position = UDim2.fromScale(-0.12, -0.12),
			BackgroundColor3 = Color3.fromRGB(120, 60, 220),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Rotation = -8,
		}, decoFrame)
		Corner(neb1, 300)
		New("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 70, 170)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150, 90, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 70, 230)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.7),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, neb1)

		local neb2 = New("Frame", {
			Size = UDim2.fromScale(1.1, 0.7),
			Position = UDim2.fromScale(0.2, 0.5),
			BackgroundColor3 = Theme.accent,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Rotation = 6,
		}, decoFrame)
		Corner(neb2, 300)
		New("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.76),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, neb2)

		local stars = {}
		for i = 1, 110 do
			local sz = math.random(1, 3)
			local f = New("Frame", {
				Size = UDim2.fromOffset(sz, sz),
				Position = UDim2.fromScale(math.random(), math.random()),
				BackgroundColor3 = (i % 7 == 0) and Theme.accent or Color3.new(1, 1, 1),
				BackgroundTransparency = 0.4,
				BorderSizePixel = 0,
			}, decoFrame)
			Corner(f, sz)
			table.insert(stars, {
				f = f,
				base = 0.2 + math.random() * 0.45,
				amp = 0.2 + math.random() * 0.35,
				ph = math.random() * 6.28,
				sp = 0.5 + math.random() * 1.8,
			})
		end
		table.insert(decoUpdaters, function(t)
			for _, s in ipairs(stars) do
				if s.f.Parent then
					s.f.BackgroundTransparency = math.clamp(s.base + math.sin(t * s.sp + s.ph) * s.amp, 0.05, 1)
				end
			end
			neb1.Rotation = -8 + math.sin(t * 0.25) * 5
			neb2.Rotation = 6 + math.cos(t * 0.2) * 5
		end)

	elseif decoKind == "aurora" then
		local cols = {
			Color3.fromRGB(0, 255, 185),
			Color3.fromRGB(0, 200, 255),
			Color3.fromRGB(165, 95, 255),
		}
		local bands = {}
		for i = 1, 3 do
			local y = 0.06 + i * 0.2
			local b = New("Frame", {
				Size = UDim2.new(1.4, 0, 0.26, 0),
				Position = UDim2.fromScale(-0.2, y),
				BackgroundColor3 = cols[i],
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Rotation = -5 + i * 4,
			}, decoFrame)
			Corner(b, 80)
			New("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0.72),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, b)
			table.insert(bands, { f = b, y = y, ph = i * 1.7 })
		end
		local dots = {}
		for i = 1, 40 do
			local sz = math.random(1, 2)
			local f = New("Frame", {
				Size = UDim2.fromOffset(sz, sz),
				Position = UDim2.fromScale(math.random(), math.random()),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.5,
				BorderSizePixel = 0,
			}, decoFrame)
			Corner(f, sz)
			table.insert(dots, { f = f, ph = math.random() * 6.28 })
		end
		table.insert(decoUpdaters, function(t)
			for _, bd in ipairs(bands) do
				if bd.f.Parent then
					bd.f.Position = UDim2.fromScale(-0.2, bd.y + math.sin(t * 0.35 + bd.ph) * 0.03)
				end
			end
			for _, d in ipairs(dots) do
				if d.f.Parent then
					d.f.BackgroundTransparency = 0.35 + 0.4 * (0.5 + 0.5 * math.sin(t * 1.2 + d.ph))
				end
			end
		end)

	elseif decoKind == "sunset" then
		local glow = New("Frame", {
			Size = UDim2.new(1.5, 0, 0.75, 0),
			Position = UDim2.fromScale(-0.25, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 110, 60),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
		}, decoFrame)
		Corner(glow, 260)
		New("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 90, 130)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 170, 80)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0.5),
			}),
		}, glow)

		local sun = New("Frame", {
			Size = UDim2.fromOffset(150, 150),
			Position = UDim2.fromScale(0.7, 0.72),
			BackgroundColor3 = Color3.fromRGB(255, 205, 120),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
		}, decoFrame)
		Corner(sun, 75)
		New("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.4),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, sun)

		for i = 1, 14 do
			local y = 0.62 + (i / 14) * 0.38
			New("Frame", {
				Size = UDim2.new(1.2, 0, 0, 1),
				Position = UDim2.fromScale(-0.1, y),
				BackgroundColor3 = Color3.fromRGB(255, 190, 130),
				BackgroundTransparency = 0.86 - (i / 14) * 0.1,
				BorderSizePixel = 0,
			}, decoFrame)
		end
		table.insert(decoUpdaters, function(t)
			if sun.Parent then
				sun.Position = UDim2.fromScale(0.7, 0.72 + math.sin(t * 0.5) * 0.02)
			end
		end)

	elseif decoKind == "grid" then
		local lineC = Theme.accent
		for i = 0, 15 do
			New("Frame", {
				Size = UDim2.new(0, 1, 1, 0),
				Position = UDim2.fromScale(i / 15, 0),
				BackgroundColor3 = lineC,
				BackgroundTransparency = 0.9,
				BorderSizePixel = 0,
			}, decoFrame)
		end
		for i = 0, 9 do
			New("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				Position = UDim2.fromScale(0, i / 9),
				BackgroundColor3 = lineC,
				BackgroundTransparency = 0.9,
				BorderSizePixel = 0,
			}, decoFrame)
		end
		local scan = New("Frame", {
			Size = UDim2.new(1, 0, 0, 2),
			Position = UDim2.fromScale(0, 0),
			BackgroundColor3 = lineC,
			BackgroundTransparency = 0.7,
			BorderSizePixel = 0,
		}, decoFrame)
		table.insert(decoUpdaters, function(t)
			if scan.Parent then
				scan.Position = UDim2.fromScale(0, (t * 0.1) % 1)
			end
		end)

	else -- "sheen": subtle diagonal glow
		local sh = New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
		}, decoFrame)
		New("UIGradient", {
			Rotation = 60,
			Color = ColorSequence.new(Theme.accent),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.92),
				NumberSequenceKeypoint.new(0.55, 0.97),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, sh)
	end
end

local decoClock = 0
Track(RunService.RenderStepped:Connect(function(dt)
	decoClock = decoClock + dt
	if not Main.Visible then return end
	for _, fn in ipairs(decoUpdaters) do
		fn(decoClock)
	end
end))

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
	listOrder = listOrder + 1
	local l = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.45, LayoutOrder = listOrder,
		ClipsDescendants = true,
		__theme = { BackgroundColor3 = "row" },
	}, page)
	New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, l)
	return l
end

local rowOrder = 0
local function CreateRow(list, title, desc, clickable, rightW)
	rightW = rightW or 210
	rowOrder = rowOrder + 1
	local r = New(clickable and "TextButton" or "Frame", {
		Size = UDim2.new(1, 0, 0, 68),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		LayoutOrder = rowOrder,
		__theme = { BackgroundColor3 = "row" },
	}, list)
	if clickable then
		r.Text = ""
		r.AutoButtonColor = false
	end
	New("TextLabel", {
		Name = "Title", Size = UDim2.new(1, -rightW, 0, 20), Position = UDim2.fromOffset(18, 13),
		BackgroundTransparency = 1, Text = title, Font = Enum.Font.GothamMedium,
		TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		__theme = { TextColor3 = "text" },
	}, r)
	New("TextLabel", {
		Name = "Desc", Size = UDim2.new(1, -rightW, 0, 18), Position = UDim2.fromOffset(18, 36),
		BackgroundTransparency = 1, Text = desc, Font = Enum.Font.Gotham,
		TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		__theme = { TextColor3 = "mute" },
	}, r)
	if #list:GetChildren() > 3 then
		New("Frame", {
			Size = UDim2.new(1, -36, 0, 1), Position = UDim2.fromOffset(18, 0),
			BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 2,
		}, r)
	end
	return r
end

local function Hover(r, key)
	r.MouseEnter:Connect(function()
		TweenService:Create(r, TweenInfo.new(0.14), { BackgroundColor3 = Theme.rowHover, BackgroundTransparency = 0.15 }):Play()
	end)
	r.MouseLeave:Connect(function()
		TweenService:Create(r, TweenInfo.new(0.14), { BackgroundColor3 = Theme[key], BackgroundTransparency = 0.25 }):Play()
	end)
end

local function ToggleRow(list, title, desc, onChange)
	local r = CreateRow(list, title, desc, true, 120)
	Hover(r, "row")
	local track = New("Frame", {
		Size = UDim2.fromOffset(48, 26), Position = UDim2.new(1, -74, 0.5, -13),
		BackgroundTransparency = 0.15, BorderSizePixel = 0,
		__theme = { BackgroundColor3 = "off" },
	}, r)
	Corner(track, 13)
	Stroke(track, "line", 1, 0.85)
	local knob = New("Frame", {
		Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(3, 3),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
	}, track)
	Corner(knob, 10)

	local obj = { Row = r }
	local state = false
	local function paint()
		TweenService:Create(track, TweenInfo.new(0.16), { BackgroundColor3 = state and Accent or Theme.off }):Play()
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
		holdId = holdId + 1
		local my = holdId
		fn()
		task.delay(0.4, function()
			while holdId == my do
				fn()
				task.wait(0.08)
			end
		end)
	end)
	local function stop() holdId = holdId + 1 end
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
			BackgroundTransparency = 0.25, AutoButtonColor = false,
			Text = text, Font = Enum.Font.GothamBold, TextSize = 18,
			__theme = { BackgroundColor3 = "rowHover", TextColor3 = "text" },
		}, holder)
		Corner(b, 17)
		Stroke(b, "line", 1, 0.85)
		b.MouseEnter:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = 0.05 }):Play() end)
		b.MouseLeave:Connect(function() TweenService:Create(b, TweenInfo.new(0.12), { BackgroundTransparency = 0.25 }):Play() end)
		return b
	end
	local minus = stepBtn("−", 0)
	local plus = stepBtn("+", 108)
	local val = New("TextLabel", {
		Size = UDim2.fromOffset(68, 34), Position = UDim2.fromOffset(37, 0), BackgroundTransparency = 1,
		Text = getText(), Font = Enum.Font.GothamMedium, TextSize = 15,
		__theme = { TextColor3 = "text" },
	}, holder)
	local obj = {}
	function obj.Refresh() val.Text = getText() end
	BindHold(minus, function() onStep(-1); obj.Refresh() end)
	BindHold(plus, function() onStep(1); obj.Refresh() end)
	return obj
end

local function ActionRow(list, title, desc, onClick, primary)
	local wrap = New("Frame", {
		Size = UDim2.new(1, 0, 0, 68),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = (listOrder + 100),
	}, list)
	New("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 16) }, wrap)

	local r = New("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ClipsDescendants = true,
		__theme = { BackgroundColor3 = "row" },
	}, wrap)
	Corner(r, 16)
	Stroke(r, "line", 1, 0.88)

	New("TextLabel", {
		Name = "Title", Size = UDim2.new(1, -36, 0, 20), Position = UDim2.fromOffset(18, 13),
		BackgroundTransparency = 1, Text = title, Font = Enum.Font.GothamMedium,
		TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		__theme = { TextColor3 = "text" },
	}, r)
	local descLbl = New("TextLabel", {
		Name = "Desc", Size = UDim2.new(1, -36, 0, 18), Position = UDim2.fromOffset(18, 36),
		BackgroundTransparency = 1, Text = desc, Font = Enum.Font.Gotham,
		TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		__theme = { TextColor3 = "mute" },
	}, r)

	if primary then
		r.BackgroundTransparency = 0.12
		descLbl.TextColor3 = Color3.fromRGB(232, 236, 255)
		OnAccent(function(c) r.BackgroundColor3 = c end)
		r.MouseEnter:Connect(function() TweenService:Create(r, TweenInfo.new(0.12), { BackgroundTransparency = 0.02 }):Play() end)
		r.MouseLeave:Connect(function() TweenService:Create(r, TweenInfo.new(0.12), { BackgroundTransparency = 0.12 }):Play() end)
	else
		Hover(r, "row")
	end
	r.MouseButton1Click:Connect(onClick)
	return wrap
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
		info.Button.BackgroundColor3 = Theme.rowHover
		info.Button.Font = on and Enum.Font.GothamBold or Enum.Font.GothamMedium
	end
	Content.CanvasPosition = Vector2.zero
end

local function AddGroup(name)
	navOrder = navOrder + 1
	local header = New("TextLabel", {
		Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = name,
		Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = navOrder,
		__theme = { TextColor3 = "mute" },
	}, NavScroll)
	New("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingTop = UDim.new(0, 8) }, header)
	local g = { header = header, items = {} }
	table.insert(NavGroups, g)
	return g
end

local function AddNav(group, id, icon, name, keywords)
	navOrder = navOrder + 1
	local b = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1,
		AutoButtonColor = false, Text = icon .. "   " .. name,
		Font = Enum.Font.GothamMedium, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = navOrder,
		__theme = { BackgroundColor3 = "rowHover", TextColor3 = "text" },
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
local gShooter = AddGroup("Shooters")
local gWorld = AddGroup("World")
local gHub = AddGroup("Hub")
AddNav(gPlayer, "move", "⚡", "Movement", "speed jump sprint noclip walk run")
AddNav(gPlayer, "fly", "🕊️", "Flight", "fly flight air")
AddNav(gPlayer, "safe", "🛡️", "Survival", "god mode health heal")
AddNav(gShooter, "shoot", "🎯", "Shooters", "aimbot aim assist fov circle esp names outline hit chance shooter")
AddNav(gWorld, "world", "🌌", "Travel", "warp teleport polo world return private solo server hop")
AddNav(gHub, "look", "🎨", "Appearance", "design theme look glass galaxy aurora sunset neon rainbow")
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
-- SHOOTERS: FOV CIRCLE, AVATAR/NAME TAGS, OUTLINE, AIM ASSIST
-- Everything here runs on the client only (camera + GUI), so it never
-- fires server remotes.
---------------------------------------------------------------------
local FovCircle = New("Frame", {
	Name = "POLO_FOV",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(fovSize, fovSize),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 60,
}, Gui)
Corner(FovCircle, 999)
Stroke(FovCircle, Color3.new(1, 1, 1), 1.6, 0.15)
local FovFill = New("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.97,
	BorderSizePixel = 0,
	ZIndex = 59,
}, FovCircle)
Corner(FovFill, 999)
OnAccent(function(c) FovFill.BackgroundColor3 = c end)

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local function IsEnemy(plr)
	if plr == Player then return false end
	local mt, ot = Player.Team, plr.Team
	if mt and ot and mt ~= ot then return false end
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

-- closest player to the crosshair that is inside the circle + visible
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

local function ClearEsp()
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		if char then
			local tag = char:FindFirstChild("POLO_TAG")
			if tag then tag:Destroy() end
			local hl = char:FindFirstChild("POLO_HL")
			if hl then hl:Destroy() end
		end
	end
end

local function BuildTag(plr, head)
	local bb = New("BillboardGui", {
		Name = "POLO_TAG",
		Size = UDim2.fromOffset(132, 58),
		StudsOffset = Vector3.new(0, 2.4, 0),
		AlwaysOnTop = true,
		MaxDistance = 220,
		LightInfluence = 0,
		ResetOnSpawn = false,
	}, head)

	local pill = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		__theme = { BackgroundColor3 = "bg" },
	}, bb)
	Corner(pill, 12)
	Stroke(pill, "line", 1, 0.75)

	local img = New("ImageLabel", {
		Size = UDim2.fromOffset(42, 42),
		Position = UDim2.fromOffset(7, 8),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Image = "",
		BackgroundColor3 = Color3.new(1, 1, 1),
	}, pill)
	Corner(img, 10)
	New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0.95),
	}) }, img)

	New("TextLabel", {
		Size = UDim2.new(1, -62, 0, 17),
		Position = UDim2.fromOffset(56, 9),
		BackgroundTransparency = 1,
		Text = plr.DisplayName ~= "" and plr.DisplayName or plr.Name,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		__theme = { TextColor3 = "text" },
	}, pill)

	New("TextLabel", {
		Size = UDim2.new(1, -62, 0, 14),
		Position = UDim2.fromOffset(56, 28),
		BackgroundTransparency = 1,
		Text = "@" .. plr.Name,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		__theme = { TextColor3 = "mute" },
	}, pill)

	New("Frame", {
		Size = UDim2.new(1, -14, 0, 3),
		Position = UDim2.new(0, 7, 1, -7),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		__theme = { BackgroundColor3 = "accent" },
	}, pill)

	task.spawn(function()
		local ok, content = pcall(function()
			return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
		end)
		if ok and type(content) == "string" and img.Parent then
			img.Image = content
		end
	end)
end

local function EnsureEsp(plr)
	if plr == Player then return end
	local char = plr.Character
	if not char then return end
	local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	if not head then return end

	local wantTag = aimOn and showNames
	local tag = head:FindFirstChild("POLO_TAG")
	if wantTag and not tag then
		BuildTag(plr, head)
	elseif not wantTag and tag then
		tag:Destroy()
	end

	local hl = char:FindFirstChild("POLO_HL")
	if aimOn and not hl then
		New("Highlight", {
			Name = "POLO_HL",
			FillTransparency = 1,
			OutlineColor = Color3.new(1, 1, 1),
			OutlineTransparency = 0.15,
			Enabled = false,
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
		}, char)
	elseif not aimOn and hl then
		hl:Destroy()
	end
end

-- tag / outline sync (cheap, runs a few times per second)
local espClock = 0
Track(RunService.Heartbeat:Connect(function(dt)
	if not aimOn then
		if espActive then
			ClearEsp()
			espActive = false
		end
		return
	end
	espClock = espClock + dt
	if espClock < 0.4 then return end
	espClock = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		EnsureEsp(plr)
	end
	espActive = true
end))

-- the aim assist itself: camera-only lerp towards a target in the circle
Track(RunService.RenderStepped:Connect(function(dt)
	if not aimOn then return end
	local cam = workspace.CurrentCamera
	if not cam or typing() then return end

	local target = FindTarget()

	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		local hl = char and char:FindFirstChild("POLO_HL")
		if hl then
			hl.Enabled = boxOutline and plr == target
		end
	end

	if not target then
		lockOn = false
		return
	end

	local now = os.clock()
	if not lockOn or now >= lockUntil then
		lockOn = (math.random(100) <= hitChance)
		lockUntil = now + 0.35
	end
	if not lockOn then return end

	local head = GetHead(target)
	if not head then return end

	local desired = CFrame.lookAt(cam.CFrame.Position, head.Position)
	cam.CFrame = cam.CFrame:Lerp(desired, math.clamp(dt * 14, 0, 1))
end))

local function SetAimbot(v)
	aimOn = v and true or false
	FovCircle.Visible = aimOn
	if not aimOn then
		lockOn = false
		if espActive then
			ClearEsp()
			espActive = false
		end
	end
end

local function SetFov(px)
	fovSize = math.clamp(math.floor(px), 80, 700)
	FovCircle.Size = UDim2.fromOffset(fovSize, fovSize)
end

local function SetShowNames(v)
	showNames = v and true or false
end

local function SetBox(v)
	boxOutline = v and true or false
end

local function SetHit(v)
	hitChance = math.clamp(math.floor(v), 5, 100)
end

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
local resetBtn = ActionRow(pMove, "Reset defaults", "Speed 16, jump 50, everything off.", ResetDefaults, true)
resetBtn.LayoutOrder = 99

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

-- SHOOTERS PAGE (English only)
local pShoot = CreatePage("shoot")
local lShoot = CreateList(pShoot)
ui.aim = ToggleRow(lShoot, "Aimbot", "Locks onto players inside the circle. Camera only - no server calls.", function(v)
	SetAimbot(v)
	ui.aim.Set(v)
	if lShootSub then lShootSub.Visible = v end
end)

lShootSub = CreateList(pShoot)
lShootSub.Visible = false
ui.fov = StepperRow(lShootSub, "Circle size", "Diameter of the aim circle on screen.",
	function() return fovSize .. " px" end,
	function(d) SetFov(fovSize + d * 20) end)
ui.names = ToggleRow(lShootSub, "Show names", "Avatar + name tag above every player.", function(v)
	SetShowNames(v)
	ui.names.Set(v)
end)
ui.box = ToggleRow(lShootSub, "Target outline", "Outlines the player you are locked onto.", function(v)
	SetBox(v)
	ui.box.Set(v)
end)
ui.hitchance = StepperRow(lShootSub, "Hit chance", "Percent chance to lock onto the target.",
	function() return hitChance .. "%" end,
	function(d) SetHit(hitChance + d * 5) end)

local pWorld = CreatePage("world")
local lWorld = CreateList(pWorld)
ActionRow(lWorld, "Warp to BY POLO World", "Tunnel into the sky arena. Your spot is saved.", WarpToPolo, true)
ActionRow(lWorld, "Return to previous spot", "Warp back to where you left.", ReturnBack, false)

local lServer = CreateList(pWorld)
ui.privateMode = ToggleRow(lServer, "Private mode", "Takes you to a solo public server and auto-reloads.", function(v)
	SetPrivateMode(v)
end)
ui.allowOthers = ToggleRow(lServer, "Allow others", "When on, stops auto-hopping when other players join.", function(v)
	SetAllowOthers(v)
end)
ActionRow(lServer, "Hop to solo server", "Find the lowest-population public server & auto-reload.", function()
	HopToSoloServer()
	task.delay(0.6, UpdatePrivateDesc)
end, false)

-- APPEARANCE: switch DESIGNS instead of picking colors
local pLook = CreatePage("look")
local lLook = CreateList(pLook)
local designRow = CreateRow(lLook, "Design", "Current: Midnight Glass. Tap a swatch to switch (5 designs).", false, 240)
ui.designRow = designRow
local swHolder = New("Frame", {
	Size = UDim2.fromOffset(182, 32), Position = UDim2.new(1, -206, 0.5, -16), BackgroundTransparency = 1,
}, designRow)
New("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10),
	VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Right,
}, swHolder)

designBtns = {}
for i, th in ipairs(Themes) do
	local b = New("TextButton", {
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = th.bg,
		BackgroundTransparency = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = i,
	}, swHolder)
	Corner(b, 13)
	New("Frame", {
		Size = UDim2.fromOffset(12, 12),
		Position = UDim2.fromOffset(7, 7),
		BackgroundColor3 = th.accent,
		BorderSizePixel = 0,
	}, b)
	local st = Stroke(b, Color3.new(1, 1, 1), 2, (i == themeIdx) and 0 or 1)
	designBtns[i] = st
	b.MouseButton1Click:Connect(function()
		ApplyTheme(i)
	end)
end

ui.rainbow = ToggleRow(lLook, "Rainbow border", "Animated rainbow outline around the hub.", function(v)
	rainbowOn = v
	RainbowBack.Visible = v
	RainbowBackGrad.Enabled = v
	MiniGradient.Enabled = v
	PaintBorder()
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
	SetAimbot(false)
	privateMode = false
	envStore.POLO_PRIVATE_ON = false
	if privateConn then privateConn:Disconnect(); privateConn = nil end
	if hopConn then hopConn:Disconnect(); hopConn = nil end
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

ActionRow(lSet, "Minimize hub", "Hide window to the floating button.", MinimizeHub, false)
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

---------------------------------------------------------------------
-- DESIGN SWITCHER
---------------------------------------------------------------------
ApplyTheme = function(i)
	if type(i) ~= "number" or i < 1 or i > #Themes then return end
	themeIdx = i
	Theme = Themes[i]

	for _, b in ipairs(themeBindings) do
		pcall(function() b.obj[b.prop] = Theme[b.key] end)
	end

	if PaintBorder then PaintBorder() end
	SetAccent(Theme.accent)
	if BuildDeco then BuildDeco(Theme.deco) end

	if designBtns then
		for j, st in ipairs(designBtns) do
			st.Transparency = (j == themeIdx) and 0 or 1
		end
	end
	if ui.designRow then
		ui.designRow.Desc.Text = "Current: " .. Theme.name .. ". Tap a swatch to switch (5 designs)."
	end
end

---------------------------------------------------------------------
-- INIT
---------------------------------------------------------------------
BuildDeco(Theme.deco)

ui.rainbow.Set(true)
PaintBorder()

if privateMode then
	SetPrivateMode(true)
else
	UpdatePrivateDesc()
end

SyncGodUI()
ApplyTheme(themeIdx)
Switch("move")
print("By Ori889911 And Polo HUB V5.0 LOADED!")
