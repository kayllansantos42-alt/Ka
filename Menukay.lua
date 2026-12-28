local base = game:HttpGet("https://raw.githubusercontent.com/kayllansantos42-alt/Ka/refs/heads/main/LanMenu.lua")
base = base:gsub("\r", "")

-- mantem o Anti Hyper Gun
for _, start in ipairs({ 'src = src:gsub("toggleRow', 'src = src:gsub("features' }) do
	local a = base:find(start, 1, true)
	if a then base = base:sub(1, a - 1) .. "-- " .. base:sub(a) end
end

-- Diagnostico antigo: tira o lixo do registro
local patch = [====[
insertBefore("loadstring(src)()", [==[
src = src:gsub("local function diagLog%(t%)\n", function()
return [[local function diagLog(t)
for _, w in ipairs({ "VoiceSeconds", "PlaytimeTotal", "player.Minutes", "ChatMessages", "player.Coins",
"state -> ", "Motor6D", "Ragdoll:BallSocket", "RagdollCollider" }) do
if tostring(t):find(w, 1, true) then return end
end
]]
end)
]==])
]====]
local at = base:find("loadstring(v2k)()", 1, true)
assert(at, "LanMenu mudou")
base = base:sub(1, at - 1) .. patch .. base:sub(at)
loadstring(base)()

-- resumo de cada golpe, escrito no mesmo painel do Diagnostico
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer
if getgenv().LanResumoStop then pcall(getgenv().LanResumoStop) end

local hit, lastPos, lastFlat, born, lastChar

local function toolsOf(char)
	local list = {}
	for _, t in ipairs(char:GetChildren()) do
		if t:IsA("Tool") then table.insert(list, t.Name) end
	end
	return #list > 0 and table.concat(list, ",") or "nada"
end

local function log(text)
	local f = getgenv().LanDiagLog
	if f then f(text) end
end

local function closest(root)
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p ~= lp and p.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		if r then
			local d = (r.Position - root.Position).Magnitude
			local items = toolsOf(c)
			if d < 100 and items ~= "nada" then table.insert(list, { d, p.Name .. " " .. math.floor(d) .. " studs [" .. items .. "]" }) end
		end
	end
	table.sort(list, function(a, b) return a[1] < b[1] end)
	local out = {}
	for i = 1, math.min(3, #list) do table.insert(out, list[i][2]) end
	return #out > 0 and table.concat(out, " ; ") or "ninguem com item"
end

local conn = RunService.Heartbeat:Connect(function(dt)
	local char = lp.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (root and hum) then return end
	if char ~= lastChar then
		lastChar, born, lastPos, lastFlat, hit = char, os.clock(), root.Position, 0, nil
	end
	local v = root.AssemblyLinearVelocity
	local flat = Vector3.new(v.X, 0, v.Z).Magnitude
	local jumped = (root.Position - lastPos).Magnitude
	local forced = root:FindFirstChild("ServerKnockback") ~= nil
	if not hit and os.clock() - born > 3 and (forced or jumped > 40 or (flat - lastFlat > 45 and flat > hum.WalkSpeed + 30)) then
		hit = { at = os.clock(), origin = lastPos, peak = 0, far = 0, server = 0,
			near = closest(root), mine = toolsOf(char), ping = math.floor(lp:GetNetworkPing() * 1000) }
	end
	if hit then
		hit.peak = math.max(hit.peak, v.Magnitude)
		hit.far = math.max(hit.far, (root.Position - hit.origin).Magnitude)
		if isnetworkowner and not root.Anchored and not isnetworkowner(root) then hit.server += dt end
		if os.clock() - hit.at > 3 then
			log("======== RESUMO DO GOLPE ========")
			log(hit.server > 0.1 and "quem mandou: SERVIDOR (script nao segura nesse tempo)" or "quem mandou: seu aparelho (da pra bloquear)")
			log(string.format("velocidade %d | foi %d studs | servidor %.2fs | ficou a %d studs do lugar | ping %dms",
				hit.peak, hit.far, hit.server, (root.Position - hit.origin).Magnitude, hit.ping))
			log("seu item: " .. hit.mine)
			log("quem estava perto: " .. hit.near)
			log("=================================")
			hit = nil
		end
	end
	lastPos, lastFlat = root.Position, flat
end)

getgenv().LanResumoStop = function() conn:Disconnect() end
