local Players = game:GetService("Players")
local Replicated = game:GetService("ReplicatedStorage")
local Atlas = require(Replicated.MareOni.Atlas)
local Builder = require(script.Parent.WorldBuilder)
local Climate = require(Replicated.MareOni.Climate)

Players.CharacterAutoLoads = false
local expected = workspace:FindFirstChild("MundoMaritimo")
local world = expected or Builder.Build(Atlas, workspace)
world.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
Climate.Apply("Atlas", 0)
world:SetAttribute("WeatherPhase", 0)
task.spawn(function()
    local phase = 0
    while world.Parent do
        task.wait(130)
        phase += 1
        world:SetAttribute("WeatherPhase", phase)
    end
end)
local runtime = Instance.new("Model")
runtime.Name = "MareOniRuntime"
runtime.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
runtime.Parent = workspace
local forces = Instance.new("Folder", runtime)
forces.Name = "Forcas"
local remote = Instance.new("RemoteEvent")
remote.Name = "AtlasOrder"
remote.Parent = Replicated.MareOni
local armies, cooldown = {}, {}
local factionCounts = { Oeste = 0, Leste = 0 }
local colors = { Oeste = Color3.fromRGB(80, 169, 220), Leste = Color3.fromRGB(214, 118, 77) }
local navSurface = RaycastParams.new()
navSurface.FilterType = Enum.RaycastFilterType.Include
navSurface.FilterDescendantsInstances = { world.MassasDeTerra }
local function groundPosition(x, z)
    local hit = workspace:Raycast(Vector3.new(x, 500, z), Vector3.new(0, -550, 0), navSurface)
    return Vector3.new(x, (hit and hit.Position.Y or 4) + 20, z)
end
local function paint(id, faction)
    local region = world.Provincias[id]
    region:SetAttribute("Owner", faction)
    region.Color = colors[faction]
    Builder.PaintProvince(Atlas, world, id, colors[faction])
end
for faction, island in pairs({ Oeste = "Poente", Leste = "Nascente" }) do
    paint(island .. "Interior", faction)
    paint(Atlas.Starts[island], faction)
end

local function notice(player, text)
    player:SetAttribute("AtlasNotice", text)
end

local function flag(model, name, position, size, color)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Color = color
    part.Anchored = true
    part.CanCollide = false
    part.Parent = model
    return part
end

local function createForce(player, domain, faction, port)
    local province = Atlas.Provinces[port]
    local marker = Instance.new("Model", forces)
    marker.Name = domain == "Naval" and "Navio de Guerra" or "Esquadrão"
    marker:SetAttribute("OwnerUserId", player.UserId)
    marker:SetAttribute("Faction", faction)
    marker:SetAttribute("Domain", domain)
    marker:SetAttribute("Province", port)
    if domain == "Naval" then
        local origin = Vector3.new(province.dock.X, 6, province.dock.Y)
        marker.PrimaryPart =
            flag(marker, "Casco", origin, Vector3.new(30, 12, 66), Color3.fromRGB(116, 74, 45))
        flag(
            marker,
            "Vela",
            origin + Vector3.new(0, 31, 0),
            Vector3.new(31, 35, 3),
            colors[faction]
        )
    else
        marker.PrimaryPart = flag(
            marker,
            "Bandeira",
            groundPosition(province.x + 34, province.z),
            Vector3.new(36, 30, 12),
            colors[faction]
        )
    end
    return marker
end

local function spawnCommander(player)
    if armies[player] then
        return
    end
    local faction = factionCounts.Oeste <= factionCounts.Leste and "Oeste" or "Leste"
    factionCounts[faction] += 1
    local port = Atlas.Starts[faction == "Oeste" and "Poente" or "Nascente"]
    local army = {
        faction = faction,
        troop = createForce(player, "Ground", faction, port),
        ship = createForce(player, "Naval", faction, port),
        embarked = false,
    }
    armies[player] = army
    player:SetAttribute("InitialPort", port)
    notice(player, "Selecione uma força. Para mudar de ilha, embarque num navio de guerra.")
end

local function removeCommander(player)
    local army = armies[player]
    if not army then
        return
    end
    factionCounts[army.faction] -= 1
    armies[player], cooldown[player] = nil, nil
    army.ship:Destroy()
    army.troop:Destroy()
end
Players.PlayerAdded:Connect(spawnCommander)
Players.PlayerRemoving:Connect(removeCommander)
for _, player in ipairs(Players:GetPlayers()) do
    spawnCommander(player)
end

local function move(army, force, destination, speed)
    local offset = destination - force:GetPivot().Position
    if offset.Magnitude < 1 then
        return
    end
    local flat = Vector3.new(offset.X, 0, offset.Z)
    local facing = flat.Magnitude > 0 and flat.Unit or Vector3.zAxis
    local start = force:GetPivot().Position
    force:PivotTo(CFrame.lookAt(start, start + facing))
    local started = os.clock()
    local duration = offset.Magnitude / speed
    while force.Parent and os.clock() - started < duration do
        local position =
            start:Lerp(destination, math.clamp((os.clock() - started) / duration, 0, 1))
        if force == army.troop then
            position = groundPosition(position.X, position.Z)
        end
        force:PivotTo(CFrame.lookAt(position, position + facing))
        if army.embarked and force == army.ship then
            army.troop:PivotTo(force:GetPivot())
        end
        task.wait(0.07)
    end
    if force.Parent then
        force:PivotTo(CFrame.lookAt(destination, destination + facing))
    end
end

remote.OnServerEvent:Connect(function(player, action, force, destination)
    local army = armies[player]
    if not army or (force ~= army.ship and force ~= army.troop) or army.busy then
        return
    end
    if os.clock() - (cooldown[player] or 0) < 0.2 then
        return
    end
    cooldown[player] = os.clock()
    local shipPort, troopPort =
        army.ship:GetAttribute("Province"), army.troop:GetAttribute("Province")
    if action == "Embark" then
        if army.embarked or shipPort ~= troopPort then
            notice(player, "Reúna o navio e as tropas no mesmo porto.")
            return
        end
        army.embarked = true
        army.troop:SetAttribute("Embarked", true)
        army.troop.PrimaryPart.Transparency = 1
        army.troop.PrimaryPart.CanQuery = false
        army.troop:PivotTo(army.ship:GetPivot())
        notice(player, "Tropas embarcadas. Selecione o navio e aponte para outro porto.")
        return
    elseif action == "Land" then
        if not army.embarked then
            notice(player, "O navio precisa levar tropas para desembarcar.")
            return
        end
        local port = Atlas.Provinces[shipPort]
        army.embarked = false
        army.troop:PivotTo(CFrame.new(port.x + 70, 22, port.z))
        army.troop.PrimaryPart.Transparency = 0
        army.troop.PrimaryPart.CanQuery = true
        army.troop:SetAttribute("Province", shipPort)
        army.troop:SetAttribute("Embarked", false)
        notice(player, "Desembarque concluído em " .. port.label)
        return
    end
    if action ~= "Move" or typeof(destination) ~= "string" then
        return
    end
    local domain = force == army.ship and "Naval" or "Ground"
    local origin = force:GetAttribute("Province")
    local destinationSpec = Atlas.Provinces[destination]
    if
        (domain == "Ground" and army.embarked) or not Atlas.FindRoute(origin, destination, domain)
    then
        notice(
            player,
            domain == "Ground" and "Marcha bloqueada. Entre ilhas, embarque num navio de guerra."
                or "Selecione um porto ligado por rota naval."
        )
        return
    end
    army.busy = true
    force:SetAttribute("Sailing", domain == "Naval")
    army.movingGround = domain == "Ground"
    if domain == "Naval" then
        local dock = destinationSpec.dock
        notice(player, "Navio a caminho de " .. destinationSpec.label)
        move(army, force, Vector3.new(dock.X, 6, dock.Y), 310)
        if army.embarked then
            army.troop:SetAttribute("Province", destination)
        end
    else
        notice(player, "Marcha terrestre para " .. destinationSpec.label)
        move(army, force, groundPosition(destinationSpec.x + 34, destinationSpec.z), 230)
    end
    if armies[player] == army then
        force:SetAttribute("Province", destination)
        army.busy = false
        army.movingGround = false
        force:SetAttribute("Sailing", nil)
        notice(player, "Chegada a " .. destinationSpec.label)
    end
end)

local progress = {}
task.spawn(function()
    while true do
        task.wait(0.5)
        local presence = {}
        for _, army in pairs(armies) do
            if not army.embarked and not army.movingGround then
                local at = army.troop:GetAttribute("Province")
                local groups = presence[at] or {}
                groups[army.faction] = true
                presence[at] = groups
            end
        end
        for _, id in ipairs(Atlas.ProvinceOrder) do
            local zone = world.Provincias[id]
            if not Atlas.Provinces[id].capital then
                local teams = presence[id]
                local both = teams and teams.Oeste and teams.Leste
                local faction = not both
                        and teams
                        and (teams.Oeste and "Oeste" or teams.Leste and "Leste")
                    or nil
                local capture = progress[id]
                local owner = zone:GetAttribute("Owner")
                zone:SetAttribute("Contested", both == true)
                if faction and faction ~= owner then
                    if not capture or capture.faction ~= faction then
                        capture = { faction = faction, ticks = 0 }
                        progress[id] = capture
                    end
                    capture.ticks += 1
                    zone:SetAttribute("Capture", math.floor(capture.ticks * 100 / 24))
                    if capture.ticks >= 24 then
                        paint(id, faction)
                        progress[id] = nil
                        zone:SetAttribute("Capture", 0)
                        for player, army in pairs(armies) do
                            if army.faction == faction then
                                notice(
                                    player,
                                    "Domínio estabelecido · " .. Atlas.Provinces[id].label
                                )
                            end
                        end
                    end
                elseif capture and not both then
                    capture.ticks = math.max(0, capture.ticks - 1)
                    zone:SetAttribute("Capture", math.floor(capture.ticks * 100 / 24))
                    if capture.ticks == 0 then
                        progress[id] = nil
                    end
                end
            end
        end
    end
end)
