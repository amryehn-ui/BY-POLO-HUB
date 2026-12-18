
-- BY POLO HUB V3.0
-- Flight + Draggable Panel
-- Roblox Studio / LocalScript

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local flying = false
local flySpeed = 65
local keys = {}

local connection
local attachment
local velocity
local orientation
local humanoid
local root

local gui = Instance.new("ScreenGui")
gui.Name = "BY_POLO_HUB"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(440, 320)
main.Position = UDim2.new(0.5,-220,0.5,-160)
main.BackgroundColor3 = Color3.fromRGB(15,15,25)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner",main).CornerRadius = UDim.new(0,16)

local outline = Instance.new("UIStroke",main)
outline.Color = Color3.fromRGB(145,75,255)
outline.Thickness = 2

local top = Instance.new("Frame")
top.Size = UDim2.new(1,0,0,65)
top.BackgroundColor3 = Color3.fromRGB(25,22,40)
top.BorderSizePixel = 0
top.Parent = main

Instance.new("UICorner",top).CornerRadius = UDim.new(0,16)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-20,0,35)
title.Position = UDim2.fromOffset(18,5)
title.BackgroundTransparency = 1
title.Text = "BY POLO HUB"
title.TextColor3 = Color3.new(1,1,1)
title.TextSize = 24
title.Font = Enum.Font.GothamBlack
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.fromOffset(200,20)
subtitle.Position = UDim2.fromOffset(20,39)
subtitle.BackgroundTransparency = 1
subtitle.Text = "PREMIUM FLIGHT SYSTEM V3.0"
subtitle.TextColor3 = Color3.fromRGB(160,120,255)
subtitle.TextSize = 10
subtitle.Font = Enum.Font.GothamBold
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = top

local function makeButton(text,pos,size)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = Color3.fromRGB(42,32,65)
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.TextSize = 14
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = false
    b.Parent = main
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,10)

    b.MouseEnter:Connect(function()
        TweenService:Create(b,TweenInfo.new(.2),{
            BackgroundColor3 = Color3.fromRGB(115,65,220)
        }):Play()
    end)

    b.MouseLeave:Connect(function()
        TweenService:Create(b,TweenInfo.new(.2),{
            BackgroundColor3 = Color3.fromRGB(42,32,65)
        }):Play()
    end)

    return b
end

local status = Instance.new("TextLabel")
status.Size = UDim2.fromOffset(350,30)
status.Position = UDim2.fromOffset(25,85)
status.BackgroundTransparency = 1
status.Text = "STATUS: FLIGHT DISABLED"
status.TextColor3 = Color3.fromRGB(220,220,235)
status.Font = Enum.Font.GothamBold
status.TextSize = 14
status.Parent = main

local flyButton = makeButton(
    "FLY: OFF",
    UDim2.fromOffset(25,125),
    UDim2.fromOffset(180,48)
)

local speedDown = makeButton(
    "- SPEED",
    UDim2.fromOffset(25,195),
    UDim2.fromOffset(110,42)
)

local speedUp = makeButton(
    "+ SPEED",
    UDim2.fromOffset(145,195),
    UDim2.fromOffset(110,42)
)

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.fromOffset(130,35)
speedLabel.Position = UDim2.fromOffset(270,198)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "SPEED: 65"
speedLabel.TextColor3 = Color3.new(1,1,1)
speedLabel.Font = Enum.Font.GothamBold
speedLabel.TextSize = 13
speedLabel.Parent = main

local close = makeButton(
    "CLOSE",
    UDim2.fromOffset(275,125),
    UDim2.fromOffset(130,48)
)

local function stopFlight()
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

    flyButton.Text = "FLY: OFF"
    status.Text = "STATUS: FLIGHT DISABLED"
end

local function startFlight()
    local character = player.Character
    if not character then return end

    humanoid = character:FindFirstChildOfClass("Humanoid")
    root = character:FindFirstChild("HumanoidRootPart")

    if not humanoid or not root then return end

    stopFlight()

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

    flyButton.Text = "FLY: ON"
    status.Text = "STATUS: FLIGHT ENABLED"

    connection = RunService.RenderStepped:Connect(function()
        if not flying or not root or not root.Parent then
            stopFlight()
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

        local flatLook = Vector3.new(look.X,0,look.Z)
        if flatLook.Magnitude > 0.01 then
            orientation.CFrame = CFrame.lookAt(
                Vector3.zero,
                flatLook.Unit
            )
        end
    end)
end

flyButton.MouseButton1Click:Connect(function()
    if flying then
        stopFlight()
    else
        startFlight()
    end
end)

speedUp.MouseButton1Click:Connect(function()
    flySpeed = math.min(flySpeed + 10,200)
    speedLabel.Text = "SPEED: "..flySpeed
end)

speedDown.MouseButton1Click:Connect(function()
    flySpeed = math.max(flySpeed - 10,10)
    speedLabel.Text = "SPEED: "..flySpeed
end)

UIS.InputBegan:Connect(function(input,processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.W then keys.W = true end
    if input.KeyCode == Enum.KeyCode.S then keys.S = true end
    if input.KeyCode == Enum.KeyCode.A then keys.A = true end
    if input.KeyCode == Enum.KeyCode.D then keys.D = true end
    if input.KeyCode == Enum.KeyCode.Space then keys.Space = true end
    if input.KeyCode == Enum.KeyCode.LeftControl then keys.LeftControl = true end
end)

UIS.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then keys.W = false end
    if input.KeyCode == Enum.KeyCode.S then keys.S = false end
    if input.KeyCode == Enum.KeyCode.A then keys.A = false end
    if input.KeyCode == Enum.KeyCode.D then keys.D = false end
    if input.KeyCode == Enum.KeyCode.Space then keys.Space = false end
    if input.KeyCode == Enum.KeyCode.LeftControl then keys.LeftControl = false end
end)

-- DRAG PANEL

local dragging = false
local dragStart
local startPosition

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

close.MouseButton1Click:Connect(function()
    stopFlight()
    gui:Destroy()
end)

player.CharacterAdded:Connect(function()
    stopFlight()
end)

print("BY POLO HUB V3.0 READY!")
