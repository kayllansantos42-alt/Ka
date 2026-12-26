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

loadstring(v2k)()
