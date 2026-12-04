local Players = game:GetService("Players")
local Rep = game:GetService("ReplicatedStorage")
local Input = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Run = game:GetService("RunService")
local player = Players.LocalPlayer
local shared = Rep:WaitForChild("MareOni")
local atlas = require(shared:WaitForChild("Atlas"))
local climate = require(shared:WaitForChild("Climate"))
local remote = shared:WaitForChild("AtlasOrder")
local world = workspace:WaitForChild("MundoMaritimo")
local forces = workspace:WaitForChild("MareOniRuntime"):WaitForChild("Forcas")
local chart = world:WaitForChild("CartaMundi")
local chartCenter = chart:GetAttribute("Center")
local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable

local center = Vector3.zero
local height = 16000
local selected, target, selectedDomain
local showing = true
local colors = {
    ink = Color3.fromRGB(21, 33, 39),
    slate = Color3.fromRGB(28, 45, 51),
    teal = Color3.fromRGB(42, 78, 82),
    line = Color3.fromRGB(117, 112, 78),
    gold = Color3.fromRGB(224, 186, 115),
    paper = Color3.fromRGB(250, 232, 196),
    muted = Color3.fromRGB(180, 186, 167),
    sea = Color3.fromRGB(28, 62, 73),
    Oeste = Color3.fromRGB(119, 200, 239),
    Leste = Color3.fromRGB(245, 153, 112),
}

local gui = Instance.new("ScreenGui")
gui.Name = "MareOniAtlasHUD"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = player:WaitForChild("PlayerGui")

local function create(class, name, props, parent)
    local item = Instance.new(class)
    item.Name = name
    for k, v in pairs(props) do
        item[k] = v
    end
    item.Parent = parent
    return item
end
local function frame(name, parent, size, pos, col)
    return create(
        "Frame",
        name,
        { Size = size, Position = pos, BackgroundColor3 = col, BorderSizePixel = 0 },
        parent
    )
end
local function text(name, parent, str, size, pos, font, pixels, col)
    return create("TextLabel", name, {
        Text = str,
        Size = size,
        Position = pos,
        BackgroundTransparency = 1,
        Font = font,
        TextSize = pixels,
        TextColor3 = col,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)
end
local function edge(f, round)
    create("UICorner", "Canto", { CornerRadius = UDim.new(0, round) }, f)
    create("UIStroke", "Filete", { Color = colors.line, Thickness = 1, Transparency = 0.25 }, f)
end
local function button(name, parent, label, size, pos, callback)
    local b = create("TextButton", name, {
        Size = size,
        Position = pos,
        Text = label,
        BorderSizePixel = 0,
        BackgroundColor3 = colors.teal,
        AutoButtonColor = true,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = colors.paper,
    }, parent)
    create("UICorner", "Canto", { CornerRadius = UDim.new(0, 5) }, b)
    b.Activated:Connect(callback)
    return b
end
local function pick(domain)
    for _, node in ipairs(forces:GetChildren()) do
        if
            node:GetAttribute("OwnerUserId") == player.UserId
            and node:GetAttribute("Domain") == domain
        then
            selected, selectedDomain = node, domain
            return
        end
    end
end
local function focus()
    local at = target
        or selected and selected:GetAttribute("Province")
        or player:GetAttribute("InitialPort")
    local spec = atlas.Provinces[at]
    if spec then
        local p = spec.dock and spec.dock:Lerp(Vector2.new(spec.x, spec.z), 0.55)
            or Vector2.new(spec.x, spec.z)
        center = Vector3.new(p.X, 0, p.Y)
        height = 320
    end
end
local function order(action)
    if selected then
        remote:FireServer(action, selected, target)
    end
end

local masthead =
    frame("Cabecalho", gui, UDim2.new(1, -32, 0, 55), UDim2.fromOffset(16, 12), colors.ink)
edge(masthead, 7)
local crest =
    frame("Brasao", masthead, UDim2.fromOffset(30, 30), UDim2.fromOffset(16, 12), colors.teal)
edge(crest, 6)
local motif = text(
    "Selo",
    crest,
    "◈",
    UDim2.fromScale(1, 1),
    UDim2.new(),
    Enum.Font.GothamBold,
    18,
    colors.gold
)
motif.TextXAlignment = Enum.TextXAlignment.Center
text(
    "Titulo",
    masthead,
    "MARÉ ONI",
    UDim2.fromOffset(186, 36),
    UDim2.fromOffset(57, 0),
    Enum.Font.Garamond,
    26,
    colors.gold
)
local location = text(
    "Regiao",
    masthead,
    "Atlas do Arquipélago",
    UDim2.new(1, -251, 0, 21),
    UDim2.fromOffset(58, 30),
    Enum.Font.GothamMedium,
    11,
    colors.muted
)
local topActions = frame(
    "OpcoesDoMapa",
    masthead,
    UDim2.fromOffset(214, 32),
    UDim2.new(1, -225, 0, 10),
    colors.ink
)
local function overview()
    center = Vector3.zero
    height = 16000
end
button(
    "VistaMundi",
    topActions,
    "Mapa-múndi",
    UDim2.fromOffset(105, 32),
    UDim2.fromOffset(0, 0),
    overview
)
button(
    "FocarRegiao",
    topActions,
    "Focar região",
    UDim2.fromOffset(105, 32),
    UDim2.fromOffset(110, 0),
    focus
)

local panel =
    frame("PainelDeComando", gui, UDim2.fromOffset(290, 360), UDim2.fromOffset(16, 92), colors.ink)
edge(panel, 8)
text(
    "Rotulo",
    panel,
    "COMANDO",
    UDim2.fromOffset(246, 17),
    UDim2.fromOffset(15, 11),
    Enum.Font.GothamBold,
    10,
    colors.gold
)
local name = text(
    "ForcaSelecionada",
    panel,
    "Selecione uma força",
    UDim2.fromOffset(263, 30),
    UDim2.fromOffset(15, 25),
    Enum.Font.Garamond,
    24,
    colors.paper
)
local origin = text(
    "Origem",
    panel,
    "",
    UDim2.fromOffset(263, 19),
    UDim2.fromOffset(15, 54),
    Enum.Font.GothamMedium,
    11,
    colors.muted
)
local troops = button(
    "SelecionarTropas",
    panel,
    "Tropas",
    UDim2.fromOffset(126, 33),
    UDim2.fromOffset(14, 83),
    function()
        pick("Ground")
    end
)
local navy = button(
    "SelecionarNavio",
    panel,
    "Navio de guerra",
    UDim2.fromOffset(126, 33),
    UDim2.fromOffset(149, 83),
    function()
        pick("Naval")
    end
)
local divider =
    frame("Divisoria", panel, UDim2.fromOffset(262, 1), UDim2.fromOffset(14, 127), colors.line)
local context = text(
    "Destino",
    panel,
    "Destinos disponíveis",
    UDim2.fromOffset(261, 20),
    UDim2.fromOffset(15, 135),
    Enum.Font.GothamBold,
    11,
    colors.gold
)
local routes = create("ScrollingFrame", "RotasValidas", {
    Size = UDim2.fromOffset(260, 91),
    Position = UDim2.fromOffset(14, 156),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
}, panel)
create(
    "UIListLayout",
    "Lista",
    { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder },
    routes
)
local go = button(
    "ExecutarOrdem",
    panel,
    "Ordenar movimento",
    UDim2.fromOffset(262, 35),
    UDim2.fromOffset(14, 256),
    function()
        if
            selected
            and target
            and atlas.FindRoute(selected:GetAttribute("Province"), target, selectedDomain)
        then
            order("Move")
        end
    end
)
local emb = button(
    "Embarcar",
    panel,
    "Embarcar",
    UDim2.fromOffset(126, 32),
    UDim2.fromOffset(14, 298),
    function()
        if selected then
            order("Embark")
        end
    end
)
local dis = button(
    "Desembarcar",
    panel,
    "Desembarcar",
    UDim2.fromOffset(126, 32),
    UDim2.fromOffset(149, 298),
    function()
        if selected then
            order("Land")
        end
    end
)
local state = text(
    "Controle",
    panel,
    "",
    UDim2.fromOffset(261, 21),
    UDim2.fromOffset(15, 333),
    Enum.Font.GothamMedium,
    11,
    colors.muted
)

local mapPanel = frame(
    "CartaDeNavegacao",
    gui,
    UDim2.fromOffset(228, 205),
    UDim2.new(1, -244, 1, -221),
    colors.ink
)
edge(mapPanel, 8)
text(
    "CartaTitulo",
    mapPanel,
    "Carta de navegação",
    UDim2.fromOffset(160, 23),
    UDim2.fromOffset(11, 4),
    Enum.Font.Garamond,
    17,
    colors.paper
)
text(
    "Norte",
    mapPanel,
    "N",
    UDim2.fromOffset(22, 20),
    UDim2.fromOffset(204, 6),
    Enum.Font.GothamBold,
    11,
    colors.gold
)
local mini =
    frame("MiniMapa", mapPanel, UDim2.fromOffset(208, 159), UDim2.fromOffset(10, 29), colors.sea)
mini.ClipsDescendants = true
local function xy(x, z)
    return x / atlas.Bounds.X + 0.5, z / atlas.Bounds.Y + 0.5
end
for _, id in ipairs(atlas.LandOrder) do
    local land = atlas.Lands[id]
    local palette = atlas.Biomes[land.biome]
    local dz = (land.max.Y - land.min.Y) / 9
    for i = 1, 9 do
        local z = land.min.Y + (i - 0.5) * dz
        local intersections = {}
        local old = land.coast[#land.coast]
        for _, v in ipairs(land.coast) do
            if (v.Y > z) ~= (old.Y > z) then
                table.insert(intersections, (old.X - v.X) * (z - v.Y) / (old.Y - v.Y) + v.X)
            end
            old = v
        end
        table.sort(intersections)
        for k = 1, #intersections - 1, 2 do
            local x, top = xy(intersections[k], z - dz / 2)
            frame(
                "Costa",
                mini,
                UDim2.fromScale(
                    (intersections[k + 1] - intersections[k]) / atlas.Bounds.X,
                    dz / atlas.Bounds.Y
                ),
                UDim2.fromScale(x, top),
                palette.land
            )
        end
    end
end
for _, id in ipairs(atlas.ProvinceOrder) do
    local spec = atlas.Provinces[id]
    local x, z = xy(spec.x, spec.z)
    local dot = frame("Posse", mini, UDim2.fromOffset(4, 4), UDim2.fromScale(x, z), colors.paper)
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.Visible = false
    local territory = world.Provincias:FindFirstChild(id)
    local function tint()
        local owner = territory:GetAttribute("Owner")
        dot.Visible = colors[owner] ~= nil
        if dot.Visible then
            dot.BackgroundColor3 = colors[owner]
        end
    end
    if territory then
        territory:GetAttributeChangedSignal("Owner"):Connect(tint)
        tint()
    end
end
local viewport =
    frame("Camera", mini, UDim2.fromOffset(22, 14), UDim2.fromScale(0.5, 0.5), colors.paper)
viewport.BackgroundTransparency = 1
viewport.AnchorPoint = Vector2.new(0.5, 0.5)
create("UIStroke", "Visor", { Color = colors.paper, Thickness = 1 }, viewport)
local mapHit = create(
    "TextButton",
    "Navegar",
    { Size = UDim2.fromScale(1, 1), Text = "", BackgroundTransparency = 1 },
    mini
)
mapHit.InputBegan:Connect(function(event)
    if
        event.UserInputType == Enum.UserInputType.MouseButton1
        or event.UserInputType == Enum.UserInputType.Touch
    then
        local p = (Vector2.new(event.Position.X, event.Position.Y) - mini.AbsolutePosition)
            / mini.AbsoluteSize
        center = Vector3.new((p.X - 0.5) * atlas.Bounds.X, 0, (p.Y - 0.5) * atlas.Bounds.Y)
        height = math.min(height, 340)
    end
end)
text(
    "Legenda",
    mapPanel,
    "Pontos coloridos · territórios conquistados",
    UDim2.fromOffset(208, 14),
    UDim2.fromOffset(10, 189),
    Enum.Font.Gotham,
    9,
    colors.muted
)

local noticeFrame =
    frame("Avisos", gui, UDim2.new(0.58, 0, 0, 39), UDim2.new(0.5, 0, 1, -19), colors.ink)
noticeFrame.AnchorPoint = Vector2.new(0.5, 1)
edge(noticeFrame, 6)
local notice = text(
    "Mensagem",
    noticeFrame,
    "",
    UDim2.new(1, -20, 1, 0),
    UDim2.fromOffset(10, 0),
    Enum.Font.GothamMedium,
    12,
    colors.paper
)
notice.TextXAlignment = Enum.TextXAlignment.Center
local chartLabels = {}
for _, id in ipairs(atlas.LandOrder) do
    local label = text(
        "Ilha_" .. id,
        gui,
        atlas.Lands[id].label,
        UDim2.fromOffset(126, 16),
        UDim2.new(),
        Enum.Font.Garamond,
        12,
        colors.paper
    )
    label.AnchorPoint = Vector2.new(0.5, 0)
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.TextStrokeColor3 = colors.ink
    label.TextStrokeTransparency = 0.36
    chartLabels[id] = label
end
for _, control in ipairs(gui:GetChildren()) do
    if control:IsA("GuiObject") and not control.Name:match("^Ilha_") then
        control.ZIndex = 3
        for _, child in ipairs(control:GetDescendants()) do
            if child:IsA("GuiObject") then
                child.ZIndex = 4
            end
        end
    end
end
local cursor = Instance.new("Highlight", workspace)
cursor.FillTransparency = 0.82
cursor.OutlineColor = colors.gold
local filter = RaycastParams.new()
filter.FilterType = Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances =
    { forces, world.Provincias, world.Portos, world.MassasDeTerra, chart.Dominio, chart.Ilhas }
local mapLabels = {}
for _, n in ipairs(world:GetDescendants()) do
    if n:IsA("BillboardGui") then
        table.insert(mapLabels, n)
    end
end
local lastLayer
local function markLayer()
    local zoomed = height < 2400
    if zoomed == lastLayer then
        return
    end
    lastLayer = zoomed
    for _, label in ipairs(mapLabels) do
        label.Enabled = label:IsDescendantOf(chart) and not zoomed
            or not label:IsDescendantOf(chart)
                and label:GetAttribute("AtlasLayer") == "Province"
                and zoomed
    end
end

local routeFocus
local function refreshRoutes()
    local at = selected and selected:GetAttribute("Province") or ""
    local key = (selectedDomain or "") .. at
    if key == routeFocus then
        return
    end
    routeFocus = key
    for _, child in ipairs(routes:GetChildren()) do
        if child:IsA("GuiButton") then
            child:Destroy()
        end
    end
    local edges = selectedDomain == "Naval" and atlas.SeaRoutes or atlas.LandRoutes
    for _, pair in ipairs(edges) do
        local other = pair[1] == at and pair[2] or pair[2] == at and pair[1]
        if other then
            button(
                other,
                routes,
                atlas.Provinces[other].label,
                UDim2.new(1, -8, 0, 26),
                UDim2.new(),
                function()
                    target = other
                    gui:SetAttribute("SelectedProvince", other)
                end
            ).TextTruncate =
                Enum.TextTruncate.AtEnd
        end
    end
end

local lastClickAt, lastClickLand = 0, nil
local function selectAt(position, send)
    local r = camera:ScreenPointToRay(position.X, position.Y)
    local hit = workspace:Raycast(r.Origin, r.Direction * 35000, filter)
    if not hit then
        return
    end
    local part = hit.Instance
    local model = part.Parent
    local province = part:GetAttribute("ProvinceId")
    if province then
        target = province
        gui:SetAttribute("SelectedProvince", province)
        gui:SetAttribute("SelectedAt", Vector2.new(position.X, position.Y))
        if send then
            local macro = shared:FindFirstChild("MacroOrder")
            if macro then
                macro:FireServer("Attack", province, gui:GetAttribute("AttackRatio") or 50)
            end
        end
        return
    end
    if
        model:GetAttribute("OwnerUserId") == player.UserId
        and model:GetAttribute("Domain") == "Ground"
    then
        selected, selectedDomain = model, "Ground"
        return
    end
    local onChart = part:IsDescendantOf(chart)
    local chartScale = chart:GetAttribute("Scale") or 0.0105
    local wx = onChart and ((hit.Position.X - chartCenter.X) / chartScale) or hit.Position.X
    local wz = onChart and ((hit.Position.Z - chartCenter.Z) / chartScale) or hit.Position.Z
    local landId = part:GetAttribute("LandId")
        or (model and model:GetAttribute("LandId"))
        or (model and model.Parent and model.Parent:GetAttribute("LandId"))
        or atlas.LandAt(wx, wz)
    if landId then
        local land = atlas.Lands[landId]
        local nowClk = os.clock()
        if onChart and not send and lastClickLand == landId and (nowClk - lastClickAt) < 0.38 then
            center = Vector3.new(land.center.X, 0, land.center.Y)
            height = 340
            lastClickAt = 0
            return
        end
        lastClickAt, lastClickLand = nowClk, landId
        local bestId, bestDist = nil, math.huge
        for _, pid in ipairs(atlas.ProvinceOrder) do
            local p = atlas.Provinces[pid]
            if p.land == landId then
                local d = (p.x - wx) * (p.x - wx) + (p.z - wz) * (p.z - wz)
                if d < bestDist then
                    bestId, bestDist = pid, d
                end
            end
        end
        if bestId then
            target = bestId
            gui:SetAttribute("SelectedProvince", bestId)
            gui:SetAttribute("SelectedAt", Vector2.new(position.X, position.Y))
            if send then
                local macro = shared:FindFirstChild("MacroOrder")
                if macro then
                    macro:FireServer("Attack", bestId, gui:GetAttribute("AttackRatio") or 50)
                end
            end
        end
    end
end
Input.InputBegan:Connect(function(event, handled)
    if handled then
        return
    end
    if event.UserInputType == Enum.UserInputType.MouseButton1 then
        selectAt(event.Position, false)
    end
    if event.UserInputType == Enum.UserInputType.MouseButton2 then
        selectAt(event.Position, true)
    end
    if event.KeyCode == Enum.KeyCode.Home then
        overview()
    end
    if event.KeyCode == Enum.KeyCode.F then
        focus()
    end
end)
Input.TouchTapInWorld:Connect(function(position, handled)
    if not handled then
        selectAt(position, false)
    end
end)
Input.InputChanged:Connect(function(event, handled)
    if not handled and event.UserInputType == Enum.UserInputType.MouseWheel then
        if height >= 2400 and event.Position.Z > 0 then
            if center.Magnitude < 1 then
                focus()
            else
                height = 340
            end
        elseif height < 2400 then
            height = math.clamp(height * math.pow(0.82, event.Position.Z), 200, 410)
        end
    end
end)

button(
    "AlternarDominio",
    gui,
    "Domínio",
    UDim2.fromOffset(86, 29),
    UDim2.new(1, -103, 0, 78),
    function()
        showing = not showing
        local parts = world.Dominios:GetDescendants()
        for _, pin in ipairs(chart.Dominio:GetChildren()) do
            table.insert(parts, pin)
        end
        for _, p in ipairs(parts) do
            if p:IsA("BasePart") then
                p.LocalTransparencyModifier = showing and 0 or 1
            end
        end
    end
)
world.Dominios.DescendantAdded:Connect(function(p)
    if p:IsA("BasePart") and not showing then
        p.LocalTransparencyModifier = 1
    end
end)

local panelScale = create("UIScale", "Escala", {}, panel)
local mapScale = create("UIScale", "Escala", {}, mapPanel)
local function layout()
    local size = camera.ViewportSize
    local compact = size.X < 850
    panelScale.Scale = compact and math.clamp((size.Y - 152) / 360, 0.62, 0.82) or 1
    mapScale.Scale = compact and 0.67 or 1
    panel.Position = UDim2.fromOffset(compact and 9 or 16, compact and 75 or 92)
    mapPanel.AnchorPoint = Vector2.new(1, 1)
    mapPanel.Position = UDim2.new(1, compact and -8 or -16, 1, compact and -11 or -16)
    noticeFrame.Size = compact and UDim2.new(0.46, 0, 0, 32) or UDim2.new(0.54, 0, 0, 39)
    noticeFrame.Position = UDim2.new(0.5, 0, 1, -15)
    notice.TextSize = compact and 10 or 12
end
local panelToggle = button(
    "AlternarComando",
    gui,
    "Comando",
    UDim2.fromOffset(87, 29),
    UDim2.new(1, -200, 0, 78),
    function()
        panel.Visible = not panel.Visible
    end
)
layout()
camera:GetPropertyChangedSignal("ViewportSize"):Connect(layout)
local elapsed = 0
local lastWeather, weatherText = nil, "Vista geral"
Run.RenderStepped:Connect(function(dt)
    local dx = (Input:IsKeyDown(Enum.KeyCode.D) and 1 or 0)
        - (Input:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
    local dz = (Input:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
        - (Input:IsKeyDown(Enum.KeyCode.W) and 1 or 0)
    center += Vector3.new(dx, 0, dz) * dt * height * 0.72
    center = Vector3.new(
        math.clamp(center.X, -atlas.Bounds.X / 2, atlas.Bounds.X / 2),
        0,
        math.clamp(center.Z, -atlas.Bounds.Y / 2, atlas.Bounds.Y / 2)
    )
    if height >= 2400 then
        local aspect = camera.ViewportSize.X / math.max(1, camera.ViewportSize.Y)
        local chartHeight = aspect < 1.1 and math.clamp(410 / math.max(0.72, aspect), 410, 440)
            or 410
        local chartFocus = chartCenter + Vector3.new(0, 0, 10)
        camera.CFrame = CFrame.lookAt(
            chartFocus + Vector3.new(0, chartHeight, 0),
            chartFocus,
            Vector3.new(0, 0, -1)
        )
        camera.Focus = CFrame.new(chartFocus)
    else
        camera.CFrame = CFrame.lookAt(center + Vector3.new(0, height, height * 0.27), center)
        camera.Focus = CFrame.new(center)
    end
    elapsed += dt
    if elapsed < 0.12 then
        return
    end
    elapsed = 0
    if not selected then
        pick("Ground")
    end
    cursor.Adornee = selected
    markLayer()
    local offset = GuiService:GetGuiInset()
    for id, label in pairs(chartLabels) do
        local land = atlas.Lands[id]
        local center2 = chartCenter
            + Vector3.new(
                land.center.X * chart:GetAttribute("Scale"),
                4,
                land.center.Y * chart:GetAttribute("Scale")
            )
        local screen, visible = camera:WorldToViewportPoint(center2)
        label.Visible = height >= 2400 and visible
        label.Position = UDim2.fromOffset(screen.X - offset.X, screen.Y - offset.Y + 8)
    end
    refreshRoutes()
    local land = atlas.LandAt(center.X, center.Z)
    local phase = world:GetAttribute("WeatherPhase") or 0
    local climateZone = height < 2400 and land and atlas.Lands[land].biome or "Atlas"
    local key = climateZone .. phase
    if key ~= lastWeather then
        lastWeather = key
        weatherText = climate.Apply(climateZone, phase)
    end
    location.Text = height < 2400 and land and (atlas.Lands[land].label .. " · " .. weatherText)
        or "Atlas do Arquipélago · 20 ilhas"
    local current = selected and selected:GetAttribute("Province")
    name.Text = selected and selected.Name or "Selecione uma força"
    origin.Text = current and atlas.Provinces[current].label or ""
    troops.BackgroundColor3 = selectedDomain == "Ground" and colors.line or colors.teal
    navy.BackgroundColor3 = selectedDomain == "Naval" and colors.line or colors.teal
    context.Text = target and atlas.Provinces[target].label or "Destinos disponíveis"
    local canMove = selected and target and atlas.FindRoute(current, target, selectedDomain)
    go.BackgroundColor3 = canMove and colors.teal or colors.slate
    local targetNode = target and world.Provincias:FindFirstChild(target)
    local occupant = targetNode and targetNode:GetAttribute("Owner")
    local progress = targetNode and targetNode:GetAttribute("Capture") or 0
    state.Text = targetNode
            and (targetNode:GetAttribute("Contested") and "Disputado" or progress > 0 and ("Ocupação · " .. progress .. "%") or occupant and ("Domínio · " .. occupant) or "Território neutro")
        or ""
    state.TextColor3 = colors[occupant] or colors.muted
    notice.Text = height >= 2400 and "Selecione uma ilha na carta para aproximar"
        or player:GetAttribute("AtlasNotice")
        or "WASD e roda para navegar · Home para ver o atlas"
    local x, z = xy(center.X, center.Z)
    viewport.Position = UDim2.fromScale(x, z)
    viewport.Size = UDim2.fromScale(
        math.clamp(height / atlas.Bounds.X, 0.065, 0.98),
        math.clamp(height / atlas.Bounds.Y, 0.065, 0.98)
    )
end)
