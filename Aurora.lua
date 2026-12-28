-- Painel local para Roblox. Pode ser usado como LocalScript em StarterPlayerScripts.
-- A entrada virtual é opcional. O painel informa quando só há controle manual.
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
label(panel,"v2.3 ·   Ctrl esquerdo",10,392,128,22,11,dim,false,true)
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
local learning
local function toggle()
    learning=nil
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
local cfg={attack=true,max=true,teleport=true,delay=12,radius=500,coins=55}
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
-- Busca complementar apenas ao abrir os menus ou pedir diagnóstico.
local function landmarks(kind,list)
    local words=kind=="stars" and {"star","summon","estrela","invoca","gacha"} or {"chest","reward","recompensa","baú","bau"}
    local seen={}
    for _,obj in ipairs(list) do seen[obj]=true end
    for _,v in ipairs(world:GetDescendants()) do
        local text,obj
        if v:IsA("ProximityPrompt") then
            text=v.ActionText.." "..v.ObjectText
            obj=v:FindFirstAncestorWhichIsA("BasePart") or v:FindFirstAncestorWhichIsA("Model")
        elseif v:IsA("TextLabel") or v:IsA("TextButton") then
            local sign=v:FindFirstAncestorWhichIsA("BillboardGui") or v:FindFirstAncestorWhichIsA("SurfaceGui")
            if sign then
                text=v.Text
                obj=sign.Adornee or sign:FindFirstAncestorWhichIsA("BasePart") or sign:FindFirstAncestorWhichIsA("Model")
                if obj and obj:IsA("Attachment") then obj=obj.Parent end
            end
        elseif v:IsA("Model") or v:IsA("BasePart") then
            text=v.Name:gsub("(%l)(%u)","%1 %2")
            obj=v
        end
        if text and obj and not seen[obj] and obj:IsDescendantOf(world) and
            (not player.Character or not obj:IsDescendantOf(player.Character)) then
            text=string.lower(text)
            for _,word in ipairs(words) do
                local match=text:find(word,1,true)
                if word=="star" then match=text:find("%f[%a]stars?%f[%A]") end
                if match then seen[obj]=true table.insert(list,obj) break end
            end
        end
    end
end
local sent=setmetatable({},{__mode="k"})
local cache,untilScan,scope={},0,nil
local pinned,diagnostic=nil,"Sem leitura"
local folders={enemies=true,enemys=true,mobs=true,dummies=true,monsters=true,npcenemies=true,bosses=true,enemy=true}
local excluded={pets=true,allies=true,units=true,fighters=true,companions=true}
local function plain(t)
    return (t:gsub("<.->",""):gsub("^%s+",""):gsub("%s+$",""))
end
local function caption(v)
    if v:IsA("TextLabel") or v:IsA("TextButton") then return plain(v.Text) end
    return ""
end
local function visible(obj)
    while obj and obj~=parent and obj~=workspace do
        if obj:IsA("GuiObject") and not obj.Visible then return false end
        if obj:IsA("LayerCollector") and not obj.Enabled then return false end
        obj=obj.Parent
    end
    return true
end
local function healthText(text)
    local s=text:upper():gsub("%s","")
    if s:find("%d") and (s:find("HP",1,true) or s:match("^%d[%d.,KMBT]*/%d")) then
        local left=s:match("([%d.,]+)[KMBT]*/") or s:match("^([%d.,]+)[KMBT]*HP")
        if left and not left:find("[1-9]") then return "dead" end
        return "hp"
    end
end
local function command(text)
    local s=plain(text):upper()
    if s=="RETREAT" or s=="RECUAR" or s=="RETIRAR" then return "back" end
    if s=="ATTACK" or s=="ATACAR" then return "attack" end
end
local function body(v)
    if not v or not v:IsDescendantOf(world) then return nil end
    local model,part
    local cur=v
    while cur and cur~=world do
        local key=cur.Name:lower()
        if excluded[key] then return nil end
        if cur:IsA("Model") then
            if Players:GetPlayerFromCharacter(cur) then return nil end
            if not model or cur:FindFirstChildOfClass("Humanoid") or cur:FindFirstChild("HumanoidRootPart") then model=cur end
        elseif cur:IsA("BasePart") and not part then part=cur end
        cur=cur.Parent
    end
    local obj=model or part
    if not obj then return nil end
    local root=model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart",true)) or part
    if root and root:IsA("BasePart") then return obj,root end
end
local heroNames={"Nomuh","High-End Nomuh","Twicey","Overhauly","Tomuro","All For Ono"}
local heroMap={}
local function norm(s)
    return s:lower():gsub("[^%w]","")
end
for _,name in ipairs(heroNames) do heroMap[norm(name)]=name end
local function hero(s)
    local key=norm(s)
    if key=="urarako" or key=="midnite" then return false end
    return heroMap[key]
end
local function byHP(text)
    local total=text:upper():gsub("%s",""):match("/([%d.,]+[KM])HP")
    if total then return ({["52.3K"]="Nomuh",["157K"]="High-End Nomuh",["314K"]="Twicey",
        ["523K"]="Overhauly",["2.6M"]="Tomuro",["15.7M"]="All For Ono"})[(total:gsub(",","."))] end
end
local function rebuild()
    cache={} scope=world
    local index,signs={},{}
    local function add(v,source)
        local obj,p=body(v)
        if not obj then return end
        if not index[obj] then
            local item={obj=obj,part=p,source=source,labels={}}
            index[obj]=item table.insert(cache,item)
        end
        return index[obj]
    end
    if pinned then add(pinned,"manual") end
    for _,tag in ipairs(groups.mob[2]) do
        for _,v in ipairs(Tags:GetTagged(tag)) do add(v,"tag") end
    end
    local function examine(v)
        if v:IsA("BillboardGui") or v:IsA("SurfaceGui") then
            local obj=v.Adornee or v.Parent
            local labels={}
            local hp=false
            for _,l in ipairs(v:GetDescendants()) do
                local s=caption(l)
                if l:IsA("TextLabel") or l:IsA("TextButton") then table.insert(labels,l) end
                if healthText(s) then hp=true end
            end
            local model=body(obj)
            if model then
                signs[model]=signs[model] or {}
                for _,l in ipairs(labels) do table.insert(signs[model],l) end
                if hp then add(obj,"placa HP") end
            end
        elseif v:IsA("Model") or v:IsA("BasePart") then
            if v.Parent and folders[v.Parent.Name:lower()] then add(v,"pasta")
            elseif hero(v.Name) then add(v,"nome")
            elseif v:IsA("Model") and (v:GetAttribute("IsEnemy")==true or v:GetAttribute("EnemyId")~=nil
                or v:GetAttribute("HP")~=nil or v:GetAttribute("Health")~=nil) then add(v,"atributo") end
        end
    end
    for _,v in ipairs(world:GetDescendants()) do examine(v) end
    for _,v in ipairs(parent:GetDescendants()) do
        if v:IsA("BillboardGui") or v:IsA("SurfaceGui") then examine(v) end
    end
    for _,item in ipairs(cache) do
        item.labels=signs[item.obj] or {}
        local hum=item.obj:FindFirstChildOfClass("Humanoid")
        item.name=item.obj.Name
        if hum and hum.DisplayName~="" then item.name=hum.DisplayName end
        local blocked=hero(item.name)==false or hero(item.obj.Name)==false
        local found=hero(item.name) or hero(item.obj.Name)
        local estimated
        for _,l in ipairs(item.labels) do
            local s=caption(l)
            if hero(s)==false then blocked=true end
            found=found or hero(s)
            estimated=estimated or byHP(s)
            if #s>0 and #s<48 and not healthText(s) and not command(s) and
                (l.Name:lower():find("name",1,true) or s:lower()=="tomuro" or s:lower()=="overhauly") then item.name=s end
        end
        item.name=found or estimated or item.name
        item.blocked=blocked
    end
    untilScan=os.clock()+2.5
end
local function mobs(base)
    if scope~=world or os.clock()>=untilScan then rebuild() end
    local out={}
    for _,item in ipairs(cache) do
        local obj=item.obj
        local hum=obj:FindFirstChildOfClass("Humanoid")
        local hp=tonumber(obj:GetAttribute("Health") or obj:GetAttribute("HP"))
        local live=not item.blocked and item.part:IsDescendantOf(world) and (not hp or hp>0) and (not hum or hum.Health>0)
        item.order=nil item.button=nil
        for _,l in ipairs(item.labels) do
            if l.Parent and visible(l) then
                local text=caption(l)
                local cmd=command(text)
                if healthText(text)=="dead" then live=false end
                if cmd=="back" or (cmd=="attack" and not item.order) then
                    item.order=cmd
                    item.button=l:IsA("GuiButton") and l or l:FindFirstAncestorWhichIsA("GuiButton")
                end
            end
        end
        if live then
            item.pos=item.part.Position
            item.d=(item.pos-base.Position).Magnitude
            table.insert(out,item)
        else sent[obj]=nil end
    end
    table.sort(out,function(a,b) return a.d<b.d end)
    diagnostic=string.format("%d ativos / %d candidatos · %s",#out,#cache,world.Name)
    return out
end
local function nearby(kind)
    local base=anchor()
    local result={}
    if not base or not world.Parent then return result end
    if kind=="mob" then return mobs(base) end
    local g=groups[kind]
    local list=entries(world,g[1],g[2])
    if kind=="stars" or kind=="gifts" then landmarks(kind,list) end
    for _,v in ipairs(list) do
        local p=v:IsA("BasePart") and v or v:FindFirstChild("HumanoidRootPart") or v:FindFirstChildWhichIsA("BasePart",true)
        local hum=v:FindFirstChildOfClass("Humanoid")
        local hp=v:GetAttribute("Health") or v:GetAttribute("HP")
        local valid=kind~="mob" or (v:IsA("Model") and not Players:GetPlayerFromCharacter(v) and
            ((hum and hum.Health>0) or (not hum and (type(hp)~="number" or hp>0))))
        if valid and p and p:IsA("BasePart") then
            local name=v.Name
            if hum and hum.DisplayName~="" then name=hum.DisplayName end
            local duplicate=false
            if kind=="stars" then
                for _,prev in ipairs(result) do
                    if (prev.pos-p.Position).Magnitude<=8 then duplicate=true break end
                end
            end
            if not duplicate then table.insert(result,{name=name,pos=p.Position,d=(base.Position-p.Position).Magnitude,part=p,obj=v}) end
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
    if kind=="mob" then
        for _,name in ipairs(heroNames) do
            if not known[name] then table.insert(opts,{name.." · aguardando",name}) end
        end
    end
    if #opts==0 then table.insert(opts,{"Nenhum local detectado",nil}) end
    return opts
end
local running,moving,alive=false,nil,true
local function halt()
    if moving and moving.Parent then moving:Move(Vector3.zero) end
    moving=nil
end
local nextScan,nextClick=0,0
local trip,allowBonus,feedback
local cycle,starPoint,starInfo,starBlocked,starPoll=nil,nil,nil,false,0
local locked,lastJump,pending
local visited=setmetatable({},{__mode='k'})
local mark=new("Highlight",gui,{Name="Alvo",Enabled=false,FillTransparency=.9,OutlineColor=rgb("FFCB45"),FillColor=rgb(red)})
local function clearTarget()
    locked=nil lastJump=nil mark.Enabled=false mark.Adornee=nil
end
local function run(value)
    cycle=nil starBlocked=false starPoll=0
    trip=nil allowBonus=false nextScan=0 pending=nil clearTarget() table.clear(visited)
    running=value
    if not value then halt() end
    power.Text=value and "Desligar" or "Ligar"
    power.BackgroundColor3=rgb(value and "8D1428" or "B31E38")
    status.Text=value and "Procurando…" or "Desligado"
end
local function fail(msg)
    run(false)
    status.Text=msg
end
local function travel(pos,obj,distance)
    local base,h=anchor()
    if not pos or not base or not h or h.Health<=0 or h.SeatPart then
        fail("Destino ou personagem indisponível") return false
    end
    if not cfg.teleport then
        h:MoveTo(pos) moving=h status.Text="Indo a pé" return true
    end
    halt()
    local char=player.Character
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances=obj and {char,obj} or {char}
    params.RespectCanCollide=true
    local delta=Vector3.new(base.Position.X-pos.X,0,base.Position.Z-pos.Z)
    local dir=delta.Magnitude>.1 and delta.Unit or Vector3.new(0,0,1)
    local side=Vector3.new(-dir.Z,0,dir.X)
    local landing
    local height=h.RigType==Enum.HumanoidRigType.R6 and 3 or h.HipHeight+base.Size.Y/2
    for _,axis in ipairs({dir,side,-side,-dir}) do
        local test=pos+axis*distance
        local floor=workspace:Raycast(test+Vector3.new(0,5,0),Vector3.new(0,-27,0),params)
        if floor and floor.Normal.Y>.65 and floor.Material~=Enum.Material.Water then
            local center=floor.Position+Vector3.new(0,height+.2,0)
            local free=not workspace:Raycast(floor.Position+Vector3.new(0,.15,0),Vector3.new(0,height+2,0),params)
            if free then
                for _,offset in ipairs({dir,side,-dir,-side}) do
                    if workspace:Raycast(center,offset*1.4,params) then free=false break end
                end
            end
            if free then landing=center break end
        end
    end
    if not landing then fail("Sem piso livre. Tente ir a pé.") return false end
    local face=Vector3.new(pos.X,landing.Y,pos.Z)
    local cf=distance>0 and CFrame.lookAt(landing,face) or CFrame.new(landing)*base.CFrame.Rotation
    char:PivotTo(cf*base.CFrame:ToObjectSpace(char:GetPivot()))
    base.AssemblyLinearVelocity=Vector3.zero
    base.AssemblyAngularVelocity=Vector3.zero
    pending={base=base,pos=landing,check=os.clock()+.85}
    lastJump=obj
    status.Text="Verificando destino…"
    return true
end
local function go(pos,obj)
    run(false)
    travel(pos,obj,obj and 5 or 0)
end

local input,attempted
local function pointer()
    if not attempted then
        attempted=true
        local ok,res=pcall(function() return UIS:CreateVirtualInput() end)
        if ok then input=res end
    end
    return input
end
local function send(pos)
    if game:GetService("GuiService").MenuIsOpen then return false,"Feche o menu do Roblox" end
    if UIS:GetFocusedTextBox() or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then return false,"Entrada ocupada" end
    local device=pointer()
    if not device then return false,"Clique manual · entrada indisponível" end
    local ok=pcall(function()
        device:SendMousePosition(pos)
        device:SendMouseButton(pos,Enum.UserInputType.MouseButton1,true,0)
        device:SendMouseButton(pos,Enum.UserInputType.MouseButton1,false,0)
    end)
    if not ok then input=nil return false,"Clique manual · entrada recusada" end
    return true,"Clique enviado · aguarde RETREAT"
end
local function clickButton(b)
    if not b or not b.Parent or not visible(b) or not b.Active or not b.Interactable then return false,"Botão indisponível" end
    local pos=b.AbsolutePosition+b.AbsoluteSize/2
    local hits=parent:GetGuiObjectsAtPosition(pos.X,pos.Y)
    if not hits[1] or not (hits[1]==b or hits[1]:IsDescendantOf(b)) then return false,"Desobstrua o botão" end
    return send(pos)
end
local hovered,hoverTime
local function hover(v)
    local cam=workspace.CurrentCamera
    if not cam then return end
    local side=cam.CFrame.RightVector*1.2
    for _,spot in ipairs({v.pos,v.pos+Vector3.new(0,1.8,0),v.pos+Vector3.new(0,3,0),v.pos+side,v.pos-side}) do
        local p,onScreen=cam:WorldToScreenPoint(spot)
        if onScreen then
            local ray=cam:ScreenPointToRay(p.X,p.Y)
            local hit=workspace:Raycast(ray.Origin,ray.Direction*10000)
            if hit and (hit.Instance==v.obj or hit.Instance:IsDescendantOf(v.obj)) then
                local free=true
                for _,g in ipairs(parent:GetGuiObjectsAtPosition(p.X,p.Y)) do
                    if g.Active or g:IsA("GuiButton") or g:IsDescendantOf(gui) then free=false break end
                end
                if free then return Vector2.new(p.X,p.Y) end
            end
        end
    end
end
local function attack(v)
    if v.order=="back" then sent[v.obj]=true return "RETREAT · sem novo clique" end
    if sent[v.obj] then return "Ordem já enviada · confira o alvo" end
    if v.order~="attack" then
        local pos=hover(v)
        if not pos then return "Mostre o alvo na tela · Ctrl" end
        local dev=pointer()
        if not dev then return "Entrada indisponível · clique manual" end
        if hovered~=v.obj or os.clock()-hoverTime>2 then
            hovered=v.obj hoverTime=os.clock()
            if not pcall(function() dev:SendMousePosition(pos) end) then input=nil return "Cursor indisponível" end
            return "Aguardando ATTACK"
        end
        if (UIS:GetMouseLocation()-game:GetService("GuiService"):GetGuiInset()-pos).Magnitude>12 then return "Aponte para o alvo" end
        local found
        for _,l in ipairs(parent:GetDescendants()) do
            if (l:IsA("TextLabel") or l:IsA("TextButton")) and not l:IsDescendantOf(gui) and visible(l) then
                local cmd=command(caption(l))
                if cmd=="back" then sent[v.obj]=true return "RETREAT · sem novo clique" end
                if cmd=="attack" and not l:FindFirstAncestorWhichIsA("BillboardGui") then
                    local center=l.AbsolutePosition+l.AbsoluteSize/2
                    if (center-pos).Magnitude<160 then found=true end
                end
            end
        end
        if not found then return "Aguardando ATTACK · clique manual" end
    end
    local ok,msg
    if v.button then ok,msg=clickButton(v.button)
    else
        local pos=hover(v)
        if not pos then return "Desobstrua o alvo · Ctrl" end
        ok,msg=send(pos)
    end
    if ok then sent[v.obj]=true end
    return msg
end
local bonusScan=0
local function bonusLabel(l)
    local s=caption(l):lower()
    return s:find("dano bônus",1,true) or s:find("dano bonus",1,true) or s:find("bonus damage",1,true)
end
local bonusButton,bonusIcon
local function bind(b)
    bonusButton=b
    bonusIcon=b:IsA("ImageButton") and b.Image or b.Text
end
local function bonusClick(t)
    if bonusButton and (not bonusButton.Parent or not visible(bonusButton) or
        (bonusButton:IsA("ImageButton") and bonusButton.Image or bonusButton.Text)~=bonusIcon) then bonusButton=nil end
    if not bonusButton and t>=bonusScan then
        bonusScan=t+2
        for _,l in ipairs(parent:GetDescendants()) do
            if not l:IsDescendantOf(gui) and bonusLabel(l) and visible(l) then
                local b=l:IsA("GuiButton") and l or l:FindFirstAncestorWhichIsA("GuiButton")
                if b then bind(b) break end
            end
        end
    end
    if not bonusButton then return "Marque o botão de bônus" end
    local ok,msg=clickButton(bonusButton)
    return ok and "Clique de bônus enviado" or msg
end
local function findTarget()
    local first
    for _,v in ipairs(nearby("mob")) do
        if (not enemy or enemy==v.name) and v.d<=cfg.radius then
            if v.obj==locked then return v end
            first=first or v
        end
    end
    return first
end
power.Activated:Connect(function()
    if running or trip then run(false)
    elseif not (cfg.farm or cfg.click or cfg.collect) then status.Text="Ative uma função de farm"
    else run(true) end
end)
section(1,"FARM AUTOMÁTICO")
check(1,"farm","Seguir alvo","Seleciona o próximo inimigo vivo pelo nome e pela distância.")
check(1,"attack","Enviar aliados","Com Seguir alvo ligado, tenta um clique ao detectar ATTACK.")
check(1,"teleport","Teleporte","Ligado: teleporte local. Desligado: andar até o destino.")
range(1,"radius","Distância de busca",10,2000," studs")
local setEnemy,collapseEnemy=choice(1,"Inimigo",function() return options("mob") end,function(v) enemy=v clearTarget() end)
setEnemy("Qualquer inimigo")
action(1,"Ir até o inimigo selecionado",function()
    local v=findTarget()
    if not v then status.Text="Sem alvo no raio de busca" return end
    go(v.pos,v.obj)
end)
action(1,"Reverificar ATTACK do alvo atual",function()
    if locked then sent[locked]=nil untilScan=0 status.Text="Aguardando ATTACK" end
end)
action(1,"Atualizar lista de inimigos",function()
    collapseEnemy() untilScan=0
    status.Text=#nearby("mob").." inimigos detectados"
    setEnemy(enemy or "Qualquer inimigo")
end)
local function learn(kind)
    run(false)
    learning=kind panel.Visible=false
    task.delay(10,function()
        if alive and learning==kind then learning=nil panel.Visible=true status.Text="Marcação expirada" end
    end)
end
action(1,"Marcar inimigo · aponte e clique com o botão direito",function() learn("mob") end)
action(1,"Limpar marcação manual",function()
    run(false) pinned=nil enemy=nil untilScan=0 setEnemy("Qualquer inimigo")
end)
note(1,"O painel se oculta por 10 s na marcação. Use o botão direito para indicar o alvo sem dar ordem de ataque.")
section(1,"DANO BÔNUS")
check(1,"click","Auto click · dano bônus","Usa apenas o botão identificado. Não precisa de Tool.")
action(1,"Marcar botão amarelo · clique direito no botão",function() learn("bonus") end)
check(1,"max","Velocidade máxima","Uma tentativa por quadro. Desligue para usar o intervalo.")
range(1,"delay","Intervalo manual",1,100," × 0,01 s")
feedback=note(1,"Sem botão marcado. A identificação automática requer uma dica de bônus dentro do botão.")
listen(UIS.InputBegan,function(key)
    if not learning or key.UserInputType~=Enum.UserInputType.MouseButton2 then return end
    local kind=learning learning=nil
    local mouse=player:GetMouse()
    if kind=="mob" then
        local obj=body(mouse.Target)
        if obj then
            pinned=obj untilScan=0
            for _,item in ipairs(nearby("mob")) do
                if item.obj==obj then
                    enemy=item.name setEnemy(enemy) status.Text="Marcado · "..enemy break
                end
            end
        else status.Text="Aponte para um inimigo do mapa" end
    else
        local b
        local pos=UIS:GetMouseLocation()-game:GetService("GuiService"):GetGuiInset()
        local size=workspace.CurrentCamera.ViewportSize
        if pos.Y>size.Y*.6 and math.abs(pos.X-size.X/2)<size.X*.18 then
            for _,hit in ipairs(parent:GetGuiObjectsAtPosition(pos.X,pos.Y)) do
                b=hit:IsA("GuiButton") and hit or hit:FindFirstAncestorWhichIsA("GuiButton")
                if b then break end
            end
        end
        if b and not b:IsDescendantOf(gui) and b:IsA("ImageButton") then
            bind(b) status.Text="Bônus marcado" feedback.Text="Botão marcado · "..b.Name
        else status.Text="Use o botão amarelo inferior" end
    end
    panel.Visible=true
end)

section(1,"YEN")
check(1,"collect","Coletar dinheiro","Tenta alcançar moedas detectadas. Coleta ainda não confirmada.")
range(1,"coins","Raio de coleta",5,100," studs")
local resetPlaces={}
local function places(i,title,kind,tip)
    section(i,title)
    local dest,point
    local set,collapse=choice(i,"Local",function() return options(kind) end,function(v) dest=v end)
    local function reset() collapse() dest=nil set("Selecionar") end
    reset()
    table.insert(resetPlaces,reset)
    action(i,"Ir até o local selecionado",function()
        for _,v in ipairs(nearby(kind)) do
            if v.name==dest then go(v.pos,v.obj) return end
        end
        status.Text="Selecione um local disponível"
    end)
    action(i,"Salvar este ponto na sessão",function()
        local p=anchor()
        if p then point=p.Position status.Text="Ponto salvo nesta aba" end
    end)
    action(i,"Ir ao ponto salvo nesta aba",function()
        if point then go(point) else status.Text="Salve um ponto primeiro" end
    end)
    if i==2 then
        check(2,"star","Ciclo Hero Star · ¥20K por giro","Com farm ligado, gasta Yen até sobrar menos de ¥20K.")
        action(2,"Salvar minha posição como Hero Star",function()
            local p=anchor()
            if p then starPoint=p.Position starBlocked=false starInfo.Text="Hero Star salva nesta sessão." end
        end)
        action(2,"Reverificar saldo e menu",function()
            starBlocked=false starPoll=0 starInfo.Text="Aguardando farm perto do alvo"
        end)
        starInfo=note(2,"Padrão desligado. Requer saldo exato e confirmação do menu Hero Star. Usa E x1, sem Q AUTO.")
        section(2,"VISITA MANUAL")
        cfg.waitStar=10
        range(2,"waitStar","Tempo na estrela",5,60," s")
        action(2,"Visitar estrela e voltar ao ponto de partida",function()
            local p=anchor()
            if not cfg.teleport or not p then status.Text="Ligue o teleporte em Farm" return end
            for _,v in ipairs(nearby(kind)) do
                if v.name==dest then
                    local origin=p.Position
                    go(v.pos,v.obj)
                    if pending then trip={origin=origin} power.Text="Cancelar" end
                    return
                end
            end
            status.Text="Escolha uma estrela"
        end)
        action(2,"Cancelar retorno",function() run(false) end)
    end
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
action(5,"Ir até a posição salva",function() go(saved) end)
action(5,"Parar movimento e farm",function() run(false) end)
section(6,"PAINEL")
action(6,"Centralizar janela",fit)
action(6,"Minimizar   ·   Ctrl esquerdo",toggle)
action(6,"Desligar e fechar o Aurora",function() gui:Destroy() end)
section(6,"DIAGNÓSTICO")
local info=note(6,"Verifique os objetos detectados no mundo selecionado.")
local detail=note(6,"A leitura mostra a origem dos alvos e a disponibilidade de cliques.")
action(6,"Verificar mapa e controles",function()
    untilScan=0
    local list=nearby("mob")
    detail.Text=diagnostic.." · "..(pointer() and "Entrada disponível" or "Entrada manual").."\n"..(list[1] and list[1].name.." · "..list[1].source or "Marque o alvo em Farm")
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
-- Hero City: nunca usa Q AUTO. Uma tecla E por débito comprovado.
local price=20000
local function amount(s)
    local n,k=plain(s):upper():gsub("%s",""):gsub("^¥",""):match("^([%d.,]+)([KMB]?)$")
    if not n then return nil end
    if k=="" then
        if n:match("^%d+$") then return tonumber(n) end
        if n:match("^%d%d?%d?[.,]%d%d%d$") then return tonumber((n:gsub("[.,]",""))) end
        return nil
    end
    return tonumber((n:gsub(",","."))) and math.floor(tonumber((n:gsub(",",".")))*({K=1000,M=1000000,B=1000000000})[k]+.5)
end
local function wallet()
    local stats=player:FindFirstChild("leaderstats")
    for _,folder in ipairs({stats or player,player}) do
        for _,key in ipairs({"Yen","YEN","yen","¥"}) do
            local val=folder:FindFirstChild(key)
            if val and (val:IsA("NumberValue") or val:IsA("IntValue")) then return val.Value,"Yen" end
            if val and val:IsA("StringValue") and not val.Value:upper():find("[KMB]") then
                local n=amount(val.Value)
                if n then return n,"Yen" end
            end
        end
    end
    local n=player:GetAttribute("Yen")
    if type(n)=="number" then return n,"Yen" end
    local exact
    for _,l in ipairs(parent:GetDescendants()) do
        if (l:IsA("TextLabel") or l:IsA("TextButton")) and not l:IsDescendantOf(gui) and visible(l) then
            local key=norm(l.Name)
            local context=norm(l.Parent.Name)
            if key=="yenbalance" or key=="yencount" or key=="yenamount" or
                (context=="yen" and (key=="amount" or key=="balance" or key=="value")) then
                local text=caption(l)
                local value=not text:upper():find("[KMB]") and amount(text)
                if value then
                    if exact and exact~=value then return nil,"Saldos divergentes" end
                    exact=value
                end
            end
        end
    end
    if exact then return exact,"HUD" end
    return nil,"Saldo exato indisponível"
end
local function isStarMenu(texts)
    local title,one,cost,key,auto=false,false,false,false,false
    for _,s in ipairs(texts) do
        local word=norm(s)
        if word=="herostar" or word=="estreladeheroi" or word=="estreladoheri" or word=="estreladoheroi" or word=="estreladeheri" then title=true end
        if word=="x1" or word=="ex1" or word=="1x" then one=true end
        if word=="e" or word=="ex1" then key=true end
        if word=="auto" or word=="qauto" then auto=true end
        if s:find("¥",1,true) and amount(s)==price then cost=true end
    end
    return title and one and cost and key and auto
end
local function menuOK()
    if UIS:GetFocusedTextBox() or UIS:IsKeyDown(Enum.KeyCode.E) or game:GetService("GuiService").MenuIsOpen then return false end
    local screens={}
    for _,l in ipairs(parent:GetDescendants()) do
        if (l:IsA("TextLabel") or l:IsA("TextButton")) and not l:IsDescendantOf(gui) and visible(l) then
            local root=l:FindFirstAncestorWhichIsA("ScreenGui")
            if root then
                local s=caption(l)
                if #s>0 then
                    screens[root]=screens[root] or {}
                    table.insert(screens[root],s)
                end
            end
        end
    end
    for _,texts in pairs(screens) do if isStarMenu(texts) then return true end end
    return false
end
local function starDestination()
    if starPoint then return starPoint,nil end
    for _,v in ipairs(nearby("stars")) do
        local obj=v.obj
        for _=1,4 do
            if not obj or obj==world then break end
            if norm(obj.Name)=="herostar" then return v.pos,v.obj end
            obj=obj.Parent
        end
    end
end
section(2,"TESTE SEM GASTAR YEN")
action(2,"Conferir saldo, menu e entrada",function()
    if running or trip then status.Text="Desligue o farm para o teste" return end
    local yen,why=wallet()
    local saldo=yen and ("¥"..yen) or why
    local menu=menuOK() and "Menu e preço reconhecidos" or "Menu ou preço não reconhecido"
    starInfo.Text=saldo.." · "..menu.." · "..(pointer() and "entrada disponível" or "entrada manual")
    status.Text="Teste concluído · veja Ciclo Hero Star"
end)
local function leaveStar(reason,block)
    local home=cycle.home
    cycle=nil starBlocked=block
    starInfo.Text=reason
    lastJump=nil nextScan=0 allowBonus=false
    if not cfg.teleport then fail("Retorno cancelado · teleporte desligado") return end
    travel(home,nil,0)
end
local function starStep(t,p)
    if not cycle then
        if not cfg.star or not cfg.farm or starBlocked or t<starPoll then return false end
        starPoll=t+1
        if not cfg.teleport then starInfo.Text="Ative o teleporte para o ciclo." return false end
        local yen,msg=wallet()
        if not yen then starInfo.Text=msg.." · farm mantido" return false end
        starInfo.Text="Saldo ¥"..yen.." · giro ¥20000"
        if yen<price then return false end
        local target=findTarget()
        if not target or target.d>10 then return false end
        if not pointer() then starInfo.Text="Sem entrada virtual · farm mantido" return false end
        local pos,obj=starDestination()
        if not pos then starInfo.Text="Salve o ponto da Hero Star perto da estrela." starBlocked=true return false end
        local home=p.Position
        if travel(pos,obj,obj and 4 or 0) then
            cycle={home=home,ready=t+1.4,expires=t+13,again=0}
            allowBonus=false
            clearTarget()
        end
        return true
    end
    if not cfg.star or not cfg.farm or not cfg.teleport then leaveStar("Ciclo desligado",false) return true end
    if t<cycle.again then return true end
    cycle.again=t+.25
    local yen=wallet()
    if not yen then leaveStar("Saldo indisponível · ciclo pausado",true) return true end
    if cycle.before then
        if yen==cycle.before-price then
            cycle.before=nil
            cycle.ready=t+4.5 cycle.expires=t+18
            starInfo.Text="Débito de ¥20000 confirmado · saldo ¥"..yen
        elseif yen~=cycle.before or t>cycle.expires then
            leaveStar("Débito não confirmado · ciclo pausado",true) return true
        else status.Text="Conferindo débito de Yen" return true end
    end
    if t<cycle.ready then status.Text="Hero Star · aguardando" return true end
    if yen<price then leaveStar("Saldo abaixo de ¥20000 · voltando",false) return true end
    if t>cycle.expires then leaveStar("Menu ou preço não confirmado · ciclo pausado",true) return true end
    if not menuOK() then status.Text="Verificando Hero Star · E x1" return true end
    local dev=pointer()
    if not dev then leaveStar("Entrada indisponível",true) return true end
    cycle.before=yen cycle.expires=t+10
    local ok=pcall(function()
        dev:SendKey(true,Enum.KeyCode.E,false)
        dev:SendKey(false,Enum.KeyCode.E,false)
    end)
    if not ok then leaveStar("Tecla E indisponível",true) end
    return true
end
local function update()
    local t=os.clock()
    if pending then
        if t<pending.check then return end
        local jump=pending
        pending=nil
        if not jump.base.Parent or (jump.base.Position-jump.pos).Magnitude>10 then
            fail("Posição mudou. Tente ir a pé.") return
        end
        status.Text="Chegou ao destino"
    end
    if trip then
        trip.finish=trip.finish or t+cfg.waitStar
        if t>=trip.finish then go(trip.origin) else status.Text="Volta em "..math.ceil(trip.finish-t).." s · giro manual" end
        return
    end
    if not running then return end
    if not (cfg.click or cfg.farm or cfg.collect) then run(false) return end
    local p,h=anchor()
    if not p or not h or h.Health<=0 then fail("Personagem indisponível") return end
    
    if starStep(t,p) then return end
    if t>=nextScan then
        nextScan=t+.35
        local target=cfg.farm and findTarget()
        allowBonus=not cfg.farm
        if (not target and locked) or (target and target.obj~=locked) then
            lastJump=nil
            locked=target and target.obj or nil
            mark.Adornee=locked mark.Enabled=locked~=nil
        end
        local coin
        if cfg.collect then
            for _,item in ipairs(nearby("cash")) do
                if not visited[item.obj] and item.d>3 then coin=item break end
            end
        end
        if coin and coin.d<=cfg.coins and coin.d>3 and coin.obj~=lastJump then
            if travel(coin.pos,coin.obj,0) and cfg.teleport then visited[coin.obj]=true end
        elseif target then
            if target.d>8 and (not cfg.teleport or target.obj~=lastJump) then
                travel(target.pos,target.obj,5)
            else
                halt()
                local order=cfg.attack and attack(target) or (target.order=="back" and "RETREAT" or "Ataque manual")
                if target.order=="back" then sent[target.obj]=true end
                allowBonus=not cfg.attack or sent[target.obj]==true
                status.Text=target.name.." · "..order
            end
        else
            halt()
            status.Text=cfg.farm and "Sem alvo · "..diagnostic or (cfg.collect and "Aguardando moedas" or "Clicker ligado")
        end
    end
    if running and not pending and cfg.click and allowBonus and t>=nextClick then
        nextClick=t+(cfg.max and 0 or cfg.delay/100)
        local message=bonusClick(t)
        if feedback.Text~=message then feedback.Text=message end
        if not cfg.farm then status.Text=message end
    end
end
task.spawn(function()
    while alive and gui.Parent do
        if running or pending or trip then
            local ok,err=pcall(update)
            if not ok then run(false) status.Text="Erro na ação. Veja o console." warn(err) end
        end
        task.wait(running and 0 or .15)
    end
end)
