--!native
--!nonstrict
--[[
	FÁBRICA: transforma malhas (triângulos com cor em cada canto) em MeshParts de verdade, com a textura dos
	materiais do Roblox. Nada é enviado para o site: a geometria nasce no próprio jogo, com EditableMesh.

	O trabalho entra numa fila e anda um pouquinho por quadro, então nada trava. O resultado de cada pedido é um
	MOLDE (peças prontas para clonar), guardado e reaproveitado por todo mundo que usa o mesmo modelo.

	Fabrica.Modo diz como está funcionando:
	  "testando"  ainda descobrindo o que este servidor permite
	  "conteudo"  malha vira conteúdo fixo da partida (o melhor caso)
	  "direto"    MeshPart ligado direto ao EditableMesh (funciona, mas cabe menos coisa)
	  "nenhum"    a API está desligada: os modelos usam a reserva em blocos. Para ligar num jogo publicado:
	              File > Experience Settings > Security > Allow Mesh / Image APIs
]]
local AssetService = game:GetService("AssetService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Malha = require(script.Parent.Malha)
local Tinta = Malha.Tinta

local vec = vector.create
local V3 = Vector3.new
local celular = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local Fabrica = {
	Modo = "testando",
	Motivo = "",
	Folga = 1, -- multiplica o tempo por quadro (a tela de carregamento aumenta)
	Contas = { Moldes = 0, Pecas = 0, Triangulos = 0, Falhas = 0 },
}

local MAX_TRI = 19000 -- o limite do Roblox é 20.000 triângulos por malha
-- quantos EditableMesh abertos ao mesmo tempo, e quantos triângulos somados neles (a memória para malhas editáveis é curta)
local MAX_VIVOS, MAX_ABERTOS = if celular then 4 else 8, if celular then 24000 else 60000
local GUARDADOS = if celular then 130 else 420 -- moldes na memória; passou disso, sai o que não é usado há mais tempo
-- segundos por quadro conforme a prioridade do pedido (1 = revelação e botões, 2 = perto, 3 = resto, 4 = deixar pronto para depois)
local TEMPO = if celular then { 0.009, 0.0045, 0.003, 0.002 } else { 0.012, 0.006, 0.0045, 0.003 }

-- MATERIAIS: "Fabric", "Neon", "Glass0.35" (o número é a transparência)... -----------------------------------------
local LISOS = { SmoothPlastic = true, Neon = true, Glass = true, ForceField = true }
local materiais: { [string]: { any } } = {}
local function material(nome: string): (Enum.Material, number)
	local m = materiais[nome]
	if not m then
		-- "T_Wood" é madeira modelada quase branca, para ser tingida em cada cópia (ver Fabrica.Clonar)
		local base, t = string.match(string.gsub(nome, "^T_", ""), "^(%a+)([%d%.]*)$")
		local ok, mat = pcall(function()
			return (Enum.Material :: any)[base]
		end)
		m = { if ok and mat then mat else Enum.Material.SmoothPlastic, tonumber(t) or 0 }
		materiais[nome] = m
	end
	return m[1], m[2]
end
local function vidro(nome: string): boolean
	return string.sub(nome, 1, 5) == "Glass" and nome ~= "Glass0"
end
Fabrica.Material, Fabrica.Vidro = material, vidro

-- TESTE: o que o Roblox deixa fazer aqui? ------------------------------------------------------------------------------
local OPCOES = { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise }
local servico = AssetService :: any
local conteudoDe = (Content :: any)
local function virarPeca(em): MeshPart
	local c = conteudoDe.fromObject(em)
	if Fabrica.Modo == "conteudo" then
		c = servico:CreateDataModelContentAsync(c)
	end
	return servico:CreateMeshPartAsync(c, OPCOES)
end
local function testar()
	local ok, erro = pcall(function()
		local em = servico:CreateEditableMesh()
		assert(em, "sem memória para EditableMesh")
		local a, b, c, d = em:AddVertex(V3(0, 1, 0)), em:AddVertex(V3(1, -1, 0)), em:AddVertex(V3(-1, -1, 1)), em:AddVertex(V3(-1, -1, -1))
		em:AddTriangle(a, c, b)
		em:AddTriangle(a, b, d)
		em:AddTriangle(a, d, c)
		em:AddTriangle(b, c, d)
		local certo = false
		for _, modo in { "conteudo", "direto" } do
			local pode, peca = pcall(function()
				local x = conteudoDe.fromObject(em)
				if modo == "conteudo" then
					x = servico:CreateDataModelContentAsync(x)
				end
				return servico:CreateMeshPartAsync(x, OPCOES)
			end)
			if pode and peca then
				peca:Destroy()
				Fabrica.Modo = modo
				certo = true
				break
			end
			Fabrica.Motivo = tostring(peca)
		end
		em:Destroy()
		assert(certo, Fabrica.Motivo)
	end)
	if not ok then
		Fabrica.Modo, Fabrica.Motivo = "nenhum", tostring(erro)
		warn("[Fábrica] malhas desligadas, usando a reserva em blocos: " .. Fabrica.Motivo)
	end
end

-- ASSAR: triângulos → EditableMesh, com o centro da caixa na origem --------------------------------------------------------
-- lista = quais triângulos (nil = de t0 a t1). o: Cor(cor, ponto) → cor, PorLugar, Uv, Branco
local tv, tn, tc, tu = table.create(3), table.create(3), table.create(3), table.create(3)
local function assar(m, lista: { number }?, t0: number, t1: number, o)
	local P, N, C, T = m.P, m.N, m.C, m.T
	local lo, hi = vec(1e9, 1e9, 1e9), vec(-1e9, -1e9, -1e9)
	local vmin, vmax = vector.min, vector.max
	for t = t0, t1 do
		local k = ((if lista then lista[t] else t) - 1) * 9
		local a, b, c = P[T[k + 1]], P[T[k + 2]], P[T[k + 3]]
		lo, hi = vmin(lo, a, b, c), vmax(hi, a, b, c)
	end
	Malha.Pausa()
	local centro = (lo + hi) * 0.5
	local em = servico:CreateEditableMesh()
	if not em then
		return nil
	end
	local vid, nid, cid, uid = {}, {}, {}, {}
	local branco = o.Branco and em:AddColor(Color3.new(1, 1, 1), 1)
	local pintar, porLugar = o.Cor, o.PorLugar
	local uv = o.Uv -- repetições da textura por stud
	local conta = 0
	for t = t0, t1 do
		local k = ((if lista then lista[t] else t) - 1) * 9
		for j = 1, 3 do
			local i = T[k + j]
			local id = vid[i]
			if not id then
				id = em:AddVertex(P[i] - centro)
				vid[i] = id
			end
			tv[j] = id
			i = T[k + 3 + j]
			id = nid[i]
			if not id then
				id = em:AddNormal(N[i])
				nid[i] = id
			end
			tn[j] = id
			if branco then
				tc[j] = branco
			else
				i = T[k + 6 + j]
				local ch = i
				local p
				if porLugar then
					p = P[T[k + 1]]
					ch = i * 64 + math.floor((p.z * 0.12 + p.y * 0.08) * 24) % 64
				end
				id = cid[ch]
				if not id then
					local cor = Tinta.Abrir(C[i])
					if pintar then
						cor = pintar(cor, p)
					end
					id = em:AddColor(Color3.new(cor.x, cor.y, cor.z), 1)
					cid[ch] = id
				end
				tc[j] = id
			end
		end
		local f = em:AddTriangle(tv[1], tv[2], tv[3])
		em:SetFaceNormals(f, tn)
		em:SetFaceColors(f, tc)
		if uv then
			-- textura projetada pelo lado que a face mais olha, a mesma escala em todo o modelo
			local n = N[T[k + 4]]
			local ax, ay, az = math.abs(n.x), math.abs(n.y), math.abs(n.z)
			local eixo = if ax >= ay and ax >= az then 1 elseif ay >= az then 2 else 3
			for j = 1, 3 do
				local i = T[k + j]
				local ch = i * 4 + eixo
				local id = uid[ch]
				if not id then
					local p = P[i]
					id = em:AddUV(if eixo == 1 then Vector2.new(p.z * uv, p.y * uv) elseif eixo == 2 then Vector2.new(p.x * uv, p.z * uv) else Vector2.new(p.x * uv, p.y * uv))
					uid[ch] = id
				end
				tu[j] = id
			end
			em:SetFaceUVs(f, tu)
		end
		conta += 1
		if conta % 48 == 0 then
			Malha.Pausa()
		end
	end
	return em, centro, hi - lo
end

-- NEON não usa cor de vértice: separa os triângulos em até três cores, cada uma vira uma peça
local function separarNeon(m, pintar)
	local peso, T = {}, m.T
	for t = 1, m.nT do
		local c = T[t * 9]
		peso[c] = (peso[c] or 0) + 1
	end
	local ordem = {}
	for c, n in peso do
		table.insert(ordem, { C = c, N = n, Cor = Tinta.Abrir(m.C[c]) })
	end
	table.sort(ordem, function(a, b)
		return if a.N == b.N then a.C < b.C else a.N > b.N
	end)
	local grupos = {}
	local de = {}
	for _, x in ordem do
		local melhor, dist = nil, 1e9
		for _, g in grupos do
			local d = vector.magnitude(g.Cor - x.Cor)
			if d < dist then
				melhor, dist = g, d
			end
		end
		if not melhor or (dist > 0.3 and #grupos < 3) then
			melhor = { Cor = x.Cor, Lista = {} }
			table.insert(grupos, melhor)
		end
		de[x.C] = melhor
	end
	for t = 1, m.nT do
		table.insert(de[T[t * 9]].Lista, t)
	end
	for _, g in grupos do
		local c = if pintar then pintar(g.Cor, vec(0, 0, 0)) else g.Cor
		g.Cor3 = Color3.new(c.x, c.y, c.z)
	end
	return grupos
end

-- FILA ----------------------------------------------------------------------------------------------------------------
--[[ Pedido: { Chave, Pri, Estado = "fila" | "fazendo" | "pronto" | "falhou", Molde }
	Peças de um molde: { Parte = MeshPart, Pos = centro (na junta), Tam = tamanho original } ]]
local pedidos: { [string]: any } = {}
local fila: { any } = {}
local numero, vivos, abertos, quantos = 0, 0, 0, 0
local fio: thread?
local limite = 0
local relogio = 0

Malha.Pausa = function()
	if os.clock() > limite and coroutine.running() == fio then
		coroutine.yield()
	end
end

local function concluir(p, molde, erro)
	if p.Estado == "pronto" or p.Estado == "falhou" then
		return
	end
	p.Molde = molde
	p.Estado = if molde then "pronto" else "falhou"
	if molde then
		Fabrica.Contas.Moldes += 1
	else
		Fabrica.Contas.Falhas += 1
		if erro then
			warn("[Fábrica] " .. p.Chave .. ": " .. tostring(erro))
		end
	end
	local ouvintes = p.Ouvintes
	p.Ouvintes = {}
	for _, fn in ouvintes do
		task.spawn(fn, molde)
	end
end

-- transforma uma malha em peças e chama guardar(peça) para cada uma
local function produzir(p, m, nome: string, o, guardar)
	if m.nT == 0 then
		return
	end
	local mat, transp = material(nome)
	local neon = mat == Enum.Material.Neon
	local tinge = string.sub(nome, 1, 2) == "T_"
	local uv = if o.Uv and not LISOS[mat.Name] then (if o.Uv == true then 0.25 else o.Uv) else nil
	local lotes = {}
	if neon then
		for _, g in separarNeon(m, o.Cor) do
			table.insert(lotes, { Lista = g.Lista, N = #g.Lista, Cor = g.Cor3 })
		end
	else
		table.insert(lotes, { N = m.nT })
	end
	for _, l in lotes do
		for t0 = 1, l.N, MAX_TRI do
			local t1 = math.min(t0 + MAX_TRI - 1, l.N)
			local meus = t1 - t0 + 1
			while vivos > 0 and (vivos >= MAX_VIVOS or abertos + meus > MAX_ABERTOS) do
				coroutine.yield("espera")
			end
			local em, centro, tam = assar(m, l.Lista, t0, t1, { Branco = neon, Cor = o.Cor, PorLugar = o.PorLugar, Uv = uv })
			for _ = 1, 240 do -- sem memória agora? espera as outras malhas fecharem e tenta de novo
				if em then
					break
				end
				coroutine.yield("espera")
				em, centro, tam = assar(m, l.Lista, t0, t1, { Branco = neon, Cor = o.Cor, PorLugar = o.PorLugar, Uv = uv })
			end
			if not em then
				p.Erro = "sem memória para mais malhas"
				return
			end
			vivos += 1
			abertos += meus
			p.Faltam += 1
			task.spawn(function()
				local ok, peca = pcall(virarPeca, em)
				vivos -= 1
				abertos -= meus
				if Fabrica.Modo == "conteudo" or not ok then
					em:Destroy()
				end
				if ok and peca then
					peca.Name = "Malha"
					peca.Anchored = false
					peca.CanCollide, peca.CanTouch, peca.CanQuery = false, false, false
					peca.Massless = true
					peca.Material = mat
					peca.Transparency = transp
					peca.Color = l.Cor or Color3.new(1, 1, 1)
					peca.CastShadow = not neon and transp < 0.2
					peca.Reflectance = o.Reflexo or 0
					Fabrica.Contas.Pecas += 1
					Fabrica.Contas.Triangulos += t1 - t0 + 1
					guardar({ Parte = peca, Pos = V3(centro.x, centro.y, centro.z), Tam = V3(math.max(tam.x, 0.02), math.max(tam.y, 0.02), math.max(tam.z, 0.02)), Tri = t1 - t0 + 1, Tinge = tinge or nil })
				else
					p.Erro = tostring(peca)
				end
				p.Faltam -= 1
				if p.Faltam == 0 and p.Calculado then
					concluir(p, if p.Erro then nil else p.Molde, p.Erro)
				end
			end)
		end
	end
end
Fabrica.Produzir = produzir

local function trabalhar()
	while true do
		local melhor, onde = nil, 0
		for i, p in fila do
			if not melhor or p.Pri < melhor.Pri or (p.Pri == melhor.Pri and p.N < melhor.N) then
				melhor, onde = p, i
			end
		end
		if not melhor then
			coroutine.yield("espera")
			continue
		end
		table.remove(fila, onde)
		melhor.Estado = "fazendo"
		Fabrica.Atual = melhor
		melhor.Faltam = 0
		local ok, erro = xpcall(function()
			melhor.Molde = melhor.Fazer(melhor)
			melhor.Calculado = true
			if melhor.Faltam == 0 then
				concluir(melhor, if melhor.Erro then nil else melhor.Molde, melhor.Erro)
			end
		end, debug.traceback)
		Fabrica.Atual = nil
		if not ok then
			concluir(melhor, nil, erro)
		end
	end
end

-- esquece o molde usado há mais tempo; quem já foi clonado continua em cena
local function limpar()
	local lista = {}
	for chave, p in pedidos do
		if p.Estado == "pronto" and not p.Fixo then
			table.insert(lista, p)
		end
	end
	table.sort(lista, function(a, b)
		return a.Uso < b.Uso
	end)
	for i = 1, math.min(#lista, math.floor(GUARDADOS * 0.15)) do
		local p = lista[i]
		pedidos[p.Chave] = nil
		quantos -= 1
		for _, peca in p.Molde.Pecas or {} do
			peca.Parte:Destroy()
		end
	end
end

--[[ Pede um molde. fazer(pedido) roda na fila, chama Fabrica.Produzir para cada malha e devolve a tabela do molde
	(com o campo Pecas: tudo que precisa ser destruído quando ele for esquecido). ]]
function Fabrica.Pedir(chave: string, prioridade: number, fazer: (any) -> any, fixo: boolean?)
	relogio += 1
	local p = pedidos[chave]
	if p then
		p.Uso = relogio
		p.Pri = math.min(p.Pri, prioridade)
		return p
	end
	numero += 1
	p = { Chave = chave, Pri = prioridade, N = numero, Uso = relogio, Estado = "fila", Fazer = fazer, Ouvintes = {}, Fixo = fixo }
	pedidos[chave] = p
	if not fixo then
		quantos += 1
		if quantos > GUARDADOS then
			limpar()
		end
	end
	if Fabrica.Modo == "nenhum" then
		p.Estado = "falhou"
	else
		table.insert(fila, p)
	end
	return p
end
-- chama fn(molde) quando ficar pronto (molde nil = não deu; use a reserva)
function Fabrica.Quando(p, fn: (any) -> ())
	if p.Estado == "pronto" or p.Estado == "falhou" then
		fn(p.Molde)
	else
		table.insert(p.Ouvintes, fn)
	end
end
-- espera até ficar pronto ou passar o tempo; devolve o molde
function Fabrica.Esperar(p, tempo: number)
	local fim = os.clock() + tempo
	while p.Estado ~= "pronto" and p.Estado ~= "falhou" and os.clock() < fim do
		task.wait()
	end
	return if p.Estado == "pronto" then p.Molde else nil
end
function Fabrica.Pronto(chave: string)
	local p = pedidos[chave]
	return if p and p.Estado == "pronto" then p.Molde else nil
end
function Fabrica.NaFila(): number
	return #fila + (if Fabrica.Atual then 1 else 0)
end

-- MODELOS PARADOS (árvores, pedras, ícones, cargas): lista de { Malha, Material } → molde simples ----------------------------
function Fabrica.Molde(chave: string, prioridade: number, modelar: () -> { [string]: any }, o)
	return Fabrica.Pedir(chave, prioridade, function(p)
		local molde = { Pecas = {} }
		for nome, m in modelar() do
			produzir(p, m, nome, o or { Uv = true }, function(peca)
				table.insert(molde.Pecas, peca)
			end)
		end
		return molde
	end, o and o.Fixo)
end
-- clona um molde simples em cf; devolve as peças. ancorar = true para cenário
-- escala: número ou Vector3. tinta: cor das partes "T_" (as outras já vêm coloridas)
function Fabrica.Clonar(molde, cf: CFrame, escala: any, pai: Instance?, ancorar: boolean?, tinta: Color3?): { BasePart }
	local lista = {}
	for i, d in molde.Pecas do
		local p = d.Parte:Clone()
		p.Size = d.Tam * escala
		p.CFrame = cf * CFrame.new(d.Pos * escala)
		if tinta and d.Tinge then
			p.Color = tinta
		end
		p.Anchored = ancorar ~= false
		p.Parent = pai
		lista[i] = p
	end
	return lista
end

-- RELÓGIO: anda com a fila um pouco a cada quadro ---------------------------------------------------------------------------
function Fabrica.Iniciar()
	if fio then
		return
	end
	fio = coroutine.create(trabalhar)
	task.spawn(testar)
	task.delay(8, function()
		if Fabrica.Modo == "testando" then
			Fabrica.Modo, Fabrica.Motivo = "nenhum", "o Roblox não respondeu"
		end
	end)
	RunService.Heartbeat:Connect(function()
		if Fabrica.Modo == "testando" then
			return
		elseif Fabrica.Modo == "nenhum" then
			while #fila > 0 do
				concluir(table.remove(fila, 1), nil)
			end
			return
		end
		local pri = if Fabrica.Atual then Fabrica.Atual.Pri else 4
		for _, p in fila do
			pri = math.min(pri, p.Pri)
		end
		limite = os.clock() + TEMPO[math.clamp(pri, 1, 4)] * Fabrica.Folga
		repeat
			local ok, motivo = coroutine.resume(fio :: thread)
			if not ok then
				warn("[Fábrica] parou: " .. tostring(motivo))
				fio = coroutine.create(trabalhar)
				break
			end
		until motivo == "espera" or os.clock() > limite
	end)
end

return Fabrica
