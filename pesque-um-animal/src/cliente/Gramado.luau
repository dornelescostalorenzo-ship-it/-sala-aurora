--!nonstrict
--[[
	GRAMADO: moitas e flores que nascem em volta da câmera enquanto se anda pela fazenda. É sempre o mesmo punhado de
	peças trocando de lugar, e cada canto do pasto tem sempre a mesma planta (o sorteio vem da posição).
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Catalogo = require(C.Cenario)
local Fabrica = require(C.Fabrica)

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local celular = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local Gramado = {}

local PASSO, RAIO = if celular then 7.5 else 4.4, if celular then 34 else 60
local X0, X1, Z0, Z1 = -111, 111, 49.5, 402 -- o pasto
-- { tipo, variante, cores, peso }
local PLANTAS = {
	{ "capim", 1, {}, 5 }, { "capim", 2, {}, 5 }, { "capim", 3, {}, 5 },
	{ "flor", 1, { "#FFFFFF", "#FFD23F" }, 1 }, { "flor", 1, { "#FF8AC2", "#FFE27A" }, 0.8 }, { "flor", 1, { "#FFD23F", "#F08A24" }, 0.8 }, { "flor", 1, { "#9BB8FF", "#FFFFFF" }, 0.6 },
}
local CHEIO = 0.62 -- parte das casas do pasto que têm planta
-- peças do mapa onde não nasce nada
local PISO = { Estrada = true, Ramal = true, Calcadao = true, Praca = true, Alicerce = true, PisoBorda = true, Deck = true, Palco = true, Pe = true, Pedestal = true, Cofre = true, MelhoriaCercado = true, MelhoriaTreino = true, Ponto = true, Penhasco = true, PilarBase = true }

local ocupado: { [number]: boolean } = {}
local livres: { [number]: { any } } = {} -- por planta: touceiras sem uso
local usadas: { [number]: any } = {} -- casa → touceira
local moldes: { [number]: any } = {}
local pasta: Folder
local ultimaX, ultimaZ = nil, nil
local fila: { { number } } = {}

local function casa(cx: number, cz: number): number
	return cx * 4096 + cz
end
local function sorte(cx: number, cz: number, n: number): number
	local h = math.sin(cx * 127.1 + cz * 311.7 + n * 74.7) * 43758.5453
	return h - math.floor(h)
end

local function marcarPisos(mapa: Instance)
	for _, p in mapa:GetDescendants() do
		if p:IsA("BasePart") and (PISO[p.Name] or string.match(p.Name, "^Vaga%d+$")) and p.Position.Y < 6 then
			local r, s = p.CFrame, p.Size / 2
			local mx = math.abs(r.RightVector.X) * s.X + math.abs(r.UpVector.X) * s.Y + math.abs(r.LookVector.X) * s.Z + 0.9
			local mz = math.abs(r.RightVector.Z) * s.X + math.abs(r.UpVector.Z) * s.Y + math.abs(r.LookVector.Z) * s.Z + 0.9
			for cx = math.floor((p.Position.X - mx) / PASSO), math.floor((p.Position.X + mx) / PASSO) do
				for cz = math.floor((p.Position.Z - mz) / PASSO), math.floor((p.Position.Z + mz) / PASSO) do
					ocupado[casa(cx + 2048, cz + 2048)] = true
				end
			end
		end
	end
end

local total = 0
for _, p in PLANTAS do
	total += p[4]
end
local function plantaDe(cx: number, cz: number): number?
	if sorte(cx, cz, 1) > CHEIO then
		return nil
	end
	local r = sorte(cx, cz, 2) * total
	for i, p in PLANTAS do
		r -= p[4]
		if r <= 0 then
			return i
		end
	end
	return 1
end

local function plantar(cx: number, cz: number, chave: number)
	local i = plantaDe(cx, cz)
	local molde = i and moldes[i]
	if not i or not molde then
		return
	end
	local x, z = (cx + 0.15 + sorte(cx, cz, 3) * 0.7) * PASSO, (cz + 0.15 + sorte(cx, cz, 4) * 0.7) * PASSO
	if x < X0 or x > X1 or z < Z0 or z > Z1 then
		return
	end
	local t = table.remove(livres[i])
	if not t then
		t = { I = i, Pecas = Fabrica.Clonar(molde, CF(0, -300, 0), 1, pasta, true) }
		for _, p in t.Pecas do
			p.CastShadow = false
		end
	end
	local k = 0.7 + sorte(cx, cz, 5) * 0.75
	local cf = CF(x, 0.05, z) * ANG(0, sorte(cx, cz, 6) * 6.28, 0)
	for n, d in molde.Pecas do
		t.Pecas[n].Size = d.Tam * k
		t.Pecas[n].CFrame = cf * CF(d.Pos * k)
	end
	usadas[chave] = t
end

local FORA = CF(0, -300, 0)
local function atualizar()
	local cam = workspace.CurrentCamera.CFrame.Position
	local cx0, cz0 = math.floor(cam.X / PASSO), math.floor(cam.Z / PASSO)
	if cx0 ~= ultimaX or cz0 ~= ultimaZ then
		ultimaX, ultimaZ = cx0, cz0
		local perto = {}
		table.clear(fila)
		if cam.Z > Z0 - RAIO and cam.Z < Z1 + RAIO and cam.Y < 90 then
			local n = math.ceil(RAIO / PASSO)
			for dx = -n, n do
				for dz = -n, n do
					local d = (dx * dx + dz * dz) * PASSO * PASSO
					if d < RAIO * RAIO then
						local cx, cz = cx0 + dx, cz0 + dz
						local chave = casa(cx + 2048, cz + 2048)
						if not ocupado[chave] then
							perto[chave] = true
							if not usadas[chave] then
								table.insert(fila, { cx, cz, chave, d })
							end
						end
					end
				end
			end
			table.sort(fila, function(a, b)
				return a[4] > b[4] -- as mais próximas ficam no fim e saem primeiro
			end)
		end
		for chave, t in usadas do
			if not perto[chave] then
				usadas[chave] = nil
				for _, p in t.Pecas do
					p.CFrame = FORA
				end
				table.insert(livres[t.I], t)
			end
		end
	end
	local limite = os.clock() + 0.0012
	while #fila > 0 and os.clock() < limite do
		local f = table.remove(fila) :: any
		if not usadas[f[3]] then
			plantar(f[1], f[2], f[3])
		end
	end
end

function Gramado.Iniciar()
	pasta = Instance.new("Folder")
	pasta.Name = "PescaGramado"
	pasta.Parent = workspace
	marcarPisos(workspace:WaitForChild("Mapa"))
	for i, p in PLANTAS do
		livres[i] = {}
		Fabrica.Quando(Fabrica.Molde(`gramado;{i}`, 3, function()
			return Catalogo.Modelar(p[1], p[2], 1, p[3])
		end, { Uv = 0.18, Fixo = true }), function(molde)
			moldes[i] = molde
			ultimaX = nil -- refaz a volta com a planta nova
		end)
	end
	RunService.Heartbeat:Connect(function()
		if next(moldes) then
			atualizar()
		end
	end)
end

return Gramado
