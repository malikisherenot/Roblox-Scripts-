-- Identity Fraud: Custom Exploit GUI
-- Features: ESP, Fraud Mimicry, Targeting
-- Note: Use at your own risk. This violates Roblox ToS.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ========== CONFIGURATION ==========
local CONFIG = {
    ESPEnabled = false,
    FraudMimicEnabled = false,
    TargetPlayer = nil,
    WalkSpeed = 16, -- Default walk speed
    NPCWalkSpeed = 8, -- Slower, NPC-like speed when mimicking
    WaveAnimationID = "rbxassetid://507770239" -- Default Roblox wave animation
}

-- ========== UI CREATION ==========
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "IdentityFraudExploitGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 400)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 30)
TitleBar.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -60, 1, 0)
TitleLabel.Position = UDim2.new(0, 5, 0, 0)
TitleLabel.Text = "Identity Fraud Exploit"
TitleLabel.Font = Enum.Font.Arial
TitleLabel.TextSize = 16
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.BackgroundTransparency = 1
TitleLabel.Parent = TitleBar

-- Minimize Button
local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Size = UDim2.new(0, 30, 0, 30)
MinimizeButton.Position = UDim2.new(1, -60, 0, 0)
MinimizeButton.Text = "-"
MinimizeButton.Font = Enum.Font.Arial
MinimizeButton.TextSize = 20
MinimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
MinimizeButton.BorderSizePixel = 0
MinimizeButton.Parent = TitleBar

-- Close Button
local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -30, 0, 0)
CloseButton.Text = "X"
CloseButton.Font = Enum.Font.Arial
CloseButton.TextSize = 20
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseButton.BorderSizePixel = 0
CloseButton.Parent = TitleBar

-- Content Frame
local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, 0, 1, -30)
ContentFrame.Position = UDim2.new(0, 0, 0, 30)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

-- ESP Toggle
local ESPToggle = Instance.new("TextButton")
ESPToggle.Size = UDim2.new(0.9, 0, 0, 35)
ESPToggle.Position = UDim2.new(0.05, 0, 0, 10)
ESPToggle.Text = "ESP: OFF"
ESPToggle.Font = Enum.Font.Arial
ESPToggle.TextSize = 14
ESPToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
ESPToggle.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
ESPToggle.BorderSizePixel = 0
ESPToggle.Parent = ContentFrame

-- Fraud Mimic Toggle
local FraudMimicToggle = Instance.new("TextButton")
FraudMimicToggle.Size = UDim2.new(0.9, 0, 0, 35)
FraudMimicToggle.Position = UDim2.new(0.05, 0, 0, 55)
FraudMimicToggle.Text = "Fraud Mimic: OFF"
FraudMimicToggle.Font = Enum.Font.Arial
FraudMimicToggle.TextSize = 14
FraudMimicToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
FraudMimicToggle.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
FraudMimicToggle.BorderSizePixel = 0
FraudMimicToggle.Parent = ContentFrame

-- Wave Button
local WaveButton = Instance.new("TextButton")
WaveButton.Size = UDim2.new(0.9, 0, 0, 35)
WaveButton.Position = UDim2.new(0.05, 0, 0, 100)
WaveButton.Text = "Perform 'Hi' Wave"
WaveButton.Font = Enum.Font.Arial
WaveButton.TextSize = 14
WaveButton.TextColor3 = Color3.fromRGB(255, 255, 255)
WaveButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
WaveButton.BorderSizePixel = 0
WaveButton.Parent = ContentFrame

-- Target Label
local TargetLabel = Instance.new("TextLabel")
TargetLabel.Size = UDim2.new(0.9, 0, 0, 25)
TargetLabel.Position = UDim2.new(0.05, 0, 0, 145)
TargetLabel.Text = "Target: None"
TargetLabel.Font = Enum.Font.Arial
TargetLabel.TextSize = 14
TargetLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TargetLabel.BackgroundTransparency = 1
TargetLabel.TextXAlignment = Enum.TextXAlignment.Left
TargetLabel.Parent = ContentFrame

-- Target Dropdown (simplified as a button that cycles targets)
local TargetButton = Instance.new("TextButton")
TargetButton.Size = UDim2.new(0.9, 0, 0, 35)
TargetButton.Position = UDim2.new(0.05, 0, 0, 175)
TargetButton.Text = "Select Target"
TargetButton.Font = Enum.Font.Arial
TargetButton.TextSize = 14
TargetButton.TextColor3 = Color3.fromRGB(255, 255, 255)
TargetButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
TargetButton.BorderSizePixel = 0
TargetButton.Parent = ContentFrame

-- ========== UI FUNCTIONALITY ==========
local isMinimized = false

MinimizeButton.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        ContentFrame.Visible = false
        MainFrame.Size = UDim2.new(0, 300, 0, 30)
        MinimizeButton.Text = "+"
    else
        ContentFrame.Visible = true
        MainFrame.Size = UDim2.new(0, 300, 0, 400)
        MinimizeButton.Text = "-"
    end
end)

CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- ========== ESP SYSTEM ==========
local espObjects = {}

local function createESP(player)
    if player == LocalPlayer then return end
    
    local character = player.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_" .. player.Name
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Adornee = character:FindFirstChild("Head") or character.PrimaryPart
    billboard.Parent = character
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = player.Name .. " [" .. humanoid.Health .. "/" .. humanoid.MaxHealth .. "]"
    textLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
    textLabel.TextStrokeTransparency = 0
    textLabel.Font = Enum.Font.Arial
    textLabel.TextSize = 14
    textLabel.Parent = billboard
    
    espObjects[player] = billboard
end

local function removeESP(player)
    if espObjects[player] then
        espObjects[player]:Destroy()
        espObjects[player] = nil
    end
end

local function toggleESP()
    CONFIG.ESPEnabled = not CONFIG.ESPEnabled
    ESPToggle.Text = "ESP: " .. (CONFIG.ESPEnabled and "ON" or "OFF")
    ESPToggle.BackgroundColor3 = CONFIG.ESPEnabled and Color3.fromRGB(0, 120, 0) or Color3.fromRGB(60, 60, 60)
    
    if CONFIG.ESPEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            createESP(player)
        end
        Players.PlayerAdded:Connect(createESP)
        Players.PlayerRemoving:Connect(removeESP)
    else
        for player, billboard in pairs(espObjects) do
            billboard:Destroy()
        end
        espObjects = {}
    end
end

ESPToggle.MouseButton1Click:Connect(toggleESP)

-- ========== FRAUD MIMIC SYSTEM ==========
local fraudMimicConnection

local function toggleFraudMimic()
    CONFIG.FraudMimicEnabled = not CONFIG.FraudMimicEnabled
    FraudMimicToggle.Text = "Fraud Mimic: " .. (CONFIG.FraudMimicEnabled and "ON" or "OFF")
    FraudMimicToggle.BackgroundColor3 = CONFIG.FraudMimicEnabled and Color3.fromRGB(0, 120, 0) or Color3.fromRGB(60, 60, 60)
    
    if CONFIG.FraudMimicEnabled then
        local character = LocalPlayer.Character
        if character and character:FindFirstChild("Humanoid") then
            character.Humanoid.WalkSpeed = CONFIG.NPCWalkSpeed
        end
        
        fraudMimicConnection = RunService.Heartbeat:Connect(function()
            if not CONFIG.FraudMimicEnabled then return end
            
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("Humanoid") then return end
            
            -- Make the character walk like an NPC (slower, less smooth)
            char.Humanoid.WalkSpeed = CONFIG.NPCWalkSpeed
            
            -- Force a more NPC-like walking animation (using default Roblox animation)
            local animate = char:FindFirstChild("Animate")
            if animate then
                local walkAnim = animate:FindFirstChild("walk")
                if walkAnim then
                    local walkAnimator = walkAnim:FindFirstChildOfClass("Animation")
                    if walkAnimator then
                        walkAnimator.AnimationId = "rbxassetid://507767714" -- Default Roblox walk
                    end
                end
            end
        end)
    else
        if fraudMimicConnection then
            fraudMimicConnection:Disconnect()
            fraudMimicConnection = nil
        end
        
        local character = LocalPlayer.Character
        if character and character:FindFirstChild("Humanoid") then
            character.Humanoid.WalkSpeed = CONFIG.WalkSpeed
        end
    end
end

FraudMimicToggle.MouseButton1Click:Connect(toggleFraudMimic)

-- ========== WAVE ("HI") FUNCTION ==========
local function performWave()
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    -- Play the wave animation
    local waveAnim = Instance.new("Animation")
    waveAnim.AnimationId = CONFIG.WaveAnimationID
    
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if animator then
        local track = animator:LoadAnimation(waveAnim)
        track:Play()
    else
        -- Fallback: use the /e wave command
        local execute = game:GetService("ReplicatedStorage"):FindFirstChild("ExecuteCommand")
        if execute then
            execute:FireServer("wave")
        end
    end
end

WaveButton.MouseButton1Click:Connect(performWave)

-- ========== TARGETING SYSTEM ==========
local targetIndex = 0
local targetList = {}

local function updateTargetList()
    targetList = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            table.insert(targetList, player)
        end
    end
end

local function selectNextTarget()
    updateTargetList()
    if #targetList == 0 then
        CONFIG.TargetPlayer = nil
        TargetLabel.Text = "Target: None"
        return
    end
    
    targetIndex = targetIndex % #targetList + 1
    CONFIG.TargetPlayer = targetList[targetIndex]
    TargetLabel.Text = "Target: " .. CONFIG.TargetPlayer.Name
    
    -- Automatically walk toward the target
    local character = LocalPlayer.Character
    if character and character:FindFirstChild("Humanoid") then
        local targetChar = CONFIG.TargetPlayer.Character
        if targetChar and targetChar:FindFirstChild("HumanoidRootPart") then
            -- Use MoveTo for NPC-like pathfinding
            character.Humanoid:MoveTo(targetChar.HumanoidRootPart.Position)
        end
    end
end

TargetButton.MouseButton1Click:Connect(selectNextTarget)

-- Continuous targeting movement
RunService.Heartbeat:Connect(function()
    if CONFIG.TargetPlayer and CONFIG.TargetPlayer.Character then
        local character = LocalPlayer.Character
        if character and character:FindFirstChild("Humanoid") then
            local targetHRP = CONFIG.TargetPlayer.Character:FindFirstChild("HumanoidRootPart")
            if targetHRP then
                character.Humanoid:MoveTo(targetHRP.Position)
            end
        end
    end
end)

-- ========== MONSTER ESP (Separate from Player ESP) ==========
local function createMonsterESP()
    -- This function would need to be adapted based on the specific monster models in Identity Fraud.
    -- It would scan the workspace for monster NPCs and apply a similar BillboardGui.
    -- For now, we can use a simplified approach: check for any non-player Humanoid.
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj ~= LocalPlayer.Character then
            local humanoid = obj:FindFirstChild("Humanoid")
            if humanoid and humanoid.Health > 0 and not Players:GetPlayerFromCharacter(obj) then
                -- This is likely a monster NPC
                local billboard = Instance.new("BillboardGui")
                billboard.Name = "MonsterESP"
                billboard.Size = UDim2.new(0, 200, 0, 50)
                billboard.StudsOffset = Vector3.new(0, 3, 0)
                billboard.AlwaysOnTop = true
                billboard.Adornee = obj:FindFirstChild("Head") or obj.PrimaryPart
                billboard.Parent = obj
                
                local textLabel = Instance.new("TextLabel")
                textLabel.Size = UDim2.new(1, 0, 1, 0)
                textLabel.BackgroundTransparency = 1
                textLabel.Text = obj.Name .. " [MONSTER]"
                textLabel.TextColor3 = Color3.fromRGB(255, 165, 0)
                textLabel.TextStrokeTransparency = 0
                textLabel.Font = Enum.Font.Arial
                textLabel.TextSize = 14
                textLabel.Parent = billboard
            end
        end
    end
end

-- ========== INITIALIZATION ==========
-- Initial ESP setup
for _, player in ipairs(Players:GetPlayers()) do
    createESP(player)
end

-- Initialize target list
updateTargetList()

print("Identity Fraud Exploit GUI loaded successfully.")
print("Use the GUI to toggle ESP, Fraud Mimic, and targeting.")
