--!nonstrict
--[[
	CENÁRIO: troca os blocos do mapa pelas malhas do catálogo (Compartilhado.Cenario).

	O mapa salvo só tem blocos, que servem de reserva e de colisão. Os grupos marcados com o atributo "Cen" dizem
	quais malhas entram no lugar deles. Aqui cada grupo vira uma "vaga" com o detalhe escolhido pela distância até a
	câmera, o personagem ou o ponto em foco (onde a isca vai cair):
	  perto → modelo cheio · médio → modelo leve · longe → volta aos blocos (paredões ganham uma versão bem simples).
	Tudo entra aos poucos, do mais perto para o mais longe, com um teto de tempo por quadro.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Catalogo = require(C.Cenario)
local Fabrica = require(C.Fabrica)

local vec = vector.create
local eu = Players.LocalPlayer
local celular = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local Cenario = { Tintas = {} :: { [string]: (BasePart, Instance) -> () } }

-- distância até onde valem o detalhe de perto e o do meio
local PERTO, MEIO = if celular then 120 else 170, if celular then 240 else 520
local ALTO, BAIXO = if celular then 1 else 2, 1
local TEMPO = if celular then 0.0015 else 0.0025 -- segundos por quadro para clonar peças
local PEDIDOS = if celular then 4 else 6 -- moldes na fila da Fábrica ao mesmo tempo
local FUNDO = { parede = true } -- tipos que têm uma versão para muito longe
local SEMPRE = { nuvem = true, planeta = not celular, vulcao = not celular, templo = not celular, castelogelo = not celular } -- silhuetas que nunca voltam a ser bloco
local SEM_SOMBRA = { capim = true, flor = true, concha = true, estrela = true, espuma = true, duna = true, vaga = true, pocalava = true, placagelo = true, estrelinha = true, nuvem = true, voragem = true, leira = true, trilha = true, deck = true, calcada = true }
local UV = { parede = 0.11, cais = 0.14, naviopirata = 0.12, templo = 0.1, vulcao = 0.07, castelogelo = 0.1, celeiro = 0.13, casa = 0.14 }

local vagas: { any } = {}
local grupos: { [Instance]: any } = {}
local moldes: { [string]: any } = {} -- chave → pedido na Fábrica
local pedindo = 0
local ouvintes: { (Instance, { BasePart }?) -> () } = {}
local espera: { any } = {}
local foco: Vector3? = nil
local seguros = 0
local pronto = false

-- LER AS MARCAS --------------------------------------------------------------------------------------------------------
local function numeros(s: string): { number }
	local t = string.split(s, ",")
	for i, x in t do
		t[i] = tonumber(x) :: any
	end
	return t :: any
end
local function ler(linha: string)
	local f = string.split(linha, ";")
	local n = numeros(f[8])
	local e = numeros(f[5])
	return {
		Tipo = f[1], V = tonumber(f[2]) or 1, Longe = f[6] == "1",
		C = if f[3] == "" then {} else string.split(f[3], "|"), P = if f[4] == "" then {} else string.split(f[4], ","),
		S = if #e == 3 then Vector3.new(e[1], e[2], e[3]) else Vector3.new(e[1], e[1], e[1]),
		Tinta = if f[7] == "" then nil else f[7],
		CF = CFrame.new(n[1], n[2], n[3], n[4], n[5], n[6], n[7], n[8], n[9], n[10], n[11], n[12]),
		Chave = table.concat({ f[1], f[2], f[3], f[4] }, ";"),
	}
end

local function novaVaga(grupo, marcas)
	local lo, hi = vec(1e9, 1e9, 1e9), vec(-1e9, -1e9, -1e9)
	for _, m in marcas do
		local p = m.CF.Position
		local r = if m.Tipo == "parede" then 18 else 5
		local v = vec(p.X, p.Y, p.Z)
		lo, hi = vector.min(lo, v - vec(r, 0, r)), vector.max(hi, v + vec(r, r, r))
	end
	local v = { G = grupo, M = marcas, Lo = lo, Hi = hi, D = 1e9, Tem = nil, Pecas = nil, Guardadas = {}, Fundo = FUNDO[marcas[1].Tipo], Sempre = SEMPRE[marcas[1].Tipo], Longe = marcas[1].Longe }
	grupo.Vagas += 1
	table.insert(vagas, v)
end

local function achar(mapa: Instance)
	local conta = 0
	for _, i in mapa:GetDescendants() do
		local texto = i:GetAttribute("Cen")
		if texto then
			local g = { I = i, Vagas = 0, Vestidas = 0 }
			grupos[i] = g
			if i:IsA("Model") and (i:GetAttribute("Girar") or i:GetAttribute("Flutua")) then
				-- quem se move leva as malhas junto; o pivô fica fixo para não mudar quando as peças trocarem
				if not i.PrimaryPart then
					i.WorldPivot = i:GetPivot()
				end
				g.Pivo = i:GetPivot()
			end
			local marcas = {}
			for linha in string.gmatch(texto, "[^\n]+") do
				table.insert(marcas, ler(linha))
			end
			if marcas[1].Tipo == "parede" then
				for _, m in marcas do -- cada pedaço de paredão escolhe o próprio detalhe
					novaVaga(g, { m })
				end
			else
				novaVaga(g, marcas)
			end
			conta += 1
			if conta % 300 == 0 then
				task.wait()
			end
		end
	end
end

-- MOLDES -----------------------------------------------------------------------------------------------------------------
local function chaveDe(m, q: number): string
	return m.Chave .. ";" .. q
end
local function pedir(m, q: number, prioridade: number?)
	local chave = chaveDe(m, q)
	local p = moldes[chave]
	if not p then
		p = Fabrica.Molde("cen;" .. chave, prioridade or 3, function()
			return Catalogo.Modelar(m.Tipo, m.V, q, m.C, m.P)
		end, { Uv = UV[m.Tipo] or 0.18, Fixo = true })
		moldes[chave] = p
		pedindo += 1
		Fabrica.Quando(p, function()
			pedindo -= 1
		end)
	end
	return p
end

-- TROCAR -------------------------------------------------------------------------------------------------------------------
local function avisar(g, pecas)
	for _, fn in ouvintes do
		fn(g.I, pecas)
	end
end

-- quais blocos somem: os que não têm nada pendurado (texto, luz, fumaça, botão) nem pedem para ficar
local function separar(g)
	local fora, some = {}, {}
	local primeira = if g.I:IsA("Model") then g.I.PrimaryPart else nil
	for _, b in g.I:GetDescendants() do
		if b:IsA("BasePart") and not b:IsA("MeshPart") and b.Transparency < 0.99 and #b:GetChildren() == 0 and not (b:GetAttribute("Fica") or b:GetAttribute("Lampiao") or b:GetAttribute("Pulsa")) then
			if b.CanCollide or b == primeira then
				table.insert(some, { P = b, T = b.Transparency, S = b.CastShadow })
			else
				table.insert(fora, { P = b, Pai = b.Parent })
			end
		end
	end
	g.Fora, g.Some = fora, some
end
local function blocos(g, mostrar: boolean)
	if g.I:IsA("BasePart") or g.Escondido == not mostrar then
		return -- peça marcada sozinha: quem cuida é o ouvinte
	end
	g.Escondido = not mostrar
	if not g.Fora then
		separar(g)
	end
	for _, b in g.Fora do
		b.P.Parent = if mostrar then b.Pai else nil
	end
	for _, b in g.Some do
		b.P.Transparency = if mostrar then b.T else 1
		b.P.CastShadow = mostrar and b.S
	end
end

local function montar(v, q: number)
	local pecas = {}
	local g = v.G
	local giro = if g.Pivo then g.I:GetPivot() * g.Pivo:Inverse() else nil
	for _, m in v.M do
		local nome = if m.Tinta and string.sub(m.Tinta, 1, 1) == "@" then string.sub(m.Tinta, 2) else nil
		local cor = if m.Tinta and not nome then Color3.fromHex(m.Tinta) else nil
		local molde = moldes[chaveDe(m, q)].Molde
		for i, p in Fabrica.Clonar(molde, if giro then giro * m.CF else m.CF, m.S, nil, true, cor) do
			if SEM_SOMBRA[m.Tipo] or (celular and p.Size.Magnitude < 9) then
				p.CastShadow = false
			end
			if nome and molde.Pecas[i].Tinge then
				p.Name = nome
			end
			table.insert(pecas, p)
		end
	end
	return pecas
end
local function guardar(v)
	local g = v.G
	if g.Pivo then
		-- quem se move não reaproveita: a pose guardada ficaria velha
		for _, p in v.Pecas do
			p:Destroy()
		end
	else
		for _, p in v.Pecas do
			p.Parent = nil
		end
		v.Guardadas[v.Tem] = v.Pecas
	end
	v.Pecas = nil
end
local function trocar(v, q: number?)
	local g = v.G
	local antes = v.Pecas
	if q then
		local pecas = v.Guardadas[q] or montar(v, q)
		v.Guardadas[q] = nil
		for _, p in pecas do
			local pintar = Cenario.Tintas[p.Name]
			if pintar then
				pintar(p, g.I)
			end
			p.Parent = g.I
		end
		if antes then
			guardar(v)
		else
			g.Vestidas += 1
		end
		v.Pecas, v.Tem = pecas, q
		if g.Vestidas == g.Vagas then
			blocos(g, false)
		end
	elseif antes then
		blocos(g, true)
		guardar(v)
		g.Vestidas -= 1
		v.Tem = nil
	end
	avisar(g, v.Pecas)
end

-- ESCOLHER -------------------------------------------------------------------------------------------------------------------
local function quer(v): number?
	-- 8% de folga para não ficar trocando na divisa
	local f = if v.Tem == nil then 1 else 1.08
	local d = v.D
	if v.Fundo then
		local q = if d < PERTO * f then ALTO elseif d < MEIO * f then ALTO - 1 else 0
		return math.max(if v.Longe then q - 1 else q, 0)
	elseif d < PERTO * f then
		return if v.Longe then BAIXO else ALTO
	elseif d < MEIO * f or v.Sempre then
		return BAIXO
	end
	return nil
end

local indice = 0
local function medir(quantos: number)
	local cam = workspace.CurrentCamera.CFrame.Position
	local pontos = { vec(cam.X, cam.Y, cam.Z) }
	local raiz = eu.Character and eu.Character.PrimaryPart
	if raiz then
		local p = raiz.Position
		table.insert(pontos, vec(p.X, p.Y, p.Z))
	end
	if foco then
		table.insert(pontos, vec(foco.X, foco.Y, foco.Z))
	end
	local zero = vector.zero
	for _ = 1, math.min(quantos, #vagas) do
		indice = indice % #vagas + 1
		local v = vagas[indice]
		local d = 1e9
		for _, p in pontos do
			d = math.min(d, vector.magnitude(vector.max(v.Lo - p, p - v.Hi, zero)))
		end
		v.D = d
		v.Quer = quer(v)
		if v.Quer ~= v.Tem and not v.NaFila and not v.Morta then
			v.NaFila = true
			table.insert(espera, v)
		end
	end
end

-- devolve "pronto", "falta" (molde ainda não saiu) ou "morto" (a Fábrica não conseguiu)
local function moldesDe(v, q: number): string
	local estado = "pronto"
	for _, m in v.M do
		local p = moldes[chaveDe(m, q)]
		if not p and pedindo < PEDIDOS then
			p = pedir(m, q, if v.D < PERTO then 2 else 3) -- o que está à vista passa na frente
		end
		if not p or p.Estado == "fila" or p.Estado == "fazendo" then
			estado = "falta"
		elseif p.Estado == "falhou" then
			return "morto"
		end
	end
	return estado
end

local vezes = 0
local function andar()
	if #espera == 0 then
		return
	end
	vezes += 1
	if vezes % 12 == 1 then
		table.sort(espera, function(a, b)
			return a.D * (if a.Sempre then 0.3 else 1) < b.D * (if b.Sempre then 0.3 else 1)
		end)
	end
	local limite = os.clock() + TEMPO * Fabrica.Folga
	local i, olhadas = 1, 0
	while i <= #espera and olhadas < 90 and os.clock() < limite do
		local v = espera[i]
		olhadas += 1
		local q = v.Quer
		local estado = if q == v.Tem or v.Morta then "saiu" elseif q == nil or v.Guardadas[q] then "pronto" else moldesDe(v, q)
		if estado == "falta" then
			i += 1
			continue
		elseif estado == "morto" then
			v.Morta = true
		elseif estado == "pronto" then
			trocar(v, q)
		end
		v.NaFila = false
		table.remove(espera, i)
	end
end

-- AQUECER: sem nada na fila, vai preparando os moldes do resto do mapa para o voo da isca não pegar ninguém de calças curtas
local proxima = 0
local function aquecer()
	while proxima < #vagas and pedindo < PEDIDOS do
		proxima += 1
		local v = vagas[proxima]
		local q = if v.Longe then BAIXO else ALTO
		for _, m in v.M do
			if v.Fundo and v.Longe then
				q = math.max(ALTO - 1, 0)
			end
			pedir(m, q, 4)
		end
	end
end

-- PARA OS OUTROS MÓDULOS --------------------------------------------------------------------------------------------------
-- ponto que também conta como "perto" (onde a isca vai cair); nil = só câmera e personagem
function Cenario.Foco(ponto: Vector3?)
	foco = ponto
end
-- as cinemáticas param as trocas para nada mudar no meio da cena
function Cenario.Segurar(sim: boolean)
	seguros = math.max(0, seguros + (if sim then 1 else -1))
end
-- fn(grupo, peças) quando um grupo ganha malhas; peças = nil quando volta aos blocos
function Cenario.Ouvir(fn: (Instance, { BasePart }?) -> ())
	table.insert(ouvintes, fn)
end
-- "Foto" de uma parte do mapa (nome do filho de Mapa.Oceano) para uma moldura: entra o que mais aparece da câmera dada
local TETO = if celular then 22000 else 70000 -- triângulos por foto
function Cenario.Foto(nome: string, moldura: ViewportFrame, cam: CFrame, meioAngulo: number)
	local mapa = workspace:FindFirstChild("Mapa")
	local origem = mapa and mapa:FindFirstChild("Oceano") and mapa.Oceano:FindFirstChild(nome)
	if not origem then
		return
	end
	local lista = {}
	for _, v in vagas do
		if v.G.I:IsDescendantOf(origem) then
			for _, m in v.M do
				local p = cam:PointToObjectSpace(m.CF.Position)
				local r = (if m.Tipo == "parede" then 20 else 7) * math.max(m.S.X, m.S.Y, m.S.Z)
				local d = math.max(-p.Z, 1)
				if -p.Z > -r and math.abs(p.X) - r < d * math.tan(math.rad(meioAngulo)) * 1.9 then
					table.insert(lista, { M = m, D = d, K = r / d })
				end
			end
		end
	end
	table.sort(lista, function(a, b)
		return a.K > b.K
	end)
	local gasto = 0
	for i = 1, math.min(#lista, 260) do
		local m, d = lista[i].M, lista[i].D
		local q = if m.Tipo == "parede" and d > 110 then 0 else BAIXO
		local pedido = moldes[chaveDe(m, q)]
		if not pedido or pedido.Estado ~= "pronto" then
			local outro = moldes[chaveDe(m, ALTO)]
			pedido = if outro and outro.Estado == "pronto" then outro else pedir(m, q, 2)
		end
		Fabrica.Quando(pedido, function(molde)
			if not molde or gasto > TETO or not moldura.Parent then
				return
			end
			local cor = if m.Tinta then (if string.sub(m.Tinta, 1, 1) == "@" then Color3.fromRGB(176, 112, 60) else Color3.fromHex(m.Tinta)) else nil
			for k, p in Fabrica.Clonar(molde, m.CF, m.S, moldura, true, cor) do
				p.CastShadow = false
				gasto += molde.Pecas[k].Tri
			end
		end)
	end
end
-- quanto do que está por perto já ficou pronto, de 0 a 1
function Cenario.Progresso(raio: number): number
	local tem, total = 0, 0
	for _, v in vagas do
		if v.D < raio then
			total += 1
			if v.Tem or v.Morta or Fabrica.Modo == "nenhum" then
				tem += 1
			end
		end
	end
	return if total == 0 then (if pronto then 1 else 0) else tem / total
end
function Cenario.Contas()
	local n, falta = 0, #espera
	for _, v in vagas do
		if v.Pecas then
			n += #v.Pecas
		end
	end
	return { Vagas = #vagas, Pecas = n, Falta = falta, Pedindo = pedindo, Aquecidas = proxima }
end

function Cenario.Iniciar()
	achar(workspace:WaitForChild("Mapa"))
	pronto = true
end
-- começa a trocar (depois que os outros módulos já olharam o mapa)
function Cenario.Comecar()
	medir(#vagas)
	local porQuadro = math.ceil(#vagas / 14)
	RunService.Heartbeat:Connect(function()
		if Fabrica.Modo == "nenhum" or Fabrica.Modo == "testando" then
			return
		end
		medir(porQuadro)
		if seguros == 0 then
			andar()
		end
		if #espera == 0 and pedindo == 0 then
			aquecer()
		end
	end)
end

return Cenario
