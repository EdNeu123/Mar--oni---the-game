-- HUD macro v2 do MARÉ ONI:
-- barra inferior de comando com Favor, poder de comandante, contador de ataques,
-- alvos de toque >= 44 px no compacto e feed de eventos global/pessoal.

local Players = game:GetService("Players")
local Rep = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")

local player = Players.LocalPlayer
local shared = Rep:WaitForChild("MareOni")
local atlas = require(shared:WaitForChild("Atlas"))
local Rules = require(shared:WaitForChild("Rules"))
local macro = shared:WaitForChild("MacroOrder")
local world = workspace:WaitForChild("MundoMaritimo")
local gui = player:WaitForChild("PlayerGui"):WaitForChild("MareOniAtlasHUD")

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
}

local panelArt = "rbxassetid://99400266134661"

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

local function button(name, parent, text, size, position, color, callback)
    local item = create("TextButton", name, {
        Size = size,
        Position = position,
        Text = text,
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        AutoButtonColor = true,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = colors.paper,
    }, parent)
    edge(item, 4)
    if callback then
        item.Activated:Connect(callback)
    end
    return item
end

local oldPanel = gui:WaitForChild("PainelDeComando", 5)
local oldToggle = gui:WaitForChild("AlternarComando", 5)
local oldNotice = gui:WaitForChild("Avisos", 5)
if oldPanel then
    oldPanel.Visible = false
end
if oldToggle then
    oldToggle.Visible = false
end
if oldNotice then
    oldNotice.Visible = false
end

local bar =
    frame("BarraMacro", gui, UDim2.fromOffset(960, 68), UDim2.new(0.5, 0, 1, -22), colors.ink)
bar.AnchorPoint = Vector2.new(0.5, 1)
bar.ZIndex = 12
edge(bar, 7, colors.line)
local barArt = create("ImageLabel", "ArteDaBarra", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Image = panelArt,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(64, 64, 960, 960),
    SliceScale = 0.12,
    ZIndex = 0,
}, bar)
barArt.ImageTransparency = 0
local barScale = create("UIScale", "Escala", { Scale = 1 }, bar)

local status = label(
    "Status",
    bar,
    "40:00 · 79%",
    UDim2.fromOffset(150, 14),
    UDim2.fromOffset(16, 6),
    Enum.Font.GothamBold,
    9,
    colors.gold
)
local factionLabel = label(
    "Faccao",
    bar,
    "OESTE",
    UDim2.fromOffset(120, 22),
    UDim2.fromOffset(16, 20),
    Enum.Font.Garamond,
    19,
    colors.Oeste
)
local playerLabel = label(
    "Jogador",
    bar,
    player.DisplayName,
    UDim2.fromOffset(166, 14),
    UDim2.fromOffset(16, 46),
    Enum.Font.GothamMedium,
    9,
    colors.muted
)

local troopsCaption = label(
    "RotuloTropas",
    bar,
    "TROPAS · ⚔ 0/3",
    UDim2.fromOffset(120, 12),
    UDim2.fromOffset(194, 8),
    Enum.Font.GothamBold,
    8,
    colors.muted
)
local troopsValue = label(
    "Tropas",
    bar,
    "120",
    UDim2.fromOffset(72, 26),
    UDim2.fromOffset(194, 21),
    Enum.Font.Garamond,
    24,
    colors.paper
)
local capacityValue = label(
    "Capacidade",
    bar,
    "/ 300",
    UDim2.fromOffset(64, 14),
    UDim2.fromOffset(252, 31),
    Enum.Font.GothamMedium,
    9,
    colors.muted
)

local attackCaption = label(
    "RotuloAtaque",
    bar,
    "ATAQUE",
    UDim2.fromOffset(90, 12),
    UDim2.fromOffset(322, 8),
    Enum.Font.GothamBold,
    8,
    colors.muted
)

local provCaption = label(
    "RotuloProv",
    bar,
    "PROVISÕES · ◆ FAVOR",
    UDim2.fromOffset(140, 12),
    UDim2.fromOffset(574, 8),
    Enum.Font.GothamBold,
    8,
    colors.muted
)
local provisionsValue = label(
    "Provisoes",
    bar,
    "240",
    UDim2.fromOffset(72, 24),
    UDim2.fromOffset(574, 24),
    Enum.Font.Garamond,
    22,
    colors.gold
)
local favorValue = label(
    "Favor",
    bar,
    "◆ 20",
    UDim2.fromOffset(72, 20),
    UDim2.fromOffset(644, 27),
    Enum.Font.GothamBold,
    12,
    colors.paper
)

local targetInfo = label(
    "Alvo",
    bar,
    "Clique numa província",
    UDim2.fromOffset(340, 14),
    UDim2.fromOffset(684, 6),
    Enum.Font.GothamMedium,
    9,
    colors.muted,
    { TextXAlignment = Enum.TextXAlignment.Right }
)

local ratios = { 10, 25, 35, 50, 75 }
local selectedRatio = 50
gui:SetAttribute("AttackRatio", selectedRatio)
local ratioButtons = {}
for index, value in ipairs(ratios) do
    local buttonItem = button(
        "Taxa" .. value,
        bar,
        tostring(value) .. "%",
        UDim2.fromOffset(38, 28),
        UDim2.fromOffset(322 + (index - 1) * 40, 26),
        colors.slate,
        function()
            selectedRatio = value
            gui:SetAttribute("AttackRatio", value)
            for _, other in pairs(ratioButtons) do
                other.BackgroundColor3 = colors.slate
                other.TextColor3 = colors.paper
            end
            buttonItem.BackgroundColor3 = colors.gold
            buttonItem.TextColor3 = colors.ink
        end
    )
    ratioButtons[value] = buttonItem
end
ratioButtons[selectedRatio].BackgroundColor3 = colors.gold
ratioButtons[selectedRatio].TextColor3 = colors.ink

local function resolveTargetId()
    local attrId = gui:GetAttribute("SelectedProvince")
    if type(attrId) == "string" and atlas.Provinces[attrId] then
        return attrId
    end
    local target = gui.PainelDeComando:FindFirstChild("Destino")
    local text = target and target.Text or ""
    if text ~= "" and text ~= "Destinos disponíveis" then
        for id, spec in pairs(atlas.Provinces) do
            if spec.label == text then
                return id
            end
        end
    end
    return nil
end

local recruitButton = button(
    "Recrutar",
    bar,
    "Recrutar",
    UDim2.fromOffset(84, 30),
    UDim2.fromOffset(684, 24),
    colors.teal,
    function()
        macro:FireServer("Recruit")
    end
)
local attackButton = button(
    "Atacar",
    bar,
    "Atacar",
    UDim2.fromOffset(84, 30),
    UDim2.fromOffset(774, 24),
    colors.gold,
    function()
        local id = resolveTargetId()
        if id then
            macro:FireServer("Attack", id, selectedRatio)
        end
    end
)
local powerButton = button(
    "Poder",
    bar,
    "Investida 35◆",
    UDim2.fromOffset(154, 30),
    UDim2.fromOffset(900, 24),
    colors.slate,
    function()
        local id = resolveTargetId()
        macro:FireServer("Power", id)
    end
)
attackButton.TextColor3 = colors.ink
attackButton.TextSize = 11
recruitButton.TextSize = 10
powerButton.TextSize = 10

local feed =
    frame("FeedDeEventos", gui, UDim2.fromOffset(310, 146), UDim2.fromOffset(16, 94), colors.ink)
feed.BackgroundTransparency = 1
feed.ZIndex = 10
local feedRows = {}
for index = 1, 4 do
    local row = frame(
        "Evento" .. index,
        feed,
        UDim2.fromOffset(310, 32),
        UDim2.fromOffset(0, (index - 1) * 36),
        colors.ink
    )
    row.BackgroundTransparency = 0.16
    row.ZIndex = 10
    edge(row, 4, colors.line)
    local accent = frame("Marca", row, UDim2.fromOffset(3, 32), UDim2.fromOffset(0, 0), colors.gold)
    accent.ZIndex = 11
    local text = label(
        "Texto",
        row,
        "",
        UDim2.new(1, -22, 1, 0),
        UDim2.fromOffset(11, 0),
        Enum.Font.GothamMedium,
        9,
        colors.paper,
        { TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 11 }
    )
    row.Visible = false
    feedRows[index] = { frame = row, text = text, accent = accent }
end

local events = {}
local lastNotice = nil
local lastGlobal = nil
local function pushEvent(text, accentColor)
    if not text or text == "" then
        return
    end
    table.insert(events, 1, { text = text, color = accentColor or colors.gold })
    while #events > 4 do
        table.remove(events)
    end
    for index, row in ipairs(feedRows) do
        local value = events[index]
        row.frame.Visible = value ~= nil
        row.text.Text = value and value.text or ""
        if value then
            row.accent.BackgroundColor3 = value.color
        end
    end
end

local lastCompact = nil
local function applyLayout()
    local size = gui.AbsoluteSize
    if size.Y < 1 then
        size = workspace.CurrentCamera.ViewportSize
    end
    local compact = size.X < 1180
    if compact then
        local scale = math.clamp((size.X - 16) / 650, 0.56, 0.86)
        local btnH = math.ceil(44 / scale)
        local btnW = math.ceil(44 / scale)
        local actionW = math.max(btnW, 82)
        local powerW = math.max(btnW, 114)
        local rowW = 5 * btnW + 4 * 6 + actionW * 2 + powerW + 24
        local totalW = math.max(640, rowW + 28)
        local totalH = 54 + btnH + 14

        barScale.Scale = scale
        bar.Size = UDim2.fromOffset(totalW, totalH)
        bar.Position = UDim2.new(0.5, 0, 1, -14)

        status.Size = UDim2.fromOffset(150, 14)
        status.Position = UDim2.fromOffset(14, 6)
        factionLabel.Size = UDim2.fromOffset(120, 22)
        factionLabel.Position = UDim2.fromOffset(14, 20)
        playerLabel.Size = UDim2.fromOffset(166, 14)
        playerLabel.Position = UDim2.fromOffset(130, 26)
        troopsCaption.Size = UDim2.fromOffset(120, 12)
        troopsCaption.Position = UDim2.fromOffset(290, 6)
        troopsValue.Size = UDim2.fromOffset(72, 26)
        troopsValue.Position = UDim2.fromOffset(290, 20)
        capacityValue.Size = UDim2.fromOffset(64, 14)
        capacityValue.Position = UDim2.fromOffset(348, 28)
        provCaption.Size = UDim2.fromOffset(140, 12)
        provCaption.Position = UDim2.fromOffset(420, 6)
        provisionsValue.Size = UDim2.fromOffset(72, 24)
        provisionsValue.Position = UDim2.fromOffset(420, 20)
        favorValue.Size = UDim2.fromOffset(72, 20)
        favorValue.Position = UDim2.fromOffset(490, 24)
        attackCaption.Visible = false
        targetInfo.Position = UDim2.fromOffset(totalW - 220, 6)
        targetInfo.Size = UDim2.fromOffset(206, 14)

        local yBtn = 50
        local x = 14
        for _, value in ipairs(ratios) do
            local btn = ratioButtons[value]
            btn.Size = UDim2.fromOffset(btnW, btnH)
            btn.Position = UDim2.fromOffset(x, yBtn)
            btn.TextSize = 14
            x += btnW + 6
        end
        x += 6
        recruitButton.Size = UDim2.fromOffset(actionW, btnH)
        recruitButton.Position = UDim2.fromOffset(x, yBtn)
        recruitButton.TextSize = 13
        x += actionW + 6
        attackButton.Size = UDim2.fromOffset(actionW, btnH)
        attackButton.Position = UDim2.fromOffset(x, yBtn)
        attackButton.TextSize = 14
        x += actionW + 6
        powerButton.Size = UDim2.fromOffset(powerW, btnH)
        powerButton.Position = UDim2.fromOffset(x, yBtn)
        powerButton.TextSize = 12
    else
        barScale.Scale = 1
        bar.Size = UDim2.fromOffset(960, 68)
        local cx = math.min(size.X * 0.5, size.X - 264 - 480)
        bar.Position = UDim2.new(0, cx, 1, -22)

        status.Size = UDim2.fromOffset(146, 14)
        status.Position = UDim2.fromOffset(48, 6)
        factionLabel.Size = UDim2.fromOffset(120, 22)
        factionLabel.Position = UDim2.fromOffset(48, 20)
        playerLabel.Size = UDim2.fromOffset(152, 14)
        playerLabel.Position = UDim2.fromOffset(48, 46)
        troopsCaption.Size = UDim2.fromOffset(108, 12)
        troopsCaption.Position = UDim2.fromOffset(204, 8)
        troopsValue.Size = UDim2.fromOffset(56, 26)
        troopsValue.Position = UDim2.fromOffset(204, 21)
        capacityValue.Size = UDim2.fromOffset(54, 14)
        capacityValue.Position = UDim2.fromOffset(258, 31)
        attackCaption.Visible = true
        attackCaption.Position = UDim2.fromOffset(316, 8)
        provCaption.Size = UDim2.fromOffset(132, 12)
        provCaption.Position = UDim2.fromOffset(516, 8)
        provisionsValue.Size = UDim2.fromOffset(62, 24)
        provisionsValue.Position = UDim2.fromOffset(516, 24)
        favorValue.Size = UDim2.fromOffset(68, 20)
        favorValue.Position = UDim2.fromOffset(578, 27)
        targetInfo.Size = UDim2.fromOffset(262, 14)
        targetInfo.Position = UDim2.fromOffset(652, 6)

        for index, value in ipairs(ratios) do
            local btn = ratioButtons[value]
            btn.Size = UDim2.fromOffset(36, 28)
            btn.Position = UDim2.fromOffset(316 + (index - 1) * 38, 26)
            btn.TextSize = 10
        end
        recruitButton.Size = UDim2.fromOffset(70, 30)
        recruitButton.Position = UDim2.fromOffset(652, 24)
        recruitButton.TextSize = 10
        attackButton.Size = UDim2.fromOffset(70, 30)
        attackButton.Position = UDim2.fromOffset(728, 24)
        attackButton.TextSize = 11
        powerButton.Size = UDim2.fromOffset(110, 30)
        powerButton.Position = UDim2.fromOffset(804, 24)
        powerButton.TextSize = 10
    end

    if lastCompact ~= compact then
        lastCompact = compact
        feed.Visible = not compact
        local mapPanel = gui:FindFirstChild("CartaDeNavegacao")
        if mapPanel then
            mapPanel.Visible = not compact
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

    local faction = player:GetAttribute("Faction") or "—"
    local troops = player:GetAttribute("Troops") or 0
    local capacity = player:GetAttribute("TroopCapacity") or Rules.BaseCapacity
    local provisions = player:GetAttribute("Provisions") or 0
    local favor = player:GetAttribute("Favor") or 0
    local activeAttacks = player:GetAttribute("ActiveAttacks") or 0
    local armed = player:GetAttribute("PowerArmed") == true
    local readyAt = player:GetAttribute("PowerReadyAt") or 0
    local land = player:GetAttribute("LandPercent") or 0
    local matchSeconds = world:GetAttribute("MatchSeconds") or 2400
    local goal = world:GetAttribute("ControlGoal") or 79
    local state = world:GetAttribute("MatchState") or "Running"

    factionLabel.Text = string.upper(faction)
    factionLabel.TextColor3 = colors[faction] or colors.paper
    playerLabel.Text = string.format("%s · %.1f%% do mundo", player.DisplayName, land)
    status.Text =
        string.format("%02d:%02d · %d%%", math.floor(matchSeconds / 60), matchSeconds % 60, goal)
    if state == "Ended" then
        status.Text = "ENCERRADA · " .. tostring(world:GetAttribute("Winner") or "—")
    end
    troopsCaption.Text = string.format("TROPAS · ⚔ %d/%d", activeAttacks, Rules.MaxAttacks)
    troopsValue.Text = tostring(troops)
    capacityValue.Text = "/ " .. tostring(capacity)
    provisionsValue.Text = tostring(provisions)
    favorValue.Text = string.format("◆ %d/%d", favor, Rules.FavorCap)

    local targetId = resolveTargetId()
    local targetNode = targetId and world.Provincias:FindFirstChild(targetId)
    local targetSpec = targetId and atlas.Provinces[targetId]
    if targetNode and targetSpec then
        local owner = targetNode:GetAttribute("Owner") or "Neutro"
        local garrison = targetNode:GetAttribute("Garrison") or 0
        targetInfo.Text = string.format("ALVO · %s · %s · %d", targetSpec.label, owner, garrison)
        local canAttack = activeAttacks < Rules.MaxAttacks
            and owner ~= faction
            and state == "Running"
        attackButton.BackgroundColor3 = canAttack and colors.gold or colors.slate
        attackButton.TextColor3 = canAttack and colors.ink or colors.muted
        attackButton.Text = activeAttacks >= Rules.MaxAttacks and "3/3" or "Atacar"
    else
        targetInfo.Text = "Clique numa província"
        attackButton.BackgroundColor3 = colors.slate
        attackButton.TextColor3 = colors.muted
        attackButton.Text = "Atacar"
    end

    local canRecruit = provisions >= Rules.RecruitCost and troops < capacity and state == "Running"
    recruitButton.BackgroundColor3 = canRecruit and colors.teal or colors.slate
    recruitButton.TextColor3 = canRecruit and colors.paper or colors.muted

    local powerSpec = Rules.Powers[faction]
    if powerSpec then
        local now = workspace:GetServerTimeNow()
        local rem = math.max(0, math.ceil(readyAt - now))
        if armed then
            powerButton.Text = "Oni ARMADA"
            powerButton.BackgroundColor3 = colors.gold
            powerButton.TextColor3 = colors.ink
        elseif rem > 0 then
            powerButton.Text = string.format("%s (%ds)", powerSpec.id, rem)
            powerButton.BackgroundColor3 = colors.slate
            powerButton.TextColor3 = colors.muted
        else
            local canPower = favor >= powerSpec.cost and state == "Running"
            powerButton.Text = string.format("%s %d◆", powerSpec.id, powerSpec.cost)
            powerButton.BackgroundColor3 = canPower and colors.teal or colors.slate
            powerButton.TextColor3 = canPower and colors.paper or colors.muted
        end
    end

    local notice = player:GetAttribute("AtlasNotice")
    if notice and notice ~= lastNotice then
        lastNotice = notice
        pushEvent(notice, colors[faction] or colors.gold)
    end
    local globalEvent = world:GetAttribute("LastEvent")
    if globalEvent and globalEvent ~= "" and globalEvent ~= lastGlobal then
        lastGlobal = globalEvent
        local msgText, evFaction = globalEvent:match("^([^|]+)|([^|]+)|")
        if msgText then
            pushEvent(msgText, colors[evFaction] or colors.gold)
        end
    end
    applyLayout()
end)
