local Atlas = {}
Atlas.Bounds = Vector2.new(9000, 6500)
Atlas.LandOrder = {"ContinentePoente", "IlhaDosSinos", "ContinenteNascente", "IlhaDaGeada", "IlhaDosBordos"}
Atlas.Lands = {
    ContinentePoente = {color=Color3.fromRGB(155,158,102), coast={
        {-3980,-2320},{-3590,-2590},{-3210,-2420},{-2940,-2570},{-2450,-2230},{-2220,-1880},
        {-1950,-1610},{-2070,-1260},{-1900,-880},{-2120,-610},{-1920,-290},{-1860,200},
        {-2170,450},{-2190,840},{-2510,1130},{-2500,1490},{-2840,1860},{-3300,1600},
        {-3560,1780},{-3890,1340},{-3750,960},{-3960,510},{-3890,60},{-4140,-310},
        {-4020,-760},{-4170,-1190},{-4010,-1590},{-4150,-2030},
    }},
    IlhaDosSinos = {color=Color3.fromRGB(143,160,112), coast={
        {-1130,-260},{-930,-500},{-780,-430},{-610,-550},{-430,-300},{-470,-70},{-380,140},
        {-540,410},{-740,470},{-810,650},{-1100,520},{-1170,320},{-1050,100},{-1180,-30},
    }},
    ContinenteNascente = {color=Color3.fromRGB(177,161,103), coast={
        {630,-750},{920,-980},{1340,-910},{1680,-1170},{2070,-950},{2190,-1210},{2640,-1110},
        {2930,-1290},{3350,-1080},{3500,-790},{3800,-530},{3610,-220},{3820,110},{3590,450},
        {3640,870},{3360,1280},{3010,1190},{2800,1480},{2410,1220},{2020,1310},{1720,1100},
        {1430,1220},{1140,950},{1030,650},{820,460},{940,190},{710,-10},{790,-350},
    }},
    IlhaDaGeada = {color=Color3.fromRGB(185,192,180), coast={
        {1070,-2430},{1400,-2670},{1810,-2510},{2120,-2840},{2520,-2740},{2750,-2520},
        {3200,-2690},{3490,-2490},{3710,-2550},{3930,-2250},{3780,-2020},{3390,-2080},
        {3130,-1890},{2760,-2000},{2440,-1860},{2020,-1980},{1700,-1810},{1390,-2040},{1170,-2070},
    }},
    IlhaDosBordos = {color=Color3.fromRGB(175,127,75), coast={
        {850,2300},{1090,2020},{1430,2160},{1720,1930},{2010,2030},{2220,2220},{2540,2180},
        {2800,2450},{2730,2720},{2390,2940},{2080,2800},{1690,3020},{1420,2820},{1100,2850},{940,2620},
    }},
}

Atlas.Provinces = {
    PoenteCapital={land="ContinentePoente", label="Capital do Poente", x=-3290, z=-870, capital="Poente"},
    PoenteSerra={land="ContinentePoente", label="Serra de Basalto", x=-3340, z=-1930},
    PoenteCampos={land="ContinentePoente", label="Campos do Junco", x=-3420, z=730},
    PoentePorto={land="ContinentePoente", label="Porto do Poente", x=-2170, z=0, dock=Vector2.new(-1790,25)},
    PoenteFortim={land="ContinentePoente", label="Fortim do Sal", x=-2680, z=960},
    SinosFarol={land="IlhaDosSinos", label="Farol dos Sinos", x=-1025, z=-155, dock=Vector2.new(-1220,25)},
    SinosTemplo={land="IlhaDosSinos", label="Templo dos Lírios", x=-759, z=70},
    SinosPorto={land="IlhaDosSinos", label="Ancoradouro dos Sinos", x=-655, z=390, dock=Vector2.new(-445,515)},
    NascentePorto={land="ContinenteNascente", label="Porto da Espuma", x=1000, z=-80, dock=Vector2.new(640,100)},
    NascenteCapital={land="ContinenteNascente", label="Capital do Nascente", x=2130, z=250, capital="Nascente"},
    NascenteSerra={land="ContinenteNascente", label="Serra da Coroa", x=2900, z=-650},
    NascenteSul={land="ContinenteNascente", label="Porto dos Bordos", x=1840, z=1060, dock=Vector2.new(1710,1370)},
    NascenteNorte={land="ContinenteNascente", label="Porto da Geada", x=1210, z=-745, dock=Vector2.new(1240,-1060)},
    GeadaPorto={land="IlhaDaGeada", label="Porto da Bruma", x=1620, z=-2240, dock=Vector2.new(1270,-1790)},
    GeadaForte={land="IlhaDaGeada", label="Forte do Inverno", x=2900, z=-2270},
    BordosPorto={land="IlhaDosBordos", label="Doca do Outono", x=1720, z=2130, dock=Vector2.new(1690,1840)},
    BordosFortaleza={land="IlhaDosBordos", label="Fortaleza de Kanetomo", x=2170, z=2530},
}

Atlas.LandRoutes = {
    {"PoenteCapital","PoenteSerra"},{"PoenteCapital","PoenteCampos"},{"PoenteCapital","PoentePorto"},
    {"PoenteCampos","PoenteFortim"},{"PoenteFortim","PoentePorto"},
    {"SinosFarol","SinosTemplo"},{"SinosTemplo","SinosPorto"},
    {"NascentePorto","NascenteCapital"},{"NascentePorto","NascenteNorte"},
    {"NascenteCapital","NascenteNorte"},{"NascenteCapital","NascenteSul"},{"NascenteCapital","NascenteSerra"},
    {"NascenteSerra","NascenteSul"},{"GeadaPorto","GeadaForte"},{"BordosPorto","BordosFortaleza"},
}
Atlas.SeaRoutes = {
    {"PoentePorto","SinosFarol"},{"SinosPorto","NascentePorto"},
    {"NascenteNorte","GeadaPorto"},{"NascenteSul","BordosPorto"},
}

function Atlas.Contains(coast, x, z)
    local inside = false
    local previous = coast[#coast]
    for _, vertex in ipairs(coast) do
        if (vertex[2] > z) ~= (previous[2] > z) then
            local crossing = (previous[1] - vertex[1]) * (z - vertex[2]) / (previous[2] - vertex[2]) + vertex[1]
            if x < crossing then inside = not inside end
        end
        previous = vertex
    end
    return inside
end

function Atlas.LandAt(x, z)
    for _, land in ipairs(Atlas.LandOrder) do
        if Atlas.Contains(Atlas.Lands[land].coast, x, z) then return land end
    end
    return nil
end

function Atlas.FindRoute(from, to, domain)
    local routes = domain == "Naval" and Atlas.SeaRoutes or Atlas.LandRoutes
    for _, pair in ipairs(routes) do
        if (pair[1] == from and pair[2] == to) or (pair[2] == from and pair[1] == to) then
            return pair
        end
    end
    return nil
end

function Atlas.Validate()
    for name, province in pairs(Atlas.Provinces) do
        assert(Atlas.LandAt(province.x, province.z) == province.land, name .. " fora da sua costa")
        if province.dock then
            assert(not Atlas.LandAt(province.dock.X, province.dock.Y), name .. " com ancoradouro fora da água")
        end
    end
    for _, pair in ipairs(Atlas.LandRoutes) do
        local a, b = Atlas.Provinces[pair[1]], Atlas.Provinces[pair[2]]
        assert(a.land == b.land, "Ligação terrestre entre massas de terra")
        local from, to = Vector2.new(a.x,a.z), Vector2.new(b.x,b.z)
        for i=0,64 do
            local pos = from:Lerp(to, i/64)
            assert(Atlas.LandAt(pos.X,pos.Y) == a.land, table.concat(pair," → ") .. " sai da terra")
        end
    end
    for _, pair in ipairs(Atlas.SeaRoutes) do
        local a, b = Atlas.Provinces[pair[1]], Atlas.Provinces[pair[2]]
        assert(a.land ~= b.land and a.dock and b.dock, "Rota naval inválida")
        assert((a.dock-b.dock).Magnitude >= 450, "Travessia curta demais")
        for i=0,64 do
            local pos = a.dock:Lerp(b.dock,i/64)
            assert(not Atlas.LandAt(pos.X,pos.Y), table.concat(pair," → ") .. " tocou terra")
        end
    end
end

return Atlas
