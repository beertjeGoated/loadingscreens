-- Bubble Tap Roblox Loading Screen
-- Install this file as a LocalScript in ReplicatedFirst.
-- The screen runs for exactly 32 seconds from script start.

local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

pcall(function() ReplicatedFirst:RemoveDefaultLoadingScreen() end)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local DURATION = 32
local started = os.clock()
local done = false

local gui = Instance.new("ScreenGui")
gui.Name = "BubbleTap"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 1000000
gui.Parent = playerGui

local bg = Instance.new("Frame")
bg.Size = UDim2.fromScale(1,1)
bg.BorderSizePixel = 0
bg.BackgroundColor3 = Color3.fromRGB(20, 27, 60)
bg.Parent = gui

local function label(parent, text, size, pos, fontSize, font, color)
    local x = Instance.new("TextLabel")
    x.BackgroundTransparency = 1
    x.Size = size
    x.Position = pos
    x.Text = text
    x.TextColor3 = color or Color3.new(1,1,1)
    x.TextSize = fontSize
    x.Font = font or Enum.Font.Gotham
    x.TextWrapped = true
    x.Parent = parent
    return x
end

local title = label(bg, "BUBBLE TAP LOADING", UDim2.new(1,0,0,62), UDim2.new(0,0,0.22,0), 34, Enum.Font.GothamBlack)
local subtitle = label(bg, "Tap the bubbles while you wait!", UDim2.new(1,0,0,32), UDim2.new(0,0,0.31,0), 16, Enum.Font.Gotham, Color3.fromRGB(205,210,225))

-- Rotating status messages (display text only; not real script injection).
local statusMessages = {
    "Starting client-side LocalScript...",
    "Accessing Roblox client services...",
    "Waiting for the local PlayerGui...",
    "Removing the default Roblox loading screen...",
    "Creating the client ScreenGui...",
    "Building the loading interface...",
    "Starting the client runtime...",
    "Completing script initialization...",
}
task.spawn(function()
    local index = 1
    while not done and gui.Parent do
        subtitle.Text = statusMessages[index]
        index = (index % #statusMessages) + 1
        task.wait(2.5)
    end
end)

local track = Instance.new("Frame")
track.AnchorPoint = Vector2.new(.5,.5)
track.Position = UDim2.new(.5,0,.79,0)
track.Size = UDim2.new(.66,0,0,14)
track.BackgroundColor3 = Color3.fromRGB(48,52,68)
track.BorderSizePixel = 0
track.Parent = bg
Instance.new("UICorner", track).CornerRadius = UDim.new(1,0)

local fill = Instance.new("Frame")
fill.Size = UDim2.new(0,0,1,0)
fill.BackgroundColor3 = Color3.fromRGB(105, 195, 255)
fill.BorderSizePixel = 0
fill.Parent = track
Instance.new("UICorner", fill).CornerRadius = UDim.new(1,0)

local percent = label(bg,"0%",UDim2.new(1,0,0,28),UDim2.new(0,0,.815,0),17,Enum.Font.GothamBold)
local timer = label(bg,"32 seconds remaining",UDim2.new(1,0,0,24),UDim2.new(0,0,.865,0),14,Enum.Font.Gotham,Color3.fromRGB(190,195,210))

local effects = Instance.new("Frame")
effects.Size = UDim2.fromScale(1,1)
effects.BackgroundTransparency = 1
effects.ClipsDescendants = true
effects.Parent = bg


task.spawn(function()
    while not done and gui.Parent do
        local bubble = Instance.new("TextButton")
        bubble.AutoButtonColor = false
        bubble.Text = ""
        bubble.Size = UDim2.fromOffset(math.random(24,62),math.random(24,62))
        bubble.Position = UDim2.new(math.random(),0,-.1,0)
        bubble.BackgroundColor3 = Color3.fromRGB(110,205,255)
        bubble.BackgroundTransparency = .68
        bubble.BorderSizePixel = 0
        bubble.Parent = effects
        Instance.new("UICorner",bubble).CornerRadius = UDim.new(1,0)
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(210,245,255)
        stroke.Transparency = .25
        stroke.Thickness = 2
        stroke.Parent = bubble
        bubble.Activated:Connect(function()
            if bubble.Parent then
                bubble:Destroy()
            end
        end)
        local duration = math.random(5,9)
        TweenService:Create(bubble,TweenInfo.new(duration,Enum.EasingStyle.Linear),{
            Position = UDim2.new(bubble.Position.X.Scale + math.random(-8,8)/100,0,1.1,0)
        }):Play()
        task.delay(duration,function() if bubble.Parent then bubble:Destroy() end end)
        task.wait(.22)
    end
end)




-- Use a single clock so the duration is not extended by animation or asset waits.
local heartbeat
heartbeat = RunService.Heartbeat:Connect(function()
    if done then return end
    local elapsed = os.clock() - started
    local progress = math.clamp(elapsed / DURATION, 0, 1)
    fill.Size = UDim2.new(progress,0,1,0)
    percent.Text = tostring(math.floor(progress * 100 + .5)) .. "%"
    timer.Text = tostring(math.max(0, math.ceil(DURATION - elapsed))) .. " seconds remaining"
    if elapsed >= DURATION then
        done = true
        heartbeat:Disconnect()
        gui:Destroy()
    end
end)
