local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

if not getgenv then
    warn("[AdvancedShaders] Executor required.")
    return
end

if getgenv().AdvancedShadersActive then
    return
end
getgenv().AdvancedShadersActive = true

local UPDATE_INTERVAL = 0.05

local function lerp(a, b, t)
    return a + (b - a) * t
end

local function lerpColor(a, b, t)
    return Color3.new(lerp(a.R, b.R, t), lerp(a.G, b.G, t), lerp(a.B, b.B, t))
end

local TIMES = {0, 5, 6, 7, 12, 17, 18, 19, 24}

local KEYFRAMES = {
    [0] = {
        cc = { brightness = -0.15, contrast = 0.25, saturation = -0.30, tint = Color3.fromRGB(70, 90, 170) },
        bloom = { intensity = 0.15, size = 18, threshold = 0.95 },
        sunRays = { intensity = 0.0, spread = 0.5 },
        dof = { farIntensity = 0.15, focusDistance = 12, inFocusRadius = 8, nearIntensity = 0.10 },
        atmo = { density = 0.42, offset = 0.00, color = Color3.fromRGB(25, 30, 65), decay = Color3.fromRGB(40, 50, 95), glare = 0.00, haze = 2.5 },
        exposure = -1.0,
    },
    [5] = {
        cc = { brightness = -0.10, contrast = 0.20, saturation = -0.15, tint = Color3.fromRGB(110, 120, 175) },
        bloom = { intensity = 0.25, size = 20, threshold = 0.92 },
        sunRays = { intensity = 0.02, spread = 0.6 },
        dof = { farIntensity = 0.12, focusDistance = 14, inFocusRadius = 10, nearIntensity = 0.08 },
        atmo = { density = 0.38, offset = 0.05, color = Color3.fromRGB(60, 75, 115), decay = Color3.fromRGB(80, 95, 135), glare = 0.05, haze = 2.0 },
        exposure = -0.7,
    },
    [6] = {
        cc = { brightness = 0.00, contrast = 0.15, saturation = 0.10, tint = Color3.fromRGB(255, 205, 155) },
        bloom = { intensity = 0.55, size = 22, threshold = 0.88 },
        sunRays = { intensity = 0.18, spread = 1.0 },
        dof = { farIntensity = 0.10, focusDistance = 16, inFocusRadius = 12, nearIntensity = 0.05 },
        atmo = { density = 0.35, offset = 0.10, color = Color3.fromRGB(255, 185, 145), decay = Color3.fromRGB(255, 170, 120), glare = 0.35, haze = 1.5 },
        exposure = -0.2,
    },
    [7] = {
        cc = { brightness = 0.05, contrast = 0.10, saturation = 0.15, tint = Color3.fromRGB(255, 240, 220) },
        bloom = { intensity = 0.60, size = 24, threshold = 0.86 },
        sunRays = { intensity = 0.15, spread = 1.0 },
        dof = { farIntensity = 0.08, focusDistance = 18, inFocusRadius = 14, nearIntensity = 0.05 },
        atmo = { density = 0.32, offset = 0.15, color = Color3.fromRGB(220, 230, 250), decay = Color3.fromRGB(200, 220, 240), glare = 0.30, haze = 1.2 },
        exposure = 0.0,
    },
    [12] = {
        cc = { brightness = 0.08, contrast = 0.08, saturation = 0.20, tint = Color3.fromRGB(255, 252, 245) },
        bloom = { intensity = 0.70, size = 26, threshold = 0.85 },
        sunRays = { intensity = 0.12, spread = 1.1 },
        dof = { farIntensity = 0.06, focusDistance = 20, inFocusRadius = 16, nearIntensity = 0.04 },
        atmo = { density = 0.28, offset = 0.20, color = Color3.fromRGB(200, 220, 255), decay = Color3.fromRGB(180, 200, 240), glare = 0.25, haze = 1.0 },
        exposure = 0.3,
    },
    [17] = {
        cc = { brightness = 0.05, contrast = 0.10, saturation = 0.15, tint = Color3.fromRGB(255, 235, 215) },
        bloom = { intensity = 0.60, size = 24, threshold = 0.87 },
        sunRays = { intensity = 0.18, spread = 1.0 },
        dof = { farIntensity = 0.08, focusDistance = 18, inFocusRadius = 14, nearIntensity = 0.05 },
        atmo = { density = 0.32, offset = 0.15, color = Color3.fromRGB(240, 205, 175), decay = Color3.fromRGB(230, 190, 155), glare = 0.30, haze = 1.3 },
        exposure = 0.1,
    },
    [18] = {
        cc = { brightness = 0.00, contrast = 0.15, saturation = 0.05, tint = Color3.fromRGB(255, 180, 130) },
        bloom = { intensity = 0.55, size = 22, threshold = 0.88 },
        sunRays = { intensity = 0.25, spread = 1.0 },
        dof = { farIntensity = 0.10, focusDistance = 16, inFocusRadius = 12, nearIntensity = 0.06 },
        atmo = { density = 0.36, offset = 0.10, color = Color3.fromRGB(255, 160, 120), decay = Color3.fromRGB(255, 140, 100), glare = 0.40, haze = 1.6 },
        exposure = -0.2,
    },
    [19] = {
        cc = { brightness = -0.08, contrast = 0.20, saturation = -0.05, tint = Color3.fromRGB(180, 130, 165) },
        bloom = { intensity = 0.35, size = 20, threshold = 0.92 },
        sunRays = { intensity = 0.08, spread = 0.7 },
        dof = { farIntensity = 0.12, focusDistance = 14, inFocusRadius = 10, nearIntensity = 0.08 },
        atmo = { density = 0.40, offset = 0.05, color = Color3.fromRGB(120, 80, 135), decay = Color3.fromRGB(150, 100, 160), glare = 0.15, haze = 2.0 },
        exposure = -0.6,
    },
    [24] = {
        cc = { brightness = -0.15, contrast = 0.25, saturation = -0.30, tint = Color3.fromRGB(70, 90, 170) },
        bloom = { intensity = 0.15, size = 18, threshold = 0.95 },
        sunRays = { intensity = 0.0, spread = 0.5 },
        dof = { farIntensity = 0.15, focusDistance = 12, inFocusRadius = 8, nearIntensity = 0.10 },
        atmo = { density = 0.42, offset = 0.00, color = Color3.fromRGB(25, 30, 65), decay = Color3.fromRGB(40, 50, 95), glare = 0.00, haze = 2.5 },
        exposure = -1.0,
    },
}

local function getSurrounding(clockTime)
    for i = 1, #TIMES - 1 do
        if clockTime >= TIMES[i] and clockTime < TIMES[i + 1] then
            return TIMES[i], TIMES[i + 1]
        end
    end
    return 0, 24
end

local function blend(k1, k2, a)
    return {
        cc = {
            brightness = lerp(k1.cc.brightness, k2.cc.brightness, a),
            contrast = lerp(k1.cc.contrast, k2.cc.contrast, a),
            saturation = lerp(k1.cc.saturation, k2.cc.saturation, a),
            tint = lerpColor(k1.cc.tint, k2.cc.tint, a),
        },
        bloom = {
            intensity = lerp(k1.bloom.intensity, k2.bloom.intensity, a),
            size = lerp(k1.bloom.size, k2.bloom.size, a),
            threshold = lerp(k1.bloom.threshold, k2.bloom.threshold, a),
        },
        sunRays = {
            intensity = lerp(k1.sunRays.intensity, k2.sunRays.intensity, a),
            spread = lerp(k1.sunRays.spread, k2.sunRays.spread, a),
        },
        dof = {
            farIntensity = lerp(k1.dof.farIntensity, k2.dof.farIntensity, a),
            focusDistance = lerp(k1.dof.focusDistance, k2.dof.focusDistance, a),
            inFocusRadius = lerp(k1.dof.inFocusRadius, k2.dof.inFocusRadius, a),
            nearIntensity = lerp(k1.dof.nearIntensity, k2.dof.nearIntensity, a),
        },
        atmo = {
            density = lerp(k1.atmo.density, k2.atmo.density, a),
            offset = lerp(k1.atmo.offset, k2.atmo.offset, a),
            color = lerpColor(k1.atmo.color, k2.atmo.color, a),
            decay = lerpColor(k1.atmo.decay, k2.atmo.decay, a),
            glare = lerp(k1.atmo.glare, k2.atmo.glare, a),
            haze = lerp(k1.atmo.haze, k2.atmo.haze, a),
        },
        exposure = lerp(k1.exposure, k2.exposure, a),
    }
end

local function ensure(className, name)
    local existing = Lighting:FindFirstChild(name)
    if existing and existing:IsA(className) then
        return existing
    end
    local effect = Instance.new(className)
    effect.Name = name
    effect.Parent = Lighting
    return effect
end

local cc = ensure("ColorCorrectionEffect", "AdvShaders_CC")
local bloom = ensure("BloomEffect", "AdvShaders_Bloom")
local sunRays = ensure("SunRaysEffect", "AdvShaders_SunRays")
local dof = ensure("DepthOfFieldEffect", "AdvShaders_DOF")

local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
if not atmo then
    atmo = Instance.new("Atmosphere")
    atmo.Name = "AdvShaders_Atmosphere"
    atmo.Parent = Lighting
end

local function apply(data)
    cc.Brightness = data.cc.brightness
    cc.Contrast = data.cc.contrast
    cc.Saturation = data.cc.saturation
    cc.TintColor = data.cc.tint

    bloom.Intensity = data.bloom.intensity
    bloom.Size = data.bloom.size
    bloom.Threshold = data.bloom.threshold

    sunRays.Intensity = data.sunRays.intensity
    sunRays.Spread = data.sunRays.spread

    dof.FarIntensity = data.dof.farIntensity
    dof.FocusDistance = data.dof.focusDistance
    dof.InFocusRadius = data.dof.inFocusRadius
    dof.NearIntensity = data.dof.nearIntensity

    atmo.Density = data.atmo.density
    atmo.Offset = data.atmo.offset
    atmo.Color = data.atmo.color
    atmo.Decay = data.atmo.decay
    atmo.Glare = data.atmo.glare
    atmo.Haze = data.atmo.haze

    Lighting.ExposureCompensation = data.exposure
end

local lastUpdate = 0

local function update()
    local now = os.clock()
    if now - lastUpdate < UPDATE_INTERVAL then
        return
    end
    lastUpdate = now

    local clockTime = Lighting.ClockTime
    if clockTime < 0 then clockTime += 24 end
    if clockTime >= 24 then clockTime -= 24 end

    local lower, upper = getSurrounding(clockTime)
    local k1, k2 = KEYFRAMES[lower], KEYFRAMES[upper]
    local alpha = (upper > lower) and ((clockTime - lower) / (upper - lower)) or 0

    apply(blend(k1, k2, math.clamp(alpha, 0, 1)))
end

update()
RunService.Heartbeat:Connect(update)
