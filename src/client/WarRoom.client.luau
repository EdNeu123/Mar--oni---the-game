-- Camada tática v2 do MARÉ ONI:
-- World Control + Top 3 no cabeçalho, Fila de ataques à direita e Popup contextual de província.

local Players = game:GetService("Players")
local Rep = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local Run = game:GetService("RunService")

local player = Players.LocalPlayer
local shared = Rep:WaitForChild("MareOni")
local atlas = require(shared:WaitForChild("Atlas"))
local Rules = require(shared:WaitForChild("Rules"))
local macro = shared:WaitForChild("MacroOrder")
local world = workspace:WaitForChild("MundoMaritimo")
local chart = world:WaitForChild("CartaMundi")
local runtime = workspace:WaitForChild("MareOniRuntime")
local attacksFolder = runtime:WaitForChild("Ataques")
local gui = player:WaitForChild("PlayerGui"):WaitForChild("MareOniAtlasHUD")
local masthead = gui:WaitForChild("Cabecalho")

local colors = {
    ink = Color3.fromRGB(21, 33, 39),
    ink2 = Color3.fromRGB(29, 44, 50),
    slate = Color3.fromRGB(38, 57, 61),
    teal = Color3.fromRGB(48, 93, 94),
    line = Color3.fromRGB(132, 117, 79),
    gold = Color3.fromRGB(224, 186, 115),
    paper = Color3.fromRGB(250, 232, 196),
    muted = Color3.fromRGB(180, 186, 167),
    danger = Color3.fromRGB(210, 112, 88),
    Oeste = Color3.fromRGB(119, 200, 239),
    Leste = Color3.fromRGB(245, 153, 112),
    Neutral = Color3.fromRGB(216, 208, 166),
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

local function edge(item, radius, strokeColor)
    if not item:FindFirstChild("Canto") then
        create("UICorner", "Canto", { CornerRadius = UDim.new(0, radius) }, item)
    end
    if not item:FindFirstChild("Filete") then
        create(
            "UIStroke",
            "Filete",
            { Color = strokeColor or colors.line, Thickness = 1, Transparency = 0.25 },
            item
        )
    end
end

-- 1. World Control + Ranking no centro do cabeçalho
local oldStatus = masthead:FindFirstChild("StatusDoAtlas")
if oldStatus then
    oldStatus:SetAttribute("ReplacedByWarRoom", true)
    oldStatus.Visible = false
end

local worldControl = frame(
    "ControleMundial",
    masthead,
    UDim2.fromOffset(396, 52),
    UDim2.new(0.5, -198, 0, 7),
    colors.ink2
)
worldControl.ZIndex = 7
edge(worldControl, 6, colors.line)

local wcTop = label(
    "Resumo",
    worldControl,
    "40:00 · Meta 79% · Oeste 0% | Leste 0%",
    UDim2.new(1, -16, 0, 14),
    UDim2.fromOffset(8, 3),
    Enum.Font.GothamBold,
    9,
    colors.paper,
    { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 }
)

local wcTrack =
    frame("Barra", worldControl, UDim2.new(1, -16, 0, 10), UDim2.fromOffset(8, 20), colors.ink)
wcTrack.ZIndex = 8
wcTrack.ClipsDescendants = true
edge(wcTrack, 3, colors.line)

local westFill = frame("OesteFill", wcTrack, UDim2.fromScale(0.05, 1), UDim2.new(), colors.Oeste)
westFill.ZIndex = 9
local eastFill =
    frame("LesteFill", wcTrack, UDim2.fromScale(0.05, 1), UDim2.fromScale(1, 0), colors.Leste)
eastFill.AnchorPoint = Vector2.new(1, 0)
eastFill.ZIndex = 9
local goalMark =
    frame("Meta79", wcTrack, UDim2.fromOffset(2, 10), UDim2.fromScale(0.79, 0), colors.gold)
goalMark.ZIndex = 10

local wcRanks = label(
    "Ranking",
    worldControl,
    "1º —",
    UDim2.new(1, -16, 0, 14),
    UDim2.fromOffset(8, 34),
    Enum.Font.GothamMedium,
    8,
    colors.gold,
    { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8 }
)

-- 2. Fila de ataques à direita
local queuePanel =
    frame("FilaDeAtaques", gui, UDim2.fromOffset(266, 210), UDim2.new(1, -16, 0, 120), colors.ink)
queuePanel.AnchorPoint = Vector2.new(1, 0)
queuePanel.BackgroundTransparency = 0.08
queuePanel.ZIndex = 14
queuePanel.Visible = false
edge(queuePanel, 6, colors.line)

local queueHeader = label(
    "Titulo",
    queuePanel,
    "FILA DE ATAQUES",
    UDim2.new(1, -16, 0, 16),
    UDim2.fromOffset(10, 5),
    Enum.Font.GothamBold,
    9,
    colors.gold,
    { ZIndex = 15 }
)

local queueRows = {}
for i = 1, 6 do
    local row = frame(
        "Ataque" .. i,
        queuePanel,
        UDim2.new(1, -16, 0, 28),
        UDim2.fromOffset(8, 24 + (i - 1) * 31),
        colors.ink2
    )
    row.ZIndex = 15
    row.Visible = false
    edge(row, 4, colors.line)

    local title = label(
        "Rota",
        row,
        "",
        UDim2.new(1, -68, 0, 15),
        UDim2.fromOffset(6, 2),
        Enum.Font.GothamMedium,
        9,
        colors.paper,
        { ZIndex = 16 }
    )
    local eta = label(
        "ETA",
        row,
        "",
        UDim2.fromOffset(60, 15),
        UDim2.new(1, -64, 0, 2),
        Enum.Font.GothamBold,
        8,
        colors.gold,
        { TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 16 }
    )
    local track = frame("Trilha", row, UDim2.new(1, -12, 0, 4), UDim2.fromOffset(6, 20), colors.ink)
    track.ZIndex = 16
    local fill = frame("Progresso", track, UDim2.fromScale(0, 1), UDim2.new(), colors.Oeste)
    fill.ZIndex = 17
    queueRows[i] = { row = row, title = title, eta = eta, fill = fill }
end

-- 3. Popup contextual de província
local popup =
    frame("PopupProvincia", gui, UDim2.fromOffset(278, 286), UDim2.fromOffset(300, 140), colors.ink)
popup.BackgroundTransparency = 0.04
popup.ZIndex = 18
popup.Visible = false
edge(popup, 7, colors.gold)

local popTitle = label(
    "Nome",
    popup,
    "Província",
    UDim2.new(1, -44, 0, 20),
    UDim2.fromOffset(12, 8),
    Enum.Font.Garamond,
    18,
    colors.gold,
    { ZIndex = 19 }
)
local closeBtn = create("TextButton", "Fechar", {
    Size = UDim2.fromOffset(24, 24),
    Position = UDim2.new(1, -30, 0, 6),
    Text = "×",
    BackgroundColor3 = colors.slate,
    TextColor3 = colors.paper,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    BorderSizePixel = 0,
    ZIndex = 19,
}, popup)
edge(closeBtn, 4, colors.line)
closeBtn.Activated:Connect(function()
    gui:SetAttribute("SelectedProvince", nil)
    popup.Visible = false
end)

local popOwner = label(
    "Dono",
    popup,
    "Neutro · 30 tropas",
    UDim2.new(1, -24, 0, 15),
    UDim2.fromOffset(12, 30),
    Enum.Font.GothamBold,
    10,
    colors.paper,
    { ZIndex = 19 }
)
local popBiome = label(
    "Bioma",
    popup,
    "Prado · Renda +2",
    UDim2.new(1, -24, 0, 14),
    UDim2.fromOffset(12, 46),
    Enum.Font.GothamMedium,
    9,
    colors.muted,
    { ZIndex = 19 }
)
local popState = label(
    "Estado",
    popup,
    "Sem construção · Estável",
    UDim2.new(1, -24, 0, 14),
    UDim2.fromOffset(12, 62),
    Enum.Font.GothamMedium,
    9,
    colors.paper,
    { ZIndex = 19 }
)

local primaryBtn = create("TextButton", "AcaoPrincipal", {
    Size = UDim2.new(1, -24, 0, 32),
    Position = UDim2.fromOffset(12, 84),
    Text = "Atacar 50%",
    BackgroundColor3 = colors.gold,
    TextColor3 = colors.ink,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    BorderSizePixel = 0,
    ZIndex = 19,
}, popup)
edge(primaryBtn, 5, colors.line)

local buildTitle = label(
    "RotuloConstruir",
    popup,
    "CONSTRUÇÕES (CIV6)",
    UDim2.new(1, -24, 0, 12),
    UDim2.fromOffset(12, 122),
    Enum.Font.GothamBold,
    8,
    colors.muted,
    { ZIndex = 19 }
)

local buildButtons = {}
for idx, bId in ipairs(Rules.BuildingOrder) do
    local b = Rules.Buildings[bId]
    local btn = create("TextButton", "Construir_" .. bId, {
        Size = UDim2.new(1, -24, 0, 26),
        Position = UDim2.fromOffset(12, 136 + (idx - 1) * 29),
        Text = string.format("%s %s (%d) · %s", b.glyph, b.label, b.cost, b.effect),
        BackgroundColor3 = colors.slate,
        TextColor3 = colors.paper,
        Font = Enum.Font.GothamMedium,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        BorderSizePixel = 0,
        ZIndex = 19,
    }, popup)
    edge(btn, 4, colors.line)
    create(
        "UIPadding",
        "Recuo",
        { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 6) },
        btn
    )
    btn.Activated:Connect(function()
        local sel = gui:GetAttribute("SelectedProvince")
        if sel then
            macro:FireServer("Build", sel, bId)
        end
    end)
    buildButtons[bId] = btn
end

primaryBtn.Activated:Connect(function()
    local sel = gui:GetAttribute("SelectedProvince")
    if not sel then
        return
    end
    local node = world.Provincias:FindFirstChild(sel)
    local faction = player:GetAttribute("Faction")
    local owner = node and node:GetAttribute("Owner")
    if owner == faction then
        if faction == "Leste" then
            macro:FireServer("Power", sel)
        end
    else
        local ratio = gui:GetAttribute("AttackRatio") or 50
        macro:FireServer("Attack", sel, ratio)
    end
end)

local function formatRank(raw)
    if type(raw) ~= "string" or raw == "" then
        return nil
    end
    local name, _, pct = raw:match("^([^|]+)|([^|]+)|(.+)$")
    if name and pct then
        return string.format("%s (%s%%)", name, pct)
    end
    return nil
end

local function projectProvince(spec)
    local cam = workspace.CurrentCamera
    if not cam then
        return nil
    end
    local chartCenter = chart:GetAttribute("Center") or Vector3.new(-41000, 0, 0)
    local chartScale = chart:GetAttribute("Scale") or 0.0105
    local pos3d
    if cam.CFrame.Position.Y >= 2400 or (cam.CFrame.Position - chartCenter).Magnitude < 3000 then
        pos3d = chartCenter + Vector3.new(spec.x * chartScale, 5, spec.z * chartScale)
    else
        pos3d = Vector3.new(spec.x, 40, spec.z)
    end
    local screen, visible = cam:WorldToViewportPoint(pos3d)
    if visible then
        local inset = GuiService:GetGuiInset()
        return Vector2.new(screen.X - inset.X, screen.Y - inset.Y)
    end
    return nil
end

local elapsed = 0
Run.RenderStepped:Connect(function(dt)
    elapsed += dt
    if elapsed < 0.1 then
        return
    end
    elapsed = 0

    local vp = gui.AbsoluteSize
    if vp.Y < 1 and workspace.CurrentCamera then
        vp = workspace.CurrentCamera.ViewportSize
    end
    local compact = vp.X < 1180
    local myFaction = player:GetAttribute("Faction") or "Oeste"
    local now = workspace:GetServerTimeNow()

    -- Atualiza World Control + Ranking
    worldControl.Visible = vp.X >= 1040
    local matchSeconds = world:GetAttribute("MatchSeconds") or 2400
    local goal = world:GetAttribute("ControlGoal") or 79
    local west = world:GetAttribute("OesteControl") or 0
    local east = world:GetAttribute("LesteControl") or 0
    wcTop.Text = string.format(
        "%02d:%02d · Meta %d%% · Oeste %d%% | Leste %d%%",
        math.floor(matchSeconds / 60),
        matchSeconds % 60,
        goal,
        west,
        east
    )
    westFill.Size = UDim2.fromScale(math.clamp(west / 100, 0.01, 1), 1)
    eastFill.Size = UDim2.fromScale(math.clamp(east / 100, 0.01, 1), 1)
    goalMark.Position = UDim2.fromScale(math.clamp(goal / 100, 0.05, 0.98), 0)

    local rankParts = {}
    for idx = 1, 3 do
        local formatted = formatRank(world:GetAttribute("Rank" .. idx))
        if formatted then
            table.insert(rankParts, string.format("%dº %s", idx, formatted))
        end
    end
    wcRanks.Text = #rankParts > 0 and table.concat(rankParts, " · ")
        or "Aguardando classificação"

    -- Atualiza Fila de Ataques
    local list = {}
    for _, cfg in ipairs(attacksFolder:GetChildren()) do
        local started = cfg:GetAttribute("StartedAt") or now
        local duration = math.max(0.5, cfg:GetAttribute("Duration") or 5)
        local rem = math.max(0, math.ceil(started + duration - now))
        table.insert(list, {
            cfg = cfg,
            rem = rem,
            progress = math.clamp((now - started) / duration, 0, 1),
        })
    end
    table.sort(list, function(a, b)
        return a.rem < b.rem
    end)

    local showQueue = #list > 0 and not compact
    queuePanel.Visible = showQueue
    if showQueue then
        local shown = math.min(6, #list)
        queuePanel.Size = UDim2.fromOffset(266, 28 + shown * 31)
        queueHeader.Text = string.format("FILA DE ATAQUES (%d)", #list)
        for i = 1, 6 do
            local r = queueRows[i]
            local item = list[i]
            if item then
                r.row.Visible = true
                local cfg = item.cfg
                local origin = cfg:GetAttribute("Origin") or ""
                local target = cfg:GetAttribute("Target") or ""
                local originSpec = atlas.Provinces[origin]
                local targetSpec = atlas.Provinces[target]
                local atkFaction = cfg:GetAttribute("Faction") or "Oeste"
                local naval = cfg:GetAttribute("Naval") == true
                local sent = cfg:GetAttribute("Sent") or 0
                local targetNode = world.Provincias:FindFirstChild(target)
                local threat = atkFaction ~= myFaction
                    and targetNode
                    and targetNode:GetAttribute("Owner") == myFaction
                r.title.Text = string.format(
                    "%s %s → %s · %d",
                    naval and "⛵" or "⚔",
                    originSpec and originSpec.label or origin,
                    targetSpec and targetSpec.label or target,
                    sent
                )
                r.eta.Text = threat and string.format("AMEAÇA · %ds", item.rem)
                    or string.format("%ds", item.rem)
                r.eta.TextColor3 = threat and colors.danger or colors.gold
                r.fill.Size = UDim2.fromScale(item.progress, 1)
                r.fill.BackgroundColor3 = colors[atkFaction] or colors.gold
            else
                r.row.Visible = false
            end
        end
    end

    -- Atualiza Popup de Província
    local sel = gui:GetAttribute("SelectedProvince")
    local spec = type(sel) == "string" and atlas.Provinces[sel]
    local node = spec and world.Provincias:FindFirstChild(sel)
    if not spec or not node then
        popup.Visible = false
        return
    end

    popup.Visible = true
    local owner = node:GetAttribute("Owner") or "Neutro"
    local garrison = node:GetAttribute("Garrison") or 0
    local terrain = node:GetAttribute("Terrain") or atlas.Lands[spec.land].biome
    local income = node:GetAttribute("Income") or 2
    local buildingId = node:GetAttribute("Building")
    local contested = node:GetAttribute("Contested") == true
    local shieldRem = math.max(0, math.ceil((node:GetAttribute("ShieldUntil") or 0) - now))

    local tag = spec.capital and " · Capital" or spec.dock and " · Porto" or ""
    popTitle.Text = spec.label .. tag
    popOwner.Text = string.format("%s · %d tropas", owner, garrison)
    popOwner.TextColor3 = colors[owner] or colors.Neutral
    popBiome.Text = string.format("Bioma: %s · Renda +%d", terrain, income)

    local bSpec = buildingId and Rules.Buildings[buildingId]
    local bLabel = bSpec and (bSpec.glyph .. " " .. bSpec.label) or "Sem construção"
    local statusText = shieldRem > 0 and string.format("Escudo %ds", shieldRem)
        or contested and "Disputada"
        or "Estável"
    popState.Text = string.format("%s · %s", bLabel, statusText)
    popState.TextColor3 = contested and colors.danger
        or shieldRem > 0 and colors.gold
        or colors.paper

    local btnH = compact and 44 or 30
    local provisions = player:GetAttribute("Provisions") or 0
    local activeAttacks = player:GetAttribute("ActiveAttacks") or 0
    local ratio = gui:GetAttribute("AttackRatio") or 50
    local showBuildList = owner == myFaction and buildingId == nil

    if owner ~= myFaction then
        primaryBtn.Visible = true
        primaryBtn.Size = UDim2.new(1, -24, 0, btnH)
        primaryBtn.Text = activeAttacks >= Rules.MaxAttacks and "Limite 3/3 ataques"
            or string.format("Atacar (%d%%)", ratio)
        primaryBtn.BackgroundColor3 = activeAttacks < Rules.MaxAttacks and colors.gold
            or colors.slate
        primaryBtn.TextColor3 = activeAttacks < Rules.MaxAttacks and colors.ink or colors.muted
    elseif myFaction == "Leste" then
        primaryBtn.Visible = true
        primaryBtn.Size = UDim2.new(1, -24, 0, btnH)
        local favor = player:GetAttribute("Favor") or 0
        local readyAt = player:GetAttribute("PowerReadyAt") or 0
        local rem = math.max(0, math.ceil(readyAt - now))
        primaryBtn.Text = rem > 0 and string.format("Estandarte (%ds)", rem) or "Estandarte (35◆)"
        local canUse = rem == 0 and favor >= Rules.Powers.Leste.cost
        primaryBtn.BackgroundColor3 = canUse and colors.teal or colors.slate
        primaryBtn.TextColor3 = canUse and colors.paper or colors.muted
    else
        primaryBtn.Visible = false
    end

    local yCursor = primaryBtn.Visible and (84 + btnH + 8) or 84
    buildTitle.Visible = showBuildList
    buildTitle.Position = UDim2.fromOffset(12, yCursor)
    if showBuildList then
        yCursor += 16
    end

    local bBtnH = compact and 34 or 25
    for _, bId in ipairs(Rules.BuildingOrder) do
        local btn = buildButtons[bId]
        btn.Visible = showBuildList
        if showBuildList then
            local b = Rules.Buildings[bId]
            local allowed, reason = Rules.CanBuild(bId, spec, terrain)
            local canAfford = provisions >= b.cost
            btn.Size = UDim2.new(1, -24, 0, bBtnH)
            btn.Position = UDim2.fromOffset(12, yCursor)
            yCursor += bBtnH + 4
            if allowed then
                btn.Text = string.format("%s %s (%d) · %s", b.glyph, b.label, b.cost, b.effect)
                btn.BackgroundColor3 = canAfford and colors.teal or colors.slate
                btn.TextColor3 = canAfford and colors.paper or colors.muted
            else
                btn.Text = string.format("%s %s · %s", b.glyph, b.label, reason)
                btn.BackgroundColor3 = colors.ink2
                btn.TextColor3 = colors.muted
            end
        end
    end

    local popH = yCursor + 8
    local popW = 280
    popup.Size = UDim2.fromOffset(popW, popH)

    local anchor = projectProvince(spec)
        or gui:GetAttribute("SelectedAt")
        or Vector2.new(vp.X * 0.5, vp.Y * 0.4)
    local px = math.clamp(anchor.X + 18, 12, math.max(12, vp.X - popW - 12))
    local py = math.clamp(anchor.Y - 60, 84, math.max(84, vp.Y - popH - 110))
    popup.Position = UDim2.fromOffset(px, py)
end)
