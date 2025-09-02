--// Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local folder = workspace:WaitForChild("Characters")

--// Settings
local orbitRadius = 6
local orbitSpeed = 0.3
local orbitHeight = 5

local orbitEnabled = true
local aimbotEnabled = true
local autoShootEnabled = true
local shootCooldown = 0.3
local lastShot = 0

--// GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "OrbitAimbotGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 300, 0, 420)
frame.Position = UDim2.new(0.5, -150, 0.5, -210)
frame.BackgroundColor3 = Color3.fromRGB(35,35,35)
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

local function createButton(text, y)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 280, 0, 40)
    btn.Position = UDim2.new(0, 10, 0, y)
    btn.Text = text
    btn.Parent = frame
    return btn
end

local tpButton = createButton("Toggle TP Orbit", 10)
local aimButton = createButton("Toggle Aimbot", 60)
local guiButton = createButton("Toggle GUI", 110)
local nextButton = createButton("Next Target", 160)
local shootButton = createButton("Toggle Auto Shoot", 210)

--// TextBoxes
local radiusLabel = Instance.new("TextLabel")
radiusLabel.Size = UDim2.new(0, 280, 0, 20)
radiusLabel.Position = UDim2.new(0, 10, 0, 260)
radiusLabel.Text = "Orbit Radius:"
radiusLabel.TextColor3 = Color3.new(1,1,1)
radiusLabel.BackgroundTransparency = 1
radiusLabel.Parent = frame

local radiusBox = Instance.new("TextBox")
radiusBox.Size = UDim2.new(0, 280, 0, 25)
radiusBox.Position = UDim2.new(0, 10, 0, 280)
radiusBox.Text = tostring(orbitRadius)
radiusBox.ClearTextOnFocus = false
radiusBox.TextColor3 = Color3.new(0,0,0)
radiusBox.BackgroundColor3 = Color3.fromRGB(200,200,200)
radiusBox.Parent = frame

radiusBox.FocusLost:Connect(function()
    local val = tonumber(radiusBox.Text)
    if val and val > 0 then
        orbitRadius = val
        radiusBox.Text = tostring(orbitRadius)
    else
        radiusBox.Text = tostring(orbitRadius)
    end
end)

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0, 280, 0, 20)
speedLabel.Position = UDim2.new(0, 10, 0, 310)
speedLabel.Text = "Orbit Speed:"
speedLabel.TextColor3 = Color3.new(1,1,1)
speedLabel.BackgroundTransparency = 1
speedLabel.Parent = frame

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0, 280, 0, 25)
speedBox.Position = UDim2.new(0, 10, 0, 330)
speedBox.Text = tostring(orbitSpeed)
speedBox.ClearTextOnFocus = false
speedBox.TextColor3 = Color3.new(0,0,0)
speedBox.BackgroundColor3 = Color3.fromRGB(200,200,200)
speedBox.Parent = frame

speedBox.FocusLost:Connect(function()
    local val = tonumber(speedBox.Text)
    if val and val > 0 then
        orbitSpeed = val
        speedBox.Text = tostring(orbitSpeed)
    else
        speedBox.Text = tostring(orbitSpeed)
    end
end)

--// Target Label
local targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.new(0, 280, 0, 25)
targetLabel.Position = UDim2.new(0, 10, 0, 370)
targetLabel.Text = "Current Target: None"
targetLabel.TextColor3 = Color3.fromRGB(255,255,0)
targetLabel.BackgroundTransparency = 1
targetLabel.TextScaled = true
targetLabel.Parent = frame

--// Button Connections
tpButton.MouseButton1Click:Connect(function() orbitEnabled = not orbitEnabled end)
aimButton.MouseButton1Click:Connect(function() aimbotEnabled = not aimbotEnabled end)
guiButton.MouseButton1Click:Connect(function() frame.Visible = not frame.Visible end)
nextButton.MouseButton1Click:Connect(function() changeTarget = true end)
shootButton.MouseButton1Click:Connect(function() autoShootEnabled = not autoShootEnabled end)

--// Targets
local currentTargetIndex = 1
local targetsList = {}
local changeTarget = false

local function updateTargets()
    targetsList = {}
    for _, target in pairs(folder:GetChildren()) do
        if target:IsA("Model") and target.PrimaryPart then
            table.insert(targetsList, target)
        end
    end
    table.sort(targetsList, function(a,b)
        local aDist = (a.PrimaryPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
        local bDist = (b.PrimaryPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
        return aDist < bDist
    end)
    if currentTargetIndex > #targetsList then
        currentTargetIndex = 1
    end
end

--// Auto Shoot + Infinite Ammo
local function autoShoot(target)
    if not autoShootEnabled then return end
    if tick() - lastShot < shootCooldown then return end
    lastShot = tick()
    
    local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
    if tool then
        -- Infinite Ammo สำหรับปืนเอเลี่ยน
        local ammo = tool:FindFirstChild("Ammo")
        if ammo and ammo:IsA("NumberValue") then
            ammo.Value = ammo.MaxValue or 9999
        end
        -- Fire RemoteEvent
        local fireEvent = tool:FindFirstChild("Fire")
        if fireEvent and fireEvent:IsA("RemoteEvent") then
            fireEvent:FireServer(target.PrimaryPart.Position)
        end
    end
end

--// Orbit Function
local function orbitCurrentTarget()
    updateTargets()
    local target = targetsList[currentTargetIndex]
    if not target then return end
    targetLabel.Text = "Current Target: " .. target.Name
    local angle = 0
    while orbitEnabled and target and target.Parent and player.Character and player.Character:FindFirstChild("HumanoidRootPart") do
        angle = angle + orbitSpeed
        local pos = target.PrimaryPart.Position
        local x = pos.X + math.cos(angle) * orbitRadius
        local z = pos.Z + math.sin(angle) * orbitRadius
        local y = pos.Y + orbitHeight

        player.Character.HumanoidRootPart.CFrame = CFrame.new(x, y, z)

        if aimbotEnabled then
            camera.CFrame = CFrame.new(camera.CFrame.Position, target.PrimaryPart.Position)
        end

        autoShoot(target)

        RunService.RenderStepped:Wait()

        if changeTarget then
            currentTargetIndex = currentTargetIndex + 1
            if currentTargetIndex > #targetsList then
                currentTargetIndex = 1
            end
            changeTarget = false
            break
        end
    end
end

--// Main Loop Function
local function startOrbitAimbot()
    currentTargetIndex = 1
    changeTarget = false
    updateTargets()
    spawn(function()
        while true do
            if orbitEnabled and #targetsList > 0 then
                orbitCurrentTarget()
            else
                targetLabel.Text = "Current Target: None"
            end
            wait(0.05)
        end
    end)
end

--// เริ่มตอนเข้ามาเกม
if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
    startOrbitAimbot()
end

--// Auto Restart เมื่อ respawn
player.CharacterAdded:Connect(function(char)
    camera = workspace.CurrentCamera
    startOrbitAimbot()
end)
