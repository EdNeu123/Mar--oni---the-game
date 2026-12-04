-- HUD personalizada · Atlas v10 · assets NVIDIA FLUX 3 Image Klein.
-- Camada de apresentação da HUD.
-- Mantém o controlador atual (AtlasView) e reorganiza os componentes já criados,
-- acrescentando leitura de facção, domínio, alvo e progresso de ocupação.

local Players = game:GetService("Players")
local Rep = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local shared = Rep:WaitForChild("MareOni")
local atlas = require(shared:WaitForChild("Atlas"))
local function mapPoint(x, z)
    return x / atlas.Bounds.X + 0.5, z / atlas.Bounds.Y + 0.5
end
local world = workspace:WaitForChild("MundoMaritimo")
local forces = workspace:WaitForChild("MareOniRuntime"):WaitForChild("Forcas")
local gui = player:WaitForChild("PlayerGui"):WaitForChild("MareOniAtlasHUD")
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local assets = {
    panel = "rbxassetid://99400266134661",
    paper = "rbxassetid://134842412868050",
    minimap = "rbxassetid://117824820716503",
    crest = "rbxassetid://122978843033624",
    button = "rbxassetid://131341449933997",
}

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
    danger = Color3.fromRGB(210, 112, 88),
    Oeste = Color3.fromRGB(119, 200, 239),
    Leste = Color3.fromRGB(245, 153, 112),
}

local function create(class, name, props, parent)
    local item = Instance.new(class)
    item.Name = name
    for key, value in pairs(props) do
        item[key] = value
    end
    item.Parent = parent
    return item
end

local function frame(name, parent, size, position, color)
    return create(
        "Frame",
        name,
        { Size = size, Position = position, BackgroundColor3 = color, BorderSizePixel = 0 },
        parent
    )
end

local function label(name, parent, text, size, position, font, pixels, color, props)
    local data = {
        Text = text,
        Size = size,
        Position = position,
        BackgroundTransparency = 1,
        Font = font,
        TextSize = pixels,
        TextColor3 = color,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }
    if props then
        for key, value in pairs(props) do
            data[key] = value
        end
    end
    return create("TextLabel", name, data, parent)
end

local function edge(item, radius, strokeColor, transparency)
    if not item:FindFirstChild("Canto") then
        create("UICorner", "Canto", { CornerRadius = UDim.new(0, radius) }, item)
    end
    if not item:FindFirstChild("Filete") then
        create("UIStroke", "Filete", {
            Color = strokeColor or colors.line,
            Thickness = 1,
            Transparency = transparency or 0.28,
        }, item)
    end
end

local function move(item, position, size)
    if position then
        item.Position = position
    end
    if size then
        item.Size = size
    end
end

local masthead = gui:WaitForChild("Cabecalho")
local title = masthead:WaitForChild("Titulo")
local region = masthead:WaitForChild("Regiao")
local panel = gui:WaitForChild("PainelDeComando")
local routes = panel:WaitForChild("RotasValidas")
local mapPanel = gui:WaitForChild("CartaDeNavegacao")
local mini = mapPanel:WaitForChild("MiniMapa")
local legend = mapPanel:WaitForChild("Legenda")
local destination = panel:WaitForChild("Destino")
local control = panel:WaitForChild("Controle")
local forceName = panel:WaitForChild("ForcaSelecionada")
local forceOrigin = panel:WaitForChild("Origem")
local noticeFrame = gui:WaitForChild("Avisos")
local noticeText = noticeFrame:WaitForChild("Mensagem")
local commandButton = gui:WaitForChild("AlternarComando")
local domainButton = gui:WaitForChild("AlternarDominio")

masthead.Size = UDim2.new(1, -32, 0, 66)
masthead:FindFirstChild("Canto").CornerRadius = UDim.new(0, 8)
title.Position = UDim2.fromOffset(62, 8)
title.Size = UDim2.fromOffset(260, 30)
title.TextSize = 27
region.Position = UDim2.fromOffset(300, 36)
region.Size = UDim2.fromOffset(180, 16)
region.Font = Enum.Font.GothamMedium
region.TextSize = 9
region.TextColor3 = colors.muted

local subtitle = label(
    "Subtitulo",
    masthead,
    "GUERRAS DA MARÉ · ATLAS V13",
    UDim2.fromOffset(300, 16),
    UDim2.fromOffset(63, 37),
    Enum.Font.GothamMedium,
    9,
    colors.muted
)
subtitle.ZIndex = 5

local goldRule =
    frame("FileteDourado", masthead, UDim2.new(1, -28, 0, 1), UDim2.fromOffset(14, 65), colors.gold)
goldRule.ZIndex = 5

local mapActions = masthead:FindFirstChild("OpcoesDoMapa")
if mapActions then
    mapActions.Position = UDim2.new(1, -240, 0, 17)
    for _, child in ipairs(mapActions:GetChildren()) do
        if child:IsA("TextButton") then
            child.Size = UDim2.fromOffset(108, 30)
            child.Font = Enum.Font.GothamBold
            child.TextSize = 9
            child.BackgroundColor3 = colors.ink2
            child.TextColor3 = colors.paper
            edge(child, 5)
        end
    end
end

local status = frame(
    "StatusDoAtlas",
    masthead,
    UDim2.fromOffset(360, 38),
    UDim2.new(0.5, -180, 0, 14),
    colors.ink
)
status.BackgroundTransparency = 1
status.ZIndex = 5

local function chip(name, x, width, caption, value, accent)
    local box =
        frame(name, status, UDim2.fromOffset(width, 38), UDim2.fromOffset(x, 0), colors.ink2)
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
    return label(
        "Valor",
        box,
        value,
        UDim2.fromOffset(width - 22, 18),
        UDim2.fromOffset(21, 16),
        Enum.Font.Garamond,
        16,
        colors.paper
    )
end

local westValue = chip("Oeste", 0, 112, "OESTE", "00", colors.Oeste)
local eastValue = chip("Leste", 120, 112, "LESTE", "00", colors.Leste)
local provisionsValue = chip("Provisoes", 240, 120, "PROVISÕES", "200", colors.gold)

panel.Size = UDim2.fromOffset(300, 458)
panel:FindFirstChild("Canto").CornerRadius = UDim.new(0, 8)
local panelRule =
    frame("FileteSuperior", panel, UDim2.new(1, -24, 0, 2), UDim2.fromOffset(12, 0), colors.gold)
panelRule.ZIndex = 5
local panelTitle = panel:WaitForChild("Rotulo")
panelTitle.Position = UDim2.fromOffset(58, 14)
panelTitle.Size = UDim2.fromOffset(160, 16)
panelTitle.Font = Enum.Font.GothamBold
panelTitle.TextSize = 9
panelTitle.TextColor3 = colors.gold

local forceCard = frame(
    "CartaoDaForca",
    panel,
    UDim2.new(1, -28, 0, 74),
    UDim2.fromOffset(14, 28),
    colors.paperSoft
)
edge(forceCard, 6, colors.line)
forceCard.ZIndex = 5
local forceStripe =
    frame("FaixaDaFaccao", forceCard, UDim2.fromOffset(4, 74), UDim2.fromOffset(0, 0), colors.Oeste)
forceStripe.ZIndex = 6

forceName.Parent = forceCard
forceName.Position = UDim2.fromOffset(14, 5)
forceName.Size = UDim2.new(1, -88, 0, 24)
forceName.Font = Enum.Font.Garamond
forceName.TextSize = 20
forceName.TextColor3 = colors.paperInk
forceName.ZIndex = 6

forceOrigin.Parent = forceCard
forceOrigin.Position = UDim2.fromOffset(14, 31)
forceOrigin.Size = UDim2.new(1, -28, 0, 16)
forceOrigin.Font = Enum.Font.GothamMedium
forceOrigin.TextSize = 9
forceOrigin.TextColor3 = colors.paperInk
forceOrigin.ZIndex = 6

local factionTag =
    frame("Faccao", forceCard, UDim2.fromOffset(62, 18), UDim2.new(1, -76, 0, 8), colors.ink)
edge(factionTag, 4, colors.ink)
factionTag.ZIndex = 6
local factionText = label(
    "Texto",
    factionTag,
    "—",
    UDim2.fromScale(1, 1),
    UDim2.new(),
    Enum.Font.GothamBold,
    8,
    colors.paper,
    { TextXAlignment = Enum.TextXAlignment.Center }
)
factionText.ZIndex = 7
local forceState = label(
    "EstadoDaForca",
    forceCard,
    "SEM ORDEM",
    UDim2.new(1, -28, 0, 14),
    UDim2.fromOffset(14, 52),
    Enum.Font.GothamBold,
    8,
    colors.paperInk
)
forceState.ZIndex = 6

local troops = panel:WaitForChild("SelecionarTropas")
local navy = panel:WaitForChild("SelecionarNavio")
move(troops, UDim2.fromOffset(14, 110), UDim2.fromOffset(132, 32))
move(navy, UDim2.fromOffset(154, 110), UDim2.fromOffset(132, 32))
troops.Text = "Tropas"
navy.Text = "Navio de guerra"
troops.TextSize = 10
navy.TextSize = 10
troops.Font = Enum.Font.GothamBold
navy.Font = Enum.Font.GothamBold

local divider = panel:WaitForChild("Divisoria")
divider.Visible = false

destination.Visible = false
control.Visible = false

local destinationsTitle = label(
    "DestinosTitulo",
    panel,
    "DESTINOS",
    UDim2.fromOffset(150, 16),
    UDim2.fromOffset(22, 152),
    Enum.Font.GothamBold,
    9,
    colors.gold
)
destinationsTitle.ZIndex = 5
local destinationCount = label(
    "DestinosContagem",
    panel,
    "0",
    UDim2.fromOffset(64, 16),
    UDim2.new(1, -78, 0, 152),
    Enum.Font.GothamBold,
    9,
    colors.muted,
    { TextXAlignment = Enum.TextXAlignment.Right }
)
destinationCount.ZIndex = 5

move(routes, UDim2.fromOffset(22, 172), UDim2.new(1, -44, 0, 92))
routes.ScrollBarThickness = 3
routes.ScrollBarImageColor3 = colors.line

local routeEmpty = label(
    "RotasVazias",
    panel,
    "Sem rotas neste domínio.\nSelecione outra formação.",
    UDim2.new(1, -44, 0, 38),
    UDim2.fromOffset(22, 188),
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
routeEmpty.ZIndex = 6

local function countRoutes()
    local count = 0
    for _, child in ipairs(routes:GetChildren()) do
        if child:IsA("GuiButton") then
            count += 1
        end
    end
    destinationCount.Text = tostring(count)
    routeEmpty.Visible = count == 0
end
routes.DescendantAdded:Connect(function(child)
    if child:IsA("GuiButton") then
        child.ZIndex = 8
        child.TextXAlignment = Enum.TextXAlignment.Left
        child.TextSize = 10
        if not child:FindFirstChild("Recuo") then
            create(
                "UIPadding",
                "Recuo",
                { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) },
                child
            )
        end
    elseif child:IsA("GuiObject") then
        child.ZIndex = 8
    end
    task.defer(countRoutes)
end)
routes.DescendantRemoving:Connect(function()
    task.defer(countRoutes)
end)
countRoutes()

local orderButton = panel:WaitForChild("ExecutarOrdem")
local embarkButton = panel:WaitForChild("Embarcar")
local landButton = panel:WaitForChild("Desembarcar")
move(orderButton, UDim2.fromOffset(22, 270), UDim2.new(1, -44, 0, 36))
orderButton.TextSize = 11
move(embarkButton, UDim2.fromOffset(14, 316), UDim2.fromOffset(132, 32))
move(landButton, UDim2.fromOffset(154, 316), UDim2.fromOffset(132, 32))
embarkButton.TextSize = 10
landButton.TextSize = 10

local targetRule =
    frame("DivisoriaAlvo", panel, UDim2.new(1, -44, 0, 1), UDim2.fromOffset(22, 358), colors.line)
targetRule.ZIndex = 5
local targetTitle = label(
    "AlvoTitulo",
    panel,
    "ALVO",
    UDim2.fromOffset(80, 14),
    UDim2.fromOffset(22, 366),
    Enum.Font.GothamBold,
    8,
    colors.gold
)
targetTitle.ZIndex = 5
local targetName = label(
    "AlvoNome",
    panel,
    "Nenhum destino selecionado",
    UDim2.new(1, -44, 0, 22),
    UDim2.fromOffset(22, 380),
    Enum.Font.Garamond,
    17,
    colors.paper
)
targetName.ZIndex = 5
local targetMeta = label(
    "AlvoDetalhe",
    panel,
    "Escolha uma província na carta ou na lista",
    UDim2.new(1, -44, 0, 14),
    UDim2.fromOffset(22, 404),
    Enum.Font.GothamMedium,
    9,
    colors.muted
)
targetMeta.ZIndex = 5
local captureTrack =
    frame("Progresso", panel, UDim2.new(1, -44, 0, 6), UDim2.fromOffset(22, 424), colors.slate)
captureTrack.ZIndex = 5
edge(captureTrack, 3)
local captureFill =
    frame("Preenchimento", captureTrack, UDim2.new(0, 0, 1, 0), UDim2.new(), colors.gold)
captureFill.ZIndex = 6
edge(captureFill, 3, colors.gold)
local captureText = label(
    "EstadoDoAlvo",
    panel,
    "Aguardando destino",
    UDim2.new(1, -44, 0, 14),
    UDim2.fromOffset(22, 434),
    Enum.Font.GothamMedium,
    9,
    colors.muted
)
captureText.ZIndex = 5

mapPanel.Size = UDim2.fromOffset(252, 252)
mapPanel:FindFirstChild("Canto").CornerRadius = UDim.new(0, 8)
local mapTitle = mapPanel:WaitForChild("CartaTitulo")
move(mapTitle, UDim2.fromOffset(70, 12), UDim2.fromOffset(160, 22))
mapTitle.Font = Enum.Font.Garamond
mapTitle.TextSize = 17
local mapSubtitle = label(
    "CartaSubtitulo",
    mapPanel,
    "20 ilhas · 21 rotas navais",
    UDim2.fromOffset(160, 14),
    UDim2.fromOffset(70, 28),
    Enum.Font.GothamMedium,
    8,
    colors.muted
)
mapSubtitle.ZIndex = 5
local north = mapPanel:WaitForChild("Norte")
move(north, UDim2.new(1, -34, 0, 10), UDim2.fromOffset(20, 20))
north.TextSize = 10
north.TextColor3 = colors.gold
move(mini, UDim2.fromOffset(18, 46), UDim2.fromOffset(216, 156))
legend.Position = UDim2.fromOffset(18, 202)
legend.Size = UDim2.new(1, -36, 0, 36)
legend.Text =
    '<font color="#77C8EF">● Oeste</font>  <font color="#F59970">● Leste</font>  ○ Neutro\n▣ Área da câmera · clique ou toque para navegar\n◆ Capital  ○ Porto  ! Disputa'
legend.RichText = true
legend.TextSize = 8

local function imageLayer(parent, name, image, scaleType, sliceCenter, sliceScale)
    local art = create("ImageLabel", name, {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = image,
        ImageColor3 = Color3.new(1, 1, 1),
        ImageTransparency = 0,
        ScaleType = scaleType,
        ZIndex = 1,
    }, parent)
    if sliceCenter then
        art.SliceCenter = sliceCenter
    end
    if sliceScale then
        art.SliceScale = sliceScale
    end
    return art
end

imageLayer(
    panel,
    "ArteDoPainel",
    assets.panel,
    Enum.ScaleType.Slice,
    Rect.new(64, 64, 960, 960),
    0.18
)
imageLayer(forceCard, "TexturaDePapel", assets.paper, Enum.ScaleType.Stretch)
imageLayer(
    mapPanel,
    "ArteDoMinimapa",
    assets.minimap,
    Enum.ScaleType.Slice,
    Rect.new(80, 80, 944, 944),
    0.18
)

local crest = masthead:FindFirstChild("Brasao")
if crest then
    local crestArt = create("ImageLabel", "ArteDoBrasao", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = assets.crest,
        ScaleType = Enum.ScaleType.Stretch,
        ZIndex = 6,
    }, crest)
    local oldMark = crest:FindFirstChild("Selo")
    if oldMark then
        oldMark.Visible = true
    end
    crest.BackgroundTransparency = 1
    crestArt.ImageTransparency = 0
end

local plaques = {}
local function syncPlaques()
    for button, plaque in pairs(plaques) do
        if button.Parent and plaque.Parent == button.Parent then
            plaque.Position = button.Position
            plaque.Size = button.Size
            plaque.ZIndex = math.max(0, button.ZIndex - 1)
        end
    end
end

local function applyPlaque(button)
    button.BackgroundTransparency = 1
    button.AutoButtonColor = false
    button.TextColor3 = colors.paper
    button.Font = Enum.Font.GothamBold
    button.ZIndex = 6
    local plaque = button.Parent:FindFirstChild("Placa_" .. button.Name)
    if not plaque then
        plaque = create("ImageLabel", "Placa_" .. button.Name, {
            Size = button.Size,
            Position = button.Position,
            BackgroundTransparency = 1,
            ZIndex = 5,
        }, button.Parent)
    end
    plaque.Image = assets.button
    plaque.ImageTransparency = 0
    plaque.ScaleType = Enum.ScaleType.Stretch
    plaques[button] = plaque
end

applyPlaque(orderButton)
applyPlaque(embarkButton)
applyPlaque(landButton)
if mapActions then
    for _, child in ipairs(mapActions:GetChildren()) do
        if child:IsA("TextButton") then
            applyPlaque(child)
        end
    end
end

local targetRing =
    frame("AlvoNoMapa", mini, UDim2.fromOffset(12, 12), UDim2.fromScale(0.5, 0.5), colors.gold)
targetRing.AnchorPoint = Vector2.new(0.5, 0.5)
targetRing.BackgroundTransparency = 1
targetRing.Visible = false
targetRing.ZIndex = 6
create("UIStroke", "Contorno", { Color = colors.gold, Thickness = 2 }, targetRing)

local function pulseAt(x, z, color)
    local pulse = frame("Ping", mini, UDim2.fromOffset(8, 8), UDim2.fromScale(x, z), color)
    pulse.AnchorPoint = Vector2.new(0.5, 0.5)
    pulse.BackgroundTransparency = 1
    pulse.ZIndex = 7
    local stroke = create("UIStroke", "Contorno", { Color = color, Thickness = 2 }, pulse)
    TweenService:Create(
        pulse,
        TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Size = UDim2.fromOffset(30, 30) }
    ):Play()
    TweenService:Create(stroke, TweenInfo.new(1.1), { Transparency = 1 }):Play()
    task.delay(1.2, function()
        pulse:Destroy()
    end)
end

for id, spec in pairs(atlas.Provinces) do
    local territory = world.Provincias:FindFirstChild(id)
    if territory then
        local x, z = mapPoint(spec.x, spec.z)
        if spec.capital then
            local pin = frame(
                "Capital_" .. id,
                mini,
                UDim2.fromOffset(9, 9),
                UDim2.fromScale(x, z),
                colors.gold
            )
            pin.AnchorPoint = Vector2.new(0.5, 0.5)
            pin.Rotation = 45
            pin.ZIndex = 7
            edge(pin, 1, colors.ink)
        end
        if spec.dock then
            local port = frame(
                "Porto_" .. id,
                mini,
                UDim2.fromOffset(5, 5),
                UDim2.fromScale(x, z),
                colors.paper
            )
            port.AnchorPoint = Vector2.new(0.5, 0.5)
            port.BackgroundTransparency = 1
            port.ZIndex = 6
            create(
                "UIStroke",
                "Contorno",
                { Color = colors.paper, Thickness = 1, Transparency = 0.2 },
                port
            )
        end
        local alert = label(
            "Ping_" .. id,
            mini,
            "!",
            UDim2.fromOffset(12, 12),
            UDim2.fromScale(x, z),
            Enum.Font.GothamBold,
            11,
            colors.danger,
            {
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextStrokeColor3 = colors.ink,
                TextStrokeTransparency = 0.1,
            }
        )
        alert.AnchorPoint = Vector2.new(0.5, 0.5)
        alert.ZIndex = 8
        alert.Visible = territory:GetAttribute("Contested") == true
        territory:GetAttributeChangedSignal("Contested"):Connect(function()
            alert.Visible = territory:GetAttribute("Contested") == true
        end)
        territory:GetAttributeChangedSignal("Owner"):Connect(function()
            pulseAt(x, z, colors[territory:GetAttribute("Owner")] or colors.gold)
        end)
    end
end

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
ambient.ZIndex = 5

move(noticeFrame, UDim2.new(0.5, 0, 1, -12), UDim2.new(0.54, 0, 0, 36))
noticeFrame.AnchorPoint = Vector2.new(0.5, 1)
edge(noticeFrame, 6)
noticeText.Size = UDim2.new(1, -22, 1, 0)
noticeText.Position = UDim2.fromOffset(11, 0)
noticeText.TextSize = 11
noticeText.TextColor3 = colors.paper
noticeText.TextWrapped = true

for _, button in ipairs({ commandButton, domainButton }) do
    button.Size = UDim2.fromOffset(92, 30)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 9
    button.BackgroundColor3 = colors.ink2
    button.TextColor3 = colors.paper
    edge(button, 5)
end
commandButton.Position = UDim2.new(1, -206, 0, 84)
domainButton.Position = UDim2.new(1, -108, 0, 84)
commandButton.Text = "Comando"
domainButton.Text = "Domínio"
commandButton.Activated:Connect(function()
    commandButton.BackgroundColor3 = panel.Visible and colors.teal or colors.ink2
    commandButton.TextColor3 = panel.Visible and colors.paper or colors.muted
end)
domainButton.Activated:Connect(function()
    domainButton.BackgroundColor3 = colors.teal
    domainButton.TextColor3 = colors.paper
end)

local function forceParts()
    local ground, naval
    for _, node in ipairs(forces:GetChildren()) do
        if node:GetAttribute("OwnerUserId") == player.UserId then
            if node:GetAttribute("Domain") == "Ground" then
                ground = node
            elseif node:GetAttribute("Domain") == "Naval" then
                naval = node
            end
        end
    end
    return ground, naval
end

local function findProvinceByLabel(text)
    for id, spec in pairs(atlas.Provinces) do
        if spec.label == text then
            return id, spec
        end
    end
end

local function updateTarget()
    local text = destination.Text
    local state = control.Text
    if not text or text == "" or text == "Destinos disponíveis" then
        targetName.Text = "Nenhum destino selecionado"
        targetMeta.Text = "Escolha uma província na carta ou na lista"
        targetMeta.TextColor3 = colors.muted
        captureText.Text = "Aguardando destino"
        captureText.TextColor3 = colors.muted
        captureFill.Size = UDim2.new(0, 0, 1, 0)
        targetRing.Visible = false
        return
    end
    local _, spec = findProvinceByLabel(text)
    local owner = string.match(state, "Domínio · (%a+)")
    local biome = spec and atlas.Lands[spec.land].biome or "Atlas"
    targetName.Text = text
    targetMeta.Text = (owner or "Território neutro") .. " · " .. biome
    targetMeta.TextColor3 = colors[owner] or colors.muted
    local progress = tonumber(string.match(state, "(%d+)%%"))
    if not progress then
        progress = string.find(state, "Disputado") and 50
            or string.find(state, "Domínio") and 100
            or 0
    end
    captureFill.Size = UDim2.new(math.clamp(progress / 100, 0, 1), 0, 1, 0)
    captureFill.BackgroundColor3 = colors[owner] or colors.gold
    if string.find(state, "Domínio") then
        captureText.Text = owner and ("Domínio consolidado · " .. owner) or "Domínio consolidado"
    else
        captureText.Text = state ~= "" and state or "Província selecionada"
    end
    captureText.TextColor3 = colors[owner] or colors.muted
    if spec then
        targetRing.Visible = true
        targetRing.Position =
            UDim2.fromScale(spec.x / atlas.Bounds.X + 0.5, spec.z / atlas.Bounds.Y + 0.5)
    else
        targetRing.Visible = false
    end
end

local function updateCounts()
    local counts = { Oeste = 0, Leste = 0 }
    for _, province in ipairs(world.Provincias:GetChildren()) do
        local owner = province:GetAttribute("Owner")
        if counts[owner] then
            counts[owner] += 1
        end
    end
    westValue.Text = string.format("%02d", counts.Oeste)
    eastValue.Text = string.format("%02d", counts.Leste)
    provisionsValue.Text = tostring(player:GetAttribute("Provisions") or 200)
end

local function applyLayout()
    local size = gui.AbsoluteSize
    if size.Y < 1 then
        size = workspace.CurrentCamera.ViewportSize
    end
    local compact = size.X < 1040
    local tight = size.Y < 430
    local panelScale = panel:FindFirstChild("Escala")
    local mapScale = mapPanel:FindFirstChild("Escala")

    if tight then
        panel.Size = UDim2.fromOffset(300, 264)
        forceCard.Size = UDim2.new(1, -28, 0, 44)
        forceStripe.Size = UDim2.fromOffset(4, 44)
        forceName.Position = UDim2.fromOffset(14, 2)
        forceName.Size = UDim2.new(1, -88, 0, 22)
        forceName.TextSize = 18
        forceOrigin.Position = UDim2.fromOffset(14, 21)
        forceOrigin.TextSize = 8
        forceState.Visible = false
        factionTag.Position = UDim2.new(1, -76, 0, 4)
        panelTitle.Visible = false
        mapTitle.Visible = false
        mapSubtitle.Visible = false
        move(mini, UDim2.fromOffset(18, 20), UDim2.fromOffset(216, 180))
        move(troops, UDim2.fromOffset(14, 74), UDim2.fromOffset(132, 28))
        move(navy, UDim2.fromOffset(154, 74), UDim2.fromOffset(132, 28))
        destinationsTitle.Position = UDim2.fromOffset(22, 112)
        destinationCount.Position = UDim2.new(1, -78, 0, 112)
        move(routes, UDim2.fromOffset(22, 130), UDim2.new(1, -44, 0, 56))
        routeEmpty.Position = UDim2.fromOffset(22, 142)
        routeEmpty.Size = UDim2.new(1, -44, 0, 30)
        move(orderButton, UDim2.fromOffset(22, 192), UDim2.new(1, -44, 0, 30))
        move(embarkButton, UDim2.fromOffset(14, 228), UDim2.fromOffset(132, 28))
        move(landButton, UDim2.fromOffset(154, 228), UDim2.fromOffset(132, 28))
        targetRule.Visible = false
        targetTitle.Visible = false
        targetName.Visible = false
        targetMeta.Visible = false
        captureTrack.Visible = false
        captureText.Visible = false
        if panelScale then
            panelScale.Scale = 0.72
        end
        if mapScale then
            mapScale.Scale = 0.68
        end
        panel.Position = UDim2.fromOffset(8, 78)
        noticeFrame.Size = UDim2.new(0.40, 0, 0, 28)
        noticeFrame.Position = UDim2.new(0.5, 0, 1, -8)
        noticeText.TextSize = 9
        ambient.Size = UDim2.new(0.40, 0, 0, 16)
        ambient.Position = UDim2.new(0.5, 0, 1, -46)
    else
        panel.Size = UDim2.fromOffset(300, 458)
        forceCard.Size = UDim2.new(1, -28, 0, 74)
        forceStripe.Size = UDim2.fromOffset(4, 74)
        forceName.Position = UDim2.fromOffset(14, 5)
        forceName.Size = UDim2.new(1, -88, 0, 24)
        forceName.TextSize = 20
        forceOrigin.Position = UDim2.fromOffset(14, 31)
        forceOrigin.TextSize = 9
        forceState.Visible = true
        factionTag.Position = UDim2.new(1, -76, 0, 8)
        panelTitle.Visible = true
        panelTitle.Position = UDim2.fromOffset(58, 14)
        mapTitle.Visible = true
        mapSubtitle.Visible = true
        move(mapTitle, UDim2.fromOffset(70, 12), UDim2.fromOffset(160, 22))
        move(mapSubtitle, UDim2.fromOffset(70, 28), UDim2.fromOffset(160, 14))
        move(mini, UDim2.fromOffset(18, 46), UDim2.fromOffset(216, 156))
        move(troops, UDim2.fromOffset(14, 110), UDim2.fromOffset(132, 32))
        move(navy, UDim2.fromOffset(154, 110), UDim2.fromOffset(132, 32))
        destinationsTitle.Position = UDim2.fromOffset(22, 152)
        destinationCount.Position = UDim2.new(1, -78, 0, 152)
        move(routes, UDim2.fromOffset(22, 172), UDim2.new(1, -44, 0, 92))
        routeEmpty.Position = UDim2.fromOffset(22, 188)
        routeEmpty.Size = UDim2.new(1, -44, 0, 38)
        move(orderButton, UDim2.fromOffset(22, 270), UDim2.new(1, -44, 0, 36))
        move(embarkButton, UDim2.fromOffset(14, 316), UDim2.fromOffset(132, 32))
        move(landButton, UDim2.fromOffset(154, 316), UDim2.fromOffset(132, 32))
        targetRule.Visible = true
        targetTitle.Visible = true
        targetName.Visible = true
        targetMeta.Visible = true
        captureTrack.Visible = true
        captureText.Visible = true
        if panelScale then
            panelScale.Scale = compact and math.clamp((size.Y - 160) / 458, 0.66, 0.88) or 1
        end
        if mapScale then
            mapScale.Scale = compact and 0.72 or 1
        end
        panel.Position = UDim2.fromOffset(compact and 8 or 16, compact and 82 or 86)
        noticeFrame.Size = compact and UDim2.new(0.46, 0, 0, 32) or UDim2.new(0.54, 0, 0, 36)
        noticeFrame.Position = UDim2.new(0.5, 0, 1, compact and -10 or -12)
        noticeText.TextSize = compact and 9 or 11
        ambient.Size = compact and UDim2.new(0.42, 0, 0, 16) or UDim2.new(0.48, 0, 0, 18)
        ambient.Position = UDim2.new(0.5, 0, 1, compact and -50 or -57)
    end

    mapPanel.Position = UDim2.new(1, compact and -8 or -16, 1, compact and -8 or -16)
    status.Visible = size.X >= 1040 and not status:GetAttribute("ReplacedByWarRoom")
    region.Visible = size.X >= 1360
    title.TextSize = compact and 22 or 27
    syncPlaques()
    for _, child in ipairs(gui:GetChildren()) do
        if child.Name:match("^Ilha_") then
            child.Size = compact and UDim2.new() or UDim2.fromOffset(132, 16)
        end
    end
end
applyLayout()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(applyLayout)

local elapsed = 0
Run.RenderStepped:Connect(function(dt)
    elapsed += dt
    if elapsed < 0.12 then
        return
    end
    elapsed = 0
    local ground, naval = forceParts()
    local faction = ground and ground:GetAttribute("Faction")
        or naval and naval:GetAttribute("Faction")
    if faction then
        factionText.Text = string.upper(faction)
        factionTag.BackgroundColor3 = colors[faction] or colors.ink
        local stripe = forceCard:FindFirstChild("FaixaDaFaccao")
        if stripe then
            stripe.BackgroundColor3 = colors[faction] or colors.muted
        end
    else
        factionText.Text = "—"
        factionTag.BackgroundColor3 = colors.ink
    end

    local forceText = forceName.Text
    if forceText == "Navio de Guerra" then
        forceState.Text = naval and naval:GetAttribute("Sailing") and "EM TRÂNSITO" or "NO PORTO"
    elseif ground and ground:GetAttribute("Embarked") then
        forceState.Text = "EMBARCADO"
    elseif ground and ground:GetAttribute("Sailing") then
        forceState.Text = "EM TRÂNSITO"
    else
        forceState.Text = "EM TERRA"
    end

    updateTarget()
    updateCounts()
    applyLayout()
    if
        gui.AbsoluteSize.Y < 430
        and targetName.Visible == false
        and targetName.Text ~= "Nenhum destino selecionado"
    then
        ambient.Text = "ALVO · " .. targetName.Text .. " · " .. targetMeta.Text
    else
        ambient.Text = "AMBIENTE · " .. string.upper(region.Text)
    end
end)
