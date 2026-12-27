local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

if not getgenv then
    warn("[TOD-Shaders] This script requires an executor environment.")
    return
end

if getgenv().TODShadersActive then
    warn("[TOD-Shaders] Already active.")
    return
end
getgenv().TODShadersActive = true

local UPDATE_INTERVAL = 0.5

local DAY_START = 6
local NIGHT_START = 18

local DAY = {
    ColorCorrection = {
        Brightness = 0.05,
        Contrast = 0.1,
        Saturation = 0.15,
        TintColor = Color3.fromRGB(255, 248, 235),
    },
    Bloom = {
        Intensity = 0.6,
        Size = 24,
        Threshold = 0.85,
    },
    SunRays = {
        Intensity = 0.1,
        Spread = 1,
    },
}

local NIGHT = {
    ColorCorrection = {
        Brightness = -0.05,
        Contrast = 0.15,
        Saturation = -0.1,
        TintColor = Color3.fromRGB(180, 200, 255),
    },
    Bloom = {
        Intensity = 0.3,
        Size = 20,
        Threshold = 0.9,
    },
    SunRays = {
        Intensity = 0.02,
        Spread = 0.8,
    },
}

local function ensureEffect(className, name)
    local existing = Lighting:FindFirstChild(name)
    if existing and existing:IsA(className) then
        return existing
    end
    local effect = Instance.new(className)
    effect.Name = name
    effect.Parent = Lighting
    return effect
end

local colorCorrection = ensureEffect("ColorCorrectionEffect", "TOD_ColorCorrection")
local bloom = ensureEffect("BloomEffect", "TOD_Bloom")
local sunRays = ensureEffect("SunRaysEffect", "TOD_SunRays")

local function applyPreset(preset)
    colorCorrection.Brightness = preset.ColorCorrection.Brightness
    colorCorrection.Contrast = preset.ColorCorrection.Contrast
    colorCorrection.Saturation = preset.ColorCorrection.Saturation
    colorCorrection.TintColor = preset.ColorCorrection.TintColor

    bloom.Intensity = preset.Bloom.Intensity
    bloom.Size = preset.Bloom.Size
    bloom.Threshold = preset.Bloom.Threshold

    sunRays.Intensity = preset.SunRays.Intensity
    sunRays.Spread = preset.SunRays.Spread
end

local function isDaytime(clockTime)
    return clockTime >= DAY_START and clockTime < NIGHT_START
end

local lastUpdate = 0

local function updateShaders()
    local now = os.clock()
    if now - lastUpdate < UPDATE_INTERVAL then
        return
    end
    lastUpdate = now

    local clockTime = Lighting.ClockTime
    if isDaytime(clockTime) then
        applyPreset(DAY)
    else
        applyPreset(NIGHT)
    end
end

updateShaders()
RunService.Heartbeat:Connect(updateShaders)
