local Players = game:GetService("Players")
local Replicated = game:GetService("ReplicatedStorage")
local Atlas = require(Replicated.MareOni.Atlas)
local Builder = require(script.Parent.WorldBuilder)

Players.CharacterAutoLoads = false
local expected = workspace:FindFirstChild("MundoMaritimo")
local world = expected or Builder.Build(Atlas, workspace)
world.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local runtime = Instance.new("Model")
runtime.Name = "MareOniRuntime"
runtime.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
runtime.Parent = workspace
local forces = Instance.new("Folder",runtime)
forces.Name = "Forcas"
local remote = Instance.new("RemoteEvent")
remote.Name = "AtlasOrder"
remote.Parent = Replicated.MareOni
local armies, cooldown = {}, {}
local factionCounts = {Oeste=0,Leste=0}
local colors = {Oeste=Color3.fromRGB(102,191,228),Leste=Color3.fromRGB(242,161,91)}

local function notice(player,text)
    player:SetAttribute("AtlasNotice",text)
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
    local marker = Instance.new("Model",forces)
    marker.Name = domain == "Naval" and "Navio de Guerra" or "Esquadrão"
    marker:SetAttribute("OwnerUserId",player.UserId)
    marker:SetAttribute("Faction",faction)
    marker:SetAttribute("Domain",domain)
    marker:SetAttribute("Province",port)
    if domain == "Naval" then
        local origin = Vector3.new(province.dock.X,6,province.dock.Y)
        marker.PrimaryPart = flag(marker,"Casco",origin,Vector3.new(30,12,66),Color3.fromRGB(116,74,45))
        flag(marker,"Vela",origin+Vector3.new(0,31,0),Vector3.new(31,35,3),colors[faction])
    else
        marker.PrimaryPart = flag(marker,"Bandeira",Vector3.new(province.x+70,22,province.z),Vector3.new(36,30,12),colors[faction])
    end
    return marker
end

local function spawnCommander(player)
    if armies[player] then return end
    local faction = factionCounts.Oeste <= factionCounts.Leste and "Oeste" or "Leste"
    factionCounts[faction] += 1
    local port = faction == "Oeste" and "PoentePorto" or "NascentePorto"
    local army = {faction=faction, troop=createForce(player,"Ground",faction,port), ship=createForce(player,"Naval",faction,port), embarked=false}
    armies[player] = army
    player:SetAttribute("InitialPort",port)
    notice(player,"Selecione uma força. Para mudar de ilha, embarque num navio de guerra.")
end

local function removeCommander(player)
    local army = armies[player]
    if not army then return end
    factionCounts[army.faction] -= 1
    armies[player], cooldown[player] = nil, nil
    army.ship:Destroy()
    army.troop:Destroy()
end
Players.PlayerAdded:Connect(spawnCommander)
Players.PlayerRemoving:Connect(removeCommander)
for _, player in ipairs(Players:GetPlayers()) do spawnCommander(player) end

local function move(army, force, destination, speed)
    local offset = destination - force:GetPivot().Position
    if offset.Magnitude < 1 then return end
    local flat = Vector3.new(offset.X,0,offset.Z)
    local facing = flat.Magnitude > 0 and flat.Unit or Vector3.zAxis
    local start = force:GetPivot().Position
    force:PivotTo(CFrame.lookAt(start,start+facing))
    local started = os.clock()
    local duration = offset.Magnitude/speed
    while force.Parent and os.clock()-started < duration do
        local position = start:Lerp(destination,math.clamp((os.clock()-started)/duration,0,1))
        force:PivotTo(CFrame.lookAt(position,position+facing))
        if army.embarked and force == army.ship then army.troop:PivotTo(force:GetPivot()) end
        task.wait(.07)
    end
    if force.Parent then force:PivotTo(CFrame.lookAt(destination,destination+facing)) end
end

remote.OnServerEvent:Connect(function(player, action, force, destination)
    local army = armies[player]
    if not army or (force ~= army.ship and force ~= army.troop) or army.busy then return end
    if os.clock()-(cooldown[player] or 0)<.2 then return end
    cooldown[player]=os.clock()
    local shipPort, troopPort = army.ship:GetAttribute("Province"), army.troop:GetAttribute("Province")
    if action == "Embark" then
        if army.embarked or shipPort ~= troopPort then notice(player,"Reúna o navio e as tropas no mesmo porto."); return end
        army.embarked = true
        army.troop:SetAttribute("Embarked",true)
        army.troop.PrimaryPart.Transparency=1
        army.troop.PrimaryPart.CanQuery=false
        army.troop:PivotTo(army.ship:GetPivot())
        notice(player,"Tropas embarcadas. Selecione o navio e aponte para outro porto.")
        return
    elseif action == "Land" then
        if not army.embarked then notice(player,"O navio precisa levar tropas para desembarcar."); return end
        local port = Atlas.Provinces[shipPort]
        army.embarked = false
        army.troop:PivotTo(CFrame.new(port.x+70,22,port.z))
        army.troop.PrimaryPart.Transparency=0
        army.troop.PrimaryPart.CanQuery=true
        army.troop:SetAttribute("Province",shipPort)
        army.troop:SetAttribute("Embarked",false)
        notice(player,"Desembarque concluído em "..port.label)
        return
    end
    if action ~= "Move" or typeof(destination) ~= "string" then return end
    local domain = force == army.ship and "Naval" or "Ground"
    local origin = force:GetAttribute("Province")
    local destinationSpec = Atlas.Provinces[destination]
    if (domain=="Ground" and army.embarked) or not Atlas.FindRoute(origin,destination,domain) then
        notice(player,domain=="Ground" and "Marcha bloqueada. Entre ilhas, embarque num navio de guerra." or "Selecione um porto ligado por rota naval.")
        return
    end
    army.busy = true
    if domain=="Naval" then
        local dock=destinationSpec.dock
        notice(player,"Navio a caminho de "..destinationSpec.label)
        move(army,force,Vector3.new(dock.X,6,dock.Y),155)
        if army.embarked then army.troop:SetAttribute("Province",destination) end
    else
        notice(player,"Marcha terrestre para "..destinationSpec.label)
        move(army,force,Vector3.new(destinationSpec.x+70,22,destinationSpec.z),128)
    end
    if armies[player] == army then
        force:SetAttribute("Province",destination)
        army.busy = false
        notice(player,"Chegada a "..destinationSpec.label)
    end
end)
