
--[[
    BY POLO HUB V3.1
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

local Accent = Color3.fromRGB(145,75,255)

local Gui = Instance.new("ScreenGui")
Gui.Name = "BY_POLO_HUB"
Gui.ResetOnSpawn = false
Gui.Parent = PlayerGui

-- MAIN WINDOW

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(580,390)
Main.Position = UDim2.new(0.5,-290,0.5,-195)
Main.BackgroundColor3 = Color3.fromRGB(14,14,23)
Main.BorderSizePixel = 0
Main.Parent = Gui

Instance.new("UICorner",Main).CornerRadius = UDim.new(0,16)

local Stroke = Instance.new("UIStroke",Main)
Stroke.Color = Accent
Stroke.Thickness = 2

-- HEADER

local Top = Instance.new("Frame")
Top.Size = UDim2.new(1,0,0,68)
Top.BackgroundColor3 = Color3.fromRGB(24,22,38)
Top.BorderSizePixel = 0
Top.Parent = Main

Instance.new("UICorner",Top).CornerRadius = UDim.new(0,16)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,-100,0,38)
Title.Position = UDim2.fromOffset(20,5)
Title.BackgroundTransparency = 1
Title.Text = "BY POLO"
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 26
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Top

local Sub = Instance.new("TextLabel")
Sub.Size = UDim2.fromOffset(250,20)
Sub.Position = UDim2.fromOffset(22,43)
Sub.BackgroundTransparency = 1
Sub.Text = "PREMIUM HUB  •  VERSION 3.1"
Sub.TextColor3 = Accent
Sub.Font = Enum.Font.GothamBold
Sub.TextSize = 10
Sub.TextXAlignment = Enum.TextXAlignment.Left
Sub.Parent = Top

-- SMALL TOP BUTTON

local Mini = Instance.new("TextButton")
Mini.Name = "BYPOLO_MINI"
Mini.Size = UDim2.fromOffset(130,38)
Mini.Position = UDim2.new(0.5,-65,0,12)
Mini.BackgroundColor3 = Color3.fromRGB(75,40,130)
Mini.Text = "✦ BY POLO"
Mini.TextColor3 = Color3.new(1,1,1)
Mini.Font = Enum.Font.GothamBlack
Mini.TextSize = 14
Mini.Visible = false
Mini.Parent = Gui

Instance.new("UICorner",Mini).CornerRadius = UDim.new(0,12)

local MiniStroke = Instance.new("UIStroke",Mini)
MiniStroke.Color = Accent
MiniStroke.Thickness = 1.5

-- BUTTON FUNCTION

local function Button(parent,text,pos,size)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = Color3.fromRGB(38,32,55)
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.AutoButtonColor = false
    b.Parent = parent

    Instance.new("UICorner",b).CornerRadius = UDim.new(0,10)

    b.MouseEnter:Connect(function()
        TweenService:Create(b,TweenInfo.new(.2),{
            BackgroundColor3 = Accent
        }):Play()
    end)

    b.MouseLeave:Connect(function()
        TweenService:Create(b,TweenInfo.new(.2),{
            BackgroundColor3 = Color3.fromRGB(38,32,55)
        }):Play()
    end)

    return b
end

local function Label(parent,text,pos,size)
    local l = Instance.new("TextLabel")
    l.Size = size
    l.Position = pos
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(235,235,245)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 14
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

-- SIDEBAR

local Side = Instance.new("Frame")
Side.Size = UDim2.new(0,145,1,-82)
Side.Position = UDim2.fromOffset(10,74)
Side.BackgroundColor3 = Color3.fromRGB(21,21,33)
Side.BorderSizePixel = 0
Side.Parent = Main

Instance.new("UICorner",Side).CornerRadius = UDim.new(0,12)

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1,-175,1,-85)
Content.Position = UDim2.fromOffset(165,75)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Pages = {}

local function CreatePage(name)
    local p = Instance.new("Frame")
    p.Name = name
    p.Size = UDim2.fromScale(1,1)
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
    for n,p in pairs(Pages) do
        p.Visible = n == name
    end
end

local function Tab(name,y)
    local b = Button(
        Side,
        name,
        UDim2.fromOffset(8,y),
        UDim2.new(1,-16,0,42)
    )

    b.MouseButton1Click:Connect(function()
        Switch(name)
    end)
end

Tab("PLAYER",15)
Tab("FLY",67)
Tab("VISUALS",119)
Tab("SETTINGS",171)

-- PLAYER PAGE

Label(PlayerPage,"PLAYER CONTROL",UDim2.fromOffset(10,5),
    UDim2.fromOffset(300,30))

local WalkSpeed = 16
local JumpPower = 50

local function GetHumanoid()
    local c = Player.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local SpeedText = Label(PlayerPage,"WALK SPEED: 16",
    UDim2.fromOffset(10,50),UDim2.fromOffset(300,30))

local SpeedMinus = Button(PlayerPage,"- SPEED",
    UDim2.fromOffset(10,90),UDim2.fromOffset(145,42))

local SpeedPlus = Button(PlayerPage,"+ SPEED",
    UDim2.fromOffset(165,90),UDim2.fromOffset(145,42))

local JumpText = Label(PlayerPage,"JUMP POWER: 50",
    UDim2.fromOffset(10,155),UDim2.fromOffset(300,30))

local JumpMinus = Button(PlayerPage,"- JUMP",
    UDim2.fromOffset(10,195),UDim2.fromOffset(145,42))

local JumpPlus = Button(PlayerPage,"+ JUMP",
    UDim2.fromOffset(165,195),UDim2.fromOffset(145,42))

local Reset = Button(PlayerPage,"RESET DEFAULTS",
    UDim2.fromOffset(10,260),UDim2.fromOffset(300,42))

SpeedMinus.MouseButton1Click:Connect(function()
    WalkSpeed = math.max(0,WalkSpeed-5)
    SpeedText.Text = "WALK SPEED: "..WalkSpeed
    local h = GetHumanoid()
    if h then h.WalkSpeed = WalkSpeed end
end)

SpeedPlus.MouseButton1Click:Connect(function()
    WalkSpeed = math.min(100,WalkSpeed+5)
    SpeedText.Text = "WALK SPEED: "..WalkSpeed
    local h = GetHumanoid()
    if h then h.WalkSpeed = WalkSpeed end
end)

JumpMinus.MouseButton1Click:Connect(function()
    JumpPower = math.max(0,JumpPower-10)
    JumpText.Text = "JUMP POWER: "..JumpPower
    local h = GetHumanoid()
    if h then
        h.UseJumpPower = true
        h.JumpPower = JumpPower
    end
end)

JumpPlus.MouseButton1Click:Connect(function()
    JumpPower = math.min(200,JumpPower+10)
    JumpText.Text = "JUMP POWER: "..JumpPower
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
end)

-- FLIGHT PAGE

Label(FlyPage,"FLIGHT CONTROL",
    UDim2.fromOffset(10,5),UDim2.fromOffset(300,30))

local Status = Label(FlyPage,"STATUS: FLIGHT OFF",
    UDim2.fromOffset(10,45),UDim2.fromOffset(320,30))

local FlyButton = Button(FlyPage,"FLY: OFF",
    UDim2.fromOffset(10,85),UDim2.fromOffset(300,48))

local SpeedValue = Label(FlyPage,"FLY SPEED: 65",
    UDim2.fromOffset(10,150),UDim2.fromOffset(300,30))

local FlyMinus = Button(FlyPage,"- SPEED",
    UDim2.fromOffset(10,190),UDim2.fromOffset(145,42))

local FlyPlus = Button(FlyPage,"+ SPEED",
    UDim2.fromOffset(165,190),UDim2.fromOffset(145,42))

Label(FlyPage,"WASD: MOVE  |  SPACE: UP",
    UDim2.fromOffset(10,250),UDim2.fromOffset(320,25))

Label(FlyPage,"CTRL: DOWN  |  CAMERA: DIRECTION",
    UDim2.fromOffset(10,275),UDim2.fromOffset(350,25))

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

        local flat = Vector3.new(look.X,0,look.Z)
        if flat.Magnitude > 0.01 then
            orientation.CFrame = CFrame.lookAt(
                Vector3.zero,flat.Unit
            )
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
    flySpeed = math.max(10,flySpeed-10)
    SpeedValue.Text = "FLY SPEED: "..flySpeed
end)

FlyPlus.MouseButton1Click:Connect(function()
    flySpeed = math.min(200,flySpeed+10)
    SpeedValue.Text = "FLY SPEED: "..flySpeed
end)

-- KEYBOARD

UIS.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == Enum.KeyCode.W then keys.W = true end
        if input.KeyCode == Enum.KeyCode.S then keys.S = true end
        if input.KeyCode == Enum.KeyCode.A then keys.A = true end
        if input.KeyCode == Enum.KeyCode.D then keys.D = true end
        if input.KeyCode == Enum.KeyCode.Space then keys.Space = true end
        if input.KeyCode == Enum.KeyCode.LeftControl then
            keys.LeftControl = true
        end
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then keys.W = false end
    if input.KeyCode == Enum.KeyCode.S then keys.S = false end
    if input.KeyCode == Enum.KeyCode.A then keys.A = false end
    if input.KeyCode == Enum.KeyCode.D then keys.D = false end
    if input.KeyCode == Enum.KeyCode.Space then keys.Space = false end
    if input.KeyCode == Enum.KeyCode.LeftControl then
        keys.LeftControl = false
    end
end)

-- VISUAL THEMES

Label(VisualPage,"CUSTOMIZE YOUR HUB",
    UDim2.fromOffset(10,5),UDim2.fromOffset(300,30))

local Themes = {
    Color3.fromRGB(145,75,255),
    Color3.fromRGB(0,170,255),
    Color3.fromRGB(255,70,130),
    Color3.fromRGB(0,210,150),
    Color3.fromRGB(255,160,50)
}

local ThemeIndex = 1

local ThemeButton = Button(VisualPage,"CHANGE THEME",
    UDim2.fromOffset(10,55),UDim2.fromOffset(230,45))

ThemeButton.MouseButton1Click:Connect(function()
    ThemeIndex = ThemeIndex % #Themes + 1
    Accent = Themes[ThemeIndex]

    Stroke.Color = Accent
    MiniStroke.Color = Accent
    Sub.TextColor3 = Accent
    Mini.BackgroundColor3 = Accent
end)

-- SETTINGS

Label(SettingsPage,"HUB SETTINGS",
    UDim2.fromOffset(10,5),UDim2.fromOffset(300,30))

local Minimize = Button(SettingsPage,"MINIMIZE HUB",
    UDim2.fromOffset(10,55),UDim2.fromOffset(230,45))

local Exit = Button(SettingsPage,"EXIT HUB",
    UDim2.fromOffset(10,115),UDim2.fromOffset(230,45))

Label(SettingsPage,"BY POLO  •  V3.1",
    UDim2.fromOffset(10,190),UDim2.fromOffset(300,30))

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

Mini.MouseButton1Click:Connect(RestoreHub)

-- CLOSE BUTTON = MINIMIZE

local CloseTop = Button(
    Top,"X",
    UDim2.new(1,-48,0,12),
    UDim2.fromOffset(35,35)
)

CloseTop.MouseButton1Click:Connect(MinimizeHub)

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

Main.Size = UDim2.fromOffset(0,0)

TweenService:Create(
    Main,
    TweenInfo.new(0.55,Enum.EasingStyle.Back,Enum.EasingDirection.Out),
    {Size = UDim2.fromOffset(580,390)}
):Play()

Switch("PLAYER")

print("BY POLO HUB V3.1 LOADED!")
