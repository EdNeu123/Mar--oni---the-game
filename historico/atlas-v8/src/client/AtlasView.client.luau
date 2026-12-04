local Players=game:GetService("Players")
local Replicated=game:GetService("ReplicatedStorage")
local Input=game:GetService("UserInputService")
local Run=game:GetService("RunService")

local player=Players.LocalPlayer
local shared=Replicated:WaitForChild("MareOni")
local atlas=require(shared:WaitForChild("Atlas"))
local remote=shared:WaitForChild("AtlasOrder")
local camera=workspace.CurrentCamera
camera.CameraType=Enum.CameraType.Scriptable
local center=Vector3.zero
local height=5700
local chosen,target

local ui=Instance.new("ScreenGui",player:WaitForChild("PlayerGui"))
ui.Name="MareOniAtlasHUD"
local box=Instance.new("Frame",ui)
box.AnchorPoint=Vector2.new(.5,1)
box.Position=UDim2.fromScale(.5,.98)
box.Size=UDim2.new(.88,0,0,102)
box.BackgroundColor3=Color3.fromRGB(26,42,49)
local summary=Instance.new("TextLabel",box)
summary.Position=UDim2.fromOffset(8,4)
summary.Size=UDim2.new(1,-16,0,30)
summary.BackgroundTransparency=1
summary.TextColor3=Color3.fromRGB(250,229,196)
summary.Font=Enum.Font.GothamBold
summary.TextSize=15
summary.TextTruncate=Enum.TextTruncate.AtEnd
local notice=summary:Clone()
notice.Position=UDim2.fromOffset(8,65)
notice.Parent=box
local function button(label,index,handler)
    local node=Instance.new("TextButton",box)
    node.Position=UDim2.new(index/5,3,0,35)
    node.Size=UDim2.new(1/5,-6,0,30)
    node.BackgroundColor3=Color3.fromRGB(59,86,93)
    node.TextColor3=Color3.fromRGB(252,230,192)
    node.Font=Enum.Font.GothamMedium
    node.TextSize=13
    node.Text=label
    node.Activated:Connect(handler)
end
local function order(action)
    if chosen then remote:FireServer(action,chosen,target) end
end

local function own(domain)
    local forces=workspace:FindFirstChild("MareOniRuntime")
    if not forces then return end
    for _, node in ipairs(forces.Forcas:GetChildren()) do
        if node:GetAttribute("OwnerUserId")==player.UserId and node:GetAttribute("Domain")==domain then
            chosen=node
            return
        end
    end
end
button("Tropas",0,function() own("Ground") end)
button("Navio",1,function() own("Naval") end)
button("Embarcar",2,function() order("Embark") end)
button("Mover",3,function() order("Move") end)
button("Desembarcar",4,function() order("Land") end)

local cursor=Instance.new("Highlight",workspace)
cursor.FillTransparency=.82
cursor.OutlineColor=Color3.fromRGB(242,221,162)
local filter=RaycastParams.new()
filter.FilterType=Enum.RaycastFilterType.Include
filter.FilterDescendantsInstances={
    workspace:WaitForChild("MareOniRuntime"):WaitForChild("Forcas"),
    workspace:WaitForChild("MundoMaritimo"):WaitForChild("Provincias"),
    workspace.MundoMaritimo:WaitForChild("Portos"),
    workspace.MundoMaritimo:WaitForChild("MassasDeTerra"),
}
local function selectAt(position,send)
    local ray=camera:ScreenPointToRay(position.X,position.Y)
    local hit=workspace:Raycast(ray.Origin,ray.Direction*15000,filter)
    if not hit then return end
    local part=hit.Instance
    local model=part.Parent
    if model:GetAttribute("OwnerUserId")==player.UserId then
        chosen=model
    else
        local province=part:GetAttribute("ProvinceId")
        if province then
            target=province
            if send then order("Move") end
        end
    end
end
Input.InputBegan:Connect(function(event,handled)
    if handled then return end
    if event.UserInputType == Enum.UserInputType.MouseButton1 then selectAt(event.Position,false) end
    if event.UserInputType == Enum.UserInputType.MouseButton2 then selectAt(event.Position,true) end
    if event.KeyCode==Enum.KeyCode.Home then center=Vector3.zero; height=5700 end
end)
Input.TouchTapInWorld:Connect(function(position,handled)
    if not handled then selectAt(position,false) end
end)
Input.InputChanged:Connect(function(event,handled)
    if not handled and event.UserInputType == Enum.UserInputType.MouseWheel then
        height=math.clamp(height*math.pow(.82,event.Position.Z),475,6900)
    end
end)

Run.RenderStepped:Connect(function(dt)
    local dx=(Input:IsKeyDown(Enum.KeyCode.D) and 1 or 0)-(Input:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
    local dz=(Input:IsKeyDown(Enum.KeyCode.S) and 1 or 0)-(Input:IsKeyDown(Enum.KeyCode.W) and 1 or 0)
    center+=Vector3.new(dx,0,dz)*dt*height*.9
    center=Vector3.new(math.clamp(center.X,-4500,4500),0,math.clamp(center.Z,-3250,3250))
    camera.CFrame=CFrame.lookAt(center+Vector3.new(0,height,height*.25),center)
    cursor.Adornee=chosen
    summary.Text=(chosen and chosen.Name or "Selecione tropas ou navio").."    •    "..(target and atlas.Provinces[target].label or "Selecione destino")
    notice.Text=player:GetAttribute("AtlasNotice") or "WASD e roda movem a câmera. Home abre o mapa-múndi."
end)
