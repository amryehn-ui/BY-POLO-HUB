
-- BY POLO HUB | V1.0

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "BY_POLO_HUB"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(500, 320)
main.Position = UDim2.new(0.5, -250, 0.5, -160)
main.BackgroundColor3 = Color3.fromRGB(15, 16, 25)
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(130, 75, 255)
stroke.Thickness = 2

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 65)
title.BackgroundTransparency = 1
title.Text = "BY POLO HUB"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBlack
title.TextSize = 26
title.Parent = main

local function button(name, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 210, 0, 42)
    b.Position = UDim2.fromOffset(145, y)
    b.BackgroundColor3 = Color3.fromRGB(55, 40, 95)
    b.Text = name
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.Parent = main
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)
    b.MouseButton1Click:Connect(callback)
    return b
end

local speed = 16
local jump = 50

local function humanoid()
    local character = player.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

button("SPEED +", 85, function()
    speed = math.min(speed + 5, 100)
    local h = humanoid()
    if h then h.WalkSpeed = speed end
end)

button("JUMP +", 140, function()
    jump = math.min(jump + 10, 200)
    local h = humanoid()
    if h then
        h.UseJumpPower = true
        h.JumpPower = jump
    end
end)

button("CLOSE HUB", 195, function()
    gui:Destroy()
end)

print("BY POLO HUB LOADED!")
