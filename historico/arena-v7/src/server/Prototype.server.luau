local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.MareOni.Config)
local Map = require(script.Parent.Map)

Players.CharacterAutoLoads = false
local preview = workspace:FindFirstChild("MareOniMapPreview")
if preview then preview:Destroy() end
local running = Instance.new("Folder", workspace)
running.Name = "MareOniRuntime"
local world = Map.Build(Config, running)
local squadsFolder = Instance.new("Model")
squadsFolder.Name = "Squads"
squadsFolder.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
squadsFolder.Parent = running
local gameState = Instance.new("Folder", ReplicatedStorage.MareOni)
gameState.Name = "PrototypeState"
local orderEvent = Instance.new("RemoteEvent", gameState)
orderEvent.Name = "Order"

local squads, owners, capture, funds, factions, lastOrder = {}, {}, {}, {}, {}, {}
local factionCount = {Oeste = 0, Leste = 0}
local score = {Oeste = 0, Leste = 0}
local supply = {}
local alive = true
local sequence = 0
local neutral = Color3.fromRGB(124,126,112)
for id, province in Config.Provinces do
    owners[id] = province.home or ""
    capture[id] = {faction = "", seconds = 0}
end

local function calculateSupply()
    for faction in Config.Factions do
        supply[faction] = Config.GetSupply(faction, owners)
    end
    for id, node in world.Provinces:GetChildren() do
        local key = node.Name
        local owner = owners[key]
        node:SetAttribute("Supplied", owner ~= "" and supply[owner][key] == true)
    end
end
calculateSupply()

local function report(player, message)
    player:SetAttribute("MareNotice", message)
end

local function count(player)
    local current = 0
    for _, squad in squads do
        if squad.owner == player then current += 1 end
    end
    return current
end

local function spawnSquad(player, troop, province)
    sequence += 1
    local data = Config.Troops[troop]
    local base = world.Provinces[province].Position
    local offset = sequence % 3 - 1
    local token = Instance.new("Part")
    token.Name = "Esquadrao_" .. sequence
    token.Size = troop == "Archer" and Vector3.new(7,4,7) or Vector3.new(10,5,8)
    token.Position = base + Vector3.new(offset*9, 5, (sequence%2)*10-5)
    token.Color = Config.Factions[factions[player]]
    token.Material = troop == "Archer" and Enum.Material.Wood or Enum.Material.Metal
    token.Anchored = true
    token.CanCollide = false
    token:SetAttribute("OwnerUserId", player.UserId)
    token:SetAttribute("Troop", data.label)
    token:SetAttribute("Health", data.health)
    token:SetAttribute("Province", province)
    token.Parent = squadsFolder
    squads[token] = {owner=player, faction=factions[player], data=data, province=province, hp=data.health}
end

local function addPlayer(player)
    if factions[player] then return end
    local faction = factionCount.Oeste <= factionCount.Leste and "Oeste" or "Leste"
    factionCount[faction] += 1
    factions[player] = faction
    funds[player] = Config.StartingFunds
    player:SetAttribute("MareFaction", faction)
    player:SetAttribute("MareFunds", funds[player])
    spawnSquad(player, "Infantry", faction)
    spawnSquad(player, "Archer", faction)
    report(player, "Selecione um esquadrão e ordene um avanço.")
end

Players.PlayerAdded:Connect(addPlayer)
for _, player in Players:GetPlayers() do addPlayer(player) end

Players.PlayerRemoving:Connect(function(player)
    local faction = factions[player]
    if faction then factionCount[faction] -= 1 end
    for token, squad in squads do
        if squad.owner == player then
            squads[token] = nil
            token:Destroy()
        end
    end
    factions[player], funds[player], lastOrder[player] = nil, nil, nil
end)

orderEvent.OnServerEvent:Connect(function(player, action, target, province)
    local faction = factions[player]
    if not alive or not faction or typeof(action) ~= "string" or typeof(province) ~= "string" then return end
    local now = os.clock()
    if now - (lastOrder[player] or 0) < .12 then return end
    lastOrder[player] = now
    local definition = Config.Provinces[province]
    if not definition then return end
    if action == "Move" then
        if typeof(target) ~= "Instance" then return end
        local squad = squads[target]
        if not squad or squad.owner ~= player then return end
        if squad.destination then report(player,"Aguarde o fim da travessia."); return end
        if not table.find(Config.Provinces[squad.province].links, province) then
            report(player, "Escolha uma província ligada pela estrada."); return
        end
        squad.destination = province
        target:SetAttribute("Destination", province)
        report(player, "Marchando para " .. definition.label)
    elseif action == "Recruit" and typeof(target) == "string" then
        local troop = Config.Troops[target]
        if not troop then return end
        if owners[province] ~= faction or not supply[faction][province] then
            report(player, "Recrute em um posto aliado abastecido."); return
        end
        if funds[player] < troop.cost or count(player) >= Config.Capacity then
            report(player, "Capacidade ou Provisões insuficientes."); return
        end
        funds[player] -= troop.cost
        player:SetAttribute("MareFunds", funds[player])
        spawnSquad(player, target, province)
        report(player, troop.label .. " recrutado em " .. definition.label)
    end
end)

local function updateMovement(dt)
    for token, squad in squads do
        local goal = squad.destination
        if goal then
            local node = world.Provinces[goal]
            local lane = (math.abs(squad.owner.UserId) % 3 - 1) * 6
            local target = node.Position + Vector3.new(lane, 5, squad.data.range > 20 and 9 or -6)
            local offset = target - token.Position
            if offset.Magnitude <= squad.data.speed * dt then
                token.Position = target
                squad.province, squad.destination = goal, nil
                token:SetAttribute("Province", goal)
                token:SetAttribute("Destination", nil)
            else
                token.Position += offset.Unit * squad.data.speed * dt
            end
        end
    end
end

local function updateCapture(dt)
    local present = {}
    local changed = false
    for _, squad in squads do
        if not squad.destination then
            local area = present[squad.province] or {}
            area[squad.faction] = true
            present[squad.province] = area
        end
    end
    for id, node in world.Provinces:GetChildren() do
        local key = node.Name
        if not Config.Provinces[key].home then
            local area = present[key] or {}
            local trend = capture[key]
            local faction = area.Oeste and not area.Leste and "Oeste" or area.Leste and not area.Oeste and "Leste" or ""
            if faction ~= "" and faction ~= owners[key] then
                if faction ~= trend.faction then trend.faction, trend.seconds = faction, 0 end
                trend.seconds += dt
                if trend.seconds >= Config.CaptureSeconds then
                    owners[key] = faction
                    node:SetAttribute("Owner", faction)
                    node.Color = Config.Factions[faction]
                    trend.faction, trend.seconds = "", 0
                    changed = true
                end
            elseif not (area.Oeste and area.Leste) then
                trend.seconds = math.max(0, trend.seconds - dt)
            end
            node:SetAttribute("Capture", math.floor(trend.seconds / Config.CaptureSeconds * 100))
            node:SetAttribute("Contested", area.Oeste == true and area.Leste == true)
        end
    end
    if changed then calculateSupply() end
end

local function resolveCombat()
    local damage = {}
    for token, squad in squads do
        if not squad.destination then
            local nearest, best = nil, squad.data.range
            for other, opponent in squads do
                if squad.faction ~= opponent.faction then
                    local distance = (token.Position - other.Position).Magnitude
                    if distance < best then nearest, best = other, distance end
                end
            end
            if nearest then damage[nearest] = (damage[nearest] or 0) + squad.data.damage end
        end
    end
    for token, value in damage do
        local squad = squads[token]
        squad.hp -= value
        token:SetAttribute("Health", math.max(0, squad.hp))
        if squad.hp <= 0 then
            squads[token] = nil
            token:Destroy()
        end
    end
end

gameState:SetAttribute("ScoreOeste", 0)
gameState:SetAttribute("ScoreLeste", 0)
gameState:SetAttribute("Seconds", Config.RoundSeconds)
local clock, combatClock = 0, 0
local previousSecond = 0
while alive do
    local dt = math.min(task.wait(.15), .5)
    if next(factions) == nil then continue end
    clock += dt
    combatClock += dt
    updateMovement(dt)
    if combatClock >= 1 then
        combatClock -= 1
        resolveCombat()
    end
    updateCapture(dt)
    local second = math.floor(clock)
    if second ~= previousSecond then
        gameState:SetAttribute("Seconds", math.max(0, Config.RoundSeconds - second))
        local production = second % 15 == 0
        local points = second % 30 == 0
        if production then
            for player, faction in factions do
                local bonus = 0
                for key in supply[faction] do
                    if not Config.Provinces[key].home then bonus += 5 end
                end
                funds[player] += 20 + math.min(15, bonus)
                player:SetAttribute("MareFunds", funds[player])
            end
        end
        if points then
            for faction in score do
                for key in supply[faction] do
                    if not Config.Provinces[key].home and not world.Provinces[key]:GetAttribute("Contested") then
                        score[faction] += 1
                    end
                end
                gameState:SetAttribute("Score" .. faction, score[faction])
            end
        end
        previousSecond = second
    end
    if second >= Config.RoundSeconds then
        alive = false
        gameState:SetAttribute("Result", score.Oeste == score.Leste and "Empate" or score.Oeste > score.Leste and "Vitória Oeste" or "Vitória Leste")
    end
end
