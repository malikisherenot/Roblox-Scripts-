-- Simple Shaders v2
-- F6: shaders on/off | F7: change preset | F8: fast day/night cycle
-- Running the script again reloads it cleanly.

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

if not getgenv then
    warn("[AdvShaders] Executor required.")
    return
end
if getgenv().AdvShadersStop then getgenv().AdvShadersStop() end

local CONFIG = {
    UpdateInterval = 1 / 30,
    DepthOfField = true,  -- false = no background blur
    CycleSpeed = 0.5,     -- in-game hours per real second (F8)
}

-- night = extra brightness after dark, so you can still see
local PRESETS = {
    { name = "Cinematic", bloom = 1.0, rays = 1.0, sat = 0.00, con = 0.00, haze = 1.0, dof = 1.0, night = 0.25 },
    { name = "Vivid",     bloom = 1.2, rays = 1.3, sat = 0.15, con = 0.05, haze = 0.7, dof = 0.5, night = 0.35 },
    { name = "Clear",     bloom = 0.6, rays = 0.7, sat = 0.05, con = -0.05, haze = 0.35, dof = 0.0, night = 0.60 },
}
local presetIndex = 1

local function lerp(a, b, t) return a + (b - a) * t end
local function lerpC(a, b, t) return a:Lerp(b, t) end

local TIMES = {0, 4, 5, 6, 7, 8, 10, 12, 14, 16, 17, 18, 19, 20, 22, 24}

local K = {
    { -- 00:00 Midnight
        ambient = Color3.fromRGB(22, 26, 48),
        outdoor = Color3.fromRGB(38, 48, 82),
        exposure = -1.15,
        envDiff = 0.15, envSpec = 0.05, shadowSoft = 0.55,
        ccB = -0.18, ccC = 0.30, ccS = -0.38, ccT = Color3.fromRGB(55, 75, 165),
        bI = 0.08, bS = 16, bT = 0.96,
        rI = 0.00, rS = 0.50,
        dF = 0.20, dD = 10, dR = 6, dN = 0.14,
        aD = 0.50, aO = -0.05, aC = Color3.fromRGB(16, 20, 52), aDe = Color3.fromRGB(28, 38, 82), aG = 0.00, aH = 3.2,
        fC = Color3.fromRGB(18, 22, 48), fS = 80, fE = 900,
        sT = Color3.fromRGB(35, 45, 95), sB = Color3.fromRGB(20, 25, 60),
    },
    { -- 04:00 Pre-dawn
        ambient = Color3.fromRGB(28, 30, 55),
        outdoor = Color3.fromRGB(45, 52, 88),
        exposure = -1.00,
        envDiff = 0.18, envSpec = 0.07, shadowSoft = 0.55,
        ccB = -0.14, ccC = 0.28, ccS = -0.30, ccT = Color3.fromRGB(70, 85, 160),
        bI = 0.15, bS = 17, bT = 0.94,
        rI = 0.01, rS = 0.55,
        dF = 0.18, dD = 11, dR = 7, dN = 0.13,
        aD = 0.48, aO = -0.02, aC = Color3.fromRGB(30, 35, 70), aDe = Color3.fromRGB(50, 55, 95), aG = 0.02, aH = 3.0,
        fC = Color3.fromRGB(28, 32, 62), fS = 90, fE = 950,
        sT = Color3.fromRGB(50, 60, 110), sB = Color3.fromRGB(30, 35, 70),
    },
    { -- 05:00 Dawn start
        ambient = Color3.fromRGB(45, 40, 65),
        outdoor = Color3.fromRGB(75, 70, 100),
        exposure = -0.80,
        envDiff = 0.25, envSpec = 0.10, shadowSoft = 0.50,
        ccB = -0.08, ccC = 0.25, ccS = -0.15, ccT = Color3.fromRGB(140, 120, 170),
        bI = 0.30, bS = 19, bT = 0.92,
        rI = 0.05, rS = 0.65,
        dF = 0.15, dD = 13, dR = 8, dN = 0.10,
        aD = 0.44, aO = 0.02, aC = Color3.fromRGB(80, 65, 110), aDe = Color3.fromRGB(100, 80, 120), aG = 0.10, aH = 2.6,
        fC = Color3.fromRGB(60, 55, 90), fS = 100, fE = 1000,
        sT = Color3.fromRGB(110, 90, 140), sB = Color3.fromRGB(60, 50, 90),
    },
    { -- 06:00 Sunrise
        ambient = Color3.fromRGB(80, 55, 55),
        outdoor = Color3.fromRGB(140, 90, 80),
        exposure = -0.50,
        envDiff = 0.35, envSpec = 0.15, shadowSoft = 0.45,
        ccB = 0.00, ccC = 0.20, ccS = 0.05, ccT = Color3.fromRGB(255, 200, 160),
        bI = 0.55, bS = 22, bT = 0.88,
        rI = 0.20, rS = 1.00,
        dF = 0.10, dD = 15, dR = 10, dN = 0.06,
        aD = 0.38, aO = 0.08, aC = Color3.fromRGB(255, 180, 140), aDe = Color3.fromRGB(255, 160, 120), aG = 0.35, aH = 1.8,
        fC = Color3.fromRGB(255, 190, 150), fS = 150, fE = 1400,
        sT = Color3.fromRGB(255, 175, 130), sB = Color3.fromRGB(200, 130, 100),
    },
    { -- 07:00 Golden sunrise
        ambient = Color3.fromRGB(100, 80, 65),
        outdoor = Color3.fromRGB(180, 140, 110),
        exposure = -0.20,
        envDiff = 0.45, envSpec = 0.20, shadowSoft = 0.40,
        ccB = 0.04, ccC = 0.15, ccS = 0.12, ccT = Color3.fromRGB(255, 225, 195),
        bI = 0.60, bS = 24, bT = 0.86,
        rI = 0.16, rS = 1.00,
        dF = 0.08, dD = 17, dR = 12, dN = 0.05,
        aD = 0.34, aO = 0.14, aC = Color3.fromRGB(245, 220, 200), aDe = Color3.fromRGB(230, 195, 170), aG = 0.30, aH = 1.4,
        fC = Color3.fromRGB(240, 215, 195), fS = 200, fE = 1800,
        sT = Color3.fromRGB(255, 210, 165), sB = Color3.fromRGB(180, 140, 110),
    },
    { -- 08:00 Morning
        ambient = Color3.fromRGB(110, 105, 100),
        outdoor = Color3.fromRGB(200, 190, 180),
        exposure = 0.00,
        envDiff = 0.55, envSpec = 0.25, shadowSoft = 0.35,
        ccB = 0.06, ccC = 0.12, ccS = 0.16, ccT = Color3.fromRGB(255, 240, 225),
        bI = 0.62, bS = 25, bT = 0.86,
        rI = 0.12, rS = 1.00,
        dF = 0.07, dD = 18, dR = 14, dN = 0.04,
        aD = 0.30, aO = 0.18, aC = Color3.fromRGB(220, 230, 250), aDe = Color3.fromRGB(200, 215, 240), aG = 0.28, aH = 1.2,
        fC = Color3.fromRGB(220, 225, 240), fS = 300, fE = 2200,
        sT = Color3.fromRGB(245, 240, 230), sB = Color3.fromRGB(180, 180, 190),
    },
    { -- 10:00 Mid-morning
        ambient = Color3.fromRGB(115, 115, 115),
        outdoor = Color3.fromRGB(210, 210, 210),
        exposure = 0.15,
        envDiff = 0.65, envSpec = 0.30, shadowSoft = 0.30,
        ccB = 0.07, ccC = 0.10, ccS = 0.18, ccT = Color3.fromRGB(255, 248, 240),
        bI = 0.65, bS = 26, bT = 0.85,
        rI = 0.10, rS = 1.05,
        dF = 0.06, dD = 20, dR = 16, dN = 0.04,
        aD = 0.28, aO = 0.20, aC = Color3.fromRGB(210, 225, 255), aDe = Color3.fromRGB(190, 210, 245), aG = 0.25, aH = 1.0,
        fC = Color3.fromRGB(210, 220, 240), fS = 400, fE = 2600,
        sT = Color3.fromRGB(250, 245, 240), sB = Color3.fromRGB(180, 185, 195),
    },
    { -- 12:00 Noon
        ambient = Color3.fromRGB(120, 120, 120),
        outdoor = Color3.fromRGB(215, 215, 215),
        exposure = 0.25,
        envDiff = 0.70, envSpec = 0.32, shadowSoft = 0.28,
        ccB = 0.08, ccC = 0.08, ccS = 0.20, ccT = Color3.fromRGB(255, 252, 248),
        bI = 0.68, bS = 26, bT = 0.85,
        rI = 0.09, rS = 1.10,
        dF = 0.06, dD = 21, dR = 16, dN = 0.04,
        aD = 0.27, aO = 0.22, aC = Color3.fromRGB(200, 220, 255), aDe = Color3.fromRGB(180, 205, 245), aG = 0.25, aH = 0.9,
        fC = Color3.fromRGB(200, 215, 240), fS = 500, fE = 2800,
        sT = Color3.fromRGB(255, 252, 245), sB = Color3.fromRGB(190, 195, 205),
    },
    { -- 14:00 Early afternoon
        ambient = Color3.fromRGB(122, 120, 118),
        outdoor = Color3.fromRGB(218, 210, 200),
        exposure = 0.20,
        envDiff = 0.68, envSpec = 0.32, shadowSoft = 0.30,
        ccB = 0.07, ccC = 0.09, ccS = 0.19, ccT = Color3.fromRGB(255, 248, 235),
        bI = 0.66, bS = 26, bT = 0.85,
        rI = 0.10, rS = 1.08,
        dF = 0.06, dD = 20, dR = 16, dN = 0.04,
        aD = 0.28, aO = 0.20, aC = Color3.fromRGB(210, 220, 250), aDe = Color3.fromRGB(190, 205, 240), aG = 0.26, aH = 1.0,
        fC = Color3.fromRGB(210, 218, 235), fS = 450, fE = 2700,
        sT = Color3.fromRGB(255, 245, 230), sB = Color3.fromRGB(190, 190, 200),
    },
    { -- 16:00 Golden hour
        ambient = Color3.fromRGB(125, 110, 100),
        outdoor = Color3.fromRGB(215, 185, 155),
        exposure = 0.00,
        envDiff = 0.60, envSpec = 0.28, shadowSoft = 0.35,
        ccB = 0.05, ccC = 0.12, ccS = 0.17, ccT = Color3.fromRGB(255, 235, 205),
        bI = 0.65, bS = 25, bT = 0.86,
        rI = 0.15, rS = 1.05,
        dF = 0.07, dD = 18, dR = 14, dN = 0.05,
        aD = 0.30, aO = 0.18, aC = Color3.fromRGB(245, 220, 195), aDe = Color3.fromRGB(235, 200, 170), aG = 0.30, aH = 1.3,
        fC = Color3.fromRGB(240, 215, 190), fS = 300, fE = 2200,
        sT = Color3.fromRGB(255, 230, 190), sB = Color3.fromRGB(190, 170, 150),
    },
    { -- 17:00 Sunset start
        ambient = Color3.fromRGB(120, 90, 80),
        outdoor = Color3.fromRGB(200, 140, 110),
        exposure = -0.20,
        envDiff = 0.50, envSpec = 0.22, shadowSoft = 0.40,
        ccB = 0.02, ccC = 0.16, ccS = 0.10, ccT = Color3.fromRGB(255, 210, 175),
        bI = 0.62, bS = 24, bT = 0.87,
        rI = 0.22, rS = 1.05,
        dF = 0.08, dD = 16, dR = 12, dN = 0.06,
        aD = 0.33, aO = 0.15, aC = Color3.fromRGB(255, 190, 155), aDe = Color3.fromRGB(250, 160, 130), aG = 0.35, aH = 1.5,
        fC = Color3.fromRGB(250, 195, 165), fS = 200, fE = 1900,
        sT = Color3.fromRGB(255, 200, 160), sB = Color3.fromRGB(200, 150, 120),
    },
    { -- 18:00 Sunset peak
        ambient = Color3.fromRGB(110, 70, 60),
        outdoor = Color3.fromRGB(175, 105, 80),
        exposure = -0.40,
        envDiff = 0.40, envSpec = 0.18, shadowSoft = 0.45,
        ccB = -0.02, ccC = 0.20, ccS = 0.02, ccT = Color3.fromRGB(255, 180, 145),
        bI = 0.58, bS = 23, bT = 0.88,
        rI = 0.28, rS = 1.00,
        dF = 0.10, dD = 14, dR = 10, dN = 0.08,
        aD = 0.36, aO = 0.12, aC = Color3.fromRGB(255, 150, 120), aDe = Color3.fromRGB(255, 130, 100), aG = 0.40, aH = 1.8,
        fC = Color3.fromRGB(250, 155, 120), fS = 150, fE = 1600,
        sT = Color3.fromRGB(255, 165, 120), sB = Color3.fromRGB(200, 110, 90),
    },
    { -- 19:00 Dusk
        ambient = Color3.fromRGB(90, 60, 75),
        outdoor = Color3.fromRGB(130, 80, 95),
        exposure = -0.65,
        envDiff = 0.30, envSpec = 0.12, shadowSoft = 0.50,
        ccB = -0.08, ccC = 0.24, ccS = -0.08, ccT = Color3.fromRGB(190, 130, 170),
        bI = 0.42, bS = 21, bT = 0.90,
        rI = 0.12, rS = 0.85,
        dF = 0.13, dD = 12, dR = 8, dN = 0.10,
        aD = 0.40, aO = 0.08, aC = Color3.fromRGB(150, 90, 130), aDe = Color3.fromRGB(175, 105, 145), aG = 0.20, aH = 2.2,
        fC = Color3.fromRGB(140, 90, 120), fS = 100, fE = 1200,
        sT = Color3.fromRGB(190, 120, 155), sB = Color3.fromRGB(110, 75, 100),
    },
    { -- 20:00 Night falls
        ambient = Color3.fromRGB(55, 55, 85),
        outdoor = Color3.fromRGB(85, 85, 125),
        exposure = -0.90,
        envDiff = 0.22, envSpec = 0.08, shadowSoft = 0.52,
        ccB = -0.13, ccC = 0.27, ccS = -0.22, ccT = Color3.fromRGB(90, 110, 170),
        bI = 0.22, bS = 18, bT = 0.94,
        rI = 0.03, rS = 0.60,
        dF = 0.16, dD = 11, dR = 7, dN = 0.12,
        aD = 0.45, aO = 0.02, aC = Color3.fromRGB(50, 55, 100), aDe = Color3.fromRGB(65, 75, 120), aG = 0.05, aH = 2.7,
        fC = Color3.fromRGB(55, 60, 95), fS = 90, fE = 1000,
        sT = Color3.fromRGB(90, 100, 155), sB = Color3.fromRGB(50, 55, 90),
    },
    { -- 22:00 Late night
        ambient = Color3.fromRGB(28, 32, 55),
        outdoor = Color3.fromRGB(45, 55, 90),
        exposure = -1.08,
        envDiff = 0.17, envSpec = 0.06, shadowSoft = 0.54,
        ccB = -0.17, ccC = 0.29, ccS = -0.35, ccT = Color3.fromRGB(60, 80, 165),
        bI = 0.12, bS = 16, bT = 0.95,
        rI = 0.01, rS = 0.52,
        dF = 0.18, dD = 10, dR = 6, dN = 0.13,
        aD = 0.48, aO = -0.03, aC = Color3.fromRGB(25, 30, 65), aDe = Color3.fromRGB(40, 50, 90), aG = 0.01, aH = 3.0,
        fC = Color3.fromRGB(28, 32, 60), fS = 85, fE = 950,
        sT = Color3.fromRGB(45, 55, 105), sB = Color3.fromRGB(25, 30, 65),
    },
    { -- 24:00 Midnight
        ambient = Color3.fromRGB(22, 26, 48),
        outdoor = Color3.fromRGB(38, 48, 82),
        exposure = -1.15,
        envDiff = 0.15, envSpec = 0.05, shadowSoft = 0.55,
        ccB = -0.18, ccC = 0.30, ccS = -0.38, ccT = Color3.fromRGB(55, 75, 165),
        bI = 0.08, bS = 16, bT = 0.96,
        rI = 0.00, rS = 0.50,
        dF = 0.20, dD = 10, dR = 6, dN = 0.14,
        aD = 0.50, aO = -0.05, aC = Color3.fromRGB(16, 20, 52), aDe = Color3.fromRGB(28, 38, 82), aG = 0.00, aH = 3.2,
        fC = Color3.fromRGB(18, 22, 48), fS = 80, fE = 900,
        sT = Color3.fromRGB(35, 45, 95), sB = Color3.fromRGB(20, 25, 60),
    },
}

local LIGHTING_PROPS = {
    "Ambient", "OutdoorAmbient", "ExposureCompensation", "EnvironmentDiffuseScale",
    "EnvironmentSpecularScale", "ShadowSoftness", "ColorShift_Top", "ColorShift_Bottom",
    "GlobalShadows",
}
local ATMO_PROPS = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" }

local enabled, cycling = false, false
local cc, bloom, rays, dof, atmo, createdAtmo
local savedLighting, savedAtmo, disabled = {}, {}, {}

local function make(cls)
    local e = Instance.new(cls)
    e.Name = "AdvShaders_" .. cls
    e.Parent = Lighting
    return e
end

-- the game's own effects would stack with ours and wash out the picture
local function muteOtherEffects()
    for _, e in ipairs(Lighting:GetChildren()) do
        if e:IsA("PostEffect") and e ~= cc and e ~= bloom and e ~= rays and e ~= dof
            and not e:IsA("BlurEffect") -- menus use blur
            and e.Enabled then
            disabled[e] = true
            e.Enabled = false
        end
    end
end

local function findSegment(ct)
    for i = 1, #TIMES - 1 do
        if ct >= TIMES[i] and ct < TIMES[i + 1] then
            return i, i + 1
        end
    end
    return 1, 2
end

local function apply()
    local ct = Lighting.ClockTime % 24
    local i1, i2 = findSegment(ct)
    local t = (ct - TIMES[i1]) / (TIMES[i2] - TIMES[i1])
    local k1, k2 = K[i1], K[i2]
    local p = PRESETS[presetIndex]
    local function n(key) return lerp(k1[key], k2[key], t) end
    local function c(key) return lerpC(k1[key], k2[key], t) end

    -- 0 during the day, 1 deep in the night
    local exposure = n("exposure")
    local darkness = math.clamp(-exposure / 1.15, 0, 1)

    Lighting.Ambient = c("ambient")
    Lighting.OutdoorAmbient = c("outdoor")
    Lighting.ExposureCompensation = exposure + p.night * darkness
    Lighting.EnvironmentDiffuseScale = n("envDiff")
    Lighting.EnvironmentSpecularScale = n("envSpec")
    Lighting.ShadowSoftness = n("shadowSoft")
    Lighting.ColorShift_Top = c("sT")
    Lighting.ColorShift_Bottom = c("sB")

    cc.Brightness = n("ccB") * 0.5
    cc.Contrast = n("ccC") + p.con
    cc.Saturation = n("ccS") + p.sat
    cc.TintColor = c("ccT")

    bloom.Intensity = n("bI") * p.bloom
    bloom.Size = n("bS")
    bloom.Threshold = n("bT")

    rays.Intensity = n("rI") * p.rays
    rays.Spread = n("rS")

    atmo.Density = n("aD") * math.min(p.haze, 1)
    atmo.Offset = n("aO")
    atmo.Color = c("aC")
    atmo.Decay = c("aDe")
    atmo.Glare = n("aG")
    atmo.Haze = n("aH") * p.haze

    -- focus follows your camera zoom, so your character stays sharp
    local cam = workspace.CurrentCamera
    dof.Enabled = CONFIG.DepthOfField and p.dof > 0
    if cam then
        dof.FocusDistance = (cam.CFrame.Position - cam.Focus.Position).Magnitude
    end
    dof.InFocusRadius = 30 + n("dR") * 2
    dof.FarIntensity = n("dF") * p.dof
    dof.NearIntensity = 0
end

local function enable()
    if enabled then return end
    enabled = true
    for _, name in ipairs(LIGHTING_PROPS) do savedLighting[name] = Lighting[name] end

    cc = make("ColorCorrectionEffect")
    bloom = make("BloomEffect")
    rays = make("SunRaysEffect")
    dof = make("DepthOfFieldEffect")

    atmo = Lighting:FindFirstChildOfClass("Atmosphere")
    createdAtmo = atmo == nil
    if createdAtmo then
        atmo = make("Atmosphere")
    else
        for _, name in ipairs(ATMO_PROPS) do savedAtmo[name] = atmo[name] end
    end

    Lighting.GlobalShadows = true
    muteOtherEffects()
    apply()
end

local function disable()
    if not enabled then return end
    enabled = false
    for _, e in ipairs({ cc, bloom, rays, dof }) do e:Destroy() end
    if createdAtmo then
        atmo:Destroy()
    else
        for name, value in pairs(savedAtmo) do atmo[name] = value end
    end
    for name, value in pairs(savedLighting) do Lighting[name] = value end
    for e in pairs(disabled) do
        if e.Parent then e.Enabled = true end
    end
    table.clear(disabled)
end

local function notify(text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification",
            { Title = "Shaders", Text = text, Duration = 2 })
    end)
end

local connections = {}

table.insert(connections, UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.F6 then
        if enabled then disable() else enable() end
        notify(enabled and "On" or "Off")
    elseif input.KeyCode == Enum.KeyCode.F7 then
        presetIndex = presetIndex % #PRESETS + 1
        notify(PRESETS[presetIndex].name)
    elseif input.KeyCode == Enum.KeyCode.F8 then
        cycling = not cycling
        notify(cycling and "Day/night cycle on" or "Day/night cycle off")
    end
end))

local acc, muteAcc = 0, 0
table.insert(connections, RunService.Heartbeat:Connect(function(dt)
    if cycling then
        Lighting.ClockTime = (Lighting.ClockTime + dt * CONFIG.CycleSpeed) % 24
    end
    if not enabled then return end
    acc += dt
    muteAcc += dt
    if muteAcc >= 1 then
        muteAcc = 0
        muteOtherEffects()
    end
    if acc >= CONFIG.UpdateInterval then
        acc = 0
        apply()
    end
end))

getgenv().AdvShadersStop = function()
    for _, conn in ipairs(connections) do conn:Disconnect() end
    disable()
    getgenv().AdvShadersStop = nil
end

enable()
notify("Loaded: F6 toggle, F7 preset, F8 cycle")
