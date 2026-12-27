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

-- tira o Anti Hyper Gun do menu e das funcoes
insertBefore("loadstring(src)()", [==[
src = src:gsub("toggleRow%(pProt, hyper%)\n", "")
src = src:gsub("features = { hyper, knock, rag }", "features = { knock, rag }")
]==])

-- limpeza: tira codigo que nunca roda (se nao achar o trecho exato, nao mexe)
insertBefore("loadstring(src)()", [==[
local function cut(from, to)
local i = src:find(from, 1, true)
local j = i and src:find(to, i, true)
if i and j then src = src:sub(1, i - 1) .. src:sub(j) end
end
-- anti hyper gun: sobras que nao sao mais usadas
if not src:find("toggleRow(pProt, hyper)", 1, true) and not src:find("{ hyper,", 1, true) then
cut("local controlsObj\n", "local BOOST_WORDS")
cut("local function gameLocked(char)", 'local rag = { name = "Anti Ragdoll"')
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

-- limpeza do v2K: funcao que nunca e chamada
do
	local i = v2k:find("local history, seenAt, returning = {}, -9, false\n", 1, true)
	local j = i and v2k:find("local blocked = {}", i, true)
	if i and j then v2k = v2k:sub(1, i - 1) .. v2k:sub(j) end
end

loadstring(v2k)()
