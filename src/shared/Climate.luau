local Lighting = game:GetService("Lighting")
local Climate = {}
local profiles = {
    Atlas = { "Vista geral", 0.008, 0, 0, 0 },
    Prado = { "Céu aberto", 0.014, 0, 0, 0 },
    Cedro = { "Bruma costeira", 0.020, 0, 0, 0 },
    Brejo = { "Névoa do brejo", 0.024, 0, 0, 0 },
    Geada = { "Vento glacial", 0.018, 0, 0, 0 },
    Outono = { "Luz de outono", 0.014, 0, 0, 0 },
    Cinzas = { "Nuvens de cinzas", 0.022, 0, 0, 0 },
}

function Climate.Apply(biome, phase)
    local p = profiles[biome] or profiles.Atlas
    local change = biome ~= "Atlas" and (phase or 0) % 3 == 1
    Lighting.ClockTime = biome == "Outono" and 15.0 or 13.8
    Lighting.Brightness = 2.2
    Lighting.EnvironmentSpecularScale = 0.02
    Lighting.EnvironmentDiffuseScale = 0.65
    Lighting.ExposureCompensation = 0.05
    Lighting.Ambient = Color3.fromRGB(156, 162, 152)
    Lighting.OutdoorAmbient = Color3.fromRGB(184, 190, 180)
    Lighting.FogColor = Color3.fromRGB(45, 112, 118)
    Lighting.FogStart = 60000
    Lighting.FogEnd = 120000
    for _, effect in ipairs(Lighting:GetChildren()) do
        if
            effect:IsA("DepthOfFieldEffect")
            or effect:IsA("BloomEffect")
            or effect:IsA("SunRaysEffect")
        then
            effect.Enabled = false
        elseif effect:IsA("Sky") then
            effect.CelestialBodiesShown = false
        end
    end
    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
        or Instance.new("Atmosphere", Lighting)
    atmosphere.Name = "ArDoArquipelago"
    atmosphere.Density = p[2] + (change and 0.004 or 0)
    atmosphere.Offset = 0.5
    atmosphere.Haze = 0
    atmosphere.Glare = 0
    atmosphere.Color = biome == "Outono" and Color3.fromRGB(229, 209, 174)
        or Color3.fromRGB(197, 220, 214)
    atmosphere.Decay = Color3.fromRGB(169, 189, 177)
    local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
        or Instance.new("Clouds", workspace.Terrain)
    clouds.Name = "NuvensRegionais"
    clouds.Cover = 0
    clouds.Density = 0
    clouds.Enabled = false
    return change and (p[1] .. " · céu fechado") or p[1]
end

return Climate
