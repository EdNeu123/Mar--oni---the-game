-- Regras compartilhadas de MARÉ ONI (Atlas v13 + macro v2):
-- construções por terreno (Civ6), Favor e poderes de comandante (AoM) e limites macro.

local Rules = {}

Rules.MaxAttacks = 3
Rules.RecruitCost = 40
Rules.RecruitTroops = 25
Rules.BaseCapacity = 300
Rules.FavorCap = 100
Rules.Tick = 5

Rules.BuildingOrder = { "Quartel", "Mercado", "Fortaleza", "Estaleiro", "Santuario" }

Rules.Buildings = {
    Quartel = {
        id = "Quartel",
        label = "Quartel",
        glyph = "⚔",
        cost = 120,
        any = true,
        effect = "+40 cap. e +2 tropas/pulso",
        terrainDesc = "Qualquer terreno",
    },
    Mercado = {
        id = "Mercado",
        label = "Mercado",
        glyph = "◆",
        cost = 100,
        biomes = { Prado = true, Outono = true },
        effect = "+6 Provisões/pulso (+9 em porto)",
        terrainDesc = "Prado ou Outono",
    },
    Fortaleza = {
        id = "Fortaleza",
        label = "Fortaleza",
        glyph = "▲",
        cost = 140,
        biomes = { Geada = true, Cinzas = true },
        capital = true,
        effect = "Defesa ×1,35",
        terrainDesc = "Geada, Cinzas ou Capital",
    },
    Estaleiro = {
        id = "Estaleiro",
        label = "Estaleiro",
        glyph = "⛵",
        cost = 110,
        dock = true,
        effect = "Rota naval 30% mais rápida",
        terrainDesc = "Requer porto",
    },
    Santuario = {
        id = "Santuario",
        label = "Santuário",
        glyph = "◈",
        cost = 90,
        biomes = { Brejo = true, Cedro = true },
        effect = "+1 Favor/pulso",
        terrainDesc = "Brejo ou Cedro",
    },
}

function Rules.CanBuild(buildingId, spec, biome)
    local b = Rules.Buildings[buildingId]
    if not b or not spec then
        return false, "Construção inválida"
    end
    if b.any then
        return true, "Permitido"
    end
    if b.dock then
        if spec.dock ~= nil then
            return true, "Porto disponível"
        end
        return false, "Requer porto"
    end
    if b.capital and spec.capital then
        return true, "Capital"
    end
    if b.biomes and biome and b.biomes[biome] then
        return true, "Bioma compatível"
    end
    return false, "Exige " .. (b.terrainDesc or "terreno próprio")
end

Rules.Powers = {
    Oeste = {
        id = "Investida",
        commander = "Yasumasa",
        label = "Investida Oni",
        cost = 35,
        cooldown = 60,
        mult = 1.3,
        speed = 0.75,
        desc = "Próximo ataque causa +30% de poder e viaja 25% mais rápido.",
    },
    Leste = {
        id = "Estandarte",
        commander = "Tomotsugu",
        label = "Estandarte da Linha",
        cost = 35,
        cooldown = 60,
        mult = 1.5,
        duration = 45,
        desc = "Protege uma província aliada com +50% de defesa por 45s.",
    },
}

return Rules
