-- Hell Atmosphere Shader (Client-Side Luau Script)
-- Author: fall-debug
-- Commands: /hell on | /hell off | /hell toggle

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local isHellActive = false

-- Backup original lighting properties & children
local OriginalLighting = {
    ClockTime = Lighting.ClockTime,
    Brightness = Lighting.Brightness,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    ColorShift_Top = Lighting.ColorShift_Top,
    ColorShift_Bottom = Lighting.ColorShift_Bottom,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    FogColor = Lighting.FogColor,
    GlobalShadows = Lighting.GlobalShadows
}

local OriginalChildren = {}
for _, child in ipairs(Lighting:GetChildren()) do
    if child:IsA("Atmosphere") or child:IsA("ColorCorrectionEffect") or child:IsA("BloomEffect") or child:IsA("Sky") then
        table.insert(OriginalChildren, child:Clone())
    end
end

local function clearCustomEffects()
    for _, child in ipairs(Lighting:GetChildren()) do
        if child:IsA("Atmosphere") or child:IsA("ColorCorrectionEffect") or child:IsA("BloomEffect") or child:IsA("Sky") then
            child:Destroy()
        end
    end
end

local function enableHell()
    if isHellActive then return end
    isHellActive = true

    clearCustomEffects()

    -- 1. Pencahayaan Dasar (Gelap & Kontras Tinggi)
    Lighting.ClockTime = 0
    Lighting.Brightness = 0.2
    Lighting.Ambient = Color3.fromRGB(15, 0, 0)
    Lighting.OutdoorAmbient = Color3.fromRGB(25, 0, 0)
    Lighting.ColorShift_Top = Color3.fromRGB(255, 20, 20)
    Lighting.ColorShift_Bottom = Color3.fromRGB(40, 0, 0)
    Lighting.FogEnd = 250
    Lighting.FogStart = 20
    Lighting.FogColor = Color3.fromRGB(120, 10, 10)
    Lighting.GlobalShadows = true

    -- 2. Kabut Atmosfer Merah Darah
    local atmosphere = Instance.new("Atmosphere")
    atmosphere.Name = "HellAtmosphere"
    atmosphere.Density = 0.55
    atmosphere.Offset = 0.1
    atmosphere.Color = Color3.fromRGB(180, 15, 15)
    atmosphere.Decay = Color3.fromRGB(40, 0, 0)
    atmosphere.Glare = 0.5
    atmosphere.Haze = 6
    atmosphere.Parent = Lighting

    -- 3. Color Correction untuk Efek Siluet & Kontras Ekstrem
    local colorCorrection = Instance.new("ColorCorrectionEffect")
    colorCorrection.Name = "HellColorCorrection"
    colorCorrection.Brightness = -0.15
    colorCorrection.Contrast = 0.65
    colorCorrection.Saturation = 0.4
    colorCorrection.TintColor = Color3.fromRGB(255, 60, 60)
    colorCorrection.Parent = Lighting

    -- 4. Bloom Effect untuk Objek Menyala/Neon
    local bloom = Instance.new("BloomEffect")
    bloom.Name = "HellBloom"
    bloom.Intensity = 1.2
    bloom.Size = 24
    bloom.Threshold = 0.9
    bloom.Parent = Lighting

    print("[HellShader] Atmosfer neraka AKTIF.")
end

local function disableHell()
    if not isHellActive then return end
    isHellActive = false

    clearCustomEffects()

    -- Kembalikan pengaturan awal server
    for prop, val in pairs(OriginalLighting) do
        Lighting[prop] = val
    end

    for _, clonedChild in ipairs(OriginalChildren) do
        clonedChild:Clone().Parent = Lighting
    end

    print("[HellShader] Pencahayaan kembali NORMAL.")
end

local function toggleHell()
    if isHellActive then
        disableHell()
    else
        enableHell()
    end
end

-- Chat Command Listener
LocalPlayer.Chatted:Connect(function(msg)
    local cmd = string.lower(msg)
    if cmd == "/hell on" or cmd == "/hell" then
        enableHell()
    elseif cmd == "/hell off" or cmd == "/unhell" then
        disableHell()
    elseif cmd == "/hell toggle" then
        toggleHell()
    end
end)

-- Aktifkan otomatis saat script dijalankan
enableHell()
