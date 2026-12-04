local Builder = {}
local STEP = 35
local SEA = Color3.fromRGB(47, 91, 107)
local paths = Color3.fromRGB(194, 168, 117)

local function group(class, name, parent)
    local item = Instance.new(class)
    item.Name = name
    item.Parent = parent
    return item
end

local function part(parent, name, size, position, color, material)
    local node = Instance.new("Part")
    node.Name = name
    node.Size = size
    node.Position = position
    node.Color = color
    node.Material = material or Enum.Material.SmoothPlastic
    node.Anchored = true
    node.CastShadow = false
    node.Parent = parent
    return node
end

local function line(parent, name, from, to, w, color)
    local d = (to - from).Magnitude
    local item = part(parent, name, Vector3.new(w, .9, d + 1), (from + to)/2, color)
    item.CFrame = CFrame.lookAt((from + to)/2, to)
    item.CanCollide, item.CanQuery = false, false
end

local function title(parent, caption, offset, maxDistance, size)
    local plate = Instance.new("BillboardGui")
    plate.Name = "Nome"
    plate.Size = UDim2.fromOffset(size or 155, 30)
    plate.StudsOffsetWorldSpace = Vector3.new(0, offset, 0)
    plate.MaxDistance = maxDistance
    plate.AlwaysOnTop = true
    local text = Instance.new("TextLabel", plate)
    text.Size = UDim2.fromScale(1,1)
    text.BackgroundColor3 = Color3.fromRGB(28,42,45)
    text.BackgroundTransparency = .17
    text.TextColor3 = Color3.fromRGB(247,228,192)
    text.TextSize = 13
    text.TextTruncate = Enum.TextTruncate.AtEnd
    text.Font = Enum.Font.GothamBold
    text.Text = caption
    plate.Parent = parent
end

local function intersections(coast, z)
    local xs = {}
    local old = coast[#coast]
    for _, p in ipairs(coast) do
        if (p[2] > z) ~= (old[2] > z) then
            table.insert(xs, (old[1]-p[1]) * (z-p[2]) / (old[2]-p[2]) + p[1])
        end
        old = p
    end
    table.sort(xs)
    return xs
end

local function provincesFor(atlas, land)
    local result = {}
    for id, t in pairs(atlas.Provinces) do
        if t.land == land then table.insert(result, {id=id, spec=t}) end
    end
    table.sort(result, function(a,b) return a.id < b.id end)
    return result
end

local function drawLand(geometry, atlas, land)
    local data = atlas.Lands[land]
    local shape = group("Model", land, nil)
    local cells = group("Folder", "Terreno", shape)
    local coast = group("Folder", "Costas", shape)
    local regionList = provincesFor(atlas, land)
    local low, high = math.huge, -math.huge
    for _, p in ipairs(data.coast) do low, high = math.min(low,p[2]), math.max(high,p[2]) end
    for z=low+STEP/2, high, STEP do
        local xs = intersections(data.coast,z)
        for i=1,#xs,2 do
            local left,right = xs[i], xs[i+1]
            if right and right-left > 1 then
                for j,a in ipairs(regionList) do
                    local lo,hi = left,right
                    for _,b in ipairs(regionList) do
                        if a ~= b then
                            local x1,z1,x2,z2 = a.spec.x,a.spec.z,b.spec.x,b.spec.z
                            local k = 2*(x2-x1)
                            local edge = x2*x2+z2*z2-x1*x1-z1*z1 - 2*(z2-z1)*z
                            if k > 0 then hi = math.min(hi,edge/k)
                            elseif k < 0 then lo = math.max(lo,edge/k)
                            elseif edge < 0 then hi = lo end
                        end
                    end
                    if hi-lo > 1 then
                        local tint = j%2==0 and data.color:Lerp(Color3.new(1,1,1),.08) or data.color:Lerp(Color3.new(0,0,0),.045)
                        local cell = part(cells, a.id, Vector3.new(hi-lo,16,STEP), Vector3.new((lo+hi)/2,-5,z), tint)
                        cell:SetAttribute("ProvinceId", a.id)
                    end
                end
            end
        end
    end
    local old = data.coast[#data.coast]
    for _, p in ipairs(data.coast) do
        line(coast, "LinhaDaCosta", Vector3.new(old[1],4,old[2]), Vector3.new(p[1],4,p[2]), 9, Color3.fromRGB(211,190,140))
        old = p
    end
    shape.Parent = geometry
end

local function markRelief(root, atlas, id, province)
    if not (id:find("Serra") or id:find("Forte") or id:find("Fortaleza") or id:find("Templo")) then return end
    local model = group("Folder", id, root)
    for i=1,7 do
        local x,z = province.x + 34*(i-4), province.z - 110 - ((i*17)%70)
        if atlas.LandAt(x,z)==province.land then
            local h = 45+(i*41)%100
            local peak = Instance.new("WedgePart")
            peak.Name = "Relevo"
            peak.Size = Vector3.new(92,h,110)
            peak.CFrame = CFrame.new(x, h/2+3, z)*CFrame.Angles(0, i*.48,0)
            peak.Color = atlas.Lands[province.land].color:Lerp(Color3.fromRGB(78,73,63),.52)
            peak.Material = Enum.Material.Slate
            peak.Anchored, peak.CanQuery, peak.CastShadow = true, false, false
            peak.Parent = model
        end
    end
end

function Builder.Build(atlas, parent)
    atlas.Validate()
    local root = group("Model", "MundoMaritimo", nil)
    local ocean = group("Folder", "Oceano", root)
    local land = group("Folder", "MassasDeTerra", root)
    local regions = group("Folder", "Provincias", root)
    local ports = group("Folder", "Portos", root)
    local relief = group("Folder", "MarcosERelevo", root)
    local travel = group("Folder", "Ligacoes", root)
    local landPaths = group("Folder", "Terrestres", travel)
    local seaPaths = group("Folder", "Maritimas", travel)
    local water=part(ocean,"MarAberto",Vector3.new(atlas.Bounds.X,3,atlas.Bounds.Y),Vector3.new(0,-15,0),SEA,Enum.Material.Slate)
    water.CanCollide = false
    root.Parent = parent
    for _, id in ipairs(atlas.LandOrder) do
        drawLand(land,atlas,id)
        task.wait()
    end
    for key, node in pairs(atlas.Provinces) do
        local center = Vector3.new(node.x,4,node.z)
        local color = node.capital and Color3.fromRGB(234,184,83) or Color3.fromRGB(211,205,179)
        local point = part(regions,key,Vector3.new(node.capital and 110 or 83,9,83),center,color,Enum.Material.Slate)
        point:SetAttribute("ProvinceId",key)
        point:SetAttribute("LandId",node.land)
        point:SetAttribute("Capital",node.capital)
        title(point,node.label,node.capital and 48 or 33,6300)
        if node.dock then
            local dock=part(ports,key,Vector3.new(64,7,64),Vector3.new(node.dock.X,-6,node.dock.Y),Color3.fromRGB(174,119,75),Enum.Material.WoodPlanks)
            dock:SetAttribute("ProvinceId",key)
            title(dock,"⚓ "..node.label,23,3250)
        end
        markRelief(relief,atlas,key,node)
    end
    for _, pair in ipairs(atlas.LandRoutes) do
        local a,b=atlas.Provinces[pair[1]],atlas.Provinces[pair[2]]
        local route=group("Folder",table.concat(pair,"_"),landPaths)
        route:SetAttribute("Domain","Ground")
        route:SetAttribute("From",pair[1])
        route:SetAttribute("To",pair[2])
        local from,to=Vector3.new(a.x,4.4,a.z),Vector3.new(b.x,4.4,b.z)
        local steps=math.ceil((to-from).Magnitude/75)
        for i=0,steps-1 do
            line(route,"Trecho",from:Lerp(to,i/steps),from:Lerp(to,(i+.64)/steps),9,paths)
        end
    end
    for _, pair in ipairs(atlas.SeaRoutes) do
        local route=group("Folder",table.concat(pair,"_"),seaPaths)
        local a,b=atlas.Provinces[pair[1]].dock,atlas.Provinces[pair[2]].dock
        route:SetAttribute("Domain","Naval")
        route:SetAttribute("From",pair[1])
        route:SetAttribute("To",pair[2])
        route:SetAttribute("Distance",(a-b).Magnitude)
    end
    return root
end

return Builder
