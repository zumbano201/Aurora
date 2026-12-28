-- Painel local para Roblox. Pode ser usado como LocalScript em StarterPlayerScripts.
-- Ajuste as pastas, tags e a chamada tool:Activate() conforme a experiência.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Tags = game:GetService("CollectionService")
local player = Players.LocalPlayer
local parent = player:WaitForChild("PlayerGui")
local previous = parent:FindFirstChild("AuroraFarm")
if previous then previous:Destroy() end

local function new(class, container, props)
    local item = Instance.new(class)
    for k,v in pairs(props) do item[k] = v end
    item.Parent = container
    return item
end
local function rgb(hex) return Color3.fromHex(hex) end
local function round(item,r)
    new("UICorner",item,{CornerRadius=UDim.new(0,r)})
    return item
end
local gui = new("ScreenGui",parent,{Name="AuroraFarm",ResetOnSpawn=false,DisplayOrder=50})
local connections = {}
local function listen(signal,fn)
    table.insert(connections,signal:Connect(fn))
end
local function rect(kind,container,x,y,w,h,color,r)
    local obj = new(kind,container,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundColor3=rgb(color),BorderSizePixel=0})
    if kind=="TextButton" then obj.Text="" end
    return round(obj,r or 10)
end
local function label(container,text,x,y,w,h,size,color,bold,center)
    return new("TextLabel",container,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
        BackgroundTransparency=1,TextSize=size,TextColor3=rgb(color),TextTruncate=Enum.TextTruncate.AtEnd,
        Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
        TextXAlignment=center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left})
end
local function button(container,text,x,y,w,h,color,ink,size)
    local b=rect("TextButton",container,x,y,w,h,color,9)
    b.Text=text
    b.TextSize=size or 14
    b.TextColor3=rgb(ink)
    b.Font=Enum.Font.GothamBold
    return b
end
local red,ink,dim="F13B56","F8F4F6","B2A9B1"
local panel=rect("Frame",gui,0,0,652,424,"08070A",9)
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
panel.Active=true
new("UIStroke",panel,{Color=rgb("802133"),Thickness=1.3})
local scale=new("UIScale",panel,{Scale=1})
local function fit()
    local size=gui.AbsoluteSize
    scale.Scale=math.max(.05,math.min(1,(size.X-16)/652,(size.Y-16)/424))
    panel.Position=UDim2.fromScale(.5,.5)
end
fit()
listen(gui:GetPropertyChangedSignal("AbsoluteSize"),fit)
local bar=rect("Frame",panel,0,0,652,37,"100B10",8)
bar.Active=true
label(bar,"AURORA",15,0,84,36,16,red,true)
label(bar,"HUB",94,0,65,36,16,ink,true)
rect("Frame",panel,0,36,652,1,red,0)
rect("Frame",panel,147,37,1,387,"321722",0)
local mini=button(bar,"−",585,6,26,24,"43131D",ink,16)
local close=button(bar,"×",617,6,26,24,"921D30",ink,17)
label(panel,"v2   ·   Ctrl esquerdo",10,392,128,22,11,dim,false,true)
local status=label(bar,"Desligado",158,0,310,36,12,dim,false)
local power=button(bar,"Ligar",480,6,96,24,"B31E38",ink,13)
local pages,tabs={},{}
local selected,drag,slider
local function switch(i)
    selected=i
    for k,page in ipairs(pages) do
        page.Visible=k==i
        tabs[k].BackgroundColor3=rgb(i==k and "751223" or "0F0D11")
        tabs[k].TextColor3=rgb(i==k and ink or dim)
        tabs[k].Mark.Visible=k==i
    end
end
for i,name in ipairs({"Farm","Invocar","Recompensas","Eventos","Viagem","Ajustes"}) do
    local n=i
    local tab=button(panel,"   "..name,8,46+40*(i-1),131,35,"100E13",ink,13)
    tab.TextXAlignment=Enum.TextXAlignment.Left
    rect("Frame",tab,1,6,3,23,red,2).Name="Mark"
    tabs[i]=tab
    tab.Activated:Connect(function() switch(n) end)
    local page=rect("ScrollingFrame",panel,157,44,487,371,"08070A",0)
    page.ScrollBarThickness=4
    page.ScrollBarImageColor3=rgb("B12640")
    page.CanvasSize=UDim2.new()
    page.AutomaticCanvasSize=Enum.AutomaticSize.Y
    page.ScrollingDirection=Enum.ScrollingDirection.Y
    new("UIListLayout",page,{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
    pages[i]=page
end
switch(1)
local function press(input)
    return input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch
end
bar.InputBegan:Connect(function(input)
    if press(input) and input.Position.X<bar.AbsolutePosition.X+470*scale.Scale then
        drag={input.Position,panel.AbsolutePosition+panel.AbsoluteSize/2}
    end
end)
listen(UIS.InputChanged,function(input)
    if input.UserInputType~=Enum.UserInputType.MouseMovement and input.UserInputType~=Enum.UserInputType.Touch then return end
    if slider then slider(input.Position.X)
    elseif drag then
        local delta=input.Position-drag[1]
        local half=panel.AbsoluteSize/2
        local size=gui.AbsoluteSize
        panel.Position=UDim2.fromOffset(math.clamp(drag[2].X+delta.X,42-half.X,size.X+half.X-42),
            math.clamp(drag[2].Y+delta.Y,half.Y,size.Y+half.Y-34))
    end
end)
listen(UIS.InputEnded,function(input) if press(input) then drag=nil slider=nil end end)
local function toggle()
    drag=nil slider=nil
    panel.Visible=not panel.Visible
    if panel.Visible then
        local p=panel.AbsolutePosition
        if p.X<0 or p.Y<0 or p.X+panel.AbsoluteSize.X>gui.AbsoluteSize.X or p.Y+panel.AbsoluteSize.Y>gui.AbsoluteSize.Y then fit() end
    end
end
mini.Activated:Connect(toggle)
close.Activated:Connect(function() gui:Destroy() end)
listen(UIS.InputBegan,function(input)
    if input.KeyCode==Enum.KeyCode.LeftControl and not UIS:GetFocusedTextBox() then toggle() end
end)
local count=0
local function row(i,height,kind)
    count=count+1
    local r=rect(kind or "Frame",pages[i],0,0,478,height,"141116",6)
    r.LayoutOrder=count
    new("UIStroke",r,{Color=rgb("31151F"),ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    return r
end
local function section(i,title)
    local r=row(i,25)
    r.BackgroundColor3=rgb("0D090E")
    label(r,title,10,0,450,25,11,red,true)
end
local function action(i,title,fn)
    local r=row(i,36,"TextButton")
    label(r,title,12,0,424,36,13,ink,false)
    label(r,"›",444,0,22,36,20,red,true,true)
    r.Activated:Connect(fn)
end
local function note(i,text)
    local r=row(i,54)
    local l=label(r,text,12,0,454,54,12,dim,false)
    l.TextTruncate=Enum.TextTruncate.None l.TextWrapped=true
    return l
end
local cfg={walk=true,delay=12,radius=180,coins=55}
local function check(i,key,title,hint)
    local r=row(i,52,"TextButton")
    label(r,title,12,5,398,21,14,ink,true)
    label(r,hint,12,26,399,20,12,dim,false)
    local track=rect("Frame",r,426,15,40,22,red,11)
    local knob=rect("Frame",track,3,3,16,16,ink,8)
    local function paint()
        track.BackgroundColor3=rgb(cfg[key] and "D31C39" or "36343C")
        knob.Position=UDim2.fromOffset(cfg[key] and 21 or 3,3)
    end
    paint()
    r.Activated:Connect(function() cfg[key]=not cfg[key] paint() end)
end
local function range(i,key,title,low,high,suffix)
    local r=row(i,50)
    label(r,title,12,2,350,24,13,ink,false)
    local value=label(r,"",368,2,98,24,13,red,true)
    value.TextXAlignment=Enum.TextXAlignment.Right
    local hit=rect("TextButton",r,12,24,454,24,"141116",0)
    hit.BackgroundTransparency=1
    local rail=rect("Frame",hit,0,10,454,5,"36303B",3)
    local fill=rect("Frame",rail,0,0,0,5,red,3)
    local dot=rect("Frame",rail,0,0,11,11,ink,6)
    local function paint()
        local f=(cfg[key]-low)/(high-low)
        fill.Size=UDim2.fromScale(f,1)
        dot.Position=UDim2.new(f,-5,0,-3)
        value.Text=cfg[key]..suffix
    end
    paint()
    hit.InputBegan:Connect(function(input)
        if not press(input) then return end
        slider=function(x)
            cfg[key]=low+math.floor(.5+(high-low)*math.clamp((x-hit.AbsolutePosition.X)/math.max(1,hit.AbsoluteSize.X),0,1))
            paint()
        end
        slider(input.Position.X)
    end)
end
local function choice(i,title,options,changed)
    local r=row(i,38)
    local b=button(r,"",0,0,478,38,"161218",ink,13)
    b.TextXAlignment=Enum.TextXAlignment.Left
    label(b,"⌄",440,0,28,32,16,red,true,true)
    local list=rect("ScrollingFrame",r,6,39,466,0,"0D0C11",5)
    list.ScrollBarThickness=4
    list.Visible=false
    local function collapse() list.Visible=false r.Size=UDim2.fromOffset(478,38) end
    local function set(text) b.Text="   "..title.."   ·   "..text end
    b.Activated:Connect(function()
        if list.Visible then collapse() return end
        list:ClearAllChildren()
        local opts=options()
        local h=math.min(5,#opts)*30
        list.Size=UDim2.fromOffset(466,h)
        list.CanvasSize=UDim2.fromOffset(0,#opts*30)
        list.CanvasPosition=Vector2.zero
        for k,opt in ipairs(opts) do
            local o=opt
            local item=button(list,o[1],0,(k-1)*30,458,29,"20171F",ink,12)
            item.Activated:Connect(function() collapse() set(o[1]) changed(o[2]) end)
        end
        r.Size=UDim2.fromOffset(478,h+44)
        list.Visible=true
    end)
    return set,collapse
end
local world,enemy=workspace,nil
local function anchor()
    local c=player.Character
    return c and c:FindFirstChild("HumanoidRootPart"),c and c:FindFirstChildOfClass("Humanoid")
end
local function entries(root,names,tags)
    local list,seen={},{}
    local function add(v)
        if not seen[v] and v:IsDescendantOf(root) then
            seen[v]=true
            table.insert(list,v)
        end
    end
    for _,name in ipairs(names) do
        local folder=root:FindFirstChild(name)
        if folder then for _,v in ipairs(folder:GetChildren()) do add(v) end end
    end
    for _,tag in ipairs(tags) do for _,v in ipairs(Tags:GetTagged(tag)) do add(v) end end
    return list
end
local groups={
    mob={{"Enemies","Mobs","Dummies","Monsters","NPCEnemies"},{"Enemy","Mob","Monster"}},
    cash={{"Coins","Money","Cash","Yen"},{"Coin","Money","Cash","Yen"}},
    stars={{"Stars","Summons"},{"Star","Summon"}},
    gifts={{"Rewards","Chests"},{"Reward","Chest"}},
    events={{"Raids","Trials","Events"},{"Raid","Trial","RaidBeacon"}}
}
local function nearby(kind)
    local base=anchor()
    local result={}
    if not base or not world.Parent then return result end
    local g=groups[kind]
    for _,v in ipairs(entries(world,g[1],g[2])) do
        local p=v:IsA("BasePart") and v or v:FindFirstChild("HumanoidRootPart") or v:FindFirstChildWhichIsA("BasePart",true)
        local hum=v:FindFirstChildOfClass("Humanoid")
        local hp=v:GetAttribute("Health") or v:GetAttribute("HP")
        local valid=kind~="mob" or (v:IsA("Model") and not Players:GetPlayerFromCharacter(v) and
            ((hum and hum.Health>0) or (not hum and (type(hp)~="number" or hp>0))))
        if valid and p and p:IsA("BasePart") then
            local name=v.Name
            if hum and hum.DisplayName~="" then name=hum.DisplayName end
            table.insert(result,{name=name,pos=p.Position,d=(base.Position-p.Position).Magnitude,part=p})
        end
    end
    table.sort(result,function(a,b) return a.d<b.d end)
    return result
end
local function options(kind)
    local opts,known={},{}
    if kind=="mob" then table.insert(opts,{"Qualquer inimigo",nil}) end
    for _,v in ipairs(nearby(kind)) do
        if not known[v.name] then
            local item={v.name,v.name,total=0,d=v.d}
            known[v.name]=item
            table.insert(opts,item)
        end
        known[v.name].total=known[v.name].total+1
    end
    for name,item in pairs(known) do
        item[1]=string.format("%s   ×%d   ·   %.0f studs",name,item.total,item.d)
    end
    if #opts==0 then table.insert(opts,{"Nenhum local detectado",nil}) end
    return opts
end
local running,moving,alive=false,nil,true
local function halt()
    if moving and moving.Parent then moving:Move(Vector3.zero) end
    moving=nil
end
local nextScan,nextClick,inRange=0,0,false
local function run(value)
    nextScan=0 inRange=false
    running=value
    if not value then halt() end
    power.Text=value and "Desligar" or "Ligar"
    power.BackgroundColor3=rgb(value and "8D1428" or "B31E38")
    status.Text=value and "Procurando…" or "Desligado"
end
local function go(pos)
    local base,h=anchor()
    if not base or not h or not pos then status.Text="Destino indisponível" return end
    run(false)
    h:MoveTo(pos)
    moving=h
    status.Text="Caminhando até o destino"
end
power.Activated:Connect(function()
    if running then run(false)
    elseif not (cfg.farm or cfg.click or cfg.collect) then status.Text="Ative uma função de farm"
    else run(true) end
end)
section(1,"FARM AUTOMÁTICO")
check(1,"farm","Auto ataque","Usa a ferramenta ao entrar no alcance do alvo.")
check(1,"walk","Andar até os inimigos","Segue o alvo selecionado enquanto o farm estiver ligado.")
range(1,"radius","Distância de busca",10,500," studs")
check(1,"click","Auto clicker","Ativa a ferramenta equipada mesmo sem alvo.")
range(1,"delay","Intervalo entre cliques",3,100," × 0,01 s")
local setEnemy,collapseEnemy=choice(1,"Inimigo",function() return options("mob") end,function(v) enemy=v end)
setEnemy("Qualquer inimigo")
action(1,"Atualizar lista de inimigos",function()
    collapseEnemy()
    status.Text=#nearby("mob").." inimigos detectados"
    setEnemy(enemy or "Qualquer inimigo")
end)
section(1,"YEN")
check(1,"collect","Coletar dinheiro","Caminha até moedas que o personagem coleta por contato.")
range(1,"coins","Raio de coleta",5,100," studs")
local resetPlaces={}
local function places(i,title,kind,tip)
    section(i,title)
    local dest
    local set,collapse=choice(i,"Local",function() return options(kind) end,function(v) dest=v end)
    local function reset() collapse() dest=nil set("Selecionar") end
    reset()
    table.insert(resetPlaces,reset)
    action(i,"Andar até o local selecionado",function()
        for _,v in ipairs(nearby(kind)) do
            if v.name==dest then go(v.pos) return end
        end
        status.Text="Selecione um local disponível"
    end)
    note(i,tip)
end
places(2,"ESTRELAS","stars","Selecione uma estrela carregada e faça a invocação pelo menu do jogo.")
places(3,"BAÚS E RECOMPENSAS","gifts","O painel localiza baús e recompensas no mapa. Use o jogo para resgatar os prêmios.")
places(4,"RAIDS E DESAFIOS","events","A lista mostra os pontos de evento detectados. A entrada é feita pelo próprio jogo.")
section(5,"MUNDOS")
local function worlds()
    local list={{"Mapa atual",workspace}}
    for _,name in ipairs({"Worlds","Maps","Zones","Islands"}) do
        local folder=workspace:FindFirstChild(name)
        if folder then
            for _,v in ipairs(folder:GetChildren()) do
                if v:IsA("Model") or v:IsA("Folder") then table.insert(list,{v.Name,v}) end
            end
        end
    end
    return list
end
local saved
local setWorld,collapseWorld=choice(5,"Mundo",worlds,function(v)
    run(false)
    world=v enemy=nil
    collapseEnemy() setEnemy("Qualquer inimigo")
    for _,reset in ipairs(resetPlaces) do reset() end
    status.Text="Filtro de mundo atualizado"
end)
setWorld("Mapa atual")
action(5,"Atualizar mundos",function()
    collapseWorld()
    status.Text=(#worlds()-1).." mundos carregados"
end)
note(5,"O filtro limita a busca aos objetos do mundo escolhido. Para mudar de mapa, use o portal do jogo.")
section(5,"POSIÇÃO")
action(5,"Salvar minha posição",function()
    local p=anchor()
    if p then saved=p.Position status.Text="Posição salva nesta sessão" end
end)
action(5,"Andar até a posição salva",function() go(saved) end)
action(5,"Parar movimento e farm",function() run(false) end)
section(6,"PAINEL")
action(6,"Centralizar janela",fit)
action(6,"Minimizar   ·   Ctrl esquerdo",toggle)
action(6,"Desligar e fechar o Aurora",function() gui:Destroy() end)
section(6,"DIAGNÓSTICO")
local info=note(6,"Verifique os objetos detectados no mundo selecionado.")
action(6,"Verificar mapa e ferramenta",function()
    local char=player.Character
    local tool=char and char:FindFirstChildOfClass("Tool")
    info.Text=string.format("%d inimigos • %d moedas • %d estrelas • %d baús • %d eventos\nFerramenta: %s",
        #nearby("mob"),#nearby("cash"),#nearby("stars"),#nearby("gifts"),#nearby("events"),tool and tool.Name or "nenhuma")
end)
note(6,"Ctrl esquerdo oculta o painel sem interromper as ações. O botão × encerra o Aurora.")
gui.Destroying:Connect(function()
    alive=false running=false halt()
    for _,conn in ipairs(connections) do conn:Disconnect() end
end)
local function update()
    if not (cfg.click or cfg.farm or cfg.collect) then run(false) return end
    local p,h=anchor()
    if not p or not h or h.Health<=0 then status.Text="Aguardando personagem" return end
    local tool=player.Character:FindFirstChildOfClass("Tool")
    local t=os.clock()
    if t>=nextScan then
        nextScan=t+.3
        inRange=false
        local coin=cfg.collect and nearby("cash")[1]
        local target
        if cfg.farm then
            for _,v in ipairs(nearby("mob")) do
                if v.d<=cfg.radius and (not enemy or enemy==v.name) then target=v break end
            end
        end
        if coin and coin.d<=cfg.coins and coin.d>1 then
            h:MoveTo(coin.pos) moving=h status.Text="Coletando Yen"
        elseif target then
            inRange=target.d<=7
            if not inRange and cfg.walk then h:MoveTo(target.pos) moving=h else halt() end
            status.Text=string.format("%s  ·  %.0f studs",target.name,target.d)
        else
            halt()
            status.Text=cfg.farm and "Sem alvo no raio" or (cfg.click and "Clicker ligado" or "Aguardando moedas")
        end
        if not tool and (cfg.click or inRange) then status.Text="Nenhuma ferramenta equipada" end
    end
    if tool and t>=nextClick and (cfg.click or (cfg.farm and inRange)) then
        nextClick=t+(cfg.click and cfg.delay/100 or .25)
        tool:Activate()
    end
end
task.spawn(function()
    while alive and gui.Parent do
        if running then
            local ok,err=pcall(update)
            if not ok then run(false) status.Text="Erro na ação. Veja o console." warn(err) end
        end
        task.wait(running and 0 or .15)
    end
end)
