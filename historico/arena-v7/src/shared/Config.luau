local Config = {}

Config.RoundSeconds = 1200
Config.CaptureSeconds = 12
Config.StartingFunds = 200
Config.Capacity = 4
Config.ProvinceOrder = {"Oeste", "Farol", "Ponte", "Bosque", "Leste"}
Config.Factions = {
    Oeste = Color3.fromRGB(82, 171, 215),
    Leste = Color3.fromRGB(239, 148, 78),
}
Config.Provinces = {
    Oeste = {label = "Capital Oeste", x = -135, z = 0, home = "Oeste", links = {"Farol", "Ponte"}},
    Farol = {label = "A · Farol", x = -45, z = -77, links = {"Oeste", "Ponte"}},
    Ponte = {label = "B · Ponte dos Sinos", x = 0, z = 0, links = {"Oeste", "Farol", "Bosque", "Leste"}},
    Bosque = {label = "C · Bosque", x = 45, z = 77, links = {"Ponte", "Leste"}},
    Leste = {label = "Capital Leste", x = 135, z = 0, home = "Leste", links = {"Ponte", "Bosque"}},
}
Config.Troops = {
    Infantry = {label = "Infantaria", cost = 65, health = 100, range = 13, damage = 13, speed = 23},
    Archer = {label = "Arqueiros", cost = 75, health = 65, range = 34, damage = 11, speed = 21},
}

function Config.GetSupply(faction, owners)
    local connected = {}
    if owners[faction] ~= faction then
        return connected
    end
    local queue = {faction}
    connected[faction] = true
    local index = 1
    while index <= #queue do
        local key = queue[index]
        index += 1
        for _, neighbor in Config.Provinces[key].links do
            if owners[neighbor] == faction and not connected[neighbor] then
                connected[neighbor] = true
                table.insert(queue, neighbor)
            end
        end
    end
    return connected
end

return Config
