-- Snake Roblox Loading Screen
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
gui.Name = "Snake"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 1000000
gui.Parent = playerGui

local bg = Instance.new("Frame")
bg.Size = UDim2.fromScale(1,1)
bg.BorderSizePixel = 0
bg.BackgroundColor3 = Color3.fromRGB(13, 24, 25)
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

local title = label(bg, "SNAKE", UDim2.new(1,0,0,62), UDim2.new(0,0,0.22,0), 34, Enum.Font.GothamBlack)
local subtitle = label(bg, "Play Snake while your game loads!", UDim2.new(1,0,0,32), UDim2.new(0,0,0.31,0), 16, Enum.Font.Gotham, Color3.fromRGB(205,210,225))

-- Rotating status messages (display text only; not real script injection).
local statusMessages = {
    "Starting client-side LocalScript...",
    "Accessing Roblox client services...",
    "Waiting for the local PlayerGui...",
    "Removing the default Roblox loading screen...",
    "Creating the client ScreenGui...",
    "Building the loading interface...",
    "Registering client input listeners...",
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
fill.BackgroundColor3 = Color3.fromRGB(95, 220, 145)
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


local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(.5,.5)
panel.Position = UDim2.new(.5,0,.55,0)
panel.Size = UDim2.new(.72,0,0,210)
panel.BackgroundColor3 = Color3.fromRGB(24,30,43)
panel.BorderSizePixel = 0
panel.Parent = effects
Instance.new("UICorner",panel).CornerRadius = UDim.new(0,14)
local hint = label(panel,"SNAKE  •  WASD / ARROWS  •  SWIPE ON MOBILE",UDim2.new(1,0,0,25),UDim2.new(0,0,0,7),12,Enum.Font.GothamBold,Color3.fromRGB(190,210,235))
local board = Instance.new("Frame")
board.AnchorPoint = Vector2.new(.5,.5)
board.Position = UDim2.new(.5,0,.58,0)
board.Size = UDim2.new(0,180,0,150)
board.BackgroundColor3 = Color3.fromRGB(12,18,26)
board.BorderSizePixel = 0
board.Parent = panel
Instance.new("UICorner",board).CornerRadius = UDim.new(0,7)

local CELL, COLS, ROWS = 15, 12, 10
local snakeBody = {{X=5,Y=5},{X=4,Y=5},{X=3,Y=5}}
local direction = {X=1,Y=0}
local nextDirection = {X=1,Y=0}
local food = {X=9,Y=5}
local score = 0
local scoreLabel = label(panel,"Score: 0",UDim2.new(1,0,0,22),UDim2.new(0,0,1,-25),13,Enum.Font.GothamBold)
local lastSwipe

local function drawCell(x,y,color)
    local c = Instance.new("Frame")
    c.Size = UDim2.fromOffset(CELL-1,CELL-1)
    c.Position = UDim2.fromOffset((x-1)*CELL,(y-1)*CELL)
    c.BackgroundColor3 = color
    c.BorderSizePixel = 0
    c.Parent = board
    return c
end

local function render()
    for _,v in ipairs(board:GetChildren()) do
        if v:IsA("Frame") then v:Destroy() end
    end
    drawCell(food.X,food.Y,Color3.fromRGB(255,95,100))
    for i,part in ipairs(snakeBody) do
        drawCell(part.X,part.Y,i==1 and Color3.fromRGB(120,240,150) or Color3.fromRGB(55,180,110))
    end
end
render()

local function setDirection(x,y)
    if x ~= -direction.X or y ~= -direction.Y then
        nextDirection = {X=x,Y=y}
    end
end

UserInputService.InputBegan:Connect(function(input,processed)
    if processed or done then return end
    local k = input.KeyCode
    if k == Enum.KeyCode.Up or k == Enum.KeyCode.W then setDirection(0,-1)
    elseif k == Enum.KeyCode.Down or k == Enum.KeyCode.S then setDirection(0,1)
    elseif k == Enum.KeyCode.Left or k == Enum.KeyCode.A then setDirection(-1,0)
    elseif k == Enum.KeyCode.Right or k == Enum.KeyCode.D then setDirection(1,0) end
end)

UserInputService.TouchStarted:Connect(function(touch,processed)
    if processed then return end
    lastSwipe = touch.Position
end)
UserInputService.TouchEnded:Connect(function(touch,processed)
    if not lastSwipe or done then return end
    local delta = touch.Position - lastSwipe
    lastSwipe = nil
    if math.abs(delta.X) > math.abs(delta.Y) then
        if math.abs(delta.X) > 20 then setDirection(delta.X > 0 and 1 or -1,0) end
    else
        if math.abs(delta.Y) > 20 then setDirection(0,delta.Y > 0 and 1 or -1) end
    end
end)

local function placeFood()
    for _=1,100 do
        local candidate = {X=math.random(1,COLS),Y=math.random(1,ROWS)}
        local occupied = false
        for _,p in ipairs(snakeBody) do
            if p.X==candidate.X and p.Y==candidate.Y then occupied=true break end
        end
        if not occupied then food=candidate return end
    end
end

task.spawn(function()
    while not done and gui.Parent do
        task.wait(.18)
        direction = nextDirection
        local head = {X=snakeBody[1].X+direction.X,Y=snakeBody[1].Y+direction.Y}
        if head.X<1 or head.X>COLS or head.Y<1 or head.Y>ROWS then
            snakeBody={{X=5,Y=5},{X=4,Y=5},{X=3,Y=5}}
            direction={X=1,Y=0}; nextDirection={X=1,Y=0}; score=0
        else
            local hit = false
            for i=1,#snakeBody-1 do
                if snakeBody[i].X==head.X and snakeBody[i].Y==head.Y then hit=true break end
            end
            if hit then
                snakeBody={{X=5,Y=5},{X=4,Y=5},{X=3,Y=5}}
                direction={X=1,Y=0}; nextDirection={X=1,Y=0}; score=0
            else
                table.insert(snakeBody,1,head)
                if head.X==food.X and head.Y==food.Y then
                    score=score+1
                    placeFood()
                else
                    table.remove(snakeBody)
                end
            end
        end
        scoreLabel.Text="Score: "..score
        render()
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
