--!nonstrict
--[[
	Monta o modelo 3D de cada animal com peças. A aparência vem do campo V de cada entrada em Animais.luau:
	  T = tipo de corpo · c1/c2/c3 = cores · Extra e ExtraCabeca = acessórios · demais campos = proporções.
	O animal olha para -Z. As partes ficam soldadas na "Raiz"; mexa só nela.
	Corpos, acessórios e ferramentas ficam na pasta Animal.
]]
local Animais = require(script.Parent.Animais)
local Mutacoes = require(script.Parent.Mutacoes)
local Raridades = require(script.Parent.Raridades)
local Pasta = script.Parent.Animal
local Ferramentas = require(Pasta.Ferramentas)
local Corpos = require(Pasta.Corpos)
require(Pasta.Acessorios)

local ConstrutorAnimal = {}
local V3 = Vector3.new

local ESCALA_RARIDADE = { comum = 0.78, incomum = 0.86, raro = 0.95, epico = 1.04, lendario = 1.12, mitico = 1.2, divino = 1.28, secreto = 1.42, primordial = 1.6 }

local FX_MUTACAO = {
	dourada = { "brilho", "#FFE27A", "#FFC61A" },
	diamante = { "brilho", "#E8FDFF", "#8EF3FF" },
	arcoiris = { "brilho", "#FF7AD9", "#7AF0FF" },
	sombria = { "trevas", "#3A1A66", "#140826" },
	eletrica = { "raios", "#FFF36B", "#FFFFFF" },
	estelar = { "estrelas", "#C9C2FF", "#FFFFFF" },
	congelada = { "neve", "#FFFFFF", "#BDEBFF" },
	sangrenta = { "trevas", "#8A1020", "#30060C" },
}

function ConstrutorAnimal.Escala(animalId: string, fator: number?): number
	local animal = Animais.PorId[animalId]
	local e = ESCALA_RARIDADE[animal.Raridade] * (animal.V.escala or 1)
	return e * math.clamp((fator or 1) ^ 0.38, 0.8, 1.5)
end

-- Remove as peças menores até caber no limite.
local function simplificar(modelo: Model, maximo: number)
	local lista = {}
	for _, p in modelo:GetChildren() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local a, b, c = p.Size.X, p.Size.Y, p.Size.Z
			-- os olhos valem mais do que o tamanho deles: sem olhos o bicho vira um tijolo
			local peso = if p.Name == "Olho" then 9 elseif p.Name == "Pupila" then 5 elseif p.Name == "Astro" then 0.3 else 1
			table.insert(lista, { P = p, Area = peso * a * b * c / math.min(a, b, c) })
		end
	end
	if #lista <= maximo then
		return
	end
	table.sort(lista, function(x, y)
		return x.Area > y.Area
	end)
	for i = maximo + 1, #lista do
		lista[i].P:Destroy()
	end
end

-- mede a caixa em volta do modelo (elipses contam como elipses, não como blocos)
local function medir(modelo: Model, comAstros: boolean): (Vector3, Vector3)
	local x0, y0, z0, x1, y1, z1 = math.huge, math.huge, math.huge, -math.huge, -math.huge, -math.huge
	for _, p in modelo:GetChildren() do
		if p:IsA("BasePart") and p.Transparency < 1 and (comAstros or p.Name ~= "Astro") then
			local px, py, pz, a, b, c, d, e, f, g, h, i = p.CFrame:GetComponents()
			local s = p.Size
			local sx, sy, sz = s.X / 2, s.Y / 2, s.Z / 2
			local mx, my, mz
			if p.Name == "elip" or p:FindFirstChildOfClass("SpecialMesh") then
				mx = math.sqrt((a * sx) ^ 2 + (b * sy) ^ 2 + (c * sz) ^ 2)
				my = math.sqrt((d * sx) ^ 2 + (e * sy) ^ 2 + (f * sz) ^ 2)
				mz = math.sqrt((g * sx) ^ 2 + (h * sy) ^ 2 + (i * sz) ^ 2)
			else
				mx = math.abs(a) * sx + math.abs(b) * sy + math.abs(c) * sz
				my = math.abs(d) * sx + math.abs(e) * sy + math.abs(f) * sz
				mz = math.abs(g) * sx + math.abs(h) * sy + math.abs(i) * sz
			end
			x0, y0, z0 = math.min(x0, px - mx), math.min(y0, py - my), math.min(z0, pz - mz)
			x1, y1, z1 = math.max(x1, px + mx), math.max(y1, py + my), math.max(z1, pz + mz)
		end
	end
	return V3(x0, y0, z0), V3(x1, y1, z1)
end

-- quantas peças cada nível de detalhe costuma usar
local function nivel(maximo: number?): number
	if not maximo or maximo >= 400 then
		return 3
	end
	return if maximo >= 130 then 2 elseif maximo >= 36 then 1 else 0
end

--[[ opcoes: Escala (fixa), Fator (tamanho sorteado), Silhueta (tudo escuro), SemParticulas,
	Maximo (limite de peças; escolhe o nível de detalhe) ou Detalhe (0 a 3, direto) ]]
function ConstrutorAnimal.Criar(animalId: string, mutacao: string?, opcoes): Model
	opcoes = opcoes or {}
	local animal = Animais.PorId[animalId]
	assert(animal, "animal desconhecido: " .. tostring(animalId))
	if mutacao and not Mutacoes.PorId[mutacao] then
		mutacao = nil
	end
	local modelo = Instance.new("Model")
	modelo.Name = animalId
	local raiz = Instance.new("Part")
	raiz.Name = "Raiz"
	raiz.Size = V3(1, 1, 1)
	raiz.Transparency = 1
	raiz.Anchored = true
	raiz.CanCollide, raiz.CanTouch, raiz.CanQuery = false, false, false
	raiz.CastShadow = false
	raiz.CFrame = CFrame.new()
	raiz.Parent = modelo
	modelo.PrimaryPart = raiz

	local semente = 7
	for i = 1, #animalId do
		semente = (semente * 31 + string.byte(animalId, i)) % 1000003
	end
	local d = animal.V
	local ctx = setmetatable({
		Modelo = modelo,
		Raiz = raiz,
		Junta = { Parte = raiz },
		Escala = opcoes.Escala or ConstrutorAnimal.Escala(animalId, opcoes.Fator),
		Mutacao = mutacao,
		Silhueta = opcoes.Silhueta == true,
		SemParticulas = opcoes.SemParticulas == true,
		Q = opcoes.Detalhe or nivel(opcoes.Maximo),
		Rnd = Random.new(semente),
		Tex = "mosaico",
		D = d,
		K = 0.8,
		Porte = 4,
		Dorso = V3(0, 1, 0),
		Centro = V3(0, 0, 0),
	}, Ferramentas.Ctx)

	local topo = Corpos[d.T](ctx, d)
	ctx:vestir(d.Extra, topo)
	if mutacao then
		local fx = FX_MUTACAO[mutacao]
		ctx:particula(fx[1], fx[2], fx[3])
	end

	local minimo, maximo = medir(modelo, false)
	local raio = (maximo - minimo).Magnitude / 2
	if d.Extra and (table.find(d.Extra, "aneis") or table.find(d.Extra, "orbitas")) then
		local a, b = medir(modelo, true)
		raio = math.max(raio, (b - a).Magnitude / 2 * 0.74)
	end
	modelo:SetAttribute("Chao", -minimo.Y)
	modelo:SetAttribute("Topo", maximo.Y)
	modelo:SetAttribute("Raio", raio)
	modelo:SetAttribute("Centro", (maximo + minimo) / 2)
	if opcoes.Maximo then
		simplificar(modelo, opcoes.Maximo)
	end
	return modelo
end

-- Raio do animal na escala 1 (monta uma vez e guarda). Serve para caber certinho em cada lugar.
local raios: { [string]: number } = {}
function ConstrutorAnimal.RaioBase(animalId: string): number
	if not raios[animalId] then
		local m = ConstrutorAnimal.Criar(animalId, nil, { Escala = 1, SemParticulas = true, Detalhe = 2 })
		raios[animalId] = m:GetAttribute("Raio")
		m:Destroy()
	end
	return raios[animalId]
end

function ConstrutorAnimal.CorRaridade(animalId: string): Color3
	return Raridades.PorId[Animais.PorId[animalId].Raridade].Cor
end

return ConstrutorAnimal
