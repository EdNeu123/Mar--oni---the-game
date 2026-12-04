local Map = {}
local neutral = Color3.fromRGB(124,126,112)

local function part(parent, name, size, cframe, color, material)
    local node = Instance.new("Part")
    node.Name = name
    node.Size = size
    node.CFrame = cframe
    node.Color = color
    node.Material = material
    node.Anchored = true
    node.TopSurface = Enum.SurfaceType.Smooth
    node.BottomSurface = Enum.SurfaceType.Smooth
    node.Parent = parent
    return node
end

function Map.Build(config, root)
    local world = Instance.new("Model")
    world.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
    world.Name = "Fronteira"
    local geometry = Instance.new("Folder", world)
    geometry.Name = "Geometry"
    local provinces = Instance.new("Folder", world)
    provinces.Name = "Provinces"
    part(geometry, "Mar", Vector3.new(420, 2, 260), CFrame.new(0, -3, 0), Color3.fromRGB(48,102,106), Enum.Material.Slate)
    local built = {}
    for _, id in config.ProvinceOrder do
        local spec = config.Provinces[id]
        local center = Vector3.new(spec.x, 0, spec.z)
        for _, other in spec.links do
            local destination = config.Provinces[other]
            local edge = id < other and id .. other or other .. id
            if not built[edge] then
                built[edge] = true
                local finish = Vector3.new(destination.x, 0, destination.z)
                part(geometry, "Rota_" .. edge, Vector3.new(15, 1, (finish-center).Magnitude),
                    CFrame.lookAt((center+finish)/2, finish), Color3.fromRGB(136,124,100), Enum.Material.Cobblestone)
            end
        end
        local marker = part(provinces, id, Vector3.new(50, 3, 43), CFrame.new(center),
            spec.home and config.Factions[spec.home] or neutral, Enum.Material.Slate)
        marker:SetAttribute("ProvinceId", id)
        marker:SetAttribute("Label", spec.label)
        marker:SetAttribute("Owner", spec.home or "")
        local label = Instance.new("BillboardGui", marker)
        label.Name = "ProvinceLabel"
        label.Size = UDim2.fromOffset(175, 38)
        label.StudsOffset = Vector3.new(0, 8, 0)
        label.AlwaysOnTop = true
        local title = Instance.new("TextLabel", label)
        title.Size = UDim2.fromScale(1, 1)
        title.BackgroundColor3 = Color3.fromRGB(21,28,31)
        title.BackgroundTransparency = .14
        title.TextColor3 = Color3.fromRGB(244,229,200)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 13
        title.Text = spec.label
        if spec.home then
            for _, side in {-1, 1} do
                part(geometry, "Torre_" .. id, Vector3.new(8, 12, 8), CFrame.new(center + Vector3.new(0, 7, side*15)),
                    Color3.fromRGB(78,80,76), Enum.Material.Slate)
            end
        elseif id == "Farol" then
            part(geometry, "Farol", Vector3.new(9, 20, 9), CFrame.new(center + Vector3.new(-15, 11, -10)),
                Color3.fromRGB(189,158,103), Enum.Material.Slate)
        elseif id == "Bosque" then
            for i = 1, 3 do
                part(geometry, "MarcoDosLirios", Vector3.new(5, 8, 5),
                    CFrame.new(center + Vector3.new((i-2)*12, 5, 15)), Color3.fromRGB(130,70,64), Enum.Material.Slate)
            end
        end
    end
    world.Parent = root
    return world
end

return Map
