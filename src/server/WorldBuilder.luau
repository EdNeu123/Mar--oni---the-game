local Builder = {}
local sand = Color3.fromRGB(222, 201, 148)
local sea = Color3.fromRGB(45, 112, 118)
local shoal = Color3.fromRGB(112, 164, 154)
local ink = Color3.fromRGB(42, 52, 43)

local function node(class, name, parent)
    local n = Instance.new(class)
    n.Name = name
    n.Parent = parent
    return n
end
local function part(parent, name, size, cf, color, class)
    local p = Instance.new(class or "Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Color = color
    p.Anchored = true
    p.CanCollide = false
    p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic
    p.Parent = parent
    return p
end

local function tri(parent, a, b, c, color)
    local ab, ac, bc = b - a, c - a, c - b
    local ab2, ac2, bc2 = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
    if ab2 > ac2 and ab2 > bc2 then
        c, a = a, c
    elseif ac2 > bc2 and ac2 > ab2 then
        a, b = b, a
    end
    ab, ac, bc = b - a, c - a, c - b
    local cross = ac:Cross(ab)
    if cross.Magnitude < 0.1 or bc.Magnitude < 0.1 then
        return
    end
    local right = cross.Unit
    local back = bc.Unit
    local up = bc:Cross(right).Unit
    local h = math.abs(ab:Dot(up))
    local aSide = math.abs(ab:Dot(back))
    local bSide = math.abs(ac:Dot(back))
    local thickness = aSide > 20 and 3.0 or 1.2
    if aSide > 0.15 then
        part(
            parent,
            "Faceta",
            Vector3.new(thickness, h, aSide),
            CFrame.fromMatrix((a + b) / 2, right, up, back),
            color,
            "WedgePart"
        )
    end
    if bSide > 0.15 then
        part(
            parent,
            "Faceta",
            Vector3.new(thickness, h, bSide),
            CFrame.fromMatrix((a + c) / 2, -right, up, -back),
            color,
            "WedgePart"
        )
    end
end

local function center(dist, height)
    return Vector3.new(dist.X, height, dist.Y)
end
local function line(parent, name, a, b, width, color)
    local p = part(
        parent,
        name,
        Vector3.new(width, 0.6, (b - a).Magnitude),
        CFrame.lookAt((a + b) / 2, b),
        color
    )
    p.CanQuery = false
end

local function title(parent, caption, size, distance, offset, region)
    local ui = node("BillboardGui", "Legenda", parent)
    ui.Size = UDim2.fromOffset(size, region and 34 or 25)
    ui.MaxDistance = distance
    ui.StudsOffsetWorldSpace = Vector3.new(0, offset, 0)
    ui.AlwaysOnTop = true
    ui:SetAttribute("AtlasLayer", region and "Region" or "Province")
    local text = node("TextLabel", "Nome", ui)
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Font = region and Enum.Font.Garamond or Enum.Font.GothamMedium
    text.TextSize = region and 23 or 12
    text.TextColor3 = Color3.fromRGB(252, 237, 200)
    text.TextStrokeTransparency = 0.24
    text.TextStrokeColor3 = Color3.fromRGB(28, 39, 37)
    text.TextTruncate = Enum.TextTruncate.AtEnd
    text.Text = caption
end

local function slope(land, p, weight)
    local x, z = (p.X - land.center.X) / 820, (p.Y - land.center.Y) / 820
    local hill = (math.sin(x * 2.3 + land.seed) * math.cos(z * 2.1 - land.seed) + 1) * 0.5
    local ridge = math.abs(math.sin((x + z * 0.75) * 2.7 + land.seed))
    local height = land.biome == "Geada" and 214 or land.biome == "Brejo" and 70 or 165
    return 13 + weight * (28 + height * (0.64 * hill + 0.36 * ridge))
end
local function facetColor(b, a, c, d)
    local normal = (c - a):Cross(d - a).Unit
    if normal.Y < 0 then
        normal = -normal
    end
    local sun = normal:Dot(Vector3.new(-0.55, 0.62, -0.55).Unit)
    local h = (a.Y + c.Y + d.Y) / 3
    local base = b.land:Lerp(b.high, math.clamp((h - 45) / 160, 0, 1) * 0.45)
    return base:Lerp(
        sun > 0.66 and Color3.fromRGB(224, 211, 159) or ink,
        math.clamp(math.abs(sun - 0.66) * 0.17, 0, 0.17)
    )
end

local function shoreMesh(land, b, model, mesh)
    local terrain = model and node("Folder", "Terreno", model)
    local shore = model and node("Folder", "Praia", model)
    local shallows = model and node("Folder", "Recifes", model)
    local rings = { {}, {}, {}, {} }
    local hull = {}
    local stride = land.rx >= 1450 and 1 or 2
    for i = 1, #land.coast, stride do
        table.insert(hull, land.coast[i])
    end
    for i, p in ipairs(hull) do
        local p1 = land.center:Lerp(p, 0.28)
        local p2 = land.center:Lerp(p, 0.60)
        local p3 = land.center:Lerp(p, 0.90)
        rings[1][i] = center(p1, slope(land, p1, 0.92))
        rings[2][i] = center(p2, slope(land, p2, 0.56))
        rings[3][i] = center(p3, slope(land, p3, 0.22))
        rings[4][i] = center(p, 3)
    end
    local summit = center(land.center, slope(land, land.center, 1))
    local function facet(parent, a, c, d, color, record)
        if parent then
            tri(parent, a, c, d, color)
        end
        if record then
            table.insert(mesh, { a, c, d })
        end
    end
    for i = 1, #hull do
        local j = i % #hull + 1
        local a, c = rings[1][i], rings[1][j]
        facet(terrain, summit, a, c, facetColor(b, summit, a, c), true)
        for k = 1, 3 do
            local p, q, r, s = rings[k][i], rings[k][j], rings[k + 1][i], rings[k + 1][j]
            local parent = k <= 2 and terrain or shore
            local shoreline = b.edge:Lerp(sand, 0.21)
            facet(parent, p, q, r, k == 3 and shoreline or facetColor(b, p, q, r), true)
            facet(parent, q, s, r, k == 3 and shoreline or facetColor(b, q, s, r), true)
            if k == 3 and shallows then
                local p0 = r + (r - summit).Unit * 31
                local p1 = s + (s - summit).Unit * 31
                line(
                    shallows,
                    "Arrebentacao",
                    Vector3.new(p0.X, -7, p0.Z),
                    Vector3.new(p1.X, -7, p1.Z),
                    15,
                    shoal
                )
            end
        end
    end
end

local function heightAt(mesh, x, z)
    for _, t in ipairs(mesh) do
        local a, b, c = t[1], t[2], t[3]
        local q = (b.Z - c.Z) * (a.X - c.X) + (c.X - b.X) * (a.Z - c.Z)
        if math.abs(q) > 0.0001 then
            local u = ((b.Z - c.Z) * (x - c.X) + (c.X - b.X) * (z - c.Z)) / q
            local v = ((c.Z - a.Z) * (x - c.X) + (a.X - c.X) * (z - c.Z)) / q
            local w = 1 - u - v
            if math.min(u, v, w) >= -0.00009 then
                return a.Y * u + b.Y * v + c.Y * w
            end
        end
    end
    return 3
end

local function grove(parent, b, land, mesh)
    local rng = Random.new(math.floor(land.seed * 10000))
    for n = 1, 34 do
        local idx = rng:NextInteger(1, #land.coast)
        local p = land.center:Lerp(land.coast[idx], rng:NextNumber(0.52, 0.83))
        local y = heightAt(mesh, p.X, p.Y)
        local h = rng:NextNumber(25, 57)
        local c = b.tree:Lerp(Color3.fromRGB(192, 170, 94), rng:NextNumber(0, 0.26))
        local trunk = part(
            parent,
            "Tronco",
            Vector3.new(7, h * 0.5, 7),
            CFrame.new(p.X, y + h * 0.21, p.Y),
            Color3.fromRGB(96, 72, 52)
        )
        trunk.CanQuery = false
        local crown = part(
            parent,
            "Copa",
            Vector3.new(h * 0.94, h, h * 0.85),
            CFrame.new(p.X, y + h * 0.65, p.Y),
            c
        )
        crown.Shape = Enum.PartType.Ball
        crown.CanQuery = false
    end
end

local function building(root, p, y, capital)
    local capitalSize = capital and 1.55 or 1
    local loc = Vector3.new(p.x, y, p.z)
    local wood = Color3.fromRGB(154, 110, 68)
    for i = 1, capital and 3 or 2 do
        local shift = Vector3.new((i - 2) * 51, 0, 23 * (i % 2))
        local w, h, d = 44 * capitalSize, 27 * capitalSize, 38 * capitalSize
        local at = loc + shift
        local foundation = part(
            root,
            "Embasamento",
            Vector3.new(w + 8, 7, d + 8),
            CFrame.new(at + Vector3.new(0, 4, 0)),
            Color3.fromRGB(165, 159, 134)
        )
        foundation.CanQuery = false
        local walls = part(
            root,
            "Madeira",
            Vector3.new(w, h, d),
            CFrame.new(at + Vector3.new(0, h * 0.5 + 7, 0)),
            wood
        )
        walls.CanQuery = false
        for _, side in ipairs({ -1, 1 }) do
            local roof = part(
                root,
                "Telhado",
                Vector3.new(w + 11, 5, d * 0.57),
                CFrame.new(at + Vector3.new(0, h + 12, side * d * 0.27))
                    * CFrame.Angles(side * 0.36, 0, 0),
                Color3.fromRGB(54, 64, 61)
            )
            roof.CanQuery = false
        end
    end
end

local chartCenter = Vector3.new(-41000, 0, 0)
local chartScale = 0.0105
local function chartPoint(p, h)
    return chartCenter + Vector3.new(p.X * chartScale, h, p.Y * chartScale)
end

function Builder.BuildChart(atlas, parent)
    local chart = node("Model", "CartaMundi", nil)
    chart.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
    chart:SetAttribute("Center", chartCenter)
    chart:SetAttribute("Scale", chartScale)
    chart.Parent = parent
    local bases = node("Folder", "Ilhas", chart)
    local political = node("Folder", "Dominio", chart)
    local ocean = part(
        chart,
        "CartaOceanica",
        Vector3.new(atlas.Bounds.X * chartScale + 44, 24, atlas.Bounds.Y * chartScale + 44),
        CFrame.new(chartCenter - Vector3.new(0, 13, 0)),
        sea
    )
    ocean.CanQuery = false
    local trim = Color3.fromRGB(177, 145, 85)
    local bank = node("Folder", "AcabamentoCartografico", chart)
    local mapW, mapH = atlas.Bounds.X * chartScale + 44, atlas.Bounds.Y * chartScale + 44
    for bx = -2048, 2048, 2048 do
        for bz = -1024, 1024, 2048 do
            local backing = part(
                bank,
                "Fundo",
                Vector3.new(2048, 24, 2048),
                CFrame.new(chartCenter + Vector3.new(bx, -16, bz)),
                sea
            )
            backing.CanQuery = false
        end
    end
    for _, sign in ipairs({ -1, 1 }) do
        line(
            bank,
            "Moldura",
            chartCenter + Vector3.new(-mapW / 2, -0.5, sign * mapH / 2),
            chartCenter + Vector3.new(mapW / 2, -0.5, sign * mapH / 2),
            1.4,
            trim
        )
        line(
            bank,
            "Moldura",
            chartCenter + Vector3.new(sign * mapW / 2, -0.5, -mapH / 2),
            chartCenter + Vector3.new(sign * mapW / 2, -0.5, mapH / 2),
            1.4,
            trim
        )
    end
    for z = -7800, 7800, 1600 do
        for x = -10900, 10900, 1800 do
            local offset = math.sin(x * 0.0018 + z * 0.003) * 280
            if not atlas.LandAt(x + offset, z) then
                local a = chartPoint(Vector2.new(x + offset, z), -0.6)
                line(
                    bank,
                    "Corrente",
                    a - Vector3.new(3, 0, 0),
                    a + Vector3.new(3, 0, 0),
                    0.35,
                    Color3.fromRGB(84, 136, 140)
                )
                line(
                    bank,
                    "Corrente",
                    a + Vector3.new(-0.8, 0, 1.4),
                    a + Vector3.new(3.6, 0, 1.4),
                    0.35,
                    Color3.fromRGB(84, 136, 140)
                )
            end
        end
    end
    for idx, id in ipairs(atlas.LandOrder) do
        local land = atlas.Lands[id]
        local style = atlas.Biomes[land.biome]
        local icon = node("Model", id, bases)
        icon:SetAttribute("LandId", id)
        local top = chartPoint(land.center, 2.2)
        for i = 1, #land.coast, 2 do
            local p, q = land.coast[i], land.coast[(i + 1) % #land.coast + 1]
            local innerA = chartPoint(land.center:Lerp(p, 0.88), 1.0)
            local innerB = chartPoint(land.center:Lerp(q, 0.88), 1.0)
            local outerA, outerB = chartPoint(p, 0), chartPoint(q, 0)
            local weight = (math.sin(i * 0.33 + land.seed) + 1) * 0.5
            tri(icon, top, innerA, innerB, style.land:Lerp(style.high, weight * 0.58))
            tri(icon, innerA, outerA, outerB, style.edge)
            tri(icon, innerA, outerB, innerB, style.edge)
        end
        local relief = node("Folder", "IconesDeRelevo", icon)
        local islandsRng = Random.new(math.floor(land.seed * 2000))
        for i = 1, land.rx > 1400 and 7 or 4 do
            local border = land.coast[(i * 11) % #land.coast + 1]
            local at = chartPoint(land.center:Lerp(border, islandsRng:NextNumber(0.26, 0.66)), 1.6)
            local h = islandsRng:NextNumber(1.8, 3.8)
            local w = islandsRng:NextNumber(1.4, 3.0)
            tri(
                relief,
                at + Vector3.new(-w, 0, 0.6),
                at + Vector3.new(0, h, 0),
                at + Vector3.new(w, 0, 1.8),
                style.high:Lerp(ink, 0.35)
            )
            tri(
                relief,
                at + Vector3.new(0, h, 0),
                at + Vector3.new(w, 0, 1.8),
                at + Vector3.new(1.8, 0, -1.2),
                style.high:Lerp(ink, 0.55)
            )
            for _, piece in ipairs(relief:GetChildren()) do
                piece.CanQuery = false
            end
        end
        local label = part(icon, "Rotulo", Vector3.one, CFrame.new(top + Vector3.new(0, 6, 0)), ink)
        label.Transparency = 1
        label.CanQuery = false
        title(label, land.label, 1, 1400, 151, true)
        label.Legenda.Nome.TextSize = 14
        label.Legenda.Nome.Font = Enum.Font.GothamBold
        if idx % 5 == 0 then
            task.wait()
        end
    end
    for _, pid in ipairs(atlas.ProvinceOrder) do
        local spec = atlas.Provinces[pid]
        local c = chartPoint(Vector2.new(spec.x, spec.z), 4.2)
        local pin = part(
            political,
            pid,
            Vector3.new(2.4, 5.8, 5.8),
            CFrame.new(c) * CFrame.Angles(0, 0, math.pi / 2),
            Color3.fromRGB(216, 208, 166)
        )
        pin.Shape = Enum.PartType.Cylinder
        pin.CanQuery = true
        pin:SetAttribute("ProvinceId", pid)
        pin:SetAttribute("LandId", spec.land)
    end
    local lines = node("Folder", "Rotas", chart)
    for _, edge in ipairs(atlas.SeaRoutes) do
        local a, b = atlas.Provinces[edge[1]].dock, atlas.Provinces[edge[2]].dock
        local count = math.max(2, math.floor((b - a).Magnitude / 380))
        for i = 0, count - 1 do
            local p, q = a:Lerp(b, i / count + 0.03), a:Lerp(b, (i + 0.45) / count + 0.03)
            line(lines, "Canal", chartPoint(p, -0.4), chartPoint(q, -0.4), 0.42, shoal)
        end
    end
    return chart
end

function Builder.Build(atlas, parent)
    atlas.Validate()
    local root = node("Model", "MundoMaritimo", parent)
    root.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
    root:SetAttribute("AtlasVersion", 13)
    local ocean = node("Folder", "Oceano", root)
    local lands = node("Folder", "MassasDeTerra", root)
    local provinces = node("Folder", "Provincias", root)
    node("Folder", "Dominios", root)
    local ports = node("Folder", "Portos", root)
    local relief = node("Folder", "MarcosERelevo", root)
    local network = node("Folder", "Ligacoes", root)
    local ground = node("Folder", "Terrestres", network)
    local naval = node("Folder", "Maritimas", network)
    local tiles = 0
    for x = -22528, 22528, 2048 do
        for z = -19456, 19456, 2048 do
            local water =
                part(ocean, "Mar", Vector3.new(2048, 16, 2048), CFrame.new(x, -15, z), sea)
            water.CanQuery = false
            tiles += 1
            if tiles % 80 == 0 then
                task.wait()
            end
        end
    end
    local heights = {}
    for _, id in ipairs(atlas.LandOrder) do
        local land = atlas.Lands[id]
        heights[id] = {}
        local body = node("Model", id, nil)
        shoreMesh(land, atlas.Biomes[land.biome], body, heights[id])
        local trees = node("Folder", "Vegetacao", body)
        grove(trees, atlas.Biomes[land.biome], land, heights[id])
        local p =
            part(body, "Rotulo", Vector3.one, CFrame.new(land.center.X, 3, land.center.Y), ink)
        p.Transparency = 1
        p.CanQuery = false
        title(p, land.label, 184, 24000, 220, true)
        body.Parent = lands
        task.wait()
    end
    for _, id in ipairs(atlas.ProvinceOrder) do
        local p = atlas.Provinces[id]
        local y = heightAt(heights[p.land], p.x, p.z)
        local marker = part(
            provinces,
            id,
            Vector3.new(38, 4, 38),
            CFrame.new(p.x, y + 4, p.z),
            p.capital and Color3.fromRGB(230, 183, 82) or Color3.fromRGB(216, 208, 166)
        )
        marker:SetAttribute("ProvinceId", id)
        marker:SetAttribute("LandId", p.land)
        title(marker, p.label, 38, 6500, 205, false)
        if not p.dock or p.capital then
            building(node("Folder", id, relief), p, y, p.capital)
        end
        if p.dock then
            local port = part(
                ports,
                id,
                Vector3.new(52, 9, 84),
                CFrame.lookAt(center(p.dock, 4), Vector3.new(p.x, 4, p.z)),
                Color3.fromRGB(161, 113, 76)
            )
            port:SetAttribute("ProvinceId", id)
            title(port, "Porto · " .. atlas.Lands[p.land].label, 21, 4400, 165, false)
            for _, i in ipairs({ -1, 1 }) do
                local mast = part(
                    ports,
                    "Baliza",
                    Vector3.new(7, 22, 7),
                    port.CFrame * CFrame.new(i * 24, 10, -35),
                    Color3.fromRGB(205, 168, 96)
                )
                mast.CanQuery = false
            end
        end
    end
    for _, pair in ipairs(atlas.LandRoutes) do
        local a, b = atlas.Provinces[pair[1]], atlas.Provinces[pair[2]]
        local route = node("Folder", table.concat(pair, "_"), ground)
        route:SetAttribute("Domain", "Ground")
        route:SetAttribute("From", pair[1])
        route:SetAttribute("To", pair[2])
        local from, to = Vector2.new(a.x, a.z), Vector2.new(b.x, b.z)
        local step = math.ceil((to - from).Magnitude / 110)
        local mesh = heights[a.land]
        for i = 0, step - 1 do
            local x, z = from:Lerp(to, i / step), from:Lerp(to, (i + 0.54) / step)
            line(
                route,
                "Trilha",
                center(x, heightAt(mesh, x.X, x.Y) + 3),
                center(z, heightAt(mesh, z.X, z.Y) + 3),
                7,
                sand
            )
        end
    end
    for _, pair in ipairs(atlas.SeaRoutes) do
        local a, b = atlas.Provinces[pair[1]].dock, atlas.Provinces[pair[2]].dock
        local route = node("Folder", table.concat(pair, "_"), naval)
        route:SetAttribute("Domain", "Naval")
        route:SetAttribute("From", pair[1])
        route:SetAttribute("To", pair[2])
        route:SetAttribute("Distance", (a - b).Magnitude)
        for i = 1, math.floor((a - b).Magnitude / 380) do
            local f = i / (math.floor((a - b).Magnitude / 380) + 1)
            local p = a:Lerp(b, f)
            line(
                route,
                "Canal",
                center(p, -8),
                center(p + (b - a).Unit * 35, -8),
                5,
                Color3.fromRGB(105, 143, 140)
            )
        end
    end
    Builder.BuildChart(atlas, root)
    return root
end
local areaCache = {}
local function crop(poly, a, b, limit)
    local output = {}
    if #poly == 0 then
        return output
    end
    local prev = poly[#poly]
    local function value(p)
        return (b.X - a.X) * p.X + (b.Y - a.Y) * p.Z - limit
    end
    local v0 = value(prev)
    for _, p in ipairs(poly) do
        local v1 = value(p)
        if (v0 <= 0) ~= (v1 <= 0) then
            table.insert(output, prev:Lerp(p, v0 / (v0 - v1)))
        end
        if v1 <= 0 then
            table.insert(output, p)
        end
        prev, v0 = p, v1
    end
    return output
end

function Builder.PaintProvince(atlas, world, id, color)
    local spec = atlas.Provinces[id]
    local folder = world.Dominios:FindFirstChild(id)
    local chart = world:FindFirstChild("CartaMundi")
    local pin = chart and chart.Dominio:FindFirstChild(id)
    if not pin and chart then
        local c = chartPoint(Vector2.new(spec.x, spec.z), 4.2)
        pin = part(
            chart.Dominio,
            id,
            Vector3.new(2.4, 5.8, 5.8),
            CFrame.new(c) * CFrame.Angles(0, 0, math.pi / 2),
            color
        )
        pin.Shape = Enum.PartType.Cylinder
        pin.CanQuery = true
        pin:SetAttribute("ProvinceId", id)
        pin:SetAttribute("LandId", spec.land)
    end
    if pin then
        pin.Color = color
    end
    if folder then
        for _, item in ipairs(folder:GetChildren()) do
            item.Color = color
        end
        return
    end
    local land = atlas.Lands[spec.land]
    local mesh = areaCache[spec.land]
    if not mesh then
        mesh = {}
        shoreMesh(land, atlas.Biomes[land.biome], nil, mesh)
        areaCache[spec.land] = mesh
    end
    local a = Vector2.new(spec.x, spec.z)
    local clips = {}
    for other, p in pairs(atlas.Provinces) do
        if other ~= id and p.land == spec.land then
            local b = Vector2.new(p.x, p.z)
            table.insert(clips, { point = b, edge = (b:Dot(b) - a:Dot(a)) / 2 })
        end
    end
    folder = node("Folder", id, nil)
    for _, face in ipairs(mesh) do
        local poly = face
        for _, cut in ipairs(clips) do
            poly = crop(poly, a, cut.point, cut.edge)
            if #poly < 3 then
                break
            end
        end
        local lift = Vector3.new(0, 2.4, 0)
        for i = 2, #poly - 1 do
            tri(folder, poly[1] + lift, poly[i] + lift, poly[i + 1] + lift, color)
        end
        for j, p in ipairs(poly) do
            local q = poly[j % #poly + 1]
            if (q - p).Magnitude > 3 then
                for _, cut in ipairs(clips) do
                    local d = cut.point - a
                    local one = math.abs(d.X * p.X + d.Y * p.Z - cut.edge)
                    local two = math.abs(d.X * q.X + d.Y * q.Z - cut.edge)
                    if math.max(one, two) < 2 then
                        line(folder, "Fronteira", p + lift, q + lift, 9, color)
                        break
                    end
                end
            end
        end
    end
    for _, item in ipairs(folder:GetChildren()) do
        item.Transparency = item.Name == "Fronteira" and 0.13 or 0.75
        item.CanQuery = false
    end
    folder.Parent = world.Dominios
end
return Builder
