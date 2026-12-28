--!nonstrict
--[[
	Monta o modelo 3D de cada animal. A aparência vem do campo V de cada entrada em Animais.luau:
	  T = tipo de corpo · c1/c2/c3 = cores · Extra e ExtraCabeca = acessórios · demais campos = proporções.
	A escultura (triângulos) fica na pasta Animal, quem a transforma em MeshPart é a Fabrica.

	Criar() devolve o modelo na hora, já com raiz, medidas e atributos. Se o molde ainda não existe, as peças
	entram sozinhas quando ele ficar pronto (atributo "Pronto"). O animal olha para -Z; mova só a raiz.
]]
local Animais = require(script.Parent.Animais)
local Animal = require(script.Parent.Animal)
local Fabrica = require(script.Parent.Fabrica)
local Medidas = require(script.Parent.Animal.Medidas)
local Mutacoes = require(script.Parent.Mutacoes)
local Pintura = require(script.Parent.Animal.Pintura)
local Raridades = require(script.Parent.Raridades)
local Reserva = require(script.Parent.Reserva)

local ConstrutorAnimal = {}
local V3, CF = Vector3.new, CFrame.new
local celular = game:GetService("UserInputService").TouchEnabled and not game:GetService("UserInputService").KeyboardEnabled

-- tamanho em studs (raio) por raridade
local RAIO_RARIDADE = { comum = 2.7, incomum = 3, raro = 3.3, epico = 3.6, lendario = 4, mitico = 4.4, divino = 4.7, secreto = 5.2, primordial = 5.8 }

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
local PARTICULAS = {
	brilho = { Tex = "sparkles_main", Taxa = 5, Vida = { 0.8, 1.4 }, Vel = { 0.4, 1.2 }, Tam = 0.5, Luz = 1 },
	fogo = { Tex = "fire_main", Taxa = 12, Vida = { 0.5, 0.9 }, Vel = { 2, 4 }, Tam = 1.5, Luz = 1, Subir = true },
	bolhas = { Tex = "sparkles_main", Taxa = 4, Vida = { 1.2, 2 }, Vel = { 1, 2 }, Tam = 0.35, Luz = 0.4, Subir = true },
	neve = { Tex = "sparkles_main", Taxa = 6, Vida = { 1.2, 2 }, Vel = { 0.5, 1 }, Tam = 0.3, Luz = 0.6 },
	raios = { Tex = "sparkles_main", Taxa = 14, Vida = { 0.15, 0.35 }, Vel = { 3, 6 }, Tam = 0.6, Luz = 1 },
	trevas = { Tex = "smoke_main", Taxa = 6, Vida = { 1, 1.8 }, Vel = { 0.6, 1.4 }, Tam = 2.2, Luz = 0, Subir = true },
	estrelas = { Tex = "sparkles_main", Taxa = 8, Vida = { 1, 2 }, Vel = { 0.3, 0.8 }, Tam = 0.7, Luz = 1 },
}
local COR_FX = { brilho = "#FFFFFF", fogo = "#FF9A2E", bolhas = "#CFF6FF", neve = "#FFFFFF", raios = "#FFF36B", trevas = "#2A1040", estrelas = "#FFFFFF" }

-- TAMANHOS --------------------------------------------------------------------------------------------------------
-- Raio do animal na escala 1. Serve para caber certinho em cada lugar.
function ConstrutorAnimal.RaioBase(animalId: string): number
	return Medidas[animalId][7]
end
function ConstrutorAnimal.Escala(animalId: string, fator: number?): number
	local animal = Animais.PorId[animalId]
	local raio = RAIO_RARIDADE[animal.Raridade] * (animal.V.escala or 1)
	return raio * math.clamp((fator or 1) ^ 0.38, 0.8, 1.5) / Medidas[animalId][7]
end
function ConstrutorAnimal.CorRaridade(animalId: string): Color3
	return Raridades.PorId[Animais.PorId[animalId].Raridade].Cor
end

-- MOLDES ---------------------------------------------------------------------------------------------------------------
-- leva uma malha para o espaço de outro quadro
local function mover(m, q)
	local o, x, y, z = q[1], q[2], q[3], q[4]
	local P, N = m.P, m.N
	for i = 1, m.nP do
		local p = P[i]
		P[i] = o + x * p.x + y * p.y + z * p.z
	end
	for i = 1, m.nN do
		local n = N[i]
		N[i] = x * n.x + y * n.y + z * n.z
	end
end

--[[ Junta malhas para gastar menos peças. Longe (q <= 1) e em fotos, tudo que é opaco vira uma peça só por junta;
	parado = true ainda solda todas as juntas numa só. ]]
local function agrupar(e, q: number, parado: boolean)
	local grupos = {} -- { Junta (índice), Nome, Malha }
	local indice, mundo = {}, {}
	for i, j in e.Juntas do
		indice[j] = i
		mundo[j] = if j.Pai then Animal.Dentro(mundo[j.Pai], j.Quadro) else j.Quadro
	end
	local enxuto = q <= 1 or parado or (celular and q == 2)
	local porChave, ordem = {}, {}
	for i, j in e.Juntas do
		local tecido, liso = 0, 0
		for nome, m in j.Malhas do
			if nome == "Fabric" then
				tecido += m.nT
			elseif nome ~= "Neon" and not Fabrica.Vidro(nome) then
				liso += m.nT
			end
		end
		for nome, m in j.Malhas do
			if m.nT == 0 then
				continue
			end
			local novo = nome
			if enxuto then
				if Fabrica.Vidro(nome) then
					novo = "Glass0.35"
				elseif nome ~= "Neon" and (nome ~= "Glass0" or q <= 1 or parado) then
					novo = if tecido > liso and not parado then "Fabric" else "SmoothPlastic"
				end
			end
			local casa = i
			if parado then
				casa = 1
				if j.Pai then
					mover(m, mundo[j])
				end
			end
			local chave = casa .. novo
			local g = porChave[chave]
			if g then
				g.Malha:Somar(m)
			else
				g = { Junta = casa, Nome = novo, Malha = m }
				porChave[chave] = g
				table.insert(ordem, g)
			end
			Animal.Pausa()
		end
	end
	-- a ordem de "pairs" não é garantida: as maiores primeiro, sempre igual
	table.sort(ordem, function(a, b)
		return if a.Malha.nT == b.Malha.nT then a.Junta .. a.Nome < b.Junta .. b.Nome else a.Malha.nT > b.Malha.nT
	end)
	for i, j in e.Juntas do
		if parado and i > 1 then
			break
		end
		grupos[i] = { Nome = j.Nome, Pai = if j.Pai then indice[j.Pai] else 0, Quadro = j.Quadro }
	end
	return ordem, grupos
end

local function quadro(q): CFrame
	local function v(a)
		return V3(a.x, a.y, a.z)
	end
	return CFrame.fromMatrix(v(q[1]), v(q[2]), v(q[3]), v(q[4]))
end

local function pedir(animalId: string, mutacao: string?, q: number, parado: boolean, prioridade: number)
	local chave = `{animalId}|{mutacao or ""}|{q}{if parado then "P" else ""}`
	return Fabrica.Pedir(chave, prioridade, function(p)
		local ficha = Animais.PorId[animalId].V
		local e = Animal.Modelar(animalId, ficha, q)
		local malhas, juntas = agrupar(e, q, parado)
		local molde = { Pecas = {}, Juntas = {}, Luzes = {}, Fx = {}, Pontos = {} }
		if q >= 2 and not parado then
			for _, g in malhas do
				local base = quadro(Animal.Mundo(e.Juntas[g.Junta]))
				for i = 1, g.Malha.nP, math.max(1, g.Malha.nP // 40) do
					local v = g.Malha.P[i]
					table.insert(molde.Pontos, base * V3(v.x, v.y, v.z))
				end
			end
		end
		for i, j in juntas do
			molde.Juntas[i] = { Nome = j.Nome, Pai = j.Pai, Rel = quadro(j.Quadro), Pecas = {} }
		end
		for _, f in e.Fx do
			if f[1] == "luz" then
				table.insert(molde.Luzes, { Pos = quadro(Animal.Mundo(f[2])) * V3(f[3].x, f[3].y, f[3].z), Cor = Color3.new(f[4].x, f[4].y, f[4].z), Alcance = f[5] })
			else
				table.insert(molde.Fx, f[1])
			end
		end
		local tinta = mutacao and Pintura[mutacao]
		for _, g in malhas do
			local fixo = g.Nome == "Glass0" or Fabrica.Vidro(g.Nome)
			local o = { Uv = q >= 2 and not parado }
			local nome = g.Nome
			if tinta and not fixo then
				o.Cor, o.PorLugar = tinta.Cor, tinta.PorLugar
				if nome ~= "Neon" then
					o.Reflexo = tinta.Reflexo
					nome = tinta.Material or nome
				end
			end
			local casa = molde.Juntas[g.Junta]
			Fabrica.Produzir(p, g.Malha, nome, o, function(peca)
				table.insert(casa.Pecas, peca)
				table.insert(molde.Pecas, peca)
			end)
		end
		return molde
	end)
end

--[[ Deixa um molde pronto antes de precisar. q = detalhe; prioridade 1 = urgente.
	parado = para fotos e bichos distantes (não anima, gasta menos) ]]
function ConstrutorAnimal.Preparar(animalId: string, mutacao: string?, q: number, prioridade: number?, parado: boolean?)
	return pedir(animalId, mutacao, q, parado == true, prioridade or 2)
end
-- Espera o molde (no máximo "tempo" segundos). Devolve true se ele está pronto.
function ConstrutorAnimal.Esperar(animalId: string, mutacao: string?, q: number, tempo: number): boolean
	local p = pedir(animalId, mutacao, q, false, 1)
	return Fabrica.Esperar(p, tempo) ~= nil or p.Estado == "falhou"
end
-- Melhor detalhe já pronto, até q (nil = nenhum ainda)
function ConstrutorAnimal.MelhorPronto(animalId: string, mutacao: string?, q: number): number?
	if Fabrica.Modo == "nenhum" then
		return q
	end
	for i = q, 0, -1 do
		if Fabrica.Pronto(`{animalId}|{mutacao or ""}|{i}`) then
			return i
		end
	end
	return nil
end
-- Pontos espalhados pela superfície, vistos da raiz na escala 1 (as estrelas da constelação do Big Bang)
function ConstrutorAnimal.Pontos(animalId: string, mutacao: string?): { Vector3 }?
	for i = 3, 0, -1 do
		local molde = Fabrica.Pronto(`{animalId}|{mutacao or ""}|{i}`)
		if molde then
			return molde.Pontos
		end
	end
	return nil
end

-- MONTAGEM ---------------------------------------------------------------------------------------------------------------
local EIXO = Instance.new("Part")
EIXO.Name = "Eixo"
EIXO.Size = V3(0.2, 0.2, 0.2)
EIXO.Transparency = 1
EIXO.CanCollide, EIXO.CanTouch, EIXO.CanQuery = false, false, false
EIXO.Massless = true
EIXO.CastShadow = false

local function soldar(base: BasePart, p: BasePart, rel: CFrame, junta: string?)
	local s = Instance.new("Weld")
	s.Name = "Solda"
	s.Part0, s.Part1, s.C0 = base, p, rel
	if junta then
		s:SetAttribute("Junta", junta)
	end
	s.Parent = p
end

local SOMBRA = Color3.fromRGB(9, 9, 14)
local function vestir(modelo: Model, molde, escala: number, silhueta: boolean, sombra: boolean)
	local raiz = modelo.PrimaryPart :: BasePart
	local eixos = {}
	for i, j in molde.Juntas do
		local eixo = raiz
		if j.Pai > 0 then
			eixo = EIXO:Clone()
			local base = eixos[j.Pai]
			local rel = CF(j.Rel.Position * escala) * j.Rel.Rotation
			eixo.CFrame = base.CFrame * rel
			soldar(base, eixo, rel, j.Nome)
			eixo.Parent = modelo
		end
		eixos[i] = eixo
		for _, d in j.Pecas do
			local p = d.Parte:Clone()
			local rel = CF(d.Pos * escala)
			p.Size = d.Tam * escala
			p.CFrame = eixo.CFrame * rel
			if silhueta then
				p.Color = SOMBRA
				p.Material = Enum.Material.SmoothPlastic
				p.Reflectance = 0
				p.CastShadow = false
			elseif not sombra then
				p.CastShadow = false
			end
			soldar(eixo, p, rel)
			p.Parent = modelo
		end
	end
end

local function particula(raiz: BasePart, tipo: string, cor, cor2, e: number)
	local d = PARTICULAS[tipo]
	if not d then
		return
	end
	local function hex(c)
		return if type(c) == "string" then Color3.fromHex(c) else c
	end
	cor = hex(cor or COR_FX[tipo])
	local p = Instance.new("ParticleEmitter")
	p.Name = "Fx_" .. tipo
	p.Texture = "rbxasset://textures/particles/" .. d.Tex .. ".dds"
	p.Rate = d.Taxa
	p.Lifetime = NumberRange.new(d.Vida[1], d.Vida[2])
	p.Speed = NumberRange.new(d.Vel[1] * e, d.Vel[2] * e)
	p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, d.Tam * e), NumberSequenceKeypoint.new(1, 0) })
	p.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	p.Color = ColorSequence.new(cor, if cor2 then hex(cor2) else cor)
	p.LightEmission = d.Luz
	p.Rotation = NumberRange.new(0, 360)
	p.RotSpeed = NumberRange.new(-60, 60)
	p.SpreadAngle = if d.Subir then Vector2.new(25, 25) else Vector2.new(180, 180)
	p.EmissionDirection = Enum.NormalId.Top
	p.Parent = raiz
end

--[[ opcoes: Escala (fixa), Fator (tamanho sorteado), Silhueta (tudo escuro), SemParticulas, SemSombra,
	Detalhe (0 a 3), Parado (não anima; para fotos e distância), Prioridade (1 a 3) ]]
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

	local escala = opcoes.Escala or ConstrutorAnimal.Escala(animalId, opcoes.Fator)
	local m = Medidas[animalId]
	modelo:SetAttribute("Chao", -m[2] * escala)
	modelo:SetAttribute("Topo", m[5] * escala)
	modelo:SetAttribute("Raio", m[7] * escala)
	modelo:SetAttribute("Centro", V3(m[1] + m[4], m[2] + m[5], m[3] + m[6]) * (escala / 2))

	local silhueta = opcoes.Silhueta == true
	local q = opcoes.Detalhe or 2
	if not silhueta and not opcoes.SemParticulas then
		local V = animal.V
		for _, lista in { V.Extra or {}, V.ExtraCabeca or {} } do
			for _, nome in lista do
				if string.sub(nome, 1, 3) == "fx_" then
					particula(raiz, string.sub(nome, 4), V.fx1, V.fx2, escala)
				end
			end
		end
		if mutacao then
			local fx = FX_MUTACAO[mutacao]
			particula(raiz, fx[1], fx[2], fx[3], escala)
		end
	end

	-- a silhueta é o mesmo molde, só que pintado de noite
	local pedido = pedir(animalId, mutacao, q, opcoes.Parado == true, opcoes.Prioridade or (if q >= 3 then 1 elseif opcoes.Parado then 3 else 2))
	local morto = false
	if pedido.Estado ~= "pronto" and pedido.Estado ~= "falhou" then
		modelo.Destroying:Connect(function()
			morto = true
		end)
	end
	Fabrica.Quando(pedido, function(molde)
		if morto then
			return
		end
		if molde then
			vestir(modelo, molde, escala, silhueta, not opcoes.SemSombra)
			if not silhueta and not opcoes.SemParticulas then
				for _, l in molde.Luzes do
					local ponto = Instance.new("Attachment")
					ponto.Position = l.Pos * escala
					local luz = Instance.new("PointLight")
					luz.Color, luz.Range, luz.Brightness, luz.Shadows = l.Cor, l.Alcance * math.min(escala, 1.6), 1.2, false
					luz.Parent = ponto
					ponto.Parent = raiz
				end
			end
		else
			Reserva.Montar(modelo, raiz, animalId, mutacao, { Raio = m[7] * escala, Chao = -m[2] * escala, Q = q, Silhueta = silhueta })
		end
		modelo:SetAttribute("Pronto", true)
	end)
	return modelo
end

return ConstrutorAnimal
