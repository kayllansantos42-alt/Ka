local src = game:HttpGet("https://raw.githubusercontent.com/exucaco-design/LanMenu/refs/heads/main/LanMenu.lua")
src = src:gsub("\r", "")

local function swap(old, new, expected)
	local parts, pos, count = {}, 1, 0
	while true do
		local a, b = src:find(old, pos, true)
		if not a then break end
		table.insert(parts, src:sub(pos, a - 1))
		table.insert(parts, new)
		pos, count = b + 1, count + 1
	end
	table.insert(parts, src:sub(pos))
	assert(count == expected, "LanMenu mudou, troca falhou: " .. old)
	src = table.concat(parts)
end

swap("local RETURN_DELAY = 0\n", "local RETURN_DELAY = 0.20\n", 1)
swap("local returnTo, returnUntil = nil, 0", "local returnTo, returnUntil, returnAt, flingCF = nil, 0, 0, nil", 1)
swap("if not returnTo then returnTo = safeCF end", "if not returnTo then returnTo = safeCF returnAt = os.clock() + RETURN_DELAY end", 1)
swap("if not restoreCF and not (h > FLING_H", "if not restoreCF and not returnTo and not flingCF and not (h > FLING_H", 1)
swap("snapTo = function(cf)\n", "snapTo = function(cf)\nif RETURN_DELAY > 0 then lastPos = root.Position return end\n", 1)
swap("armReturn()\nend\nlastPush = now", "armReturn()\nend\narmReturn()\nlastPush = now", 2)
swap("now - lastPush >= RETURN_DELAY", "now >= returnAt", 1)
swap("elseif mine then", "elseif mine and now >= returnAt then", 1)

swap("hardTo(safeCF)\nend\nlocal settleCF", [[if not flingCF then
flingCF = safeCF
task.delay(0.1, function()
local cf = flingCF
flingCF = nil
if root.Parent and hum.Health > 0 then hardTo(cf) end
end)
end
end
local settleCF]], 1)
swap("local function moveBusy(char, hum)\n", "local function moveBusy(char, hum)\nif char:GetAttribute(\"WerewolfEyes\") == true and hum.SeatPart == nil then return false end\n", 1)
swap("local function boostFlag(char)\n", "local function boostFlag(char)\nif char:GetAttribute(\"WerewolfEyes\") == true then return false end\n", 1)

swap('showPage("Lucky")\n', [==[do
local opt = { notify = false, autotp = false }
local found = {}
local function chestOf(o)
if not o:IsA("ProximityPrompt") then return nil end
if not (o.ObjectText .. " " .. o.ActionText):lower():find("chest", 1, true) then return nil end
local t = o.Parent
if t and t:IsA("Attachment") then t = t.Parent end
if t and luckyTarget(t) then return t end
return nil
end
local page = addCategory("Baú", 6, true)
sectionLabel(page, "BAÚ")
optRow(page, "Aviso Baú", function() return opt.notify end, function(v) opt.notify = v end)
optRow(page, "Auto TP Baú", function() return opt.autotp end, function(v) opt.autotp = v end)
local btn = smallBtn(page, "TP no Baú mais perto", UDim2.new(1, -8, 0, 32), UDim2.new(), Color3.fromRGB(135,65,215))
btn.Activated:Connect(function()
local r = rootOf()
if not r then return end
local best, bestD
for o, prompt in pairs(found) do
local part = o.Parent and prompt.Parent and prompt.Enabled and luckyTarget(o)
if part then
local d = (part.Position - r.Position).Magnitude
if not bestD or d < bestD then best, bestD = o, d end
end
end
if best and luckyTP(best) then
btn.Text = "OK: " .. best.Name
else
btn.Text = "nenhum baú"
end
task.delay(2, function() btn.Text = "TP no Baú mais perto" end)
end)
local signs, deadline = {}, {}
local function kindOf(label)
local root = label:FindFirstAncestorWhichIsA("LayerCollector")
if not root then return nil end
local text = root:GetFullName()
if root:IsA("BillboardGui") and root.Adornee then text = text .. " " .. root.Adornee:GetFullName() end
for _, d in ipairs(root:GetDescendants()) do
if d:IsA("TextLabel") then text = text .. " " .. d.Text end
end
text = text:lower()
if text:find("lucky", 1, true) then return "lucky" end
if text:find("chest", 1, true) or text:find("treasure", 1, true) then return "chest" end
return nil
end
local function clean(t)
return (t:gsub("<[^>]+>", "")):lower()
end
task.spawn(function()
while gui.Parent do
for _, area in ipairs({ workspace, lp:FindFirstChildOfClass("PlayerGui") }) do
for _, d in ipairs(area:GetDescendants()) do
if d:IsA("TextLabel") and clean(d.Text):find("next in", 1, true) then
signs[d] = kindOf(d)
end
end
end
task.wait(10)
end
end)
task.spawn(function()
while gui.Parent do
for label, kind in pairs(signs) do
if not label.Parent then
signs[label] = nil
else
local clock = clean(label.Text):match("next in%s*([%d:]+)")
if clock then
local secs = 0
for n in clock:gmatch("%d+") do secs = secs * 60 + tonumber(n) end
deadline[kind] = os.clock() + secs
end
end
end
task.wait(0.5)
end
end)
local chestClock
local function secondsOf(text)
local t = clean(text)
local h, m, sec = t:match("(%d+)%s*h"), t:match("(%d+)%s*m"), t:match("(%d+)%s*s")
if not (m and sec) and not (h and m) then return nil end
return (tonumber(h) or 0) * 3600 + (tonumber(m) or 0) * 60 + (tonumber(sec) or 0)
end
local function findChestClock()
local pg = lp:FindFirstChildOfClass("PlayerGui")
if not pg then return nil end
for _, d in ipairs(pg:GetDescendants()) do
if d:IsA("TextLabel") and clean(d.Text):find("treasure chest", 1, true) then
local box = d.Parent
for _ = 1, 3 do
if not box or box == pg then break end
for _, other in ipairs(box:GetDescendants()) do
if other:IsA("TextLabel") and secondsOf(other.Text) then return other end
end
box = box.Parent
end
end
end
return nil
end
task.spawn(function()
while gui.Parent do
if not (chestClock and chestClock.Parent and secondsOf(chestClock.Text)) then
chestClock = findChestClock()
end
local secs = chestClock and secondsOf(chestClock.Text)
if secs and chestClock.Text ~= chestClock:GetAttribute("LanSeen") then
chestClock:SetAttribute("LanSeen", chestClock.Text)
deadline.chest = os.clock() + secs
end
task.wait(1)
end
end)
local function timer(parent, kind)
local label = new("TextLabel", {Size = UDim2.new(1, -8, 0, 34), BackgroundTransparency = 1, TextColor3 = TXT,
Font = Enum.Font.GothamBold, TextSize = 12, TextWrapped = true, Text = "Aguardando o 1º spawn", LayoutOrder = -1}, parent)
local started = os.clock()
local last, every
task.spawn(function()
while gui.Parent do
local left = deadline[kind] and deadline[kind] - os.clock()
if left and left > 0 then
label.Text = string.format("Próximo em %d:%02d (relógio do jogo)", math.floor(left / 60), math.floor(left % 60))
elseif last then
local ago = os.clock() - last
local text = string.format("Último há %d:%02d", ago // 60, ago % 60)
if every then
local left = math.max(0, every - ago)
text = text .. string.format(" | próximo em ~%d:%02d", left // 60, left % 60)
end
label.Text = text
else
local wait = os.clock() - started
label.Text = string.format("Aguardando o 1º spawn há %d:%02d", math.floor(wait / 60), math.floor(wait % 60))
end
task.wait(1)
end
end)
return function()
local now = os.clock()
if last and now - last < 20 then return end
if last then every = now - last end
last = now
end
end
local chestMark = timer(page, "chest")
local luckyMark = timer(pLucky, "lucky")
keep(workspace.DescendantAdded:Connect(function(d)
if d.Parent and d.Parent.Name == "LuckyBlocksActive" then luckyMark() end
end))
do
local history, seenAt, returning = {}, -9, false
local function brazilNear(root)
for _, plr in ipairs(Players:GetPlayers()) do
local c = plr ~= lp and plr.Character
local r = c and c:FindFirstChild("HumanoidRootPart")
if r and (r.Position - root.Position).Magnitude < 80 then
for _, t in ipairs(c:GetChildren()) do
if t:IsA("Tool") and t.Name:lower():find("brazil", 1, true) then return true end
end
end
end
return false
end
local blocked = {}
local function blockRemote(r)
if not (getconnections and r:IsA("RemoteEvent")) then return end
local full = r:GetFullName():lower()
if not full:find("brazil", 1, true) then return end
local ok, list = pcall(getconnections, r.OnClientEvent)
if not ok then return end
for _, c in ipairs(list) do
if pcall(function() c:Disable() end) then table.insert(blocked, c) end
end
end
local storage = game:GetService("ReplicatedStorage")
for _, d in ipairs(storage:GetDescendants()) do blockRemote(d) end
keep(storage.DescendantAdded:Connect(function(d) task.delay(1, blockRemote, d) end))
keep(gui.AncestryChanged:Connect(function()
if not gui.Parent then
for _, c in ipairs(blocked) do pcall(function() c:Enable() end) end
end
end))
local calm = Vector3.zero
local PIN_SECONDS = 2
local pinUntil, pinCF, good, lastChar = 0, nil, nil, nil
local moveWords = { "fly", "carpet", "skate", "spring", "mola", "tapete", "dash", "launch" }
local function ownsRoot(r)
if isnetworkowner then
local ok, o = pcall(isnetworkowner, r)
return ok and o
end
return true
end
local function startPin(now)
if not good then return end
if now >= pinUntil or not pinCF then pinCF = good end
pinUntil = now + PIN_SECONDS
end
keep(stepSignal:Connect(function()
local char = lp.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
if not root or not knock.on or tpPending then return end
if char ~= lastChar then
lastChar = char
calm, good, pinCF, pinUntil = Vector3.zero, nil, nil, 0
end
local v = root.AssemblyLinearVelocity
local flat = Vector3.new(v.X - calm.X, 0, v.Z - calm.Z)
local myHum = char:FindFirstChildOfClass("Humanoid")
if not myHum then calm = v return end
local tool = char:FindFirstChildOfClass("Tool")
local name = tool and tool.Name:lower() or ""
for _, word in ipairs(moveWords) do
if name:find(word, 1, true) then
calm, good, pinUntil = v, root.CFrame, 0
return
end
end
if myHum.SeatPart or myHum.Health <= 0 or char:GetAttribute("IsCarried") == true then
calm, good, pinUntil = v, root.CFrame, 0
return
end
local now = os.clock()
good = good or root.CFrame
if root:FindFirstChild("ServerKnockback") then startPin(now) end
local walk = myHum.MoveDirection * myHum.WalkSpeed
local ext = Vector3.new(v.X - walk.X, 0, v.Z - walk.Z).Magnitude
if ext > 60 or v.Y > 90 then startPin(now) end
if flat.Magnitude > 60 or v.Y - calm.Y > 90 then
root.AssemblyLinearVelocity = Vector3.new(walk.X, math.min(v.Y, math.max(calm.Y, 0)), walk.Z)
root.AssemblyAngularVelocity = Vector3.zero
else
calm = v
if now >= pinUntil and myHum.FloorMaterial ~= Enum.Material.Air then good = root.CFrame end
end
if now < pinUntil and pinCF and ownsRoot(root) then
if (root.Position - pinCF.Position).Magnitude > 0.3 or root.AssemblyLinearVelocity.Magnitude > 2 then
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
root.CFrame = pinCF
end
end
end))
end
local function add(prompt, isNew)
local o = chestOf(prompt)
if not o or found[o] == prompt then return end
found[o] = prompt
if not isNew then return end
chestMark()
if opt.notify then
pcall(function()
game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Baú spawnou!", Text = o.Name, Duration = 8 })
end)
end
if opt.autotp then
task.delay(0.05, function()
if opt.autotp and o.Parent then luckyTP(o) end
end)
end
end
for _, d in ipairs(workspace:GetDescendants()) do add(d, false) end
keep(workspace.DescendantAdded:Connect(function(d)
if d:IsA("ProximityPrompt") then
task.delay(0.3, function()
if d.Parent then add(d, true) end
end)
end
end))
keep(workspace.DescendantRemoving:Connect(function(d) found[d] = nil end))
end
showPage("Lucky")
]==], 1)

swap("task.delay(0.25, function()\nif luckyOpt.autotp", "task.delay(0.05, function()\nif luckyOpt.autotp", 1)

-- so volta se a trava falhar (mais de 8 studs fora do lugar)
src = src:gsub("hardTo%(returnTo%)", "if (root.Position - returnTo.Position).Magnitude > 8 + hum.WalkSpeed * 0.2 then hardTo(returnTo) end")

loadstring(src)()
