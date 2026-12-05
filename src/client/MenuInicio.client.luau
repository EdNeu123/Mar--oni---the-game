local Players = game:GetService("Players")
local UserInputService=game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")

local function create(class, parent, props)
    local instance = Instance.new(class)
    for key, value in pairs(props) do instance[key] = value end
    instance.Parent = parent
    return instance
end

local assets = require(script.Parent:WaitForChild("AberturaAssets"))
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local ink = Color3.fromRGB(9, 21, 25)
local gold = Color3.fromRGB(227, 191, 118)
local cream = Color3.fromRGB(246, 233, 203)
local gui = create("ScreenGui", playerGui, {Name="MareOniAbertura", ScreenInsets=Enum.ScreenInsets.None, ClipToDeviceSafeArea=false, ResetOnSpawn=false})
local root = create("Frame",gui,{Size=UDim2.fromScale(1,1),BackgroundColor3=ink,BorderSizePixel=0})
local map = create("ImageLabel",root,{Name="Atlas",Size=UDim2.fromScale(1.08,1.08),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Image=assets.Atlas,ScaleType=Enum.ScaleType.Crop,BackgroundTransparency=1,ImageColor3=Color3.fromRGB(154,171,174)})
local function picture(parent,name,id)
    return create("ImageLabel",parent,{Name=name,Image="rbxassetid://"..id,BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})
end
root.ClipsDescendants=true
local stage=create("Frame",root,{Name="Tomotsugu",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,1)})
local body=picture(stage,"General","71624863161141")
local braidA=picture(stage,"TrancaEsquerda","79930849865174")
local braidB=picture(stage,"TrancaDireita","97344900958781")
local eyes={}
for _,pos in ipairs({Vector2.new(.649,.270),Vector2.new(.713,.347)}) do
    local eye=create("Frame",stage,{Name="Reflexo",Position=UDim2.fromScale(pos.X,pos.Y),AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromScale(.006,.004),BackgroundColor3=Color3.fromRGB(203,240,255),BorderSizePixel=0,Rotation=24})
    create("UICorner",eye,{CornerRadius=UDim.new(1,0)})
    table.insert(eyes,eye)
end
local flower=picture(root,"Lirio","70721890034828")
flower.Size=UDim2.fromOffset(56,38)
local veil = create("Frame",root,{Name="Sombra lateral",Size=UDim2.fromScale(1,1),BackgroundColor3=ink,BorderSizePixel=0})
create("UIGradient",veil,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.05),NumberSequenceKeypoint.new(.32,.37),NumberSequenceKeypoint.new(.62,1),NumberSequenceKeypoint.new(1,.84)})})
local particles={}
for index=1,32 do
    local size=index%3+1
    particles[index]=create("Frame",root,{Size=UDim2.fromOffset(size,size),BorderSizePixel=0,BackgroundColor3=gold})
end

local panel=create("Frame",root,{Name="Comandos",AnchorPoint=Vector2.new(0,.5),Position=UDim2.fromScale(.075,.54),Size=UDim2.fromOffset(300,250),BackgroundTransparency=1})
local function label(parent,name,value,y,height,size,color,font)
    return create("TextLabel",parent,{Name=name,Position=UDim2.fromOffset(0,y),Size=UDim2.new(1,0,0,height),BackgroundTransparency=1,Text=value,TextColor3=color,TextSize=size,Font=font,TextXAlignment=Enum.TextXAlignment.Left})
end
label(panel,"Marca","MARÉ ONI",0,55,46,cream,Enum.Font.Garamond)
label(panel,"Subtitulo","GUERRAS DA MARÉ",51,22,13,gold,Enum.Font.GothamMedium)
local message=label(panel,"Mensagem","",242,47,13,cream,Enum.Font.Gotham)
message.TextWrapped=true
local function action(name,value,y,callback)
    local primary=name=="Jogar"
    local b=create("TextButton",panel,{Name=name,Text="",AutoButtonColor=false,Position=UDim2.fromOffset(0,y),Size=UDim2.new(1,0,0,46),BackgroundColor3=primary and gold or ink,BackgroundTransparency=primary and 0 or .12,BorderSizePixel=0})
    create("UICorner",b,{CornerRadius=UDim.new(0,6)})
    local stroke=create("UIStroke",b,{Color=gold,Transparency=primary and .12 or .56})
    local trim=picture(b,"Moldura","112452451368304")
    trim.ImageTransparency=primary and .74 or .20
    trim.ScaleType=Enum.ScaleType.Slice
    trim.SliceCenter=Rect.new(160, 86, 784, 152)
    trim.SliceScale=.22
    local fill=create("UIGradient",b,{Rotation=90,Color=ColorSequence.new(primary and Color3.fromRGB(255,249,224) or Color3.fromRGB(222,236,234),primary and Color3.fromRGB(220,177,112) or Color3.fromRGB(118,144,150))})
    local insignia=picture(b,"Selo","121665621170116")
    insignia.Size=UDim2.fromOffset(28,28)
    insignia.Position=UDim2.fromOffset(12,9)
    insignia.ImageColor3=Color3.new(1,1,1)
    local t=label(b,"Texto",value,0,46,17,primary and ink or cream,Enum.Font.GothamMedium)
    t.Position=UDim2.fromOffset(52,0)
    t.Size=UDim2.new(1,-72,1,0)
    local arrow=label(b,"Seta","›",0,46,25,primary and ink or gold,Enum.Font.Garamond)
    arrow.Position=UDim2.new(1,-32,0,0)
    arrow.Size=UDim2.fromOffset(24,46)
    local function highlight(on)
        stroke.Thickness=on and 2 or 1
        fill.Offset=Vector2.new(0,on and .25 or 0)
        t.Position=UDim2.fromOffset(on and 56 or 52,0)
    end
    b.MouseEnter:Connect(function() highlight(true) end)
    b.MouseLeave:Connect(function() highlight(false) end)
    b.SelectionGained:Connect(function() highlight(true) end)
    b.SelectionLost:Connect(function() highlight(false) end)
    b.Activated:Connect(callback)
    return b,t
end
local sound=create("Sound",SoundService,{Name="ChamadoDaMare",SoundId=assets.Theme or "",Volume=.42,Looped=true})
local portraits={
    {"Yasumasa","85110962276274",.71,.92,-1.4,2.0645},
    {"Hirotsune","114832947770049",.73,.94,1.1,1.7415},
    {"Tomotsugu","71624863161141",.68,.97,0,2},
    {"Kanetomo","97111219894376",.69,.97,-.75,1.9961},
    {"Kiyochika","81172160154165",.70,.91,1.65,1.9069},
    {"Kojiro","77406384187303",.75,.95,-.95,2.3486},
}
local captainInfo=require(script.Parent:WaitForChild("Abertura3D")).Captains
local motion=true
local selectedCaptain=3
local rotationStart=os.clock()
local overlay
local openShop
local openSettings
local page="inicio"
local playText
local settingsText
local storeText
local function show(value)
    page=value
    playText.Text=value=="inicio" and "Jogar" or "Voltar"
    settingsText.Text=value=="som" and (sound.Volume>0 and "Música ligada" or "Música desligada") or "Configurações"
    storeText.Text="Loja"
    message.Text=value=="modos" and "Treino, Guerra Rápida e Mundial · em desenvolvimento"
        or value=="loja" and "Prévias de skins e DLCs. Catálogo e compras em desenvolvimento." or ""
end
local _, play=action("Jogar","Jogar",80,function() show(page=="inicio" and "modos" or "inicio") end)
local _, shop=action("Loja","Loja",132,function() openShop() end)
local _, settings=action("Configuracoes","Configurações",184,function() openSettings() end)
playText,storeText,settingsText=play,shop,settings

local info=create("Frame",root,{Name="Ficha",BackgroundTransparency=.17,BackgroundColor3=ink,BorderSizePixel=0,AnchorPoint=Vector2.new(1,1),Size=UDim2.fromOffset(390,120),Position=UDim2.fromScale(.95,.95)})
create("UIPadding",info,{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)})
local caption=label(info,"Comandante","",0,32,29,cream,Enum.Font.Garamond)
local title=label(info,"Titulo","",33,17,13,gold,Enum.Font.GothamMedium)
local lore=label(info,"Lore","",54,34,13,cream,Enum.Font.Gotham)
lore.TextWrapped=true
local passive=label(info,"Passiva","",92,22,13,gold,Enum.Font.GothamBold)

local shelf=create("TextButton",root,{Name="Vitrine",Text="",AutoButtonColor=false,BackgroundColor3=Color3.fromRGB(43,28,39),BorderSizePixel=0,AnchorPoint=Vector2.new(0,1),ClipsDescendants=true})
create("UICorner",shelf,{CornerRadius=UDim.new(0,7)})
local rim=create("UIStroke",shelf,{Color=gold,Transparency=.30})
local preview=picture(shelf,"Estudo","95627507951040")
preview.Size=UDim2.fromScale(.54,1)
preview.Position=UDim2.fromScale(.46,0)
preview.ScaleType=Enum.ScaleType.Crop
local heading=label(shelf,"Categoria","SKIN  /  ESTUDO",7,15,11,gold,Enum.Font.GothamBold)
local subtitle=label(shelf,"Nome","Lírios de Porcelana",23,25,18,cream,Enum.Font.Garamond)
local cta=label(shelf,"Acao","Ver aparência  ›",50,18,12,cream,Enum.Font.GothamMedium)
for _,line in {heading,subtitle,cta} do line.Position+=UDim2.fromOffset(12,0) end
local shimmer=create("Frame",shelf,{Name="ReflexoDaMoldura",AnchorPoint=Vector2.new(.5,0),Size=UDim2.fromOffset(52,2),BorderSizePixel=0,BackgroundColor3=gold})
local ornament=picture(shelf,"Petala","70721890034828")
ornament.Size=UDim2.fromOffset(27,20)
local skinImage=preview.Image
local dlcImage="rbxassetid://111155002327620"
local campaign=false
local paused=false
local comparing=false
local lastChange=os.clock()
local transition
local function carouselButton(name,text,offset)
    local button=create("TextButton",root,{Name=name,Size=UDim2.fromOffset(44,44),Text=text,TextSize=19,Font=Enum.Font.GothamMedium,TextColor3=gold,BackgroundColor3=ink,BorderSizePixel=0})
    button.ZIndex=3
    create("UICorner",button,{CornerRadius=UDim.new(0,6)})
    button:SetAttribute("Offset",offset)
    return button
end
local pauseButton=carouselButton("PausarVitrine","Ⅱ",96)
local nextButton=carouselButton("ProximaOferta","›",48)
local function advance()
    campaign=not campaign
    lastChange=os.clock()
    if transition then transition:Cancel() end
    preview.Image=campaign and dlcImage or skinImage
    preview.ImageTransparency=1
    heading.Text=campaign and "DLC  /  PRÉVIA" or "SKIN  /  ESTUDO"
    subtitle.Text=campaign and "Pântano Afogado" or "Lírios de Porcelana"
    cta.Text=campaign and "Ver campanha  ›" or "Ver aparência  ›"
    shelf.BackgroundColor3=campaign and Color3.fromRGB(27,51,42) or Color3.fromRGB(43,28,39)
    transition=TweenService:Create(preview,TweenInfo.new(.42,Enum.EasingStyle.Quad),{ImageTransparency=0})
    transition:Play()
end
pauseButton.Activated:Connect(function()
    paused=not paused
    pauseButton.Text=paused and "▷" or "Ⅱ"
    lastChange=os.clock()
end)
nextButton.Activated:Connect(advance)
shelf.Activated:Connect(function()
    openShop(campaign and "dlc" or "skin")
end)

overlay=create("TextButton",root,{Name="TelaSecundaria",Text="",AutoButtonColor=false,Visible=false,Size=UDim2.fromScale(1,1),BackgroundColor3=ink,BackgroundTransparency=0,ZIndex=20,Modal=true})
local sheet=create("Frame",overlay,{Name="Painel",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(.91,0,.88,0),BackgroundColor3=Color3.fromRGB(15,34,39),BorderSizePixel=0,ZIndex=21})
create("UICorner",sheet,{CornerRadius=UDim.new(0,10)})
sheet.ClipsDescendants=true
local decor=picture(overlay,"CenarioDaTela","87735439058018")
decor.ScaleType=Enum.ScaleType.Crop
decor.AnchorPoint=Vector2.new(.5,.5)
decor.Position=UDim2.fromScale(.5,.5)

decor.ZIndex=20
decor.ImageColor3=Color3.new(1,1,1)
decor.ImageTransparency=0
sheet.BackgroundTransparency=1
create("Frame",sheet,{Name="Filete",BackgroundColor3=gold,BackgroundTransparency=.45,BorderSizePixel=0,Position=UDim2.new(.05,0,0,57),Size=UDim2.new(.9,0,0,1),ZIndex=22})
local function sectionText(name,y,h,size,color)
    return create("TextLabel",sheet,{Name=name,Text="",TextWrapped=true,Position=UDim2.new(.05,0,y,0),Size=UDim2.new(.90,0,h,0),BackgroundTransparency=1,TextColor3=color,Font=Enum.Font.GothamMedium,TextSize=size,ZIndex=22,TextXAlignment=Enum.TextXAlignment.Left})
end
local screenTitle=sectionText("Titulo",0,0,27,cream)
screenTitle.Font=Enum.Font.Garamond
screenTitle.Position=UDim2.new(.05,0,0,8)
screenTitle.Size=UDim2.new(.63,0,0,47)
local collection=sectionText("Colecao",0,0,12,gold)
local itemName=sectionText("Item",.62,.11,19,cream)
local itemDescription=sectionText("Descricao",.73,.12,13,gold)
local product=picture(sheet,"Produto","95627507951040")
product.Size=UDim2.fromScale(.9,.35)
product.Position=UDim2.fromScale(.05,.26)
product.ScaleType=Enum.ScaleType.Fit
product.ZIndex=22
local original=picture(sheet,"Original","71624863161141")
original.ScaleType=Enum.ScaleType.Fit
original.ZIndex=22
original.Visible=false
local captionOriginal=sectionText("LegendaOriginal",0,0,11,gold)
captionOriginal.Text="ORIGINAL"
captionOriginal.Visible=false
local captionSkin=sectionText("LegendaSkin",0,0,11,gold)
captionSkin.Text="ESTUDO DE SKIN"
captionSkin.Visible=false
itemName.Font=Enum.Font.Garamond
itemName.TextSize=24
local function option(name,value,x,y,w,onClick)
    local b=create("TextButton",sheet,{Name=name,Text=value,Position=UDim2.fromScale(x,y),Size=UDim2.new(w,0,0,45),BackgroundColor3=Color3.fromRGB(34,54,55),TextColor3=cream,Font=Enum.Font.GothamMedium,TextSize=13,ZIndex=23})
    create("UICorner",b,{CornerRadius=UDim.new(0,5)})
    create("UIGradient",b,{Rotation=90,Color=ColorSequence.new(Color3.fromRGB(250,240,214),Color3.fromRGB(150,165,167))})
    local trim=picture(b,"Moldura","112452451368304")
    trim.ScaleType=Enum.ScaleType.Slice
    trim.SliceCenter=Rect.new(160, 86, 784, 152)
    trim.SliceScale=.21
    trim.ImageTransparency=.43
    trim.ZIndex=23
    b.TextTransparency=1
    local visibleText=create("TextLabel",b,{
        Name="Rotulo",Text=b.Text,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,
        TextColor3=cream,Font=Enum.Font.GothamMedium,TextSize=14,ZIndex=24,
    })
    b:GetPropertyChangedSignal("Text"):Connect(function() visibleText.Text=b.Text end)
    local line=create("UIStroke",b,{Color=gold,Transparency=.62})
    b.MouseEnter:Connect(function() line.Transparency=.18 end)
    b.MouseLeave:Connect(function() line.Transparency=.62 end)
    b.SelectionGained:Connect(function() line.Transparency=.18 end)
    b.SelectionLost:Connect(function() line.Transparency=.62 end)
    b.Activated:Connect(onClick)
    return b
end
local layoutSecondary
local renderShop
local tabs={}
tabs[1]=option("Skins","Skins",.05,.15,.43,function() renderShop("skin") end)
tabs[2]=option("DLC","Campanhas",.52,.15,.43,function() renderShop("dlc") end)
local close=option("Fechar","Voltar",.75,.035,.20,function() overlay.Visible=false end)
close.TextSize=14
close.Position=UDim2.new(.74,0,0,8)
UserInputService.InputBegan:Connect(function(input)
    if overlay.Visible and (input.KeyCode==Enum.KeyCode.Escape or input.KeyCode==Enum.KeyCode.ButtonB) then
        overlay.Visible=false
    end
end)
local compare=option("Comparar","Ver original",.05,.86,.90,function()
    comparing=not comparing
    renderShop("skin")
end)
local settingsControls={}
local musicLevel=.42
local muted=false
local function renderSettings()
    settingsControls[1].Text=not muted and "Música ligada" or "Música desligada"
    settingsControls[3].Text=string.format("Volume  %d%%",math.floor(musicLevel*100+.5))
    settingsControls[5].Text=motion and "Movimento padrão" or "Movimento reduzido"
end
settingsControls[1]=option("Musica","",.05,.20,.90,function()
    muted=not muted
    sound.Volume=muted and 0 or musicLevel
    renderSettings()
end)
local function changeVolume(delta)
    musicLevel=math.clamp(musicLevel+delta,0,1)
    sound.Volume=muted and 0 or musicLevel
    renderSettings()
end
settingsControls[2]=option("Menos","−",.05,.40,.17,function() changeVolume(-.1) end)
settingsControls[3]=option("Volume","",.25,.40,.50,function() end)
settingsControls[3].Interactable=false
settingsControls[4]=option("Mais","+",.78,.40,.17,function() changeVolume(.1) end)
settingsControls[5]=option("Movimento","",.05,.61,.90,function()
    motion=not motion
    renderSettings()
end)
renderShop=function(kind)
    overlay:SetAttribute("Pagina","Loja")
    screenTitle.Text="Loja da Maré"
    decor.Image="rbxassetid://87735439058018"
    local isSkin=kind=="skin"
    tabs[1].BackgroundColor3=isSkin and Color3.fromRGB(91,66,43) or Color3.fromRGB(34,54,55)
    tabs[2].BackgroundColor3=isSkin and Color3.fromRGB(34,54,55) or Color3.fromRGB(91,66,43)
    original.Visible=isSkin and comparing
    captionOriginal.Visible=original.Visible
    captionSkin.Visible=original.Visible

    product.Image=isSkin and skinImage or dlcImage
    product:SetAttribute("CurrentOffer",kind)
    collection.Text=isSkin and "COLEÇÃO  /  TOMOTSUGU" or "CRÔNICAS DE YASUMASA  /  CAMPANHA PvE"
    itemName.Text=isSkin and "Lírios de Porcelana" or "Pântano Afogado"
    itemDescription.Text=isSkin and "Porcelana entalhada, laca carmim e os lírios do general afogado. Visual cosmético com a passiva original." or "Dispute os portos e as passarelas antes que a maré redesenhe a rota. Campanha em desenvolvimento."
    compare.Visible=isSkin
    compare.Text=comparing and "Ver skin em destaque" or "Comparar com o original"
    if layoutSecondary then layoutSecondary() end
end
openShop=function(kind)
    sheet.Size=UDim2.fromScale(.96,.94)
    sheet.BackgroundColor3=Color3.fromRGB(31,11,14)
    overlay.BackgroundColor3=Color3.fromRGB(24,8,12)
    for _,control in settingsControls do control.Visible=false end
    for _,tab in tabs do tab.Visible=true end
    product.Visible=true
    collection.Visible=true
    itemName.Visible=true
    itemDescription.Visible=true
    comparing=false
    renderShop(kind or "skin")
    overlay.Visible=true
end
openSettings=function()
    sheet.Size=UDim2.fromScale(.96,.94)
    sheet.BackgroundColor3=Color3.fromRGB(9,22,35)
    overlay.BackgroundColor3=Color3.fromRGB(8,16,29)
    overlay:SetAttribute("Pagina","Configuracoes")
    for _,control in settingsControls do control.Visible=true end
    for _,tab in tabs do tab.Visible=false end
    original.Visible=false
    captionOriginal.Visible=false
    captionSkin.Visible=false
    product.Visible=false
    collection.Visible=false
    itemName.Visible=false
    itemDescription.Visible=false
    compare.Visible=false
    screenTitle.Text="Configurações"
    decor.Image="rbxassetid://87068638897783"
    renderSettings()
    overlay.Visible=true
    if layoutSecondary then layoutSecondary() end
end

local started=os.clock()
task.spawn(function()
    local items={map,sound,dlcImage,skinImage,"rbxassetid://112452451368304","rbxassetid://87735439058018","rbxassetid://87068638897783"}
    for _,entry in portraits do table.insert(items,"rbxassetid://"..entry[2]) end
    for _,object in ipairs(root:GetDescendants()) do
        if object:IsA("ImageButton") then table.insert(items,object) end
    end
    pcall(function() ContentProvider:PreloadAsync(items) end)
    started=os.clock()
    if sound.SoundId~="" then sound:Play() end
end)
local camera=workspace.CurrentCamera
local wide
layoutSecondary=function()
    local size=script:GetAttribute("TestViewport") or camera.ViewportSize
    local horizontal=size.X/size.Y>=1.25
    local compact=size.Y<560
    local top=compact and 27 or 59
    local headerHeight=compact and 43 or 56
    local tabsY=top+headerHeight+11
    local artTop=tabsY+48
    local titleX=.045
    screenTitle.Position=UDim2.new(titleX,0,0,top)
    screenTitle.Size=UDim2.new(.60,0,0,headerHeight)
    screenTitle.TextSize=compact and 24 or 34
    close.Position=UDim2.new(.78,0,0,top+4)
    sheet.Filete.Position=UDim2.new(titleX,0,0,top+headerHeight)
    sheet.Filete.Size=UDim2.fromScale(.9,0)+UDim2.fromOffset(0,1)
    tabs[1].Position=UDim2.new(.045,0,0,tabsY)
    tabs[2].Position=UDim2.new(horizontal and .18 or .52,0,0,tabsY)
    tabs[1].Size=UDim2.new(horizontal and .125 or .43,0,0,44)
    tabs[2].Size=tabs[1].Size
    local available=math.floor(size.Y*.94)
    local artHeight=math.max(65,available-artTop-(horizontal and 7 or 179))
    local comparingNow=original.Visible
    local artX=horizontal and .32 or .04
    local artW=horizontal and .68 or .92
    local slotW=comparingNow and artW*.49 or artW
    product.Position=UDim2.new(comparingNow and artX+artW*.51 or artX,0,0,artTop)
    product.Size=UDim2.new(slotW,0,0,artHeight)
    original.Position=UDim2.new(artX,0,0,artTop)
    original.Size=UDim2.new(slotW,0,0,artHeight)
    captionOriginal.Position=UDim2.new(artX,8,0,artTop+8)
    captionOriginal.Size=UDim2.new(slotW,-8,0,19)
    captionSkin.Position=UDim2.new(artX+artW*.51,8,0,artTop+8)
    captionSkin.Size=UDim2.new(slotW,-8,0,19)
    local copyWidth=horizontal and .275 or .90
    local descriptionY=horizontal and math.max(artTop+5,available*.37) or available-145
    collection.Position=UDim2.new(.045,0,0,descriptionY)
    collection.Size=UDim2.new(copyWidth,0,0,19)
    itemName.Position=UDim2.new(.045,0,0,descriptionY+23)
    itemName.Size=UDim2.new(copyWidth,0,0,horizontal and 70 or 38)
    itemName.TextSize=compact and 22 or horizontal and 39 or 29
    itemDescription.Position=UDim2.new(.045,0,0,descriptionY+(horizontal and 99 or 65))
    itemDescription.Size=UDim2.new(copyWidth,0,0,horizontal and 52 or 32)
    itemDescription.TextColor3=cream
    compare.Position=horizontal and not compact and UDim2.new(.045,0,0,math.min(available-49,descriptionY+163)) or UDim2.new(.045,0,1,-49)
    compare.Size=UDim2.new(copyWidth,0,0,44)
    local settingsTop=tabsY+14
    local settingsWidth=horizontal and .36 or .9
    local columns={0,0,.21,.82,0}
    local widths={1,.18,.58,.18,1}
    for index,control in ipairs(settingsControls) do
        local row=index==1 and 0 or index==5 and 2 or 1
        control.Position=UDim2.new(.045+columns[index]*settingsWidth,0,0,settingsTop+row*56)
        control.Size=UDim2.new(widths[index]*settingsWidth,0,0,46)
    end
end
local function layout()
    local size=script:GetAttribute("TestViewport") or camera.ViewportSize
    root.Size=script:GetAttribute("TestViewport") and UDim2.fromOffset(size.X,size.Y) or UDim2.fromScale(1,1)
    local vertical=size.X<size.Y
    decor.Size=UDim2.fromScale(1,1)
    wide=size.X>=900
    local margin=wide and .075 or .05
    local width=wide and 300 or math.clamp(math.floor(size.X*.34),142,249)
    if vertical then width=math.floor(size.X*(1-margin*2)) end
    panel.Position=UDim2.fromScale(margin,vertical and .76 or wide and .49 or .52)
    panel.Size=UDim2.fromOffset(width,250)
    panel.Marca.TextSize=wide and 46 or 34
    local portrait=portraits[selectedCaptain]
    local artHeight=math.min(size.Y*(vertical and .46 or portrait[4]),size.X*(vertical and .63 or .56))
    stage.Size=UDim2.fromOffset(artHeight*portrait[6],artHeight)
    stage.Position=UDim2.new(vertical and .51 or portrait[3],0,1,14)
    layoutSecondary()
    panel.Position=vertical and UDim2.fromOffset(size.X*margin,78) or UDim2.fromScale(margin,wide and .44 or .41)
    panel.AnchorPoint=Vector2.new(0,vertical and 0 or .5)
    info.Position=UDim2.fromScale(1-margin,vertical and .56 or .965)
    info.Size=UDim2.fromOffset(vertical and width or wide and 390 or math.floor(size.X*.50),wide and 120 or 104)
    caption.TextSize=wide and 29 or 22
    title.TextSize=wide and 13 or 11
    lore.TextSize=wide and 13 or 12
    passive.TextSize=wide and 13 or 11
    passive.Position=UDim2.fromOffset(0,wide and 92 or 81)
    lore.Position=UDim2.fromOffset(0,wide and 54 or 50)
    shelf.Visible=true
    shelf.Position=vertical and UDim2.new(margin,0,1,-12) or wide and UDim2.new(margin,0,.80,0) or UDim2.new(margin,0,1,-12)
    shelf.Size=UDim2.fromOffset(vertical and math.min(width,285) or width,72)
    for _,button in {pauseButton,nextButton} do
        local offset=button:GetAttribute("Offset")
        button.Position=shelf.Position+UDim2.fromOffset(shelf.Size.X.Offset-offset,-119)
    end
    if vertical then
        info.Position=UDim2.fromScale(.95,.58)
    end
end
camera:GetPropertyChangedSignal("ViewportSize"):Connect(layout)
script:GetAttributeChangedSignal("TestViewport"):Connect(layout)
layout()
local displayed
local function showCaptain(index)
    local portrait=portraits[index]
    local entry=captainInfo[index]
    selectedCaptain=index
    displayed=index
    body.Image="rbxassetid://"..portrait[2]
    local full=index==3
    braidA.Visible=full
    braidB.Visible=full
    flower.Visible=full
    for _,eye in eyes do eye.Visible=full end
    caption.Text=entry.name.."  "..entry.kanji
    title.Text=entry.title
    lore.Text=entry.lore
    passive.Text="Passiva prevista  ·  "..entry.passive
    layout()
end
showCaptain(3)
RunService.RenderStepped:Connect(function()
    local elapsed=(sound.IsLoaded and sound.IsPlaying and sound.TimePosition or os.clock()-started)%15
    local t=os.clock()-started
    if overlay.Visible then
        return
    end
    local index=(math.floor((os.clock()-rotationStart)/7)+2)%#portraits+1
    if index~=displayed then showCaptain(index) end
    if not paused and os.clock()-lastChange>=9 then advance() end
    local phase=(os.clock()-rotationStart)%7
    body.ImageTransparency=motion and math.clamp(1-phase/.36,0,1) or 0
    local portrait=portraits[index]
    body.Position=motion and UDim2.fromOffset(portrait[5]*math.sin(phase*.8)*5,0) or UDim2.new()
    if not motion then
        flower.Visible=false
        shimmer.Visible=false
        for _,particle in particles do particle.Visible=false end
        braidA.Position=UDim2.new()
        braidB.Position=UDim2.new()
        for _,eye in eyes do eye.BackgroundTransparency=1 end
        return
    end
    flower.Visible=index==3
    for _,particle in particles do particle.Visible=true end
    braidA.Position=UDim2.fromOffset(math.sin(t*1.32)*1.7,0)
    braidB.Position=UDim2.fromOffset(math.sin(t*1.04+.8)*1.4,0)
    local pulse=math.exp(-((elapsed-3.15)/.5)^2)+.72*math.exp(-((elapsed-9)/.37)^2)
    for _,eye in eyes do eye.BackgroundTransparency=1-.84*pulse end
    local drift=(t*.094)%1
    flower.Position=UDim2.fromScale(.93-.38*drift,.06+.86*drift)
    flower.Rotation=-18+70*drift
    flower.ImageTransparency=.2+.8*(math.abs(drift-.5)*2)^4
    local sweep=(t%7)/2.2
    shimmer.Visible=sweep<1
    shimmer.Position=UDim2.fromScale(sweep,0)
    ornament.Position=UDim2.fromScale(.46+.028*math.sin(t*.7),.59+.04*math.cos(t*.88))
    ornament.Rotation=-18+8*math.sin(t*.62)
    preview.Position=UDim2.fromScale(.46+.013*math.sin(t*.5),0)
    rim.Transparency=.40-.25*math.max(0,math.sin(t*.75))^8
    map.Position=UDim2.fromScale(.5+math.sin(elapsed*math.pi/7.5)*.014,.5)
    for i,particle in ipairs(particles) do
        particle.Position=UDim2.fromScale((i*.619+os.clock()*.019)%1,(i*.437-os.clock()*.014)%1)
        particle.BackgroundTransparency=.48+.29*math.sin(os.clock()*1.3+i)
    end
end)