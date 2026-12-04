local Atlas = {}
Atlas.Bounds = Vector2.new(42000, 36000)
Atlas.Lands, Atlas.LandOrder, Atlas.Provinces, Atlas.ProvinceOrder = {}, {}, {}, {}
Atlas.LandRoutes, Atlas.SeaRoutes, Atlas.Starts = {}, {}, {}
Atlas.Biomes = {
    Prado = {
        land = Color3.fromRGB(154, 173, 105),
        high = Color3.fromRGB(174, 169, 121),
        edge = Color3.fromRGB(222, 202, 149),
        tree = Color3.fromRGB(66, 108, 66),
    },
    Geada = {
        land = Color3.fromRGB(194, 208, 194),
        high = Color3.fromRGB(234, 238, 229),
        edge = Color3.fromRGB(210, 217, 203),
        tree = Color3.fromRGB(61, 102, 92),
    },
    Outono = {
        land = Color3.fromRGB(196, 152, 74),
        high = Color3.fromRGB(169, 124, 83),
        edge = Color3.fromRGB(230, 189, 122),
        tree = Color3.fromRGB(192, 96, 46),
    },
    Brejo = {
        land = Color3.fromRGB(122, 145, 92),
        high = Color3.fromRGB(148, 156, 104),
        edge = Color3.fromRGB(184, 178, 118),
        tree = Color3.fromRGB(76, 110, 66),
    },
    Cedro = {
        land = Color3.fromRGB(119, 156, 104),
        high = Color3.fromRGB(143, 171, 122),
        edge = Color3.fromRGB(214, 198, 142),
        tree = Color3.fromRGB(58, 102, 76),
    },
    Cinzas = {
        land = Color3.fromRGB(142, 127, 113),
        high = Color3.fromRGB(176, 156, 140),
        edge = Color3.fromRGB(202, 184, 154),
        tree = Color3.fromRGB(128, 92, 108),
    },
}
-- Id, nome, centro X/Z, raio X/Z, direção da costa e bioma.
-- Escala macro para 50 jogadores: 20 ilhas de tamanhos alternados.
-- A grade é irregular: ilhas pequenas abrem rotas curtas e grandes criam frentes.
local islands = {
    { "Poente", "Basalto do Poente", -16500, -14500, 3400, 2600, 0.42, "Prado" },
    { "Sal", "Ilha do Sal", -4200, -13200, 1800, 1400, 2.1, "Prado" },
    { "Cascatas", "Ilha das Cascatas", 5800, -14800, 2800, 2200, 0.55, "Cedro" },
    { "Nascente", "Trono do Nascente", 16400, -13400, 3000, 2400, 2.8, "Prado" },
    { "Vigilia", "Vigília dos Cedros", -12600, -6300, 2000, 1600, 0.85, "Cedro" },
    { "Sinos", "Ilha dos Sinos", -200, -7700, 3400, 2600, 1.63, "Prado" },
    { "Nacar", "Ilha de Nácar", 9700, -6200, 1900, 1500, 2.2, "Geada" },
    { "Bruma", "Vigia da Bruma", 17800, -7200, 2600, 2000, 0.3, "Geada" },
    { "Tinta", "Ilha da Tinta", -17400, 700, 2800, 2200, 0.13, "Cinzas" },
    { "Junco", "Pântano dos Juncos", -7800, -800, 1700, 1300, 2.8, "Brejo" },
    { "Geada", "Coroa da Geada", 2400, 600, 3200, 2400, 1.17, "Geada" },
    { "Kanetomo", "Corte de Kanetomo", 13600, -900, 2400, 1900, 0.7, "Outono" },
    { "Gralhas", "Ilha das Gralhas", -14800, 6400, 2400, 1900, 2.9, "Cinzas" },
    { "Lirios", "Ilha dos Lírios", -4000, 7000, 3000, 2300, 0.14, "Prado" },
    { "Espuma", "Costa da Espuma", 6700, 6200, 1800, 1400, 2.4, "Cedro" },
    { "Lanternas", "Ilha das Lanternas", 16000, 7000, 3200, 2500, 1.59, "Outono" },
    { "Gaivota", "Pouso das Gaivotas", -16500, 14600, 1900, 1500, 2.2, "Cedro" },
    { "Porcelana", "Enseada de Porcelana", -6000, 14000, 3300, 2600, 2, "Cedro" },
    { "Bordos", "Ilha dos Bordos", 3400, 14700, 2200, 1700, 0.9, "Outono" },
    { "Fornalha", "Fornalha Rubra", 14000, 14000, 2800, 2200, 0.25, "Cinzas" },
}

local function polar(island, angle)
    local n = island.seed
    local wave = 1
        + 0.16 * math.sin(3 * angle + n)
        + 0.105 * math.cos(5 * angle + 2 * n)
        + 0.06 * math.sin(9 * angle + 3 * n)
        + 0.024 * math.cos(14 * angle + n)
    local dx = math.cos(angle) * island.rx * wave
    local dz = math.sin(angle) * island.rz * wave
    local c, s = math.cos(island.turn), math.sin(island.turn)
    return island.center + Vector2.new(dx * c - dz * s, dx * s + dz * c)
end
for i, row in ipairs(islands) do
    local id, label, x, z, rx, rz, turn, biome = table.unpack(row)
    local land = {
        label = label,
        center = Vector2.new(x, z),
        rx = rx,
        rz = rz,
        turn = turn,
        biome = biome,
        seed = i * 0.731,
        coast = {},
    }
    for s = 0, 55 do
        local p = polar(land, s * math.pi / 28)
        table.insert(land.coast, p)
    end
    local minu, maxu = Vector2.new(math.huge, math.huge), Vector2.new(-math.huge, -math.huge)
    for _, p in ipairs(land.coast) do
        minu = Vector2.new(math.min(minu.X, p.X), math.min(minu.Y, p.Y))
        maxu = Vector2.new(math.max(maxu.X, p.X), math.max(maxu.Y, p.Y))
    end
    land.min, land.max = minu, maxu
    Atlas.Lands[id] = land
    table.insert(Atlas.LandOrder, id)
end

function Atlas.Contains(coast, x, z)
    local inside = false
    local previous = coast[#coast]
    for _, vertex in ipairs(coast) do
        if (vertex.Y > z) ~= (previous.Y > z) then
            local cross = (previous.X - vertex.X) * (z - vertex.Y) / (previous.Y - vertex.Y)
                + vertex.X
            if x < cross then
                inside = not inside
            end
        end
        previous = vertex
    end
    return inside
end

function Atlas.LandAt(x, z)
    for _, id in ipairs(Atlas.LandOrder) do
        local l = Atlas.Lands[id]
        if
            x >= l.min.X
            and x <= l.max.X
            and z >= l.min.Y
            and z <= l.max.Y
            and Atlas.Contains(l.coast, x, z)
        then
            return id
        end
    end
end

local function addProvince(id, spec)
    Atlas.Provinces[id] = spec
    table.insert(Atlas.ProvinceOrder, id)
end
for _, id in ipairs(Atlas.LandOrder) do
    local l = Atlas.Lands[id]
    addProvince(id .. "Interior", {
        land = id,
        label = l.label,
        x = l.center.X,
        z = l.center.Y,
        capital = id == "Poente" or id == "Nascente",
    })
    if l.rx >= 2200 then
        local point = l.center:Lerp(l.coast[43], 0.52)
        addProvince(
            id .. "Serra",
            { land = id, label = "Altos de " .. l.label, x = point.X, z = point.Y }
        )
        table.insert(Atlas.LandRoutes, { id .. "Interior", id .. "Serra" })
    end
end

local function getBerth(id, toward)
    local center = Atlas.Lands[id].center
    local direction = (toward - center).Unit
    local low, high = 0, 3600
    for _ = 1, 18 do
        local mid = (low + high) / 2
        local p = center + direction * mid
        if Atlas.LandAt(p.X, p.Y) == id then
            low = mid
        else
            high = mid
        end
    end
    return center + direction * (low * 0.84), center + direction * (low + 115)
end
local function sample(a, b, expected)
    local steps = math.max(16, math.ceil((b - a).Magnitude / 43))
    for i = 0, steps do
        local p = a:Lerp(b, i / steps)
        if Atlas.LandAt(p.X, p.Y) ~= expected then
            return false
        end
    end
    return true
end

local candidates = {}
for ai, a in ipairs(Atlas.LandOrder) do
    for bi = ai + 1, #Atlas.LandOrder do
        local b = Atlas.LandOrder[bi]
        local aLand, bLand = Atlas.Lands[a], Atlas.Lands[b]
        local d = (aLand.center - bLand.center).Magnitude
        if d <= 10500 then
            local aPort, aDock = getBerth(a, bLand.center)
            local bPort, bDock = getBerth(b, aLand.center)
            local dist = (aDock - bDock).Magnitude
            local forward = (bDock - aDock):Dot(bLand.center - aLand.center) > 0
            if forward and dist >= 460 and sample(aDock, bDock, nil) then
                table.insert(candidates, {
                    a = a,
                    b = b,
                    ptA = aPort,
                    ptB = bPort,
                    dockA = aDock,
                    dockB = bDock,
                    d = dist,
                })
            end
        end
    end
end
table.sort(candidates, function(a, b)
    return a.d < b.d
end)
local degree, selected, component = {}, {}, {}
for _, id in ipairs(Atlas.LandOrder) do
    degree[id] = 0
    component[id] = id
end
local function connect(r)
    selected[r] = true
    degree[r.a] += 1
    degree[r.b] += 1
    local function createPort(island, other, point, dock)
        local no = degree[island]
        local key = island .. "Porto" .. no
        local title = Atlas.Lands[island].label
        addProvince(key, {
            land = island,
            label = "Porto · " .. title .. " → " .. Atlas.Lands[other].label,
            x = point.X,
            z = point.Y,
            dock = dock,
        })
        table.insert(Atlas.LandRoutes, { island .. "Interior", key })
        if not Atlas.Starts[island] then
            Atlas.Starts[island] = key
        end
        return key
    end
    table.insert(
        Atlas.SeaRoutes,
        { createPort(r.a, r.b, r.ptA, r.dockA), createPort(r.b, r.a, r.ptB, r.dockB) }
    )
end
for _, r in ipairs(candidates) do
    if component[r.a] ~= component[r.b] then
        local was, current = component[r.b], component[r.a]
        for _, id in ipairs(Atlas.LandOrder) do
            if component[id] == was then
                component[id] = current
            end
        end
        connect(r)
    end
end
for _, r in ipairs(candidates) do
    if #Atlas.SeaRoutes >= 21 then
        break
    end
    if not selected[r] and degree[r.a] < 5 and degree[r.b] < 5 then
        connect(r)
    end
end

function Atlas.FindRoute(from, to, domain)
    local routes = domain == "Naval" and Atlas.SeaRoutes or Atlas.LandRoutes
    for _, r in ipairs(routes) do
        if (r[1] == from and r[2] == to) or (r[2] == from and r[1] == to) then
            return r
        end
    end
end
function Atlas.Validate()
    assert(#Atlas.LandOrder == 20, "O atlas macro precisa de vinte ilhas")
    local origin = component[Atlas.LandOrder[1]]
    for _, id in ipairs(Atlas.LandOrder) do
        local land = Atlas.Lands[id]
        assert(component[id] == origin and degree[id] > 0, id .. " sem ligação naval")
        for _, v in ipairs(land.coast) do
            assert(
                Atlas.LandAt(
                    v.X * 0.998 + 0.002 * land.center.X,
                    v.Y * 0.998 + 0.002 * land.center.Y
                ) == id,
                id .. " sobreposto"
            )
        end
    end
    for id, p in pairs(Atlas.Provinces) do
        assert(Atlas.LandAt(p.x, p.z) == p.land, id .. " fora da terra")
        if p.dock then
            assert(not Atlas.LandAt(p.dock.X, p.dock.Y), id .. " ancoradouro em terra")
        end
    end
    for _, r in ipairs(Atlas.LandRoutes) do
        local a, b = Atlas.Provinces[r[1]], Atlas.Provinces[r[2]]
        assert(
            a.land == b.land and sample(Vector2.new(a.x, a.z), Vector2.new(b.x, b.z), a.land),
            table.concat(r, " → ") .. " rota terrestre inválida"
        )
    end
    for _, r in ipairs(Atlas.SeaRoutes) do
        local a, b = Atlas.Provinces[r[1]], Atlas.Provinces[r[2]]
        assert(
            a.land ~= b.land and a.dock and b.dock and sample(a.dock, b.dock, nil),
            table.concat(r, " → ") .. " rota marítima inválida"
        )
        assert((a.dock - b.dock).Magnitude >= 460, "Travessia curta demais")
    end
end
return Atlas
