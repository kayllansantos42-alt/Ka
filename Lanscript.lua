local v2k = game:HttpGet("https://raw.githubusercontent.com/kayllansantos42-alt/Ka/refs/heads/main/v2K.lua")
v2k = v2k:gsub("\r", "")

local function insertBefore(anchor, text)
	local a = v2k:find(anchor, 1, true)
	assert(a, "v2K mudou, correcao da mola falhou: " .. anchor)
	v2k = v2k:sub(1, a - 1) .. text .. v2k:sub(a)
end

-- com a mola na mao, a trava do empurrao fica desligada
insertBefore([["fly", "carpet", "skate"]], [["coil", ]])

-- enquanto a mola acelera voce, o retorno do anti knockback tambem fica desligado
insertBefore([[swap("local function boostFlag]], [==[swap("local function moveBusy(char, hum)\n", "local function moveBusy(char, hum)\nif hum:GetAttribute(\"CoilBaseSpeed\") then return true end\n", 1)
]==])

-- tapete: sem trava nem retorno enquanto voa e ate 1s depois de pousar
insertBefore("local function startPin(now)", "local flying, landedAt, flewAt = false, nil, 0\n")
insertBefore("local v = root.AssemblyLinearVelocity\n", [==[
local h = char:FindFirstChildOfClass("Humanoid")
if h then
if lp:GetAttribute("MagicCarpetEquipped") or root:FindFirstChild("FlightPower") then
flying, landedAt, flewAt = true, nil, os.clock()
elseif flying then
if h.FloorMaterial ~= Enum.Material.Air then landedAt = landedAt or os.clock() end
if (landedAt and os.clock() - landedAt > 1) or os.clock() - flewAt > 8 then flying = false end
end
h:SetAttribute("LanAir", flying or nil)
if flying then
calm, good, pinUntil = root.AssemblyLinearVelocity, root.CFrame, 0
return
end
end
]==])
insertBefore([[swap("local function boostFlag]], [==[swap("local function moveBusy(char, hum)\n", "local function moveBusy(char, hum)\nif hum:GetAttribute(\"LanAir\") then return true end\n", 1)
]==])

-- sentado de mentira durante a fixacao: o anti ragdoll nao levanta voce antes da hora
insertBefore([[swap("local function boostFlag]], [==[swap("local function moveBusy(char, hum)\n", "local function moveBusy(char, hum)\nif hum:GetAttribute(\"LanPinSit\") then return true end\n", 1)
]==])

-- bau: confere a cada 1s, mesmo que o bau so reapareca ou mude de lugar
insertBefore("keep(workspace.DescendantRemoving", [==[
task.spawn(function()
local done, ticks = {}, 0
while gui.Parent do
task.wait(1)
ticks = ticks + 1
if ticks % 5 == 0 then
for _, d in ipairs(workspace:GetDescendants()) do add(d, false) end
end
for o, prompt in pairs(found) do
local part = o.Parent and prompt.Parent and prompt.Enabled and luckyTarget(o)
if not part then
done[prompt] = nil
elseif opt.autotp and (not done[prompt] or (part.Position - done[prompt]).Magnitude > 25) then
if luckyTP(o) then
done[prompt] = part.Position
break
end
end
end
end
end)
]==])

-- fixacao de 0.1s, contada a partir de quando o controle volta pra voce
v2k = v2k:gsub("local PIN_SECONDS = [%d%.]+", "local PIN_SECONDS = 0.1")
insertBefore("if now < pinUntil and pinCF", "if now < pinUntil and not root.Anchored and not ownsRoot(root) then pinUntil = now + PIN_SECONDS end\n")

-- bau: procura tambem pelo nome do objeto
insertBefore([[if not (o.ObjectText .. " " .. o.ActionText):lower()]], "local label = (o.ObjectText .. ' ' .. o.ActionText .. ' ' .. o:GetFullName()):lower()\n")
v2k = v2k:gsub('if not %(o%.ObjectText %.%. " " %.%. o%.ActionText%):lower%(%):find%("chest", 1, true%) then return nil end', 'if not (label:find("chest", 1, true) or label:find("treasure", 1, true)) then return nil end')

-- botao que copia a lista de botoes do jogo
insertBefore("local signs, deadline = {}, {}", [==[
local listBtn = smallBtn(page, "Copiar lista de botões", UDim2.new(1, -8, 0, 32), UDim2.new(), Color3.fromRGB(70,70,90))
listBtn.Activated:Connect(function()
local r = rootOf()
local lines = {}
for _, d in ipairs(workspace:GetDescendants()) do
if d:IsA("ProximityPrompt") then
local p = d.Parent
local pos = p and (p:IsA("Attachment") and p.WorldPosition or p:IsA("BasePart") and p.Position)
local dist = (r and pos) and math.floor((pos - r.Position).Magnitude) or -1
table.insert(lines, string.format("%s | %s | %s | ligado=%s | %d studs", d.ActionText, d.ObjectText, d:GetFullName(), tostring(d.Enabled), dist))
end
end
if setclipboard then
setclipboard(table.concat(lines, "\n"))
listBtn.Text = "Copiado: " .. #lines
else
listBtn.Text = "sem copiar neste executor"
end
end)
local searchBtn = smallBtn(page, "Buscar baú (copiar)", UDim2.new(1, -8, 0, 32), UDim2.new(), Color3.fromRGB(70,70,90))
local searching = false
searchBtn.Activated:Connect(function()
if searching then return end
searching = true
searchBtn.Text = "buscando..."
task.spawn(function()
local count = 0
local ok, err = pcall(function()
local r = rootOf()
local function posOf(o)
if o:IsA("BasePart") then return o.Position end
if o:IsA("Model") then return o:GetPivot().Position end
if o:IsA("Attachment") then return o.WorldPosition end
end
local function dist(o)
local p = o and posOf(o)
return (p and r) and math.floor((p - r.Position).Magnitude) or -1
end
local out = { "== PERTO DE VOCE (ate 30 studs) ==" }
local n = 0
for _, d in ipairs(workspace:GetDescendants()) do
n = n + 1
if n % 3000 == 0 then task.wait() end
if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
local m = dist(d.Parent)
if m >= 0 and m <= 30 then
table.insert(out, d.ClassName .. " | " .. d:GetFullName() .. " | " .. m .. " studs")
end
end
end
table.insert(out, "== NOME COM CHEST / TREASURE ==")
for _, service in ipairs({ workspace, game:GetService("ReplicatedStorage") }) do
for _, d in ipairs(service:GetDescendants()) do
n = n + 1
if n % 3000 == 0 then task.wait() end
local text = d.Name:lower()
for key, value in pairs(d:GetAttributes()) do
text = text .. " " .. (key .. "=" .. tostring(value)):lower()
end
if (text:find("chest") and not text:find("uppertorso")) or text:find("treasure") then
count = count + 1
if count <= 60 then
table.insert(out, d.ClassName .. " | " .. d:GetFullName() .. " | " .. dist(d) .. " studs")
end
end
end
end
table.insert(out, "total: " .. count)
local result = table.concat(out, "\n")
if setclipboard then setclipboard(result) end
print(result)
pcall(function()
game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Busca do baú", Text = "Copiado. Cole no chat.", Duration = 6 })
end)
end)
if not ok then
warn(err)
searchBtn.Text = "erro na busca"
else
searchBtn.Text = setclipboard and ("Copiado: " .. count) or "sem copiar (veja o F9)"
end
task.delay(2.5, function() searchBtn.Text = "Buscar baú (copiar)" end)
searching = false
end)
end)
]==])

-- aviso e contador do bau dentro da aba Bau
insertBefore("local signs, deadline = {}, {}", [==[
do
local state = game:GetService("ReplicatedStorage"):FindFirstChild("ServerState")
state = state and state:FindFirstChild("ChestSpawn")
local active = state and state:FindFirstChild("ChestActiveFlag")
local nextAt = state and state:FindFirstChild("ChestNextAt")
if active and nextAt then
local label = new("TextLabel", {Size = UDim2.new(1, -8, 0, 28), BackgroundColor3 = CARD, TextColor3 = TXT,
Font = Enum.Font.GothamBold, TextSize = 13, LayoutOrder = -2, Text = ""}, page)
new("UICorner", {CornerRadius = UDim.new(0, 6)}, label)
-- a aba Bau mostra so o contador
local function hide(o)
if o ~= label and o:IsA("GuiObject") then o.Visible = false end
end
for _, o in ipairs(page:GetChildren()) do hide(o) end
keep(page.ChildAdded:Connect(hide))
task.spawn(function()
while gui.Parent do
if active.Value then
label.Text = "Baú ATIVO no mapa"
else
local left = nextAt.Value
if left > 1000000000 then left = left - workspace:GetServerTimeNow() end
left = math.max(0, math.floor(left))
label.Text = string.format("Próximo baú em %d:%02d", math.floor(left / 60), left % 60)
end
task.wait(1)
end
end)
end
end
]==])

-- fixacao como sentar e levantar: o personagem senta parado (ancorado) e depois levanta
local function replaceExact(old, new)
	local a, b = v2k:find(old, 1, true)
	assert(a, "v2K mudou, fixacao falhou")
	v2k = v2k:sub(1, a - 1) .. new .. v2k:sub(b + 1)
end
insertBefore("keep(stepSignal:Connect(function()\nlocal char = lp.Character", [==[local anchoredRoot, anchoredAt, anchoredHum
local function releaseAnchor()
local r, h = anchoredRoot, anchoredHum
anchoredRoot, anchoredHum = nil, nil
if r and r.Parent then
r.Anchored = false
r.AssemblyLinearVelocity = Vector3.zero
r.AssemblyAngularVelocity = Vector3.zero
end
if h and h.Parent then
h:SetAttribute("LanPinSit", nil)
h.Sit = false
end
end
keep(RunService.Heartbeat:Connect(function()
if anchoredRoot and (os.clock() >= pinUntil or os.clock() - anchoredAt > PIN_SECONDS + 1) then releaseAnchor() end
end))
keep(gui.AncestryChanged:Connect(function()
if not gui.Parent then releaseAnchor() end
end))
]==])
replaceExact([==[if now < pinUntil and pinCF and ownsRoot(root) then
if (root.Position - pinCF.Position).Magnitude > 0.3 or root.AssemblyLinearVelocity.Magnitude > 2 then
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
root.CFrame = pinCF
end
end
]==], [==[if now < pinUntil and pinCF and ownsRoot(root) then
if not anchoredRoot and not root.Anchored then
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
root.CFrame = pinCF
root.Anchored = true
anchoredRoot, anchoredAt, anchoredHum = root, now, myHum
myHum:SetAttribute("LanPinSit", true)
myHum.Sit = true
end
end
]==])

-- sem retorno: so a fixacao segura voce no lugar
-- (o resgate do vazio continua, para voce nao morrer caindo do mapa)
v2k = v2k:gsub("if root%.Parent and hum%.Health > 0 then hardTo%(cf%) end", "if inVoid and root.Parent and hum.Health > 0 then hardTo(cf) end")
insertBefore("loadstring(src)()", 'src = src:gsub("local RETURN_ENABLED = true", "local RETURN_ENABLED = false")\n')

-- limpeza: tira codigo que nunca roda (se nao achar o trecho exato, nao mexe)
insertBefore("loadstring(src)()", [==[
local function cut(from, to)
local i = src:find(from, 1, true)
local j = i and src:find(to, i, true)
if i and j then src = src:sub(1, i - 1) .. src:sub(j) end
end
-- anti knockback: bloco de salto enorme que nunca dispara
cut("if d.Magnitude > 100000000 then\n", "if (fastFlat or fastUp or displaced) and now >= coolUntil and alert then")
-- anti knockback: snapTo ja volta cedo, o resto dele nunca rodava
do
local i = src:find("snapTo = function(cf)\n", 1, true)
local j = i and src:find("local function hardTo(cf)\n", i, true)
if j and src:sub(i, j):find("if RETURN_DELAY > 0 then lastPos = root.Position return end", 1, true) then
src = src:sub(1, i - 1) .. "snapTo = function(cf)\nlastPos = root.Position\nend\n" .. src:sub(j)
end
end
-- anti knockback: ramo do REACT.knock acima de 0, que fica sempre em 0
if src:find("local REACT = { knock = 0,", 1, true) then
local old = "if REACT.knock > 0 then\ntask.delay(REACT.knock * 0.5, function() pcall(function() i:Destroy() end) end)\nelse\npcall(function() i:Destroy() end)\nend\n"
local a, b = src:find(old, 1, true)
if a then src = src:sub(1, a - 1) .. "pcall(function() i:Destroy() end)\n" .. src:sub(b + 1) end
end
]==])

-- correcoes da revisao (se nao achar o trecho exato, nao mexe)
insertBefore("loadstring(src)()", [==[
local function swapOnce(old, new)
local a, b = src:find(old, 1, true)
if a then src = src:sub(1, a - 1) .. new .. src:sub(b + 1) end
end
-- anti ragdoll: espera 0.15s antes de levantar (rede/banco de verdade demora um instante pra ter assento)
swapOnce("local function unseatNow()\nif skip() then return end\nif hum.SeatPart == nil and (hum.Sit or hum:GetState() == Enum.HumanoidStateType.Seated) then\n", "local sitSince\nlocal function unseatNow()\nlocal sitting = hum.Sit or hum:GetState() == Enum.HumanoidStateType.Seated\nif hum.SeatPart ~= nil or not sitting then sitSince = nil return end\nif skip() then return end\nsitSince = sitSince or os.clock()\nif os.clock() - sitSince >= 0.15 then\nsitSince = nil\n")
swapOnce("add(hum:GetPropertyChangedSignal(\"Sit\"):Connect(function()\nif hum.Sit then unseatNow() end\nend))\n", "add(hum:GetPropertyChangedSignal(\"Sit\"):Connect(unseatNow))\n")
-- anti knockback: andar normal (menos de 22 studs/s) nao e empurrao
swapOnce("local function pushed(horiz, prevH)\nif os.clock() - wsChangedAt < 0.8 then return false end\n", "local function pushed(horiz, prevH)\nif os.clock() - wsChangedAt < 0.8 then return false end\nif horiz < 22 then return false end\n")
-- anti hyper gun: 0.1s, e nao mexe em abraco, carregado, algema ou minigame
swapOnce("local REACT = { knock = 0, rag = 0, hyper = 0.35 }", "local REACT = { knock = 0, rag = 0, hyper = 0.1 }")
swapOnce("or char:GetAttribute(\"IsMinigame\") == true\n", "or char:GetAttribute(\"IsMinigame\") == true or char:GetAttribute(\"InHug\") == true\n")
swapOnce("local function unanchor(p)\nif not p.Anchored then return end\nif REACT.hyper > 0 then\ntask.delay(REACT.hyper, function()\nif p.Parent and p.Anchored then p.Anchored = false end\nend)\n", "local function unanchor(p)\nif not p.Anchored or gameLocked(char) then return end\nif REACT.hyper > 0 then\ntask.delay(REACT.hyper, function()\nif p.Parent and p.Anchored and not gameLocked(char) then p.Anchored = false end\nend)\n")
]==])

-- limpeza do v2K: funcao que nunca e chamada
do
	local i = v2k:find("local history, seenAt, returning = {}, -9, false\n", 1, true)
	local j = i and v2k:find("local blocked = {}", i, true)
	if i and j then v2k = v2k:sub(1, i - 1) .. v2k:sub(j) end
end

loadstring(v2k)()
