-- Simple Shaders v6
-- F6: shaders on/off | F7: change preset | F8: fast day/night cycle
-- Running the script again reloads it cleanly.

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

if not getgenv then
    warn("[AdvShaders] Executor required.")
    return
end
if getgenv().AdvShadersStop then getgenv().AdvShadersStop() end

local CONFIG = {
    PlayerLight = true,   -- soft lights on your character
    DepthOfField = true,  -- false = no background blur
    CycleSpeed = 0.5,     -- in-game hours per real second (F8)
}

-- night = extra brightness after dark, so you can still see
local PRESETS = {
    { name = "Cinematic", bloom = 1.0, rays = 1.0, sat = 0.00, con = 0.00, haze = 1.0, dof = 1.0, night = 0.05 },
    { name = "Vivid",     bloom = 1.2, rays = 1.3, sat = 0.15, con = 0.05, haze = 0.7, dof = 0.5, night = 0.15 },
    { name = "Clear",     bloom = 0.6, rays = 0.7, sat = 0.05, con = -0.05, haze = 0.35, dof = 0.0, night = 0.35 },
}
local presetIndex = 1

local function lerp(a, b, t) return a + (b - a) * t end
local function lerpC(a, b, t) return a:Lerp(b, t) end

local TIMES = {0, 4, 5, 6, 7, 8, 10, 12, 14, 16, 17, 18, 19, 20, 22, 24}

local K = {
    { -- 00:00 Midnight
        ambient = Color3.fromRGB(70, 80, 120),
        outdoor = Color3.fromRGB(105, 125, 180),
        exposure = -0.25,
        envDiff = 0.4, envSpec = 0.3, shadowSoft = 0.55,
        ccB = 0.0, ccC = 0.12, ccS = -0.05, ccT = Color3.fromRGB(195, 210, 255),
        bI = 0.45, bS = 22, bT = 0.88,
        rI = 0.00, rS = 0.50,
        dF = 0.20, dD = 10, dR = 6, dN = 0.14,
        aD = 0.3, aO = -0.05, aC = Color3.fromRGB(70, 90, 150), aDe = Color3.fromRGB(50, 65, 120), aG = 0.15, aH = 1.3,
        fC = Color3.fromRGB(18, 22, 48), fS = 80, fE = 900,
        sT = Color3.fromRGB(150, 180, 255), sB = Color3.fromRGB(70, 85, 140),
    },
    { -- 04:00 Pre-dawn
        ambient = Color3.fromRGB(75, 80, 120),
        outdoor = Color3.fromRGB(115, 125, 180),
        exposure = -0.25,
        envDiff = 0.4, envSpec = 0.3, shadowSoft = 0.55,
        ccB = 0.0, ccC = 0.12, ccS = -0.05, ccT = Color3.fromRGB(195, 210, 255),
        bI = 0.45, bS = 22, bT = 0.88,
        rI = 0.01, rS = 0.55,
        dF = 0.18, dD = 11, dR = 7, dN = 0.13,
        aD = 0.3, aO = -0.02, aC = Color3.fromRGB(70, 90, 150), aDe = Color3.fromRGB(50, 65, 120), aG = 0.15, aH = 1.3,
        fC = Color3.fromRGB(28, 32, 62), fS = 90, fE = 950,
        sT = Color3.fromRGB(150, 180, 255), sB = Color3.fromRGB(70, 85, 140),
    },
    { -- 05:00 Dawn start
        ambient = Color3.fromRGB(85, 75, 105),
        outdoor = Color3.fromRGB(135, 120, 160),
        exposure = -0.25,
        envDiff = 0.25, envSpec = 0.10, shadowSoft = 0.50,
        ccB = 0.0, ccC = 0.14, ccS = 0.02, ccT = Color3.fromRGB(140, 120, 170),
        bI = 0.30, bS = 19, bT = 0.92,
        rI = 0.05, rS = 0.65,
        dF = 0.15, dD = 13, dR = 8, dN = 0.10,
        aD = 0.32, aO = 0.02, aC = Color3.fromRGB(80, 65, 110), aDe = Color3.fromRGB(100, 80, 120), aG = 0.10, aH = 1.6,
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
        ambient = Color3.fromRGB(85, 72, 82),
        outdoor = Color3.fromRGB(145, 125, 135),
        exposure = -0.05,
        envDiff = 0.7, envSpec = 0.5, shadowSoft = 0.22,
        ccB = 0.04, ccC = 0.16, ccS = 0.18, ccT = Color3.fromRGB(255, 226, 196),
        bI = 0.5, bS = 24, bT = 0.93,
        rI = 0.16, rS = 1.00,
        dF = 0.08, dD = 17, dR = 12, dN = 0.05,
        aD = 0.3, aO = 0.14, aC = Color3.fromRGB(245, 220, 200), aDe = Color3.fromRGB(230, 195, 170), aG = 0.35, aH = 1.2,
        fC = Color3.fromRGB(240, 215, 195), fS = 200, fE = 1800,
        sT = Color3.fromRGB(255, 200, 135), sB = Color3.fromRGB(160, 115, 85),
    },
    { -- 08:00 Morning
        ambient = Color3.fromRGB(70, 76, 92),
        outdoor = Color3.fromRGB(135, 145, 170),
        exposure = 0.05,
        envDiff = 0.75, envSpec = 0.55, shadowSoft = 0.18,
        ccB = 0.06, ccC = 0.14, ccS = 0.2, ccT = Color3.fromRGB(255, 242, 225),
        bI = 0.4, bS = 25, bT = 0.95,
        rI = 0.12, rS = 1.00,
        dF = 0.07, dD = 18, dR = 14, dN = 0.04,
        aD = 0.27, aO = 0.18, aC = Color3.fromRGB(220, 230, 250), aDe = Color3.fromRGB(200, 215, 240), aG = 0.25, aH = 0.9,
        fC = Color3.fromRGB(220, 225, 240), fS = 300, fE = 2200,
        sT = Color3.fromRGB(255, 226, 180), sB = Color3.fromRGB(150, 125, 95),
    },
    { -- 10:00 Mid-morning
        ambient = Color3.fromRGB(72, 80, 98),
        outdoor = Color3.fromRGB(138, 150, 178),
        exposure = 0.05,
        envDiff = 0.8, envSpec = 0.6, shadowSoft = 0.12,
        ccB = 0.07, ccC = 0.16, ccS = 0.22, ccT = Color3.fromRGB(255, 248, 238),
        bI = 0.35, bS = 26, bT = 0.97,
        rI = 0.10, rS = 1.05,
        dF = 0.06, dD = 20, dR = 16, dN = 0.04,
        aD = 0.25, aO = 0.20, aC = Color3.fromRGB(210, 225, 255), aDe = Color3.fromRGB(190, 210, 245), aG = 0.2, aH = 0.6,
        fC = Color3.fromRGB(210, 220, 240), fS = 400, fE = 2600,
        sT = Color3.fromRGB(255, 240, 210), sB = Color3.fromRGB(155, 135, 105),
    },
    { -- 12:00 Noon
        ambient = Color3.fromRGB(75, 82, 100),
        outdoor = Color3.fromRGB(142, 154, 180),
        exposure = 0.0,
        envDiff = 0.8, envSpec = 0.6, shadowSoft = 0.1,
        ccB = 0.08, ccC = 0.16, ccS = 0.22, ccT = Color3.fromRGB(255, 251, 244),
        bI = 0.35, bS = 26, bT = 0.97,
        rI = 0.09, rS = 1.10,
        dF = 0.06, dD = 21, dR = 16, dN = 0.04,
        aD = 0.24, aO = 0.22, aC = Color3.fromRGB(200, 220, 255), aDe = Color3.fromRGB(180, 205, 245), aG = 0.2, aH = 0.5,
        fC = Color3.fromRGB(200, 215, 240), fS = 500, fE = 2800,
        sT = Color3.fromRGB(255, 246, 228), sB = Color3.fromRGB(155, 140, 115),
    },
    { -- 14:00 Early afternoon
        ambient = Color3.fromRGB(78, 78, 92),
        outdoor = Color3.fromRGB(145, 145, 165),
        exposure = 0.03,
        envDiff = 0.8, envSpec = 0.6, shadowSoft = 0.12,
        ccB = 0.07, ccC = 0.17, ccS = 0.23, ccT = Color3.fromRGB(255, 244, 225),
        bI = 0.4, bS = 26, bT = 0.96,
        rI = 0.10, rS = 1.08,
        dF = 0.06, dD = 20, dR = 16, dN = 0.04,
        aD = 0.25, aO = 0.20, aC = Color3.fromRGB(210, 220, 250), aDe = Color3.fromRGB(190, 205, 240), aG = 0.25, aH = 0.7,
        fC = Color3.fromRGB(210, 218, 235), fS = 450, fE = 2700,
        sT = Color3.fromRGB(255, 232, 190), sB = Color3.fromRGB(165, 135, 100),
    },
    { -- 16:00 Golden hour
        ambient = Color3.fromRGB(90, 72, 80),
        outdoor = Color3.fromRGB(155, 130, 140),
        exposure = 0.05,
        envDiff = 0.75, envSpec = 0.55, shadowSoft = 0.15,
        ccB = 0.05, ccC = 0.18, ccS = 0.22, ccT = Color3.fromRGB(255, 228, 192),
        bI = 0.55, bS = 25, bT = 0.92,
        rI = 0.15, rS = 1.05,
        dF = 0.07, dD = 18, dR = 14, dN = 0.05,
        aD = 0.28, aO = 0.18, aC = Color3.fromRGB(245, 220, 195), aDe = Color3.fromRGB(235, 200, 170), aG = 0.35, aH = 1.2,
        fC = Color3.fromRGB(240, 215, 190), fS = 300, fE = 2200,
        sT = Color3.fromRGB(255, 190, 115), sB = Color3.fromRGB(170, 120, 85),
    },
    { -- 17:00 Sunset start
        ambient = Color3.fromRGB(90, 65, 80),
        outdoor = Color3.fromRGB(150, 115, 135),
        exposure = -0.05,
        envDiff = 0.65, envSpec = 0.45, shadowSoft = 0.2,
        ccB = 0.02, ccC = 0.19, ccS = 0.18, ccT = Color3.fromRGB(255, 212, 175),
        bI = 0.6, bS = 24, bT = 0.9,
        rI = 0.22, rS = 1.05,
        dF = 0.08, dD = 16, dR = 12, dN = 0.06,
        aD = 0.31, aO = 0.15, aC = Color3.fromRGB(255, 190, 155), aDe = Color3.fromRGB(250, 160, 130), aG = 0.4, aH = 1.5,
        fC = Color3.fromRGB(250, 195, 165), fS = 200, fE = 1900,
        sT = Color3.fromRGB(255, 165, 90), sB = Color3.fromRGB(160, 100, 75),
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
        ambient = Color3.fromRGB(115, 80, 100),
        outdoor = Color3.fromRGB(175, 115, 135),
        exposure = -0.25,
        envDiff = 0.30, envSpec = 0.12, shadowSoft = 0.50,
        ccB = 0.0, ccC = 0.16, ccS = 0.08, ccT = Color3.fromRGB(190, 130, 170),
        bI = 0.42, bS = 21, bT = 0.90,
        rI = 0.12, rS = 0.85,
        dF = 0.13, dD = 12, dR = 8, dN = 0.10,
        aD = 0.33, aO = 0.08, aC = Color3.fromRGB(150, 90, 130), aDe = Color3.fromRGB(175, 105, 145), aG = 0.20, aH = 1.7,
        fC = Color3.fromRGB(140, 90, 120), fS = 100, fE = 1200,
        sT = Color3.fromRGB(190, 120, 155), sB = Color3.fromRGB(110, 75, 100),
    },
    { -- 20:00 Night falls
        ambient = Color3.fromRGB(80, 80, 120),
        outdoor = Color3.fromRGB(125, 130, 185),
        exposure = -0.25,
        envDiff = 0.4, envSpec = 0.08, shadowSoft = 0.52,
        ccB = 0.0, ccC = 0.13, ccS = 0.0, ccT = Color3.fromRGB(175, 185, 250),
        bI = 0.4, bS = 18, bT = 0.94,
        rI = 0.03, rS = 0.60,
        dF = 0.16, dD = 11, dR = 7, dN = 0.12,
        aD = 0.31, aO = 0.02, aC = Color3.fromRGB(50, 55, 100), aDe = Color3.fromRGB(65, 75, 120), aG = 0.05, aH = 1.5,
        fC = Color3.fromRGB(55, 60, 95), fS = 90, fE = 1000,
        sT = Color3.fromRGB(90, 100, 155), sB = Color3.fromRGB(50, 55, 90),
    },
    { -- 22:00 Late night
        ambient = Color3.fromRGB(70, 80, 120),
        outdoor = Color3.fromRGB(105, 125, 180),
        exposure = -0.25,
        envDiff = 0.4, envSpec = 0.3, shadowSoft = 0.54,
        ccB = 0.0, ccC = 0.12, ccS = -0.05, ccT = Color3.fromRGB(195, 210, 255),
        bI = 0.45, bS = 22, bT = 0.88,
        rI = 0.01, rS = 0.52,
        dF = 0.18, dD = 10, dR = 6, dN = 0.13,
        aD = 0.3, aO = -0.03, aC = Color3.fromRGB(70, 90, 150), aDe = Color3.fromRGB(50, 65, 120), aG = 0.15, aH = 1.3,
        fC = Color3.fromRGB(28, 32, 60), fS = 85, fE = 950,
        sT = Color3.fromRGB(150, 180, 255), sB = Color3.fromRGB(70, 85, 140),
    },
    { -- 24:00 Midnight
        ambient = Color3.fromRGB(70, 80, 120),
        outdoor = Color3.fromRGB(105, 125, 180),
        exposure = -0.25,
        envDiff = 0.4, envSpec = 0.3, shadowSoft = 0.55,
        ccB = 0.0, ccC = 0.12, ccS = -0.05, ccT = Color3.fromRGB(195, 210, 255),
        bI = 0.45, bS = 22, bT = 0.88,
        rI = 0.00, rS = 0.50,
        dF = 0.20, dD = 10, dR = 6, dN = 0.14,
        aD = 0.3, aO = -0.05, aC = Color3.fromRGB(70, 90, 150), aDe = Color3.fromRGB(50, 65, 120), aG = 0.15, aH = 1.3,
        fC = Color3.fromRGB(18, 22, 48), fS = 80, fE = 900,
        sT = Color3.fromRGB(150, 180, 255), sB = Color3.fromRGB(70, 85, 140),
    },
}

local LIGHTING_PROPS = {
    "Ambient", "OutdoorAmbient", "ExposureCompensation", "EnvironmentDiffuseScale",
    "EnvironmentSpecularScale", "ShadowSoftness", "ColorShift_Top", "ColorShift_Bottom",
    "GlobalShadows", "Brightness",
}
local ATMO_PROPS = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" }

local enabled, cycling = false, false
local sky, createdSky, savedSun, savedMoon
local lastClock, lastPreset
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

local function set(obj, prop, value)
    if obj[prop] ~= value then obj[prop] = value end
end

local function findSegment(ct)
    for i = 1, #TIMES - 1 do
        if ct >= TIMES[i] and ct < TIMES[i + 1] then
            return i, i + 1
        end
    end
    return 1, 2
end

local stashed = {} -- the game's atmospheres, put back when shaders are off

local function alive(e) return e and e.Parent == Lighting end

-- recreate anything the game removed, and remove anything that competes
local function guard()
    if not alive(cc) then cc = make("ColorCorrectionEffect") end
    if not alive(bloom) then bloom = make("BloomEffect") end
    if not alive(rays) then rays = make("SunRaysEffect") end
    if not alive(dof) then dof = make("DepthOfFieldEffect") end
    if not alive(atmo) then atmo = make("Atmosphere") end
    for _, e in ipairs(Lighting:GetChildren()) do
        if e:IsA("Atmosphere") and e ~= atmo then
            stashed[e] = true
            e.Parent = nil
        end
    end
    if not alive(sky) then
        sky = Lighting:FindFirstChildOfClass("Sky")
        createdSky = sky == nil
        if createdSky then
            sky = make("Sky")
        else
            savedSun, savedMoon = sky.SunAngularSize, sky.MoonAngularSize
        end
    end
    for _, e in ipairs({ cc, bloom, rays }) do set(e, "Enabled", true) end
    set(Lighting, "GlobalShadows", true)
    muteOtherEffects()
end

local function apply(force)
    local clock = Lighting.ClockTime
    if not force and clock == lastClock and presetIndex == lastPreset then return end
    lastClock, lastPreset = clock, presetIndex

    local ct = clock % 24
    local i1, i2 = findSegment(ct)
    local t = (ct - TIMES[i1]) / (TIMES[i2] - TIMES[i1])
    local k1, k2 = K[i1], K[i2]
    local p = PRESETS[presetIndex]
    local function n(key) return lerp(k1[key], k2[key], t) end
    local function c(key) return lerpC(k1[key], k2[key], t) end

    -- sun height: 1 = overhead, 0 = horizon, below 0 = night
    local height = Lighting:GetSunDirection().Y
    local golden = math.clamp(1 - math.abs(height) / 0.4, 0, 1)
    local darkness = math.clamp(-height / 0.25, 0, 1)

    set(Lighting, "Ambient", c("ambient"))
    set(Lighting, "OutdoorAmbient", c("outdoor"))
    set(Lighting, "ExposureCompensation", n("exposure") + p.night * darkness)
    set(Lighting, "EnvironmentDiffuseScale", n("envDiff"))
    set(Lighting, "EnvironmentSpecularScale", n("envSpec"))
    set(Lighting, "ShadowSoftness", n("shadowSoft"))
    set(Lighting, "ColorShift_Top", c("sT"))
    set(Lighting, "ColorShift_Bottom", c("sB"))

    set(cc, "Brightness", n("ccB") * 0.5)
    set(cc, "Contrast", n("ccC") + p.con)
    set(cc, "Saturation", n("ccS") + p.sat)
    set(cc, "TintColor", c("ccT"))

    set(bloom, "Intensity", (n("bI") + 0.2 * golden) * p.bloom)
    set(bloom, "Size", n("bS"))
    set(bloom, "Threshold", n("bT"))

    set(rays, "Intensity", (n("rI") + 0.08 * golden) * (1 - darkness) * p.rays)
    set(rays, "Spread", n("rS"))

    set(atmo, "Density", n("aD") * math.min(p.haze, 1))
    set(atmo, "Offset", n("aO"))
    set(atmo, "Color", c("aC"))
    set(atmo, "Decay", c("aDe"))
    set(atmo, "Glare", n("aG"))
    set(atmo, "Haze", n("aH") * p.haze)

    -- stronger sunlight by day, soft moonlight by night
    set(Lighting, "Brightness", lerp(3, 2.2, darkness))
    -- big glowing sun near the horizon, large moon at night
    set(sky, "SunAngularSize", 12 + 9 * golden)
    set(sky, "MoonAngularSize", 15)
end

local function updateFocus()
    local p = PRESETS[presetIndex]
    local cam = workspace.CurrentCamera
    set(dof, "Enabled", CONFIG.DepthOfField and p.dof > 0)
    if cam then
        set(dof, "FocusDistance", (cam.CFrame.Position - cam.Focus.Position).Magnitude)
    end
    set(dof, "InFocusRadius", 60)
    set(dof, "FarIntensity", 0.07 * p.dof)
    set(dof, "NearIntensity", 0)
end

local fill, rim          -- attachments holding the character lights
local shadowParts = {}   -- parts whose shadows we switched on
local shadowTimer = 0

local function makeLight(root, name, range)
    local a = Instance.new("Attachment")
    a.Name = name
    local light = Instance.new("PointLight")
    light.Range = range
    light.Shadows = false -- keeps the sun/moon shadow clean
    light.Parent = a
    a.Parent = root
    return a
end

local function removeLights()
    if fill then fill:Destroy() end
    if rim then rim:Destroy() end
    fill, rim = nil, nil
end

local function fixShadows()
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character then
            for _, part in ipairs(player.Character:GetDescendants()) do
                if part:IsA("BasePart") and part.Transparency < 1 and not part.CastShadow then
                    shadowParts[part] = true
                    part.CastShadow = true
                end
            end
        end
    end
end

local function updatePlayer(dt)
    shadowTimer += dt
    if shadowTimer >= 1 then
        shadowTimer = 0
        fixShadows()
    end

    local character = Players.LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local cam = workspace.CurrentCamera
    if not (CONFIG.PlayerLight and root and cam) then
        removeLights()
        return
    end
    if not fill or fill.Parent ~= root then
        removeLights()
        fill = makeLight(root, "AdvShaders_Fill", 9)
        rim = makeLight(root, "AdvShaders_Rim", 8)
    end

    -- fill sits on the camera side, rim sits behind you to outline the edges
    local toCam = cam.CFrame.Position - root.Position
    toCam = Vector3.new(toCam.X, 0, toCam.Z)
    toCam = toCam.Magnitude > 0.1 and toCam.Unit or -root.CFrame.LookVector
    local side = toCam:Cross(Vector3.yAxis)
    fill.WorldPosition = root.Position + toCam * 4 + side * 2 + Vector3.new(0, 2, 0)
    rim.WorldPosition = root.Position - toCam * 3 - side * 2 + Vector3.new(0, 3, 0)

    -- warm sunlight by day and evening, cool moonlight at night
    local height = Lighting:GetSunDirection().Y
    local darkness = math.clamp(-height / 0.25, 0, 1)
    local golden = math.clamp(1 - math.abs(height) / 0.4, 0, 1)
    local sun = Color3.fromRGB(255, 244, 230):Lerp(Color3.fromRGB(255, 165, 95), golden)
    local key = sun:Lerp(Color3.fromRGB(150, 180, 255), darkness)

    local f, r = fill:FindFirstChildOfClass("PointLight"), rim:FindFirstChildOfClass("PointLight")
    f.Color = key:Lerp(Color3.new(1, 1, 1), 0.4)
    f.Brightness = lerp(0.25, 0.5, darkness)
    r.Color = key
    r.Brightness = 0.6 + 0.6 * golden
end

local function enable()
    if enabled then return end
    enabled = true
    for _, name in ipairs(LIGHTING_PROPS) do savedLighting[name] = Lighting[name] end

    guard()
    apply(true)
    updateFocus()
end

local function disable()
    if not enabled then return end
    enabled = false
    removeLights()
    for part in pairs(shadowParts) do part.CastShadow = false end
    table.clear(shadowParts)
    for _, e in ipairs({ cc, bloom, rays, dof, atmo }) do e:Destroy() end
    for e in pairs(stashed) do
        pcall(function() e.Parent = Lighting end)
    end
    if createdSky then
        sky:Destroy()
    else
        sky.SunAngularSize, sky.MoonAngularSize = savedSun, savedMoon
    end
    sky = nil
    for name, value in pairs(savedLighting) do Lighting[name] = value end
    for e in pairs(disabled) do
        if e.Parent then e.Enabled = true end
    end
    table.clear(disabled)
    table.clear(stashed)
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

-- runs last before each frame is drawn, so our lighting wins
RunService:BindToRenderStep("AdvShaders", Enum.RenderPriority.Last.Value + 1, function(dt)
    if cycling then
        Lighting.ClockTime = (Lighting.ClockTime + dt * CONFIG.CycleSpeed) % 24
    end
    if not enabled then return end
    guard()
    apply(true) -- set() only writes values that differ
    updateFocus()
    updatePlayer(dt)
end)

getgenv().AdvShadersStop = function()
    RunService:UnbindFromRenderStep("AdvShaders")
    for _, conn in ipairs(connections) do conn:Disconnect() end
    disable()
    getgenv().AdvShadersStop = nil
end

enable()
notify("Loaded: F6 toggle, F7 preset, F8 cycle")
