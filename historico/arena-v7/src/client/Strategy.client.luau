local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Replicated = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local state = Replicated:WaitForChild("MareOni"):WaitForChild("PrototypeState")
local orderEvent = state:WaitForChild("Order")
local runtime = workspace:WaitForChild("MareOniRuntime")
local provinces = runtime:WaitForChild("Fronteira"):WaitForChild("Provinces")
local squads = runtime:WaitForChild("Squads")
local selectedTroop, selectedProvince
local shift = Vector3.zero
local zoom = 1
local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable

local gui = Instance.new("ScreenGui")
gui.Name = "MareOniPrototypeHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local dark = Color3.fromRGB(24,32,35)
local ink = Color3.fromRGB(250,232,195)
local function panel(name, size, position, anchor)
    local frame = Instance.new("Frame")
    frame.Name = name
    frame.Size = size
    frame.Position = position
    frame.AnchorPoint = anchor
    frame.BackgroundColor3 = dark
    frame.BorderSizePixel = 0
    frame.Parent = gui
    local corner = Instance.new("UICorner", frame)
    corner.CornerRadius = UDim.new(0,8)
    return frame
end
local top = panel("Placar", UDim2.new(.86,0,0,42), UDim2.fromScale(.5,.015), Vector2.new(.5,0))
local bottom = panel("Ordens", UDim2.new(.9,0,0,145), UDim2.fromScale(.5,.98), Vector2.new(.5,1))
local function label(parent, y, height)
    local l = Instance.new("TextLabel")
    l.Position = UDim2.fromOffset(10,y)
    l.Size = UDim2.new(1,-20,0,height)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamMedium
    l.TextSize = 15
    l.TextColor3 = ink
    l.TextTruncate = Enum.TextTruncate.AtEnd
    l.Parent = parent
    return l
end
local scoreboard = label(top,1,40)
local selection = label(bottom,4,25)
local notice = label(bottom,91,22)
local help = label(bottom,115,20)
help.Text = "Clique para selecionar · botão direito ordena · WASD e roda controlam câmera"
local function button(name, x, y, width, callback)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = UDim2.new(width,-7,0,26)
    b.Position = UDim2.new(x,4,0,y)
    b.BackgroundColor3 = Color3.fromRGB(54,77,76)
    b.TextColor3 = ink
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 13
    b.Text = name
    b.Parent = bottom
    b.Activated:Connect(callback)
end

local indicator = Instance.new("Highlight")
indicator.FillTransparency = .76
indicator.FillColor = Color3.fromRGB(242,211,146)
indicator.OutlineColor = indicator.FillColor
indicator.Enabled = false
indicator.Parent = workspace

local function selectNode(node)
    if node and node.Parent == squads and node:GetAttribute("OwnerUserId") == player.UserId then
        selectedTroop = node
        indicator.Adornee = node
        indicator.Enabled = true
    elseif node and node.Parent == provinces then
        selectedProvince = node
    end
end
local ids = {"Oeste","Farol","Ponte","Bosque","Leste"}
local names = {"Oeste","A · Farol","B · Ponte","C · Bosque","Leste"}
for i, id in ipairs(ids) do
    button(names[i],(i-1)/5,32,.2,function() selectNode(provinces:FindFirstChild(id)) end)
end
local function move(node)
    if node and selectedTroop and selectedTroop.Parent then
        orderEvent:FireServer("Move", selectedTroop, node.Name)
    end
end
button("Mover",0,61,.26,function() move(selectedProvince) end)
button("Infantaria · 65",.26,61,.36,function()
    if selectedProvince then orderEvent:FireServer("Recruit","Infantry",selectedProvince.Name) end
end)
button("Arqueiros · 75",.62,61,.38,function()
    if selectedProvince then orderEvent:FireServer("Recruit","Archer",selectedProvince.Name) end
end)

local filter = RaycastParams.new()
filter.FilterType = Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances = {provinces,squads}
local function hitAt(position)
    local ray = camera:ScreenPointToRay(position.X,position.Y)
    local hit = workspace:Raycast(ray.Origin,ray.Direction*1200,filter)
    return hit and hit.Instance
end
Input.InputBegan:Connect(function(event, processed)
    if processed then return end
    if event.UserInputType == Enum.UserInputType.MouseButton1 then
        selectNode(hitAt(event.Position))
    elseif event.UserInputType == Enum.UserInputType.MouseButton2 then
        local hit = hitAt(event.Position)
        if hit and hit.Parent == provinces then selectNode(hit); move(hit) end
    end
end)
Input.TouchTapInWorld:Connect(function(position, processed)
    if not processed then selectNode(hitAt(position)) end
end)
Input.InputChanged:Connect(function(event, processed)
    if not processed and event.UserInputType == Enum.UserInputType.MouseWheel then
        zoom = math.clamp(zoom - event.Position.Z*.1,.52,1.6)
    end
end)
local function describeProvince(node)
    if not node then return "Escolha um ponto" end
    local owner = node:GetAttribute("Owner") or ""
    local progress = node:GetAttribute("Capture") or 0
    local status = owner == "" and "neutro" or node:GetAttribute("Supplied") and "abastecido" or "isolado"
    if node:GetAttribute("Contested") then status = "em disputa" end
    return string.format("%s · %s · %d%%",node:GetAttribute("Label"),status,progress)
end
local refresh = 0
RunService.RenderStepped:Connect(function(dt)
    local x = (Input:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (Input:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
    local z = (Input:IsKeyDown(Enum.KeyCode.S) and 1 or 0) - (Input:IsKeyDown(Enum.KeyCode.W) and 1 or 0)
    shift += Vector3.new(x,0,z) * dt*105
    shift = Vector3.new(math.clamp(shift.X,-145,145),0,math.clamp(shift.Z,-100,100))
    camera.CFrame = CFrame.lookAt(shift + Vector3.new(0,272,98)*zoom,shift)
    refresh += dt
    if refresh < .2 then return end
    refresh = 0
    if not selectedProvince then
        selectedProvince = provinces:FindFirstChild(player:GetAttribute("MareFaction") or "")
    end
    if selectedTroop and not selectedTroop.Parent then selectedTroop=nil; indicator.Enabled=false end
    local seconds = state:GetAttribute("Seconds") or 0
    scoreboard.Text = string.format("OESTE %d    ·    %02d:%02d    ·    %d LESTE    /    %d provisões",
        state:GetAttribute("ScoreOeste") or 0,math.floor(seconds/60),seconds%60,
        state:GetAttribute("ScoreLeste") or 0,player:GetAttribute("MareFunds") or 0)
    selection.Text = (selectedTroop and (selectedTroop:GetAttribute("Troop").." · "..selectedTroop:GetAttribute("Health").." PV") or "Sem esquadrão").."  /  "..describeProvince(selectedProvince)
    notice.Text = state:GetAttribute("Result") or player:GetAttribute("MareNotice") or ""
end)
