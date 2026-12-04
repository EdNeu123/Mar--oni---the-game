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
local panelVisible = true
local routeFocus
local lastTarget
local colors = {
    ink = Color3.fromRGB(21, 33, 39),
    ink2 = Color3.fromRGB(29, 44, 50),
    slate = Color3.fromRGB(38, 57, 61),
    teal = Color3.fromRGB(48, 93, 94),
    line = Color3.fromRGB(132, 117, 79),
    gold = Color3.fromRGB(224, 186, 115),
    paper = Color3.fromRGB(250, 232, 196),
    paperSoft = Color3.fromRGB(238, 219, 183),
    paperInk = Color3.fromRGB(45, 43, 34),
    muted = Color3.fromRGB(180, 186, 167),
    sea = Color3.fromRGB(28, 62, 73),
    danger = Color3.fromRGB(196, 106, 88),
    success = Color3.fromRGB(126, 168, 120),
    Oeste = Color3.fromRGB(119, 200, 239),
    Leste = Color3.fromRGB(245, 153, 112),
}

local gui = Instance.new("ScreenGui")
gui.Name = "MareOniAtlasHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 10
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

local function label(name, parent, str, size, pos, font, pixels, col, props)
    local data = {
        Text = str,
        Size = size,
        Position = pos,
        BackgroundTransparency = 1,
        Font = font,
        TextSize = pixels,
        TextColor3 = col,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }
    if props then
        for k, v in pairs(props) do
            data[k] = v
        end
    end
    return create("TextLabel", name, data, parent)
end

local function edge(item, round, strokeColor)
    create("UICorner", "Canto", { CornerRadius = UDim.new(0, round) }, item)
    create(
        "UIStroke",
        "Filete",
        { Color = strokeColor or colors.line, Thickness = 1, Transparency = 0.28 },
        item
    )
end

local function rule(parent, name, size, pos, col)
    local line = frame(name, parent, size, pos, col)
    line.BorderSizePixel = 0
    return line
end

local function tag(name, parent, str, pos, width, col)
    local box = frame(name, parent, UDim2.fromOffset(width, 18), pos, col)
    edge(box, 4, col)
    local caption = label(
        "Texto",
        box,
        str,
        UDim2.fromScale(1, 1),
        UDim2.new(),
        Enum.Font.GothamBold,
        8,
        colors.paper,
        { TextXAlignment = Enum.TextXAlignment.Center }
    )
    return box, caption
end

local function button(name, parent, str, size, pos, kind, callback)
    local palette = {
        primary = { bg = colors.teal, fg = colors.paper },
        secondary = { bg = colors.slate, fg = colors.paper },
        ghost = { bg = colors.ink2, fg = colors.paper },
        active = { bg = colors.gold, fg = colors.ink },
        route = { bg = colors.slate, fg = colors.paper },
    }
    local chosen = palette[kind] or palette.secondary
    local item = create(
        "TextButton",
        name,
        {
            Size = size,
            Position = pos,
            Text = str,
            BorderSizePixel = 0,
            BackgroundColor3 = chosen.bg,
            AutoButtonColor = true,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = chosen.fg,
            TextXAlignment = Enum.TextXAlignment.Center,
        },
        parent
    )
    edge(item, 5, kind == "active" and colors.gold or colors.line)
    if callback then
        item.Activated:Connect(callback)
    end
    return item
end

local function chip(name, parent, x, width, caption, value, accent)
    local box = frame(name, parent, UDim2.fromOffset(width, 38), UDim2.fromOffset(x, 0), colors.ink2)
    edge(box, 5)
    local dot = frame("Marca", box, UDim2.fromOffset(5, 5), UDim2.fromOffset(10, 11), accent)
    dot.AnchorPoint = Vector2.new(0, 0.5)
    create("UICorner", "Canto", { CornerRadius = UDim.new(1, 0) }, dot)
    label(
        "Rotulo",
        box,
        caption,
        UDim2.fromOffset(width - 22, 12),
        UDim2.fromOffset(21, 4),
        Enum.Font.GothamBold,
        8,
        colors.muted
    )
    local number = label(
        "Valor",
        box,
        value,
        UDim2.fromOffset(width - 22, 18),
        UDim2.fromOffset(21, 16),
        Enum.Font.Garamond,
        16,
        colors.paper
    )
    return number
end

local masthead = frame(
    "Cabecalho",
    gui,
    UDim2.new(1, -32, 0, 66),
    UDim2.fromOffset(16, 10),
    colors.ink
)
edge(masthead, 8)

local crest = frame("Brasao", masthead, UDim2.fromOffset(38, 38), UDim2.fromOffset(14, 14), colors.teal)
edge(crest, 7, colors.gold)
local crestMark = label(
    "Selo",
    crest,
    "◈",
    UDim2.fromScale(1, 1),
    UDim2.new(),
    Enum.Font.GothamBold,
    21,
    colors.gold,
    { TextXAlignment = Enum.TextXAlignment.Center }
)
crestMark.TextStrokeTransparency = 0.5

local title = label(
    "Titulo",
    masthead,
    "MARÉ ONI",
    UDim2.fromOffset(260, 30),
    UDim2.fromOffset(62, 8),
    Enum.Font.Garamond,
    27,
    colors.gold
)
local subtitle = label(
    "Subtitulo",
    masthead,
    "GUERRAS DA MARÉ · ATLAS V9",
    UDim2.fromOffset(300, 16),
    UDim2.fromOffset(63, 37),
    Enum.Font.GothamMedium,
    9,
    colors.muted
)
local location = label(
    "Regiao",
    masthead,
    "Atlas do Arquipélago · 20 ilhas",
    UDim2.fromOffset(160, 16),
    UDim2.fromOffset(300, 36),
    Enum.Font.GothamMedium,
    9,
    colors.muted
)

local status = frame(
    "StatusDoAtlas",
    masthead,
    UDim2.fromOffset(360, 38),
    UDim2.new(0.5, -180, 0, 14),
    colors.ink
)
status.BackgroundTransparency = 1
local westValue = chip("Oeste", status, 0, 112, "OESTE", "00", colors.Oeste)
local eastValue = chip("Leste", status, 120, 112, "LESTE", "00", colors.Leste)
local provisionsValue = chip("Provisoes", status, 240, 120, "PROVISÕES", "200", colors.gold)

local topActions = frame(
    "AcoesDoMapa",
    masthead,
    UDim2.fromOffset(224, 32),
    UDim2.new(1, -240, 0, 17),
    colors.ink
)
button("VistaMundi", topActions, "Mapa-múndi", UDim2.fromOffset(108, 30), UDim2.fromOffset(0, 1), "ghost", function()
    center = Vector3.zero
    height = 16000
end)
button("FocarRegiao", topActions, "Focar região", UDim2.fromOffset(108, 30), UDim2.fromOffset(112, 1), "ghost", function()
    local at = target
        or selected and selected:GetAttribute("Province")
        or player:GetAttribute("InitialPort")
    local spec = atlas.Provinces[at]
    if spec then
        center = Vector3.new(spec.x, 0, spec.z)
        height = 1320
    end
end)
rule("FileteDourado", masthead, UDim2.new(1, -28, 0, 1), UDim2.fromOffset(14, 65), colors.gold)

local panel
local toggles = frame(
    "AtalhosDaHud",
    gui,
    UDim2.fromOffset(190, 30),
    UDim2.new(1, -206, 0, 84),
    colors.ink
)
toggles.BackgroundTransparency = 1
local toggleCommand
local toggleDomain
toggleCommand = button("AlternarComando", toggles, "Comando · ON", UDim2.fromOffset(92, 30), UDim2.fromOffset(0, 0), "ghost", function()
    panelVisible = not panelVisible
    panel.Visible = panelVisible
    toggleCommand.Text = panelVisible and "Comando · ON" or "Comando · OFF"
    toggleCommand.BackgroundColor3 = panelVisible and colors.teal or colors.ink2
    toggleCommand.TextColor3 = panelVisible and colors.paper or colors.muted
end)
toggleDomain = button("AlternarDominio", toggles, "Domínio · ON", UDim2.fromOffset(92, 30), UDim2.fromOffset(98, 0), "ghost", function()
    showing = not showing
    toggleDomain.Text = showing and "Domínio · ON" or "Domínio · OFF"
    toggleDomain.BackgroundColor3 = showing and colors.teal or colors.ink2
    toggleDomain.TextColor3 = showing and colors.paper or colors.muted
    local parts = world.Dominios:GetDescendants()
    for _, pin in ipairs(chart.Dominio:GetChildren()) do
        table.insert(parts, pin)
    end
    for _, p in ipairs(parts) do
        if p:IsA("BasePart") then
            p.LocalTransparencyModifier = showing and 0 or 1
        end
    end
end)

panel = frame(
    "PainelDeComando",
    gui,
    UDim2.fromOffset(300, 458),
    UDim2.fromOffset(16, 86),
    colors.ink
)
edge(panel, 8)
rule("FileteSuperior", panel, UDim2.new(1, -24, 0, 2), UDim2.fromOffset(12, 0), colors.gold)
label(
    "Rotulo",
    panel,
    "COMANDO",
    UDim2.fromOffset(160, 16),
    UDim2.fromOffset(14, 10),
    Enum.Font.GothamBold,
    9,
    colors.gold
)

local forceCard = frame(
    "ForcaSelecionada",
    panel,
    UDim2.new(1, -28, 0, 74),
    UDim2.fromOffset(14, 28),
    colors.paper
)
edge(forceCard, 6, colors.line)
local factionStripe = frame(
    "FaixaDaFaccao",
    forceCard,
    UDim2.fromOffset(4, 74),
    UDim2.fromOffset(0, 0),
    colors.Oeste
)
local forceName = label(
    "Nome",
    forceCard,
    "Nenhuma força",
    UDim2.new(1, -84, 0, 24),
    UDim2.fromOffset(14, 5),
    Enum.Font.Garamond,
    20,
    colors.paperInk
)
local forceMeta = label(
    "Origem",
    forceCard,
    "Aguardando seleção",
    UDim2.new(1, -28, 0, 16),
    UDim2.fromOffset(14, 31),
    Enum.Font.GothamMedium,
    9,
    colors.paperInk
)
local forceState = label(
    "Estado",
    forceCard,
    "SEM ORDEM",
    UDim2.new(1, -28, 0, 14),
    UDim2.fromOffset(14, 52),
    Enum.Font.GothamBold,
    8,
    colors.paperInk
)
local factionTag, factionCaption = tag(
    "Faccao",
    forceCard,
    "—",
    UDim2.new(1, -76, 0, 8),
    62,
    colors.ink
)

local tabGround = button("Tropas", panel, "Tropas", UDim2.fromOffset(132, 32), UDim2.fromOffset(14, 110), "active", function()
    selectedDomain = "Ground"
    routeFocus = nil
end)
local tabNaval = button("NavioDeGuerra", panel, "Navio de guerra", UDim2.fromOffset(132, 32), UDim2.fromOffset(154, 110), "secondary", function()
    selectedDomain = "Naval"
    routeFocus = nil
end)

local destinationTitle = label(
    "Destinos",
    panel,
    "DESTINOS",
    UDim2.fromOffset(150, 16),
    UDim2.fromOffset(14, 152),
    Enum.Font.GothamBold,
    9,
    colors.gold
)
local destinationCount = label(
    "Contagem",
    panel,
    "0",
    UDim2.fromOffset(64, 16),
    UDim2.new(1, -78, 0, 152),
    Enum.Font.GothamBold,
    9,
    colors.muted,
    { TextXAlignment = Enum.TextXAlignment.Right }
)

local routes = create(
    "ScrollingFrame",
    "RotasValidas",
    {
        Size = UDim2.new(1, -28, 0, 92),
        Position = UDim2.fromOffset(14, 172),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = colors.line,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ClipsDescendants = true,
    },
    panel
)
create("UIListLayout", "Lista", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, routes)
local routeEmpty = label(
    "Vazio",
    panel,
    "Sem rotas neste domínio.\nSelecione outra formação.",
    UDim2.new(1, -28, 0, 38),
    UDim2.fromOffset(14, 188),
    Enum.Font.GothamMedium,
    10,
    colors.muted,
    {
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
    }
)
routeEmpty.Visible = false

local go = button("ExecutarOrdem", panel, "Ordenar movimento", UDim2.new(1, -28, 0, 36), UDim2.fromOffset(14, 270), "primary", function()
    if
        selected
        and target
        and atlas.FindRoute(selected:GetAttribute("Province"), target, selectedDomain)
    then
        remote:FireServer("Move", selected, target)
    end
end)
go.TextSize = 11

local embark = button("Embarcar", panel, "Embarcar", UDim2.fromOffset(132, 32), UDim2.fromOffset(14, 316), "secondary", function()
    if selected then
        remote:FireServer("Embark", selected, target)
    end
end)
embark.TextSize = 10
local land = button("Desembarcar", panel, "Desembarcar", UDim2.fromOffset(132, 32), UDim2.fromOffset(154, 316), "secondary", function()
    if selected then
        remote:FireServer("Land", selected, target)
    end
end)
land.TextSize = 10

rule("DivisoriaAlvo", panel, UDim2.new(1, -28, 0, 1), UDim2.fromOffset(14, 358), colors.line)
label(
    "RotuloAlvo",
    panel,
    "ALVO",
    UDim2.fromOffset(80, 14),
    UDim2.fromOffset(14, 366),
    Enum.Font.GothamBold,
    8,
    colors.gold
)
local targetName = label(
    "Alvo",
    panel,
    "Nenhum destino selecionado",
    UDim2.new(1, -28, 0, 22),
    UDim2.fromOffset(14, 380),
    Enum.Font.Garamond,
    17,
    colors.paper
)
local targetMeta = label(
    "AlvoDetalhe",
    panel,
    "Escolha uma província na carta ou na lista",
    UDim2.new(1, -28, 0, 14),
    UDim2.fromOffset(14, 404),
    Enum.Font.GothamMedium,
    9,
    colors.muted
)
local captureTrack = frame(
    "Progresso",
    panel,
    UDim2.new(1, -28, 0, 6),
    UDim2.fromOffset(14, 424),
    colors.slate
)
edge(captureTrack, 3)
local captureFill = frame("Preenchimento", captureTrack, UDim2.new(0, 0, 1, 0), UDim2.new(), colors.gold)
edge(captureFill, 3, colors.gold)
local captureText = label(
    "EstadoDoAlvo",
    panel,
    "Aguardando destino",
    UDim2.new(1, -28, 0, 14),
    UDim2.fromOffset(14, 434),
    Enum.Font.GothamMedium,
    9,
    colors.muted
)

local mapPanel = frame(
    "CartaDeNavegacao",
    gui,
    UDim2.fromOffset(252, 252),
    UDim2.new(1, -16, 1, -16),
    colors.ink
)
mapPanel.AnchorPoint = Vector2.new(1, 1)
edge(mapPanel, 8)
label(
    "CartaTitulo",
    mapPanel,
    "Carta de navegação",
    UDim2.fromOffset(180, 22),
    UDim2.fromOffset(12, 5),
    Enum.Font.Garamond,
    17,
    colors.paper
)
label(
    "CartaSubtitulo",
    mapPanel,
    "20 ilhas · 29 rotas navais",
    UDim2.fromOffset(180, 14),
    UDim2.fromOffset(12, 24),
    Enum.Font.GothamMedium,
    8,
    colors.muted
)
label(
    "Norte",
    mapPanel,
    "N",
    UDim2.fromOffset(20, 20),
    UDim2.new(1, -30, 0, 6),
    Enum.Font.GothamBold,
    10,
    colors.gold,
    { TextXAlignment = Enum.TextXAlignment.Center }
)

local mini = frame("MiniMapa", mapPanel, UDim2.fromOffset(228, 166), UDim2.fromOffset(12, 42), colors.sea)
mini.ClipsDescendants = true
edge(mini, 4, colors.line)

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
        local owner = territory and territory:GetAttribute("Owner")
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

local targetRing = frame(
    "AlvoNoMapa",
    mini,
    UDim2.fromOffset(12, 12),
    UDim2.fromScale(0.5, 0.5),
    colors.gold
)
targetRing.AnchorPoint = Vector2.new(0.5, 0.5)
targetRing.BackgroundTransparency = 1
targetRing.Visible = false
create("UIStroke", "Contorno", { Color = colors.gold, Thickness = 2 }, targetRing)

local viewport = frame("Camera", mini, UDim2.fromOffset(22, 14), UDim2.fromScale(0.5, 0.5), colors.paper)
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
        height = math.min(height, 1450)
    end
end)

local legend = label(
    "Legenda",
    mapPanel,
    "",
    UDim2.new(1, -24, 0, 30),
    UDim2.fromOffset(12, 212),
    Enum.Font.GothamMedium,
    8,
    colors.muted,
    { RichText = true }
)
legend.Text =
    '<font color="#77C8EF">● Oeste</font>  <font color="#F59970">● Leste</font>  ○ Neutro\n▣ Área da câmera · clique ou toque para navegar'

local ambient = label(
    "Ambiente",
    gui,
    "",
    UDim2.new(0.48, 0, 0, 18),
    UDim2.new(0.5, 0, 1, -57),
    Enum.Font.GothamBold,
    9,
    colors.muted,
    {
        TextXAlignment = Enum.TextXAlignment.Center,
        TextStrokeColor3 = colors.ink,
        TextStrokeTransparency = 0.2,
    }
)
ambient.AnchorPoint = Vector2.new(0.5, 1)

local actionNotice = frame(
    "Avisos",
    gui,
    UDim2.new(0.54, 0, 0, 36),
    UDim2.new(0.5, 0, 1, -12),
    colors.ink
)
actionNotice.AnchorPoint = Vector2.new(0.5, 1)
edge(actionNotice, 6)
local notice = label(
    "Mensagem",
    actionNotice,
    "",
    UDim2.new(1, -22, 1, 0),
    UDim2.fromOffset(11, 0),
    Enum.Font.GothamMedium,
    11,
    colors.paper,
    { TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true }
)

local chartLabels = {}
for _, id in ipairs(atlas.LandOrder) do
    local chartLabel = label(
        "Ilha_" .. id,
        gui,
        atlas.Lands[id].label,
        UDim2.fromOffset(132, 16),
        UDim2.new(),
        Enum.Font.Garamond,
        12,
        colors.paper,
        {
            TextXAlignment = Enum.TextXAlignment.Center,
            TextStrokeColor3 = colors.ink,
            TextStrokeTransparency = 0.36,
        }
    )
    chartLabel.AnchorPoint = Vector2.new(0.5, 0)
    chartLabel.Visible = false
    chartLabels[id] = chartLabel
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
-- A lista de rotas é criada em tempo de execução; sem este ajuste ela fica
-- atrás do fundo do painel por causa do ZIndex global.
for _, child in ipairs(routes:GetDescendants()) do
    if child:IsA("GuiObject") then
        child.ZIndex = 8
    end
end
routes.DescendantAdded:Connect(function(child)
    if child:IsA("GuiObject") then
        child.ZIndex = 8
    end
end)

local cursor = Instance.new("Highlight", workspace)
cursor.FillTransparency = 0.82
cursor.OutlineColor = colors.gold
local filter = RaycastParams.new()
filter.FilterType = Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances = { forces, world.Provincias, world.Portos, chart.Ilhas }
local mapLabels = {}
for _, n in ipairs(world:GetDescendants()) do
    if n:IsA("BillboardGui") then
        table.insert(mapLabels, n)
    end
end

local lastLayer
local function markLayer()
    local zoomed = height < 5200
    if zoomed == lastLayer then
        return
    end
    lastLayer = zoomed
    for _, item in ipairs(mapLabels) do
        item.Enabled = item:IsDescendantOf(chart) and not zoomed
            or not item:IsDescendantOf(chart)
                and item:GetAttribute("AtlasLayer") == "Province"
                and zoomed
    end
end

local function refreshTarget()
    local spec = target and atlas.Provinces[target]
    local node = target and world.Provincias:FindFirstChild(target)
    if not spec then
        targetName.Text = "Nenhum destino selecionado"
        targetMeta.Text = "Escolha uma província na carta ou na lista"
        targetMeta.TextColor3 = colors.muted
        captureText.Text = "Aguardando destino"
        captureText.TextColor3 = colors.muted
        captureFill.Size = UDim2.new(0, 0, 1, 0)
        targetRing.Visible = false
        lastTarget = target
        return
    end

    local owner = node and node:GetAttribute("Owner")
    local progress = node and node:GetAttribute("Capture") or 0
    local biome = atlas.Lands[spec.land].biome
    targetName.Text = spec.label
    targetMeta.Text = (owner or "Território neutro") .. " · " .. biome
    targetMeta.TextColor3 = colors[owner] or colors.muted
    captureText.Text = node and node:GetAttribute("Contested")
            and "Disputado · presença inimiga"
        or progress > 0 and ("Ocupação · " .. progress .. "%")
        or selectedDomain == "Naval" and "Travessia naval"
        or "Rota terrestre"
    captureText.TextColor3 = colors[owner] or colors.muted
    captureFill.Size = UDim2.new(math.clamp(progress / 100, 0, 1), 0, 1, 0)
    captureFill.BackgroundColor3 = colors[owner] or colors.gold
    targetRing.Visible = true
    local x, z = xy(spec.x, spec.z)
    targetRing.Position = UDim2.fromScale(x, z)
    lastTarget = target
end

local function refreshRoutes()
    local at = selected and selected:GetAttribute("Province") or ""
    local key = (selectedDomain or "") .. at
    if key == routeFocus and lastTarget == target then
        return
    end
    routeFocus = key
    for _, child in ipairs(routes:GetChildren()) do
        if child:IsA("GuiButton") then
            child:Destroy()
        end
    end
    local edges = selectedDomain == "Naval" and atlas.SeaRoutes or atlas.LandRoutes
    local count = 0
    for _, pair in ipairs(edges) do
        local other = pair[1] == at and pair[2] or pair[2] == at and pair[1]
        if other then
            count += 1
            local routeButton = button(
                other,
                routes,
                atlas.Provinces[other].label,
                UDim2.new(1, -8, 0, 28),
                UDim2.new(),
                "route",
                function()
                    target = other
                    refreshTarget()
                end
            )
            routeButton.TextXAlignment = Enum.TextXAlignment.Left
            routeButton.TextSize = 10
            routeButton.TextTruncate = Enum.TextTruncate.AtEnd
            routeButton.ZIndex = 8
            create(
                "UIPadding",
                "Recuo",
                { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) },
                routeButton
            )
        end
    end
    destinationCount.Text = tostring(count)
    routeEmpty.Visible = count == 0
    refreshTarget()
end

local function pick(domain)
    selectedDomain = domain
    selected = nil
    for _, node in ipairs(forces:GetChildren()) do
        if
            node:GetAttribute("OwnerUserId") == player.UserId
            and node:GetAttribute("Domain") == domain
        then
            selected = node
            break
        end
    end
    routeFocus = nil
end

local function order(action)
    if selected then
        remote:FireServer(action, selected, target)
    end
end

local function selectAt(position, send)
    local r = camera:ScreenPointToRay(position.X, position.Y)
    local hit = workspace:Raycast(r.Origin, r.Direction * 35000, filter)
    if not hit then
        return
    end
    local part = hit.Instance
    local model = part.Parent
    if model:GetAttribute("LandId") and part:IsDescendantOf(chart) then
        local land = atlas.Lands[model:GetAttribute("LandId")]
        center = Vector3.new(land.center.X, 0, land.center.Y)
        height = 1320
        return
    end
    if model:GetAttribute("OwnerUserId") == player.UserId then
        selected, selectedDomain = model, model:GetAttribute("Domain")
        routeFocus = nil
    else
        local province = part:GetAttribute("ProvinceId")
        if province then
            target = province
            refreshTarget()
            if send then
                order("Move")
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
        center = Vector3.zero
        height = 16000
    end
    if event.KeyCode == Enum.KeyCode.F then
        local at = target or selected and selected:GetAttribute("Province")
        local spec = atlas.Provinces[at]
        if spec then
            center = Vector3.new(spec.x, 0, spec.z)
            height = 1320
        end
    end
    if event.KeyCode == Enum.KeyCode.Escape then
        target = nil
        refreshTarget()
    end
end)
Input.TouchTapInWorld:Connect(function(position, handled)
    if not handled then
        selectAt(position, false)
    end
end)
Input.InputChanged:Connect(function(event, handled)
    if not handled and event.UserInputType == Enum.UserInputType.MouseWheel then
        if height >= 5200 and event.Position.Z > 0 then
            if center.Magnitude < 1 then
                local at = target or selected and selected:GetAttribute("Province")
                local spec = atlas.Provinces[at]
                if spec then
                    center = Vector3.new(spec.x, 0, spec.z)
                    height = 1320
                end
            else
                height = 1450
            end
        elseif height < 5200 then
            height = math.clamp(height * math.pow(0.82, event.Position.Z), 460, 2350)
        end
    end
end)

for _, p in ipairs(world.Dominios:GetDescendants()) do
    if p:IsA("BasePart") then
        p.LocalTransparencyModifier = showing and 0 or 1
    end
end
for _, p in ipairs(chart.Dominio:GetChildren()) do
    if p:IsA("BasePart") then
        p.LocalTransparencyModifier = showing and 0 or 1
    end
end

local panelScale = create("UIScale", "Escala", {}, panel)
local mapScale = create("UIScale", "Escala", {}, mapPanel)
local function layout()
    local size = camera.ViewportSize
    local compact = size.X < 1040
    local tight = size.Y < 700
    panelScale.Scale = compact and math.clamp((size.Y - 160) / 458, 0.66, 0.88) or 1
    mapScale.Scale = compact and 0.72 or 1
    panel.Position = UDim2.fromOffset(compact and 8 or 16, tight and 78 or 86)
    mapPanel.Position = UDim2.new(1, compact and -8 or -16, 1, compact and -8 or -16)
    status.Visible = size.X >= 1040
    location.Visible = size.X >= 1280
    title.TextSize = compact and 22 or 27
    subtitle.TextSize = compact and 8 or 9
    actionNotice.Size = compact and UDim2.new(0.46, 0, 0, 32) or UDim2.new(0.54, 0, 0, 36)
    actionNotice.Position = UDim2.new(0.5, 0, 1, compact and -10 or -12)
    ambient.Size = compact and UDim2.new(0.42, 0, 0, 16) or UDim2.new(0.48, 0, 0, 18)
    ambient.Position = UDim2.new(0.5, 0, 1, compact and -50 or -57)
    notice.TextSize = compact and 9 or 11
end
layout()
camera:GetPropertyChangedSignal("ViewportSize"):Connect(layout)

local elapsed = 0
local lastWeather, weatherText = nil, "Atlas"
local function refreshCounts()
    local counts = { Oeste = 0, Leste = 0 }
    for _, province in ipairs(world.Provincias:GetChildren()) do
        local owner = province:GetAttribute("Owner")
        if counts[owner] then
            counts[owner] += 1
        end
    end
    westValue.Text = string.format("%02d", counts.Oeste)
    eastValue.Text = string.format("%02d", counts.Leste)
end
refreshCounts()
task.spawn(function()
    while gui.Parent do
        refreshCounts()
        task.wait(0.5)
    end
end)

local function refreshProvisions()
    provisionsValue.Text = tostring(player:GetAttribute("Provisions") or 200)
end
refreshProvisions()
player:GetAttributeChangedSignal("Provisions"):Connect(refreshProvisions)

local function ownedTroop()
    for _, node in ipairs(forces:GetChildren()) do
        if
            node:GetAttribute("OwnerUserId") == player.UserId
            and node:GetAttribute("Domain") == "Ground"
        then
            return node
        end
    end
end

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
    if height >= 5200 then
        local aspect = camera.ViewportSize.X / math.max(1, camera.ViewportSize.Y)
        local chartHeight = math.max(532, 660 / math.max(0.75, aspect) * 1.26)
        local chartFocus = chartCenter + Vector3.new(-63, 0, -25)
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
    refreshRoutes()

    local offset = GuiService:GetGuiInset()
    for id, chartLabel in pairs(chartLabels) do
        local land = atlas.Lands[id]
        local center2 = chartCenter
            + Vector3.new(
                land.center.X * chart:GetAttribute("Scale"),
                4,
                land.center.Y * chart:GetAttribute("Scale")
            )
        local screen, visible = camera:WorldToViewportPoint(center2)
        local x = math.clamp(screen.X - offset.X, 26, camera.ViewportSize.X - 26)
        local y = math.clamp(screen.Y - offset.Y + 8, 86, camera.ViewportSize.Y - 92)
        chartLabel.Position = UDim2.fromOffset(x, y)
        chartLabel.Visible = height >= 5200 and visible
    end

    local land = atlas.LandAt(center.X, center.Z)
    local phase = world:GetAttribute("WeatherPhase") or 0
    local climateZone = height < 5200 and land and atlas.Lands[land].biome or "Atlas"
    local key = climateZone .. phase
    if key ~= lastWeather then
        lastWeather = key
        weatherText = climate.Apply(climateZone, phase)
    end

    local current = selected and selected:GetAttribute("Province")
    local faction = selected and selected:GetAttribute("Faction") or "Neutro"
    local troop = ownedTroop()
    local embarked = troop and troop:GetAttribute("Embarked")
    local forceStateText = "SEM ORDEM"
    if selected then
        if selected:GetAttribute("Sailing") then
            forceStateText = "EM TRÂNSITO"
        elseif embarked then
            forceStateText = "EMBARCADO"
        elseif selectedDomain == "Naval" then
            forceStateText = "NO PORTO"
        else
            forceStateText = "EM TERRA"
        end
    end
    local forceOrigin = current and atlas.Provinces[current].label or "Aguardando seleção"
    forceName.Text = selected and selected.Name or "Nenhuma força"
    forceMeta.Text = string.upper(forceOrigin)
    forceState.Text = forceStateText
    factionTag.BackgroundColor3 = colors[faction] or colors.ink
    factionCaption.Text = string.upper(faction)
    factionStripe.BackgroundColor3 = colors[faction] or colors.muted
    forceName.TextColor3 = colors.paperInk
    forceMeta.TextColor3 = colors.paperInk
    forceState.TextColor3 = colors.paperInk

    tabGround.BackgroundColor3 = selectedDomain == "Ground" and colors.gold or colors.slate
    tabGround.TextColor3 = selectedDomain == "Ground" and colors.ink or colors.paper
    tabNaval.BackgroundColor3 = selectedDomain == "Naval" and colors.gold or colors.slate
    tabNaval.TextColor3 = selectedDomain == "Naval" and colors.ink or colors.paper

    location.Text = height < 5200 and land and (atlas.Lands[land].label .. " · " .. weatherText)
        or "Atlas do Arquipélago · 20 ilhas"
    ambient.Text = "AMBIENTE · " .. string.upper(weatherText)

    local canMove = selected and target and atlas.FindRoute(current, target, selectedDomain)
    go.BackgroundColor3 = canMove and colors.teal or colors.slate
    go.TextColor3 = canMove and colors.paper or colors.muted

    local canEmbark = selected and selectedDomain == "Ground" and not embarked
    local canLand = selected and selectedDomain == "Naval" and embarked
    embark.BackgroundColor3 = canEmbark and colors.teal or colors.slate
    embark.TextColor3 = canEmbark and colors.paper or colors.muted
    land.BackgroundColor3 = canLand and colors.teal or colors.slate
    land.TextColor3 = canLand and colors.paper or colors.muted

    notice.Text = height >= 5200 and "Selecione uma ilha na carta para aproximar"
        or player:GetAttribute("AtlasNotice")
        or "WASD e roda para navegar · Home para o atlas"
    local x, z = xy(center.X, center.Z)
    viewport.Position = UDim2.fromScale(x, z)
    viewport.Size = UDim2.fromScale(
        math.clamp(height / atlas.Bounds.X, 0.065, 0.98),
        math.clamp(height / atlas.Bounds.Y, 0.065, 0.98)
    )
end)
