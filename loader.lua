
-- BY POLO HUB V2.0
-- Created by POLO

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("BY_POLO_HUB")
if old then old:Destroy() end

local Speed = 16
local Jump = 50
local DefaultSpeed = 16
local DefaultJump = 50

local Colors = {
    Color3.fromRGB(135, 75, 255),
    Color3.fromRGB(0, 170, 255),
    Color3.fromRGB(255, 75, 130),
    Color3.fromRGB(0, 210, 150),
    Color3.fromRGB(255, 160, 50)
}
local ColorIndex = 1
local Accent = Colors[ColorIndex]

local function GetHumanoid()
    local char = Player.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function ApplyStats()
    local h = GetHumanoid()
    if h then
        h.WalkSpeed = Speed
        h.UseJumpPower = true
        h.JumpPower = Jump
    end
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "BY_POLO_HUB"
Gui.ResetOnSpawn = false
Gui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(580, 390)
Main.Position = UDim2.new(0.5, -290, 0.5, -195)
Main.BackgroundColor3 = Color3.fromRGB(13, 14, 22)
Main.BorderSizePixel = 0
Main.Parent = Gui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 15)

local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = Accent
MainStroke.Thickness = 1.7

local Top = Instance.new("Frame")
Top.Size = UDim2.new(1, 0, 0, 65)
Top.BackgroundColor3 = Color3.fromRGB(22, 22, 34)
Top.BorderSizePixel = 0
Top.Parent = Main

Instance.new("UICorner", Top).CornerRadius = UDim.new(0, 15)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 0, 35)
Title.Position = UDim2.fromOffset(20, 5)
Title.BackgroundTransparency = 1
Title.Text = "BY POLO"
Title.TextColor3 = Color3.new(1,1,1)
Title.TextSize = 24
Title.Font = Enum.Font.GothamBlack
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Top

local Sub = Instance.new("TextLabel")
Sub.Size = UDim2.fromOffset(200, 20)
Sub.Position = UDim2.fromOffset(22, 38)
Sub.BackgroundTransparency = 1
Sub.Text = "PREMIUM HUB  |  V2.0"
Sub.TextColor3 = Accent
Sub.TextSize = 10
Sub.Font = Enum.Font.GothamBold
Sub.TextXAlignment = Enum.TextXAlignment.Left
Sub.Parent = Top

local function Corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function MakeButton(parent, name, pos, size)
    local b = Instance.new("TextButton")
    b.Size = size or UDim2.fromOffset(180, 42)
    b.Position = pos
    b.BackgroundColor3 = Color3.fromRGB(32, 30, 48)
    b.Text = name
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.AutoButtonColor = false
    b.Parent = parent
    Corner(b, 9)

    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.15), {
            BackgroundColor3 = Accent
        }):Play()
    end)

    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(32, 30, 48)
        }):Play()
    end)

    return b
end

local function MakeLabel(parent, name, pos)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.fromOffset(360, 30)
    l.Position = pos
    l.BackgroundTransparency = 1
    l.Text = name
    l.TextColor3 = Color3.fromRGB(235,235,245)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 15
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

-- SIDEBAR

local Side = Instance.new("Frame")
Side.Size = UDim2.new(0, 145, 1, -80)
Side.Position = UDim2.fromOffset(10, 72)
Side.BackgroundColor3 = Color3.fromRGB(20, 21, 32)
Side.BorderSizePixel = 0
Side.Parent = Main
Corner(Side, 10)

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -175, 1, -85)
Content.Position = UDim2.fromOffset(165, 75)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Pages = {}

local function NewPage(name)
    local p = Instance.new("Frame")
    p.Name = name
    p.Size = UDim2.fromScale(1,1)
    p.BackgroundTransparency = 1
    p.Visible = false
    p.Parent = Content
    Pages[name] = p
    return p
end

local PlayerPage = NewPage("Player")
local VisualPage = NewPage("Visuals")
local SettingsPage = NewPage("Settings")

local function SwitchPage(name)
    for n, p in pairs(Pages) do
        p.Visible = n == name
    end
end

local function MakeTab(name, y)
    local b = MakeButton(
        Side,
        name,
        UDim2.fromOffset(8,y),
        UDim2.new(1,-16,0,42)
    )
    b.MouseButton1Click:Connect(function()
        SwitchPage(name)
    end)
end

MakeTab("PLAYER", 15)
MakeTab("VISUALS", 67)
MakeTab("SETTINGS", 119)

-- PLAYER PAGE

MakeLabel(PlayerPage, "PLAYER CONTROL", UDim2.fromOffset(10,5))

local SpeedLabel = MakeLabel(
    PlayerPage, "WalkSpeed: 16", UDim2.fromOffset(10,48)
)

local SpeedMinus = MakeButton(
    PlayerPage, "- SPEED",
    UDim2.fromOffset(10,85), UDim2.fromOffset(165,42)
)

local SpeedPlus = MakeButton(
    PlayerPage, "+ SPEED",
    UDim2.fromOffset(190,85), UDim2.fromOffset(165,42)
)

local JumpLabel = MakeLabel(
    PlayerPage, "JumpPower: 50", UDim2.fromOffset(10,145)
)

local JumpMinus = MakeButton(
    PlayerPage, "- JUMP",
    UDim2.fromOffset(10,182), UDim2.fromOffset(165,42)
)

local JumpPlus = MakeButton(
    PlayerPage, "+ JUMP",
    UDim2.fromOffset(190,182), UDim2.fromOffset(165,42)
)

local ResetStats = MakeButton(
    PlayerPage, "RESET DEFAULTS",
    UDim2.fromOffset(10,245), UDim2.fromOffset(345,42)
)

SpeedMinus.MouseButton1Click:Connect(function()
    Speed = math.max(0, Speed - 5)
    SpeedLabel.Text = "WalkSpeed: " .. Speed
    ApplyStats()
end)

SpeedPlus.MouseButton1Click:Connect(function()
    Speed = math.min(100, Speed + 5)
    SpeedLabel.Text = "WalkSpeed: " .. Speed
    ApplyStats()
end)

JumpMinus.MouseButton1Click:Connect(function()
    Jump = math.max(0, Jump - 10)
    JumpLabel.Text = "JumpPower: " .. Jump
    ApplyStats()
end)

JumpPlus.MouseButton1Click:Connect(function()
    Jump = math.min(200, Jump + 10)
    JumpLabel.Text = "JumpPower: " .. Jump
    ApplyStats()
end)

ResetStats.MouseButton1Click:Connect(function()
    Speed = DefaultSpeed
    Jump = DefaultJump
    SpeedLabel.Text = "WalkSpeed: " .. Speed
    JumpLabel.Text = "JumpPower: " .. Jump
    ApplyStats()
end)

-- VISUALS PAGE

MakeLabel(VisualPage, "VISUAL CUSTOMIZATION",
    UDim2.fromOffset(10,5))

local ThemeButton = MakeButton(
    VisualPage,
    "CHANGE ACCENT COLOR",
    UDim2.fromOffset(10,55),
    UDim2.fromOffset(250,45)
)

ThemeButton.MouseButton1Click:Connect(function()
    ColorIndex = ColorIndex % #Colors + 1
    Accent = Colors[ColorIndex]

    TweenService:Create(MainStroke, TweenInfo.new(0.3), {
        Color = Accent
    }):Play()

    Sub.TextColor3 = Accent
end)

local ThemeInfo = MakeLabel(
    VisualPage, "Choose your favorite theme!",
    UDim2.fromOffset(10,115)
)

-- SETTINGS PAGE

MakeLabel(SettingsPage, "HUB SETTINGS",
    UDim2.fromOffset(10,5))

local HideButton = MakeButton(
    SettingsPage, "HIDE HUB",
    UDim2.fromOffset(10,55),
    UDim2.fromOffset(250,42)
)

local CloseButton = MakeButton(
    SettingsPage, "CLOSE HUB",
    UDim2.fromOffset(10,110),
    UDim2.fromOffset(250,42)
)

local Version = MakeLabel(
    SettingsPage, "BY POLO HUB | VERSION 2.0",
    UDim2.fromOffset(10,175)
)

-- HIDE / SHOW

local ShowButton = Instance.new("TextButton")
ShowButton.Size = UDim2.fromOffset(110,42)
ShowButton.Position = UDim2.new(0,20,0.5,0)
ShowButton.BackgroundColor3 = Accent
ShowButton.Text = "BY POLO"
ShowButton.TextColor3 = Color3.new(1,1,1)
ShowButton.Font = Enum.Font.GothamBlack
ShowButton.TextSize = 14
ShowButton.Visible = false
ShowButton.Parent = Gui
Corner(ShowButton, 10)

HideButton.MouseButton1Click:Connect(function()
    Main.Visible = false
    ShowButton.Visible = true
end)

ShowButton.MouseButton1Click:Connect(function()
    Main.Visible = true
    ShowButton.Visible = false
end)

CloseButton.MouseButton1Click:Connect(function()
    Gui:Destroy()
end)

-- RESPAWN SUPPORT

Player.CharacterAdded:Connect(function()
    task.wait(0.5)
    ApplyStats()
end)

-- DRAG WINDOW

local Dragging = false
local DragStart
local StartPosition

Top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = true
        DragStart = input.Position
        StartPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if Dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - DragStart

        Main.Position = UDim2.new(
            StartPosition.X.Scale,
            StartPosition.X.Offset + delta.X,
            StartPosition.Y.Scale,
            StartPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        Dragging = false
    end
end)

-- OPEN ANIMATION

Main.Size = UDim2.fromOffset(0,0)

TweenService:Create(
    Main,
    TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    {Size = UDim2.fromOffset(580,390)}
):Play()

SwitchPage("PLAYER")

print("BY POLO HUB V2.0 LOADED!")
