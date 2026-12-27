local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

if not getgenv then
    warn("[LocalR6] This script requires an executor environment.")
    return
end

if getgenv().LocalR6Active then
    warn("[LocalR6] Already active.")
    return
end
getgenv().LocalR6Active = true

local R6_ANIMS = {
    idle = "rbxassetid://180435571",
    walk = "rbxassetid://180426354",
    jump = "rbxassetid://125750702",
    fall = "rbxassetid://180436148",
}

local function playR6Animation(humanoid, animId)
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = humanoid
    end
    local anim = Instance.new("Animation")
    anim.AnimationId = animId
    local track = animator:LoadAnimation(anim)
    track:Play()
end

local function convertToR6(character)
    if character:GetAttribute("LocalR6") then
        return
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        return
    end

    if humanoid.RigType == Enum.HumanoidRigType.R6 then
        character:SetAttribute("LocalR6", true)
        return
    end

    local success, description = pcall(function()
        return Players:GetHumanoidDescriptionFromUserIdAsync(LocalPlayer.UserId)
    end)
    if not success or not description then
        warn("[LocalR6] Failed to fetch HumanoidDescription.")
        return
    end

    local r6Model = Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R6)
    r6Model.Name = LocalPlayer.Name
    r6Model:SetAttribute("LocalR6", true)

    local oldRoot = character:FindFirstChild("HumanoidRootPart")
    if oldRoot then
        r6Model:PivotTo(oldRoot.CFrame)
    end

    r6Model.Parent = workspace
    LocalPlayer.Character = r6Model

    local newHumanoid = r6Model:FindFirstChildOfClass("Humanoid")
    if newHumanoid and workspace.CurrentCamera then
        workspace.CurrentCamera.CameraSubject = newHumanoid
        newHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    end

    if newHumanoid then
        task.wait(0.2)
        playR6Animation(newHumanoid, R6_ANIMS.idle)
    end

    character:Destroy()
end

local function onCharacterAdded(character)
    task.defer(convertToR6, character)
end

if LocalPlayer.Character then
    onCharacterAdded(LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(onCharacterAdded)
