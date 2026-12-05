local Scene = {}

Scene.Captains = {
    {name="Yasumasa", kanji="安政", title="Oni do Pântano Afogado", lore="Quando os diques romperam, Yasumasa tomou para si a guarda das terras submersas.", passive="+10% de ataque terrestre", color=Color3.fromRGB(227,166,80), motion="impact"},
    {name="Hirotsune", kanji="広常", title="Espectro das Ondas", lore="Hirotsune guia frotas pela espuma, onde a lua desaparece e até os faróis perdem o rumo.", passive="+15% de velocidade naval", color=Color3.fromRGB(108,204,242), motion="wave"},
    {name="Tomotsugu", kanji="友継", title="General Afogado dos Lírios", lore="Seu estandarte ainda marca a posição dos que juraram defender a margem.", passive="+10% de defesa da guarnição", color=Color3.fromRGB(206,95,111), motion="guard"},
    {name="Kanetomo", kanji="兼友", title="Asura Dourado do Outono", lore="As folhas anunciam sua chegada aos mercados e fortalezas da Corte Dourada.", passive="+10% de renda de dinheiro", color=Color3.fromRGB(255,168,65), motion="leaves"},
    {name="Kiyochika", kanji="清近", title="Rakshasa Silencioso da Cascata", lore="Sob a máscara rachada, Kiyochika conhece correntes que os navegadores desenham de memória.", passive="−10% de consumo de combustível naval", color=Color3.fromRGB(184,135,240), motion="mist"},
    {name="Kojiro", kanji="小次郎", title="Soberano Carmesim da Luz Sagrada", lore="Kojiro mantém as lanternas acesas até que a última companhia termine o treino.", passive="+10% de velocidade de treinamento", color=Color3.fromRGB(251,95,82), motion="flare"},
}

local function make(class, parent, properties)
    local object = Instance.new(class)
    for key, value in pairs(properties) do object[key] = value end
    object.Parent = parent
    return object
end

function Scene.new(parent, models)
    local viewport = make("ViewportFrame", parent, {
        Name="Palco3D", Size=UDim2.fromScale(1,1), BackgroundTransparency=1,
        Ambient=Color3.fromRGB(156,146,145), LightColor=Color3.fromRGB(255,231,198),
        LightDirection=Vector3.new(-1,-.55,-.72),
    })
    local world = make("WorldModel", viewport, {Name="Capitaes"})
    local camera = make("Camera", viewport, {FieldOfView=34})
    viewport.CurrentCamera = camera
    local figures = {}
    for index, hero in ipairs(Scene.Captains) do
        local template = models and models:FindFirstChild(hero.name)
        if template then
            local figure = template:Clone()
            local center, size = figure:GetBoundingBox()
            figure.PrimaryPart = nil
            figure.WorldPivot = CFrame.new(center.Position - Vector3.new(0,size.Y/2,0))
            figures[index] = figure
        end
    end

    local sparks = {}
    for index=1,36 do
        sparks[index] = make("Part",world,{
            Name="VFX", Anchored=true, CanQuery=false, CanCollide=false,
            CastShadow=false, Material=Enum.Material.Neon, Shape=Enum.PartType.Ball,
        })
    end
    local active
    local activeIndex
    local function show(index, elapsed, wide)
        local hero = Scene.Captains[index]
        if activeIndex ~= index then
            if active then active.Parent = nil end
            activeIndex = index
            active = figures[index]
            if active then active.Parent = world end
            viewport.LightColor = hero.color:Lerp(Color3.new(1,1,1),.65)
        end
        local phase=math.clamp(elapsed/2.5,0,1)
        local orbit=(-.34+phase*.66)*(index%2==0 and -1 or 1)
        local distance=(wide and 16.2 or 18.5)-phase*1.65
        camera.CFrame=CFrame.lookAt(Vector3.new(math.sin(orbit)*distance,4.2+phase*.7,math.cos(orbit)*distance),Vector3.new(0,4.4,0))
        local gesture=math.sin(math.pi*math.clamp((elapsed-.20)/.95,0,1))
        local pose={
            impact=CFrame.new(0,-gesture*.24,gesture*.45)*CFrame.Angles(-gesture*.12,0,0),
            wave=CFrame.Angles(0,gesture*.42,gesture*.04),
            guard=CFrame.new(0,-gesture*.18,.06)*CFrame.Angles(gesture*.10,-gesture*.3,0),
            leaves=CFrame.Angles(0,-gesture*.46,0),
            mist=CFrame.new(-gesture*.49,gesture*.32,0)*CFrame.Angles(0,gesture*.24,0),
            flare=CFrame.new(gesture*.26,0,gesture*.32)*CFrame.Angles(-gesture*.07,gesture*.42,0),
        }
        if active then
            local yaw=index==1 and 0 or math.pi
            active:PivotTo(CFrame.new(0,math.sin(elapsed*2.6)*.035,0)*pose[hero.motion]*CFrame.Angles(0,yaw,0))
        end
        for i,spark in ipairs(sparks) do
            local degree=i*2.39996+elapsed*(index%2==0 and -1 or 1)
            local life=(i*.173+elapsed*.49)%1
            local radius=hero.motion=="impact" and (.48+life*4.7) or 1.4+life*2.5
            local height
            if hero.motion=="impact" then height=.32+math.sin(life*math.pi)*.32
            elseif hero.motion=="wave" then height=1.3+math.sin(degree*2)*.8+life
            elseif hero.motion=="guard" then height=life*4.5
            elseif hero.motion=="leaves" then height=6.8-5.7*life
            elseif hero.motion=="mist" then height=.6+life*1.5
            else height=.8+life*6.6 end
            local thickness=hero.motion=="mist" and .21 or .055
            spark.Color=hero.color
            spark.Size=Vector3.new(thickness*(hero.motion=="wave" and 6 or 2),thickness,thickness*1.4)*(1+gesture)
            spark.CFrame=CFrame.new(math.cos(degree)*radius,height,math.sin(degree)*radius)*CFrame.Angles(0,-degree,i)
            spark.Transparency=math.clamp(.22+life*.65-gesture*.2,.1,.95)
        end
        return active~=nil
    end
    return show
end
return Scene