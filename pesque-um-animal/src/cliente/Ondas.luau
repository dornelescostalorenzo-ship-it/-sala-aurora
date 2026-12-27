--!nonstrict
--[[
	O mar que se mexe. Em volta da câmera corre um tapete de malhas facetadas (Cenario/Mar.luau): como a onda se
	repete na borda de cada ladrilho, basta deslizar o tapete e dar a volta. No PC vão duas camadas em sentidos
	opostos, e as cristas de uma furam a outra. Mais longe fica a água parada do mapa.
	Sem malhas (Fabrica.Modo "nenhum"), o tapete é de blocos que sobem e descem.
	As cores vêm do próprio mapa (cada área tem a sua) e podem ser tingidas pelo clima e pelas cinemáticas.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Areas = require(C.Areas)
local Config = require(C.Config)
local Fabrica = require(C.Fabrica)
local Mare = require(C.Cenario.Mare)
local Catalogo = require(C.Cenario)
local Peca = require(C.Peca)

local Ondas = { Forca = 1 }
local V3, CF = Vector3.new, CFrame.new

local celular = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local NX, NZ = if celular then 18 else 26, if celular then 11 else 16 -- tamanho do tapete, em ladrilhos
local MEIA, COLUNAS = 172, 36 -- metade da largura do corredor; ladrilhos de parede a parede
local LADO = MEIA * 2 / COLUNAS
local COSTA = Config.LinhaVermelhaZ - 7.6
local LISO = Config.NivelAgua - 0.06 -- altura da água calma
local FUNDO = Config.NivelAgua - 1.05 -- escondido debaixo da água parada
local ALTO = 2.4

local celulas = {} -- ladrilhos: { P, X, Z (índices no mar), C (cores), N (nível de brilho) }
local pecas, cfs = {}, {}
local cores: { [string]: any } = {} -- cor original da água de cada área
local parados: { any } = {} -- peças de água do mapa: { P, C }
local tinta: Color3?, forcaTinta = nil, 0
local versao = 0
local tempo, conta = 0, 0
local calma: Vector3?, raioCalma = nil, 0
local malha: any = nil -- tapete de malhas, quando existir

local function tingir(c: Color3): Color3
	return if tinta and forcaTinta > 0.01 then c:Lerp(tinta, forcaTinta) else c
end

local function altura(x: number, z: number): number
	local h = (math.sin(x * 0.055 + tempo * 1.3) * 0.34 + math.sin(z * 0.08 - tempo * 1.05 + x * 0.02) * 0.4 + math.sin((x + z) * 0.13 + tempo * 2.1) * 0.16) * Ondas.Forca
	if calma then
		local dx, dz = x - calma.X, z - calma.Z
		h *= math.clamp((math.sqrt(dx * dx + dz * dz) - raioCalma) / 16, 0, 1)
	end
	return h
end

-- TAPETE DE MALHAS -----------------------------------------------------------------------------------------------------
local LARG = Mare.Largura
local NC = math.ceil(MEIA * 2 / LARG) + 1
local ATRAS, FRENTE = 70, if celular then 230 else 400 -- até onde o tapete vai, a partir da câmera
local fileiras: { any } = {} -- { Z (meio), F (fundo), A (área), C (cores) } do raso ao cósmico

local function marcarFileiras()
	for _, a in Areas.Lista do
		local ini, fim = if a.Ordem == 1 then Config.LinhaVermelhaZ - COSTA else a.Inicio, a.Fim
		local n = math.max(1, math.floor((fim - ini) / 36 + 0.5))
		for i = 1, n do
			table.insert(fileiras, { Z = Config.LinhaVermelhaZ - ini - (i - 0.5) * (fim - ini) / n, F = (fim - ini) / n, A = a })
		end
	end
end

-- quanto a onda aparece num ponto: some perto do lugar calmo
local function forcaEm(x: number, z: number): number
	if not calma then
		return Ondas.Forca
	end
	local d = math.sqrt((x - calma.X) ^ 2 + (z - calma.Z) ^ 2)
	return Ondas.Forca * math.clamp((d - raioCalma - 4) / 26, 0.05, 1)
end

local function camada(pasta: Instance, molde, vel: number, dy: number, clara: number, nf: number)
	local c = { Vel = vel, Dy = dy, Clara = clara, Moldes = molde.Pecas, Fileiras = {} }
	for s = 1, nf do
		local f = { Vez = -1, Ladrilhos = {} }
		for k = 1, NC do
			local l = { Amp = -1, Pecas = {} }
			for i, d in molde.Pecas do
				local p = d.Parte:Clone()
				p.Name = "Mar"
				p.CastShadow = false
				p.Anchored = true
				p.CFrame = CF(0, -300, 0)
				p.Reflectance = if d.Tinge and p.Transparency < 0.1 then 0.06 else 0
				p.Parent = pasta
				l.Pecas[i] = p
				table.insert(malha.Pecas, p)
			end
			f.Ladrilhos[k] = l
		end
		c.Fileiras[s] = f
	end
	return c
end

local function tingirFileira(c, f, r)
	local base = cores[r.A.Id]
	if not base then
		return
	end
	local cor = tingir(base[1]:Lerp(base[2], 0.5)):Lerp(Color3.new(1, 1, 1), c.Clara)
	for _, l in f.Ladrilhos do
		for i, d in c.Moldes do
			if d.Tinge then
				l.Pecas[i].Color = cor
			end
		end
	end
end

local function passoMalha()
	local cam = workspace.CurrentCamera.CFrame.Position
	local nf = malha.N
	-- primeira fileira à vista
	local r0 = 1
	while r0 < #fileiras and fileiras[r0].Z - fileiras[r0].F / 2 > cam.Z + ATRAS do
		r0 += 1
	end
	r0 = math.clamp(r0, 1, math.max(1, #fileiras - nf + 1))
	local n = 0
	for _, c in malha.Camadas do
		local corre = (tempo * c.Vel) % LARG
		for s = 1, nf do
			local vez = r0 + (s - r0) % nf
			local r = fileiras[vez]
			local f = c.Fileiras[s]
			local nova = f.Vez ~= vez or f.V ~= versao
			if nova and r then
				f.Vez, f.V = vez, versao
				tingirFileira(c, f, r)
			end
			local y = LISO + c.Dy + math.sin(tempo * 0.8 + vez * 0.9) * 0.1 * Ondas.Forca
			for k, l in f.Ladrilhos do
				local x = -MEIA - LARG + corre + (k - 0.5) * LARG
				local amp = if r then forcaEm(x, r.Z) else 0.05
				if nova or math.abs(l.Amp - amp) > 0.04 then
					l.Amp = amp
					for i, d in c.Moldes do
						l.Pecas[i].Size = V3(d.Tam.X, math.max(d.Tam.Y * amp, 0.05), d.Tam.Z * (if r then r.F / 36 else 1))
					end
				end
				for _, d in c.Moldes do
					n += 1
					malha.CF[n] = if r then CF(x + d.Pos.X, y + d.Pos.Y * l.Amp, r.Z + d.Pos.Z * r.F / 36) else CF(0, -300, 0)
				end
			end
		end
	end
	workspace:BulkMoveTo(malha.Pecas, malha.CF, Enum.BulkMoveMode.FireCFrameChanged)
end

local function vestirMalha(pasta: Folder)
	local function pedir(v: number, q: number)
		return Fabrica.Molde(`mar;{v};{q}`, 2, function()
			return Catalogo.Modelar("mar", v, q)
		end, { Fixo = true })
	end
	local q = if celular then 1 else 2
	local p1 = pedir(1, q)
	local p2 = if celular then nil else pedir(2, 1)
	Fabrica.Quando(p1, function(m1)
		if not m1 then
			return
		end
		local function montar(m2)
			local nf = math.min(#fileiras, math.ceil((ATRAS + FRENTE) / 36))
			malha = { N = nf, Pecas = {}, CF = {}, Camadas = {} }
			local camadas = { camada(pasta, m1, 2.3, 0, 0.12, nf) }
			if m2 then
				table.insert(camadas, camada(pasta, m2, -3.6, -0.06, 0.4, nf))
			end
			malha.Camadas = camadas
			for _, p in pecas do
				p:Destroy()
			end
			table.clear(pecas)
			table.clear(celulas)
			for _, a in parados do -- o xadrez da água parada sai: fica uma cor só ao longe
				if a.P.Name == "AguaXadrez" then
					a.P.Transparency = 1
				end
			end
		end
		if p2 then
			Fabrica.Quando(p2, montar)
		else
			montar(nil)
		end
	end)
end

-- Altura da superfície num ponto (para boias e barcos).
function Ondas.Altura(x: number, z: number): number
	if malha then
		for _, r in fileiras do
			if z <= r.Z + r.F / 2 and z > r.Z - r.F / 2 then
				local u = ((x + MEIA + LARG - tempo * 2.3) / LARG) % 1
				return LISO + Mare.Altura(u, (z - r.Z) / r.F + 0.5) * Mare.Alto * forcaEm(x, z)
			end
		end
		return LISO
	end
	return LISO + altura(x, z)
end

-- Alisa o mar em volta de um ponto (palco das cinemáticas, boia do jogador). nil = mar normal.
function Ondas.Calmar(ponto: Vector3?, raio: number?)
	calma, raioCalma = ponto, raio or 20
end

-- Cores do ladrilho: a mesma paridade do xadrez parado, em três tons (vale, meio, crista).
local function pintar(c)
	local x, z = (c.X + 0.5) * LADO, COSTA - (c.Z + 0.5) * LADO
	local a = Areas.NaDistancia(math.max(Config.LinhaVermelhaZ - z, 0))
	local base = cores[a.Id]
	if not base then
		return
	end
	local ini = if a.Ordem == 1 then 3 else a.Inicio
	local nz = math.max(1, math.floor((a.Fim - ini) / 28.6 + 0.5))
	local ix = math.floor((x + MEIA) / (MEIA * 2 / 12))
	local iz = math.floor((z - (Config.LinhaVermelhaZ - a.Fim)) / ((a.Fim - ini) / nz))
	local cor = tingir(base[if (ix + iz + a.Ordem) % 2 == 0 then 2 else 1])
	c.C = { cor:Lerp(Color3.new(0, 0, 0), 0.08), cor, cor:Lerp(Color3.new(1, 1, 1), 0.16), cor:Lerp(Color3.new(1, 1, 1), 0.36) }
	c.N, c.V = nil, versao
end

local function passo(dt: number)
	conta += dt
	if conta < 1 / 30 then
		return
	end
	tempo += conta
	conta = 0
	local cam = workspace.CurrentCamera.CFrame
	if cam.Position.Z > 190 then
		return -- lá no fundo da fazenda o mar mal aparece
	end
	if malha then
		return passoMalha()
	end
	local olhar = cam.LookVector * V3(1, 0, 1)
	olhar = if olhar.Magnitude > 0.05 then olhar.Unit else V3(0, 0, -1)
	local foco = cam.Position + olhar * (NZ * LADO * 0.42)
	local x0 = math.clamp(math.floor(foco.X / LADO) - NX // 2, -COLUNAS // 2, COLUNAS // 2 - NX)
	local z0 = math.max(0, math.floor((COSTA - foco.Z) / LADO) - NZ // 2)
	local esq, dir, frente = x0 == -COLUNAS // 2, x0 == COLUNAS // 2 - NX, z0 == 0
	local i = 0
	for a = 0, NX - 1 do
		local x = x0 + (a - x0) % NX
		local px = (x + 0.5) * LADO
		local bx = math.min(if esq then 9 else x - x0 + 0.5, if dir then 9 else x0 + NX - x - 0.5)
		for b = 0, NZ - 1 do
			i += 1
			local c = celulas[i]
			local z = z0 + (b - z0) % NZ
			if c.X ~= x or c.Z ~= z or c.V ~= versao then
				c.X, c.Z = x, z
				pintar(c)
			end
			local pz = COSTA - (z + 0.5) * LADO
			local borda = math.clamp(math.min(bx, if frente then 9 else z - z0 + 0.5, z0 + NZ - z - 0.5) / 2.6, 0, 1)
			local h = altura(px, pz)
			local n = if borda < 0.75 then 2 elseif h > 0.56 then 4 elseif h > 0.24 then 3 elseif h < -0.34 then 1 else 2
			if c.N ~= n and c.C then
				c.N = n
				c.P.Color = c.C[n]
			end
			cfs[i] = CF(px, FUNDO + (LISO + h - FUNDO) * borda - ALTO / 2, pz)
		end
	end
	workspace:BulkMoveTo(pecas, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Muda a cor do mar inteiro aos poucos (clima, cinemáticas). cor nil = volta ao normal.
local vez = 0
function Ondas.Tingir(cor: Color3?, forca: number?, t: number?)
	local para = if cor then forca or 0.6 else 0
	if para == 0 and forcaTinta == 0 then
		return
	end
	vez += 1
	local minha, de, corDe = vez, forcaTinta, tinta or cor
	task.spawn(function()
		local passos = math.max(1, math.floor((t or 1) * 8))
		for k = 1, passos do
			if vez ~= minha then
				return
			end
			local s = k / passos
			forcaTinta = de + (para - de) * s
			tinta = if cor and corDe then corDe:Lerp(cor, s) else corDe
			versao += 1
			for _, a in parados do
				a.P.Color = tingir(a.C)
			end
			task.wait(1 / 8)
		end
	end)
end

function Ondas.Iniciar()
	local oceano = workspace:WaitForChild("Mapa"):WaitForChild("Oceano")
	for _, a in Areas.Lista do
		local pasta = oceano:WaitForChild(a.Id)
		local lisa, xadrez = pasta:FindFirstChild("Agua"), pasta:FindFirstChild("AguaXadrez")
		if lisa and xadrez then
			cores[a.Id] = { lisa.Color, xadrez.Color }
		end
		for _, p in pasta:GetChildren() do
			if p.Name == "Agua" or p.Name == "AguaXadrez" then
				table.insert(parados, { P = p, C = (p :: BasePart).Color })
			end
		end
	end
	local pasta = Instance.new("Folder")
	pasta.Name = "PescaOndas"
	for i = 1, NX * NZ do
		local p = Peca.Nova("bloco", V3(LADO, ALTO, LADO), CF(0, -300, 0), "#33C9DA", { Pai = pasta })
		celulas[i] = { P = p, V = -1 }
		pecas[i] = p
	end
	pasta.Parent = workspace
	marcarFileiras()
	vestirMalha(pasta)
	RunService.RenderStepped:Connect(passo)
end

return Ondas
