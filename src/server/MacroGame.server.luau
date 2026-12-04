-- Núcleo macro v2 do MARÉ ONI: múltiplos ataques simultâneos, fila global,
-- construções por terreno (Civ6), Favor e poderes (AoM), ranking e bot Leste.

local Players = game:GetService("Players")
local Replicated = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local shared = Replicated:WaitForChild("MareOni")
local Atlas = require(shared:WaitForChild("Atlas"))
local Rules = require(shared:WaitForChild("Rules"))
local Builder = require(game.ServerScriptService.MareOni.WorldBuilder)

local existingWorld = workspace:FindFirstChild("MundoMaritimo")
if existingWorld and existingWorld:GetAttribute("AtlasVersion") ~= 13 then
    for _, child in ipairs(existingWorld:GetChildren()) do
        child:Destroy()
        task.wait()
    end
    existingWorld:Destroy()
    existingWorld = nil
end
local world = existingWorld or Builder.Build(Atlas, workspace)

Players.CharacterAutoLoads = false
world.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
world:SetAttribute("MatchState", "Running")
world:SetAttribute("MatchSeconds", 2400)
world:SetAttribute("ControlGoal", 79)
world:SetAttribute("Winner", nil)
world:SetAttribute("WeatherPhase", 0)
world:SetAttribute("LastEvent", "")
world:SetAttribute("Rank1", "")
world:SetAttribute("Rank2", "")
world:SetAttribute("Rank3", "")

local oldRuntime = workspace:FindFirstChild("MareOniRuntime")
if oldRuntime then
    oldRuntime:Destroy()
end
local runtime = Instance.new("Model")
runtime.Name = "MareOniRuntime"
runtime.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
runtime.Parent = workspace

local forces = Instance.new("Folder")
forces.Name = "Forcas"
forces.Parent = runtime

local attacksFolder = Instance.new("Folder")
attacksFolder.Name = "Ataques"
attacksFolder.Parent = runtime

for _, name in ipairs({ "MacroOrder", "AtlasOrder" }) do
    local old = shared:FindFirstChild(name)
    if old then
        old:Destroy()
    end
end
local macroRemote = Instance.new("RemoteEvent")
macroRemote.Name = "MacroOrder"
macroRemote.Parent = shared

local legacyRemote = Instance.new("RemoteEvent")
legacyRemote.Name = "AtlasOrder"
legacyRemote.Parent = shared

local colors = {
    Oeste = Color3.fromRGB(80, 169, 220),
    Leste = Color3.fromRGB(214, 118, 77),
    Neutral = Color3.fromRGB(216, 208, 166),
}

local playerActors = {}
local factionCounts = { Oeste = 0, Leste = 0 }
local rateBuckets = {}
local matchSeconds = 2400
local matchState = "Running"
local attackSeq = 0
local eventSeq = 0
local noticeSeq = {}

local function provinceNode(id)
    return world.Provincias:FindFirstChild(id)
end

local function startFor(faction)
    return Atlas.Starts[faction == "Oeste" and "Poente" or "Nascente"]
end

local function publishEvent(text, faction)
    eventSeq += 1
    world:SetAttribute("LastEvent", string.format("%s|%s|%d", text, faction or "Neutral", eventSeq))
end

local function makePlayerActor(player, faction)
    return {
        isBot = false,
        player = player,
        userId = player.UserId,
        name = player.DisplayName,
        faction = faction,
        get = function(_, key)
            return player:GetAttribute(key)
        end,
        set = function(_, key, value)
            player:SetAttribute(key, value)
        end,
        notify = function(_, text)
            local seq = (noticeSeq[player] or 0) + 1
            noticeSeq[player] = seq
            local suffix = string.rep("\u{200B}", (seq % 3) + 1)
            player:SetAttribute("AtlasNoticeSeq", seq)
            player:SetAttribute("AtlasNotice", text .. suffix)
        end,
    }
end

local botStats = {
    Faction = "Leste",
    Troops = 120,
    TroopCapacity = Rules.BaseCapacity,
    Provisions = 240,
    Favor = 20,
    PowerReadyAt = 0,
    PowerArmed = false,
    ActiveAttacks = 0,
    LandPercent = 0,
}

local botActor = {
    isBot = true,
    userId = -901,
    name = "Tomotsugu (bot)",
    faction = "Leste",
    get = function(_, key)
        return botStats[key]
    end,
    set = function(_, key, value)
        botStats[key] = value
    end,
    notify = function(_, text)
        publishEvent(text, "Leste")
    end,
}

local function activeActors()
    local list = {}
    for _, actor in pairs(playerActors) do
        table.insert(list, actor)
    end
    if factionCounts.Leste == 0 then
        table.insert(list, botActor)
    end
    return list
end

local function countActorAttacks(userId)
    local total = 0
    for _, cfg in ipairs(attacksFolder:GetChildren()) do
        if cfg:GetAttribute("OwnerUserId") == userId then
            total += 1
        end
    end
    return total
end

local function isTargeting(userId, targetId)
    for _, cfg in ipairs(attacksFolder:GetChildren()) do
        if cfg:GetAttribute("OwnerUserId") == userId and cfg:GetAttribute("Target") == targetId then
            return true
        end
    end
    return false
end

local function updateContested(targetId)
    local node = provinceNode(targetId)
    if not node then
        return
    end
    local contested = false
    for _, cfg in ipairs(attacksFolder:GetChildren()) do
        if cfg:GetAttribute("Target") == targetId then
            contested = true
            break
        end
    end
    node:SetAttribute("Contested", contested)
end

local function paint(id, faction, garrison)
    local node = provinceNode(id)
    if not node then
        return
    end
    node:SetAttribute("Owner", faction)
    node:SetAttribute("Garrison", garrison)
    node.Color = colors[faction] or colors.Neutral
    Builder.PaintProvince(Atlas, world, id, colors[faction] or colors.Neutral)
end

local function initializeProvinces()
    for id, spec in pairs(Atlas.Provinces) do
        local node = provinceNode(id)
        if node then
            local land = Atlas.Lands[spec.land]
            local neutral = 30 + math.floor(land.rx / 100)
            if spec.dock then
                neutral += 10
            end
            node:SetAttribute("Owner", nil)
            node:SetAttribute("Holder", nil)
            node:SetAttribute("Garrison", neutral)
            node:SetAttribute("Income", spec.capital and 5 or spec.dock and 3 or 2)
            node:SetAttribute("Terrain", land.biome)
            node:SetAttribute("Contested", false)
            node:SetAttribute("Capture", 0)
            node:SetAttribute("Building", nil)
            node:SetAttribute("ShieldUntil", 0)
            node.Color = colors.Neutral
            Builder.PaintProvince(Atlas, world, id, colors.Neutral)
        end
    end
    paint("PoenteInterior", "Oeste", 180)
    paint(Atlas.Starts.Poente, "Oeste", 120)
    paint("NascenteInterior", "Leste", 180)
    paint(Atlas.Starts.Nascente, "Leste", 120)
    if factionCounts.Leste == 0 then
        local eastInt = provinceNode("NascenteInterior")
        local eastStart = provinceNode(Atlas.Starts.Nascente)
        if eastInt then
            eastInt:SetAttribute("Holder", botActor.userId)
        end
        if eastStart then
            eastStart:SetAttribute("Holder", botActor.userId)
        end
    end
end

local function refreshControl()
    local totalWeight, westWeight, eastWeight = 0, 0, 0
    local westCount, eastCount = 0, 0
    local holderWeights = {}

    for id, spec in pairs(Atlas.Provinces) do
        local weight = spec.capital and 3 or spec.dock and 2 or 1
        totalWeight += weight
        local node = provinceNode(id)
        local owner = node and node:GetAttribute("Owner")
        local holder = node and node:GetAttribute("Holder")
        if owner == "Oeste" then
            westWeight += weight
            westCount += 1
        elseif owner == "Leste" then
            eastWeight += weight
            eastCount += 1
        end
        if holder then
            holderWeights[holder] = (holderWeights[holder] or 0) + weight
        end
    end

    local westPercent = math.floor(100 * westWeight / totalWeight + 0.5)
    local eastPercent = math.floor(100 * eastWeight / totalWeight + 0.5)
    world:SetAttribute("OesteControl", westPercent)
    world:SetAttribute("LesteControl", eastPercent)
    world:SetAttribute("OesteProvinces", westCount)
    world:SetAttribute("LesteProvinces", eastCount)

    local ranking = {}
    for _, actor in ipairs(activeActors()) do
        local w = holderWeights[actor.userId] or 0
        local pct = math.floor(1000 * w / totalWeight + 0.5) / 10
        if pct == 0 then
            local count = math.max(1, factionCounts[actor.faction] or 1)
            local facW = actor.faction == "Oeste" and westWeight or eastWeight
            pct = math.floor(1000 * (facW / count) / totalWeight + 0.5) / 10
        end
        actor:set("LandPercent", pct)
        table.insert(ranking, { name = actor.name, faction = actor.faction, pct = pct })
    end

    table.sort(ranking, function(a, b)
        if a.pct ~= b.pct then
            return a.pct > b.pct
        end
        return a.name < b.name
    end)

    for rank = 1, 3 do
        local entry = ranking[rank]
        world:SetAttribute(
            "Rank" .. rank,
            entry and string.format("%s|%s|%.1f", entry.name, entry.faction, entry.pct) or ""
        )
    end

    if matchState == "Running" and math.max(westPercent, eastPercent) >= 79 then
        matchState = "Ended"
        world:SetAttribute("MatchState", matchState)
        world:SetAttribute("Winner", westPercent > eastPercent and "Oeste" or "Leste")
        publishEvent(
            string.format(
                "Vitória de %s por controle mundial!",
                westPercent > eastPercent and "Oeste" or "Leste"
            ),
            westPercent > eastPercent and "Oeste" or "Leste"
        )
    end
end

local function markerPosition(spec)
    local at = spec.dock or Vector2.new(spec.x, spec.z)
    return Vector3.new(at.X, 80, at.Y)
end

local function createMarker(userId, faction, provinceId, domain, labelText)
    local spec = Atlas.Provinces[provinceId]
    local model = Instance.new("Model")
    model.Name = domain == "Ground" and "Comando" or "Expedicao"
    model:SetAttribute("OwnerUserId", userId)
    model:SetAttribute("Faction", faction)
    model:SetAttribute("Domain", domain)
    model:SetAttribute("Province", provinceId)

    local part = Instance.new("Part")
    part.Name = "Marcador"
    part.Size = domain == "Ground" and Vector3.new(26, 20, 12) or Vector3.new(22, 18, 10)
    part.Color = colors[faction] or colors.Neutral
    part.Material = Enum.Material.SmoothPlastic
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = true
    part.CastShadow = false
    part.CFrame = CFrame.new(markerPosition(spec))
    part.Parent = model
    model.PrimaryPart = part

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "Etiqueta"
    billboard.Size = UDim2.fromOffset(160, 26)
    billboard.StudsOffset = Vector3.new(0, 28, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = part

    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Font = Enum.Font.GothamBold
    text.TextSize = 12
    text.TextColor3 = Color3.fromRGB(250, 232, 196)
    text.TextStrokeColor3 = Color3.fromRGB(21, 33, 39)
    text.TextStrokeTransparency = 0.1
    text.Text = labelText
    text.Parent = billboard

    model.Parent = forces
    return model
end

local function chooseOrigin(faction, targetId)
    local bestGround, bestGroundGar = nil, -1
    local bestNaval, bestNavalGar = nil, -1
    for _, id in ipairs(Atlas.ProvinceOrder) do
        local node = provinceNode(id)
        if node and node:GetAttribute("Owner") == faction then
            local gar = node:GetAttribute("Garrison") or 0
            if Atlas.FindRoute(id, targetId, "Ground") then
                if gar > bestGroundGar then
                    bestGround, bestGroundGar = id, gar
                end
            elseif Atlas.FindRoute(id, targetId, "Naval") then
                if gar > bestNavalGar then
                    bestNaval, bestNavalGar = id, gar
                end
            end
        end
    end
    if bestGround then
        return bestGround, false
    end
    if bestNaval then
        return bestNaval, true
    end
    return nil, false
end

local function spawnPlayer(player)
    if playerActors[player] then
        return
    end
    local faction = factionCounts.Oeste <= factionCounts.Leste and "Oeste" or "Leste"
    factionCounts[faction] += 1
    local port = startFor(faction)
    local actor = makePlayerActor(player, faction)
    actor.commandMarker =
        createMarker(player.UserId, faction, port, "Ground", "Comando · " .. faction)
    playerActors[player] = actor

    player:SetAttribute("Faction", faction)
    player:SetAttribute("Troops", 120)
    player:SetAttribute("TroopCapacity", Rules.BaseCapacity)
    player:SetAttribute("Provisions", 240)
    player:SetAttribute("Favor", 20)
    player:SetAttribute("PowerReadyAt", 0)
    player:SetAttribute("PowerArmed", false)
    player:SetAttribute("ActiveAttacks", 0)
    player:SetAttribute("ArmyProvince", port)
    player:SetAttribute("InitialPort", port)
    player:SetAttribute("AttackRatio", 50)
    player:SetAttribute("Attacking", false)

    local interiorId = faction == "Oeste" and "PoenteInterior" or "NascenteInterior"
    for _, pid in ipairs({ interiorId, port }) do
        local node = provinceNode(pid)
        if node and node:GetAttribute("Owner") == faction then
            local holder = node:GetAttribute("Holder")
            if not holder or holder < 0 then
                node:SetAttribute("Holder", player.UserId)
            end
        end
    end

    actor:notify(
        "Comande suas províncias. Clique no mapa para abrir ações, construir ou atacar."
    )
    refreshControl()
end

local function removePlayer(player)
    local actor = playerActors[player]
    if not actor then
        return
    end
    if actor.commandMarker then
        actor.commandMarker:Destroy()
    end
    if factionCounts[actor.faction] and factionCounts[actor.faction] > 0 then
        factionCounts[actor.faction] -= 1
    end
    playerActors[player] = nil
    noticeSeq[player] = nil
    rateBuckets[player] = nil
    refreshControl()
end

local function moveMarker(marker, provinceId, duration)
    local spec = Atlas.Provinces[provinceId]
    local part = marker and marker.PrimaryPart
    if not part or not spec then
        return
    end
    local goal = CFrame.new(markerPosition(spec))
    local tween = TweenService:Create(
        part,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        { CFrame = goal }
    )
    tween:Play()
    tween.Completed:Wait()
end

local function resolveAttack(actor, cfg, marker, sent, target, powered)
    local targetNode = provinceNode(target)
    local targetSpec = Atlas.Provinces[target]
    if targetNode and targetSpec and matchState == "Running" then
        local faction = actor.faction
        if targetNode:GetAttribute("Owner") ~= faction then
            local now = workspace:GetServerTimeNow()
            local defenders = targetNode:GetAttribute("Garrison") or 30
            local baseBonus = targetSpec.capital and 1.25 or targetSpec.dock and 1.12 or 1.05
            local fortMult = targetNode:GetAttribute("Building") == "Fortaleza" and 1.35 or 1
            local shieldUntil = targetNode:GetAttribute("ShieldUntil") or 0
            local shieldMult = shieldUntil > now and 1.5 or 1
            local defensePower = defenders * baseBonus * fortMult * shieldMult
            local attackPower = sent * (0.95 + math.random() * 0.1) * (powered and 1.3 or 1)

            if attackPower > defensePower then
                local survivors = math.max(5, sent - math.floor(defensePower * 0.55))
                paint(target, faction, survivors)
                targetNode:SetAttribute("Holder", actor.userId)
                targetNode:SetAttribute("ShieldUntil", 0)
                local msg = string.format(
                    "%s capturou %s (%d tropas).",
                    actor.name,
                    targetSpec.label,
                    survivors
                )
                actor:notify(msg)
                publishEvent(msg, faction)
            else
                local defendersLeft = math.max(5, defenders - math.floor(attackPower * 0.6))
                targetNode:SetAttribute("Garrison", defendersLeft)
                local refund = math.floor(sent * 0.35)
                local cap = actor:get("TroopCapacity") or Rules.BaseCapacity
                local cur = actor:get("Troops") or 0
                actor:set("Troops", math.min(cap, cur + refund))
                local msg = string.format(
                    "Ataque de %s repelido em %s (%d restantes).",
                    actor.name,
                    targetSpec.label,
                    defendersLeft
                )
                actor:notify(msg)
                if not actor.isBot then
                    publishEvent(msg, faction)
                end
            end
        end
    end

    if cfg and cfg.Parent then
        cfg:Destroy()
    end
    if marker and marker.Parent then
        marker:Destroy()
    end
    local remainingCount = countActorAttacks(actor.userId)
    actor:set("ActiveAttacks", remainingCount)
    actor:set("Attacking", remainingCount > 0)
    updateContested(target)
    refreshControl()
end

local function performAttack(actor, target, ratio)
    if matchState ~= "Running" or type(target) ~= "string" then
        return false
    end
    local targetNode = provinceNode(target)
    local targetSpec = Atlas.Provinces[target]
    if not targetNode or not targetSpec then
        return false
    end
    if targetNode:GetAttribute("Owner") == actor.faction then
        actor:notify("Essa província já pertence à sua facção.")
        return false
    end
    if countActorAttacks(actor.userId) >= Rules.MaxAttacks then
        actor:notify("Limite de 3 ataques simultâneos atingido.")
        return false
    end
    if isTargeting(actor.userId, target) then
        actor:notify("Você já possui um ataque em curso contra " .. targetSpec.label .. ".")
        return false
    end
    local origin, naval = chooseOrigin(actor.faction, target)
    if not origin then
        actor:notify("Sem fronteira com esse alvo. Conquiste uma província vizinha ou um porto.")
        return false
    end
    local troops = actor:get("Troops") or 0
    local clampedRatio = math.clamp(math.floor(tonumber(ratio) or 50), 10, 100)
    local sent = math.floor(troops * clampedRatio / 100)
    if sent < 10 then
        actor:notify("Tropas insuficientes para atacar. Recrute ou reduza o percentual.")
        return false
    end

    local powered = actor:get("PowerArmed") == true
    if powered then
        actor:set("PowerArmed", false)
    end

    actor:set("Troops", troops - sent)
    actor:set("AttackRatio", clampedRatio)

    local originSpec = Atlas.Provinces[origin]
    local originNode = provinceNode(origin)
    local distance = (Vector2.new(originSpec.x, originSpec.z) - Vector2.new(
        targetSpec.x,
        targetSpec.z
    )).Magnitude
    local duration = math.clamp((naval and 7 or 4) + distance / 3500, 4, 15)
    if naval and originNode and originNode:GetAttribute("Building") == "Estaleiro" then
        duration *= 0.7
    end
    if powered then
        duration *= Rules.Powers.Oeste.speed
    end

    attackSeq += 1
    local attackId = string.format("Atk_%d_%d", actor.userId, attackSeq)
    local cfg = Instance.new("Configuration")
    cfg.Name = attackId
    cfg:SetAttribute("Id", attackId)
    cfg:SetAttribute("OwnerUserId", actor.userId)
    cfg:SetAttribute("OwnerName", actor.name)
    cfg:SetAttribute("Faction", actor.faction)
    cfg:SetAttribute("Origin", origin)
    cfg:SetAttribute("Target", target)
    cfg:SetAttribute("Sent", sent)
    cfg:SetAttribute("StartedAt", workspace:GetServerTimeNow())
    cfg:SetAttribute("Duration", duration)
    cfg:SetAttribute("Naval", naval)
    cfg:SetAttribute("Powered", powered)
    cfg.Parent = attacksFolder

    local activeCount = countActorAttacks(actor.userId)
    actor:set("ActiveAttacks", activeCount)
    actor:set("Attacking", true)
    targetNode:SetAttribute("Contested", true)

    local marker = createMarker(
        actor.userId,
        actor.faction,
        origin,
        "Expedicao",
        string.format("%s %d · %s", naval and "⛵" or "⚔", sent, actor.faction)
    )
    marker:SetAttribute("Sailing", naval)

    local msg = string.format(
        "%s atacou %s (%d tropas%s, %ds).",
        actor.name,
        targetSpec.label,
        sent,
        powered and " · Oni" or "",
        math.floor(duration + 0.5)
    )
    actor:notify(msg)
    if actor.isBot or powered then
        publishEvent(msg, actor.faction)
    end

    task.spawn(function()
        moveMarker(marker, target, duration)
        resolveAttack(actor, cfg, marker, sent, target, powered)
    end)
    return true
end

local function performRecruit(actor)
    if matchState ~= "Running" then
        return false
    end
    local provisions = actor:get("Provisions") or 0
    local troops = actor:get("Troops") or 0
    local capacity = actor:get("TroopCapacity") or Rules.BaseCapacity
    if provisions < Rules.RecruitCost then
        actor:notify("Provisões insuficientes. São 40 por recrutamento.")
        return false
    end
    if troops >= capacity then
        actor:notify("Capacidade máxima atingida.")
        return false
    end
    actor:set("Provisions", provisions - Rules.RecruitCost)
    actor:set("Troops", math.min(capacity, troops + Rules.RecruitTroops))
    return true
end

local function performBuild(actor, target, buildingId)
    if matchState ~= "Running" or type(target) ~= "string" or type(buildingId) ~= "string" then
        return false
    end
    local targetNode = provinceNode(target)
    local targetSpec = Atlas.Provinces[target]
    local b = Rules.Buildings[buildingId]
    if not targetNode or not targetSpec or not b then
        return false
    end
    if targetNode:GetAttribute("Owner") ~= actor.faction then
        actor:notify("Só é possível construir em províncias da sua facção.")
        return false
    end
    if targetNode:GetAttribute("Building") ~= nil then
        actor:notify(targetSpec.label .. " já possui uma construção.")
        return false
    end
    local terrain = targetNode:GetAttribute("Terrain") or Atlas.Lands[targetSpec.land].biome
    local allowed, reason = Rules.CanBuild(buildingId, targetSpec, terrain)
    if not allowed then
        actor:notify(reason)
        return false
    end
    local provisions = actor:get("Provisions") or 0
    if provisions < b.cost then
        actor:notify(string.format("Provisões insuficientes (%d necessárias).", b.cost))
        return false
    end
    actor:set("Provisions", provisions - b.cost)
    targetNode:SetAttribute("Building", buildingId)
    if not targetNode:GetAttribute("Holder") then
        targetNode:SetAttribute("Holder", actor.userId)
    end
    if buildingId == "Quartel" then
        local cap = (actor:get("TroopCapacity") or Rules.BaseCapacity) + 40
        actor:set("TroopCapacity", cap)
    end
    local msg = string.format("%s ergueu %s em %s.", actor.name, b.label, targetSpec.label)
    actor:notify(msg)
    publishEvent(msg, actor.faction)
    return true
end

local function performPower(actor, target)
    if matchState ~= "Running" then
        return false
    end
    local spec = Rules.Powers[actor.faction]
    if not spec then
        return false
    end
    local now = workspace:GetServerTimeNow()
    local readyAt = actor:get("PowerReadyAt") or 0
    if now < readyAt then
        actor:notify(string.format("%s em recarga (%ds).", spec.label, math.ceil(readyAt - now)))
        return false
    end
    local favor = actor:get("Favor") or 0
    if favor < spec.cost then
        actor:notify(string.format("Favor insuficiente (%d necessários).", spec.cost))
        return false
    end

    if actor.faction == "Oeste" then
        if actor:get("PowerArmed") == true then
            actor:notify("Investida Oni já está armada para o próximo ataque.")
            return false
        end
        actor:set("Favor", favor - spec.cost)
        actor:set("PowerArmed", true)
        actor:set("PowerReadyAt", now + spec.cooldown)
        local msg = string.format("%s armou %s (+30%% poder)!", actor.name, spec.label)
        actor:notify(msg)
        publishEvent(msg, "Oeste")
        return true
    end

    if type(target) ~= "string" then
        actor:notify("Selecione uma província aliada para erguer o Estandarte.")
        return false
    end
    local targetNode = provinceNode(target)
    local targetSpec = Atlas.Provinces[target]
    if not targetNode or not targetSpec or targetNode:GetAttribute("Owner") ~= "Leste" then
        actor:notify("O Estandarte só pode proteger províncias do Leste.")
        return false
    end
    actor:set("Favor", favor - spec.cost)
    actor:set("PowerReadyAt", now + spec.cooldown)
    targetNode:SetAttribute("ShieldUntil", now + spec.duration)
    local msg = string.format("%s ergueu Estandarte em %s!", actor.name, targetSpec.label)
    actor:notify(msg)
    publishEvent(msg, "Leste")
    return true
end

local function allowRate(player)
    local now = os.clock()
    local bucket = rateBuckets[player]
    if not bucket or now - bucket.start >= 1 then
        rateBuckets[player] = { start = now, count = 1 }
        return true
    end
    if bucket.count >= 4 then
        return false
    end
    bucket.count += 1
    return true
end

macroRemote.OnServerEvent:Connect(function(player, action, arg1, arg2)
    local actor = playerActors[player]
    if not actor or type(action) ~= "string" or not allowRate(player) then
        return
    end
    if action == "Attack" then
        performAttack(actor, arg1, arg2)
    elseif action == "Recruit" then
        performRecruit(actor)
    elseif action == "Build" then
        performBuild(actor, arg1, arg2)
    elseif action == "Power" then
        performPower(actor, arg1)
    end
end)

legacyRemote.OnServerEvent:Connect(function(player, action)
    local actor = playerActors[player]
    if actor and (action == "Move" or action == "Embark" or action == "Land") then
        actor:notify("Use o comando Atacar na barra ou no popup da província.")
    end
end)

Players.PlayerAdded:Connect(spawnPlayer)
Players.PlayerRemoving:Connect(removePlayer)
for _, player in ipairs(Players:GetPlayers()) do
    spawnPlayer(player)
end

initializeProvinces()
refreshControl()

-- Pulso de economia, tropas, capacidade e Favor (5 s)
task.spawn(function()
    while true do
        task.wait(Rules.Tick)
        if matchState ~= "Running" then
            continue
        end
        local actors = activeActors()
        local activeById = {}
        local firstByFaction = {}
        for _, actor in ipairs(actors) do
            activeById[actor.userId] = actor
            if not firstByFaction[actor.faction] then
                firstByFaction[actor.faction] = actor.userId
            end
        end

        local facCounts = { Oeste = 0, Leste = 0 }
        local stats = {}
        for _, actor in ipairs(actors) do
            stats[actor.userId] = { barracks = 0, shrines = 0, marketIncome = 0 }
        end

        for _, id in ipairs(Atlas.ProvinceOrder) do
            local node = provinceNode(id)
            if node then
                local owner = node:GetAttribute("Owner")
                if owner and facCounts[owner] ~= nil then
                    facCounts[owner] += 1
                    local holder = node:GetAttribute("Holder")
                    if
                        not holder
                        or not activeById[holder]
                        or activeById[holder].faction ~= owner
                    then
                        holder = firstByFaction[owner]
                        if holder then
                            node:SetAttribute("Holder", holder)
                        end
                    end
                    local bId = node:GetAttribute("Building")
                    if holder and stats[holder] and bId then
                        if bId == "Quartel" then
                            stats[holder].barracks += 1
                        elseif bId == "Santuario" then
                            stats[holder].shrines += 1
                        elseif bId == "Mercado" then
                            local spec = Atlas.Provinces[id]
                            stats[holder].marketIncome += (spec and spec.dock) and 9 or 6
                        end
                    end
                end
            end
        end

        for _, actor in ipairs(actors) do
            local s = stats[actor.userId]
            local cap = Rules.BaseCapacity + s.barracks * 40
            local prov = actor:get("Provisions") or 0
            local troops = actor:get("Troops") or 0
            local favor = actor:get("Favor") or 0
            local fCount = facCounts[actor.faction] or 0

            actor:set("TroopCapacity", cap)
            actor:set("Provisions", math.min(9999, prov + 10 + fCount * 2 + s.marketIncome))
            actor:set("Troops", math.min(cap, troops + 2 + s.barracks * 2))
            actor:set("Favor", math.min(Rules.FavorCap, favor + 1 + s.shrines))
        end
    end
end)

-- Bot Leste "Normal" (Tomotsugu): ativo enquanto não houver humano no Leste
task.spawn(function()
    while true do
        task.wait(7)
        if matchState ~= "Running" or factionCounts.Leste > 0 then
            continue
        end
        if
            (botActor:get("Provisions") or 0) >= 80
            and (botActor:get("Troops") or 0) < (botActor:get("TroopCapacity") or 300) - 25
        then
            performRecruit(botActor)
        end

        if (botActor:get("Provisions") or 0) >= 160 then
            for _, id in ipairs(Atlas.ProvinceOrder) do
                local node = provinceNode(id)
                local spec = Atlas.Provinces[id]
                if
                    node
                    and spec
                    and node:GetAttribute("Owner") == "Leste"
                    and node:GetAttribute("Building") == nil
                then
                    local terrain = node:GetAttribute("Terrain") or Atlas.Lands[spec.land].biome
                    for _, bId in ipairs({ "Quartel", "Mercado", "Estaleiro", "Fortaleza" }) do
                        if
                            Rules.CanBuild(bId, spec, terrain)
                            and (botActor:get("Provisions") or 0) >= Rules.Buildings[bId].cost
                        then
                            performBuild(botActor, id, bId)
                            break
                        end
                    end
                    break
                end
            end
        end

        local now = workspace:GetServerTimeNow()
        if
            (botActor:get("Favor") or 0) >= Rules.Powers.Leste.cost
            and now >= (botActor:get("PowerReadyAt") or 0)
        then
            for _, id in ipairs(Atlas.ProvinceOrder) do
                local node = provinceNode(id)
                if
                    node
                    and node:GetAttribute("Owner") == "Leste"
                    and node:GetAttribute("Contested") == true
                    and (node:GetAttribute("ShieldUntil") or 0) <= now
                then
                    performPower(botActor, id)
                    break
                end
            end
        end

        local troops = botActor:get("Troops") or 0
        if countActorAttacks(botActor.userId) < 2 and troops >= 45 then
            local bestTarget, bestScore = nil, math.huge
            for _, id in ipairs(Atlas.ProvinceOrder) do
                local node = provinceNode(id)
                local spec = Atlas.Provinces[id]
                if
                    node
                    and spec
                    and node:GetAttribute("Owner") ~= "Leste"
                    and not isTargeting(botActor.userId, id)
                then
                    local origin = chooseOrigin("Leste", id)
                    if origin then
                        local gar = node:GetAttribute("Garrison") or 30
                        local bonus = (spec.capital and 1.25 or spec.dock and 1.12 or 1.05)
                            * (node:GetAttribute("Building") == "Fortaleza" and 1.35 or 1)
                        local estDef = gar * bonus
                        if troops * 0.55 > estDef * 1.05 and estDef < bestScore then
                            bestTarget, bestScore = id, estDef
                        end
                    end
                end
            end
            if bestTarget then
                performAttack(botActor, bestTarget, 55)
            end
        end
    end
end)

-- Relógio de partida e ciclo climático
task.spawn(function()
    local weatherTimer = 0
    while true do
        task.wait(1)
        if matchState == "Running" then
            matchSeconds = math.max(0, matchSeconds - 1)
            world:SetAttribute("MatchSeconds", matchSeconds)
            weatherTimer += 1
            if weatherTimer >= 45 then
                weatherTimer = 0
                world:SetAttribute("WeatherPhase", (world:GetAttribute("WeatherPhase") or 0) + 1)
            end
            if matchSeconds == 0 then
                matchState = "Ended"
                world:SetAttribute("MatchState", matchState)
                local west = world:GetAttribute("OesteControl") or 0
                local east = world:GetAttribute("LesteControl") or 0
                world:SetAttribute(
                    "Winner",
                    west > east and "Oeste" or east > west and "Leste" or "Empate"
                )
            end
        end
    end
end)
