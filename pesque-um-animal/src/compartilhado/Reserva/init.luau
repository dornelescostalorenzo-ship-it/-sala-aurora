--!nonstrict
--[[
	RESERVA: a versão dos animais feita só de peças comuns (blocos, cunhas, cilindros). Entra em cena apenas quando
	o Roblox não deixa criar malhas (ver Fabrica.Modo). Mesma ficha V, mesmas juntas.
]]
local Animais = require(script.Parent.Animais)
local Ferramentas = require(script.Ferramentas)
local Corpos = require(script.Corpos)
require(script.Acessorios)

local Reserva = {}
local V3, CF = Vector3.new, CFrame.new

local LIMITE = { [0] = 22, 70, 200 } -- peças por nível de detalhe (o 3 não tem limite)

-- Remove as peças menores até caber no limite.
local function simplificar(pecas: { BasePart }, maximo: number)
	local lista = {}
	for _, p in pecas do
		if p.Transparency < 1 then
			local a, b, c = p.Size.X, p.Size.Y, p.Size.Z
			-- os olhos valem mais do que o tamanho deles: sem olhos o bicho vira um tijolo
			local peso = if p.Name == "Olho" then 9 elseif p.Name == "Pupila" then 5 elseif p.Name == "Astro" then 0.3 else 1
			table.insert(lista, { P = p, Area = peso * a * b * c / math.min(a, b, c) })
		end
	end
	table.sort(lista, function(x, y)
		return x.Area > y.Area
	end)
	for i = maximo + 1, #lista do
		lista[i].P:Destroy()
	end
end

-- caixa em volta das peças, vista da raiz
local function medir(raiz: BasePart, pecas: { BasePart }): (Vector3, Vector3)
	local x0, y0, z0, x1, y1, z1 = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
	for _, p in pecas do
		if p.Transparency < 1 and p.Name ~= "Astro" then
			local px, py, pz, a, b, c, d, e, f, g, h, i = raiz.CFrame:ToObjectSpace(p.CFrame):GetComponents()
			local s = p.Size / 2
			local mx = math.abs(a) * s.X + math.abs(b) * s.Y + math.abs(c) * s.Z
			local my = math.abs(d) * s.X + math.abs(e) * s.Y + math.abs(f) * s.Z
			local mz = math.abs(g) * s.X + math.abs(h) * s.Y + math.abs(i) * s.Z
			x0, y0, z0 = math.min(x0, px - mx), math.min(y0, py - my), math.min(z0, pz - mz)
			x1, y1, z1 = math.max(x1, px + mx), math.max(y1, py + my), math.max(z1, pz + mz)
		end
	end
	return V3(x0, y0, z0), V3(x1, y1, z1)
end

local function construir(modelo: Model, eixo: BasePart, animalId: string, mutacao: string?, escala: number, q: number, silhueta: boolean): { BasePart }
	local d = Animais.PorId[animalId].V
	local semente = 7
	for i = 1, #animalId do
		semente = (semente * 31 + string.byte(animalId, i)) % 1000003
	end
	local antes = {}
	for _, p in modelo:GetChildren() do
		antes[p] = true
	end
	local ctx = setmetatable({
		Modelo = modelo, Raiz = eixo, Junta = { Parte = eixo }, Escala = escala, Mutacao = mutacao, Silhueta = silhueta, SemParticulas = true, Q = q,
		Rnd = Random.new(semente), Tex = "mosaico", D = d, K = 0.8, Porte = 4, Dorso = V3(0, 1, 0), Centro = V3(0, 0, 0),
	}, Ferramentas.Ctx)
	local topo = Corpos[d.T](ctx, d)
	ctx:vestir(d.Extra, topo)
	local novas = {}
	for _, p in modelo:GetChildren() do
		if p:IsA("BasePart") and not antes[p] then
			table.insert(novas, p)
		end
	end
	return novas
end

local medidas: { [string]: { any } } = {}
local function medida(animalId: string): (Vector3, Vector3)
	if not medidas[animalId] then
		local m, eixo = Instance.new("Model"), Instance.new("Part")
		eixo.CFrame = CF()
		local a, b = medir(eixo, construir(m, eixo, animalId, nil, 1, 1, false))
		m:Destroy()
		eixo:Destroy()
		medidas[animalId] = { a, b }
	end
	return medidas[animalId][1], medidas[animalId][2]
end

--[[ Monta o animal de blocos dentro de um modelo que já tem raiz, ocupando a caixa pedida (pés no mesmo chão).
	chao = distância da raiz até os pés; raio = tamanho desejado ]]
function Reserva.Montar(modelo: Model, raiz: BasePart, animalId: string, mutacao: string?, o)
	local a, b = medida(animalId)
	local escala = o.Raio / ((b - a).Magnitude / 2)
	local eixo = Instance.new("Part")
	eixo.Name = "Eixo"
	eixo.Size = V3(0.2, 0.2, 0.2)
	eixo.Transparency = 1
	eixo.CanCollide, eixo.CanTouch, eixo.CanQuery = false, false, false
	eixo.Massless = true
	eixo.CastShadow = false
	local rel = CF(0, -o.Chao - a.Y * escala, 0)
	eixo.CFrame = raiz.CFrame * rel
	local s = Instance.new("Weld")
	s.Part0, s.Part1, s.C0 = raiz, eixo, rel
	s.Parent = eixo
	eixo.Parent = modelo
	local pecas = construir(modelo, eixo, animalId, mutacao, escala, o.Q, o.Silhueta == true)
	if LIMITE[o.Q] then
		simplificar(pecas, LIMITE[o.Q])
	end
end

return Reserva
