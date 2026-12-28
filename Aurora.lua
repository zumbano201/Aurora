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
local panel=rect("Frame",gui,0,0,400,484,"12141F",18)
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
new("UIStroke",panel,{Color=rgb("383950"),Thickness=1.4})
local scale=new("UIScale",panel,{Scale=1})
local function resize()
    local s=gui.AbsoluteSize
    scale.Scale=math.max(.1,math.min(1,(s.X-20)/400,(s.Y-20)/484))
end
resize()
listen(gui:GetPropertyChangedSignal("AbsoluteSize"),resize)
local mint="66E9C1"
local white="F4F4FE"
local muted="A3A9C5"
local badge=rect("Frame",panel,20,19,42,42,"FFFFFF",13)
new("UIGradient",badge,{Color=ColorSequence.new(rgb("AA93FF"),rgb("6244E5")),Rotation=50})
label(badge,"A",0,0,42,42,25,white,true,true)
label(panel,"Aurora",74,16,190,28,22,white,true)
label(panel,"ANIME LEGENDS",75,43,200,16,11,"BBAAFF",true)
local hide=button(panel,"–",302,23,34,34,"242739",white,20)
local close=button(panel,"×",346,23,34,34,"332536","FF9EAD",21)
label(panel,"MUNDO",20,78,210,16,11,muted,true)
local refresh=button(panel,"Atualizar",293,72,87,25,"232638","C6BBFF",12)
local left=button(panel,"‹",20,104,40,40,"292B40",white,23)
local right=button(panel,"›",340,104,40,40,"292B40",white,23)
local worldText=label(panel,"Mundo atual",66,104,268,40,15,white,true,true)
local rows={
    {"Auto ataque","Aproximar e usar a ferramenta","B39CFF","322B50","01"},
    {"Coletar dinheiro","Caminhar até os itens próximos",mint,"173D39","02"},
    {"Auto clicker","Usar a ferramenta equipada","FFCA80","433224","03"}
}
local on={false,false,false}
local switches={}
local running=false
local function paint(i)
    local s=switches[i]
    s[1].BackgroundColor3=rgb(on[i] and mint or "40445B")
    s[2].Position=UDim2.fromOffset(on[i] and 24 or 4,4)
    s[2].BackgroundColor3=rgb(on[i] and "14332F" or "E1E4F3")
end
for i,row in ipairs(rows) do
    local n=i
    local card=rect("TextButton",panel,20,158+(i-1)*63,360,56,"1D2030",12)
    local icon=rect("Frame",card,11,11,34,34,row[4],10)
    label(icon,row[5],0,0,34,34,13,row[3],true,true)
    label(card,row[1],56,7,224,21,15,white,true)
    label(card,row[2],56,28,245,20,12,muted,false)
    local track=rect("Frame",card,300,15,46,26,"40445B",13)
    local knob=rect("Frame",track,4,4,18,18,white,9)
    switches[i]={track,knob}
    card.Activated:Connect(function() on[n]=not on[n] paint(n) end)
end
label(panel,"Velocidade",21,349,150,32,14,white,true)
local minus=button(panel,"–",199,349,34,32,"292B40",white,18)
local plus=button(panel,"+",346,349,34,32,"292B40",white,18)
local rate=label(panel,"12 / s",233,349,113,32,14,"C8BBFF",true,true)
local cps=12
local function speed(d)
    cps=math.clamp(cps+d,1,30)
    rate.Text=cps.." / s"
end
minus.Activated:Connect(function() speed(-1) end)
plus.Activated:Connect(function() speed(1) end)
local power=button(panel,"Ligar",20,395,360,44,"8665F3",white,16)
local status=label(panel,"Desligado",21,445,245,30,12,mint,true)
label(panel,"Ctrl esquerdo",267,445,112,30,12,muted,false,true)
local function toggle() panel.Visible=not panel.Visible end
hide.Activated:Connect(toggle)
close.Activated:Connect(function() gui:Destroy() end)
listen(UIS.InputBegan,function(input)
    if input.KeyCode==Enum.KeyCode.LeftControl and not UIS:GetFocusedTextBox() then toggle() end
end)

local worlds,index={},1
local function current()
    return worlds[index] or workspace
end
local function showWorld()
    worldText.Text=current()==workspace and "Mundo atual" or current().Name
end
local function scan()
    local last=current()
    worlds={}
    for _,name in ipairs({"Worlds","Maps","Zones","Islands"}) do
        local folder=workspace:FindFirstChild(name)
        if folder then
            for _,child in ipairs(folder:GetChildren()) do
                if child:IsA("Folder") or child:IsA("Model") then table.insert(worlds,child) end
            end
            if #worlds>0 then break end
        end
    end
    table.sort(worlds,function(a,b) return a.Name<b.Name end)
    index=table.find(worlds,last) or 1
    showWorld()
end
local function cycle(delta)
    if #worlds>0 then index=(index-1+delta)%#worlds+1 showWorld()
    else status.Text="Só o mundo atual foi detectado" end
end
left.Activated:Connect(function() cycle(-1) end)
right.Activated:Connect(function() cycle(1) end)
refresh.Activated:Connect(scan)
scan()
local moving=nil
local function stopWalk()
    if moving and moving.Parent then moving:Move(Vector3.zero) end
    moving=nil
end
local function setRunning(value)
    running=value
    power.Text=value and "Desligar" or "Ligar"
    power.BackgroundColor3=rgb(value and "C34666" or "8665F3")
    status.Text=value and "Ligado" or "Desligado"
    if not value then stopWalk() end
end
local function any() return on[1] or on[2] or on[3] end
power.Activated:Connect(function()
    if not running and not any() then status.Text="Escolha uma função acima" return end
    setRunning(not running)
end)
local alive=true
gui.Destroying:Connect(function()
    alive=false
    running=false
    stopWalk()
    for _,conn in ipairs(connections) do conn:Disconnect() end
end)
local function candidates(root,names,tags)
    local list={}
    for _,name in ipairs(names) do
        local folder=root:FindFirstChild(name)
        if folder then
            for _,obj in ipairs(folder:GetChildren()) do table.insert(list,obj) end
        end
    end
    for _,tag in ipairs(tags) do
        for _,obj in ipairs(Tags:GetTagged(tag)) do
            if obj:IsDescendantOf(root) then table.insert(list,obj) end
        end
    end
    return list
end
local function nearest(root,pos,enemy,limit)
    local items
    if enemy then items=candidates(root,{"Enemies","Mobs","Dummies"},{"Enemy","Mob"})
    else items=candidates(root,{"Coins","Cash","Money"},{"Coin","Money","Cash"}) end
    local best
    for _,obj in ipairs(items) do
        local part=obj:IsA("BasePart") and obj or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart",true)
        local hp=obj:FindFirstChildOfClass("Humanoid")
        if part and part:IsA("BasePart") and (not enemy or (hp and hp.Health>0 and obj:IsA("Model") and not Players:GetPlayerFromCharacter(obj))) then
            local d=(part.Position-pos).Magnitude
            if d<limit then best=part limit=d end
        end
    end
    return best,limit
end
local nextMove,nextClick=0,0
local inRange=false
local function update()
    if not any() then setRunning(false) return end
    local char=player.Character
    local human=char and char:FindFirstChildOfClass("Humanoid")
    local base=char and char:FindFirstChild("HumanoidRootPart")
    if not human or not base or human.Health<=0 then status.Text="Aguardando personagem" return end
    local now=os.clock()
    local tool=char:FindFirstChildOfClass("Tool")
    if now>=nextMove then
        nextMove=now+.24
        inRange=false
        local root=current()
        local target,d
        if on[2] then target,d=nearest(root,base.Position,false,55) end
        if target then
            status.Text="Coletando dinheiro"
            human:MoveTo(target.Position)
            moving=human
        elseif on[1] then
            target,d=nearest(root,base.Position,true,180)
            if not target then status.Text="Nenhum alvo próximo" stopWalk()
            elseif d>7 then
                status.Text="Indo até o alvo"
                human:MoveTo(target.Position)
                moving=human
            else
                stopWalk()
                inRange=true
                status.Text="Atacando"
            end
        else
            stopWalk()
            status.Text=on[3] and "Clicker ligado" or "Aguardando dinheiro"
        end
        if (on[3] or inRange) and not tool then status.Text="Equipe uma ferramenta (Tool)" end
    end
    if tool and now>=nextClick and (on[3] or (on[1] and inRange)) then
        nextClick=now+1/(on[3] and cps or 4)
        tool:Activate()
    end
end
task.spawn(function()
while alive and gui.Parent do
    if running then
        local ok,err=pcall(update)
        if not ok then setRunning(false) status.Text="Erro na ação. Veja o console." warn(err) end
    end
    task.wait()
end
end)
