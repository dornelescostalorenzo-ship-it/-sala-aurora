--!nonstrict
--[[
	PALCO — onde as cinemáticas acontecem, no mar bem na frente do jogador.
	Coordenadas: (0, 0, 0) é a superfície da água; +Z aponta para a praia (onde fica a câmera), -Z para o mar aberto.
	Cada cinemática recebe um palco "p" e usa os métodos abaixo; tudo que ela cria some em p:Limpar().
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local ConstrutorAnimal = require(C.ConstrutorAnimal)
local Peca = require(C.Peca)
local Raridades = require(C.Raridades)
local Ambiente = require(script.Parent.Ambiente)
local Animador = require(script.Parent.Animador)
local Camera = require(script.Parent.Camera)
local Fx = require(script.Parent.Fx)
local Kit = require(script.Parent.Kit)
local Sons = require(script.Parent.Sons)

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local MEIA_VOLTA = ANG(0, math.pi, 0)

local Palco = {}
Palco.__index = Palco

-- o: Animal, Mutacao, Fator, X (posição do jogador na praia)
function Palco.Novo(o)
	local animal = Animais.PorId[o.Animal]
	local rar = Raridades.PorId[animal.Raridade]
	local self = setmetatable({
		Animal = animal, Mutacao = o.Mutacao, Fator = o.Fator or 1, Raridade = rar, Cor = Raridades.CorTexto(rar.Id), Cor2 = rar.Cor2,
		S = V3(math.clamp(o.X or 0, -150, 150), Config.NivelAgua, Config.LinhaVermelhaZ - 34),
		Pasta = Instance.new("Folder"), Fios = {}, Giros = {}, Escondidas = {}, Seguidores = {},
		Giro = 0, GiroVel = 0, Flutua = 0, Vigor = 1.4, T = 0, Vivo = true, Escalas = {}, Originais = {},
	}, Palco)
	self.Pasta.Name = "Cinematica"
	self.Pasta.Parent = workspace
	self.Gui = Kit.Novo("Frame", { Name = "Cena", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = Kit.Efeitos })
	self.Pos = Instance.new("CFrameValue")
	self.Pos.Value = CF(self.S - V3(0, 60, 0))
	self:_esconder()
	self.Relogio = RunService.RenderStepped:Connect(function(dt)
		self:_passo(dt)
	end)
	return self
end

-- Some com placas e enfeites do mapa que ficariam na frente da cena.
function Palco:_esconder()
	local mapa = workspace:FindFirstChild("Mapa")
	local function tentar(pasta, raio)
		for _, item in pasta and pasta:GetChildren() or {} do
			local pos = if item:IsA("BasePart") then item.Position elseif item:IsA("Model") then item:GetPivot().Position else nil
			if pos and math.abs(pos.X - self.S.X) < raio and pos.Z < 4 and pos.Z > self.S.Z - 34 and item.Name ~= "Fundo" and item.Name ~= "LinhaVermelha" and item.Name ~= "BordaBranca" and item.Name ~= "Barreira" then
				for _, d in if item:IsA("BasePart") then { item } else item:GetDescendants() do
					if d:IsA("BasePart") then
						d.LocalTransparencyModifier = 1
						table.insert(self.Escondidas, d)
					elseif d:IsA("SurfaceGui") then
						d.Enabled = false
						table.insert(self.Escondidas, d)
					end
				end
			end
		end
	end
	if mapa then
		tentar(mapa:FindFirstChild("Praia"), 26)
		local oceano = mapa:FindFirstChild("Oceano")
		tentar(oceano and oceano:FindFirstChild("praia"), 34)
	end
end

function Palco:_passo(dt: number)
	self.T += dt
	self.Giro += self.GiroVel * dt
	local r = self.Rodando
	if r then
		local s = math.clamp((self.T - r.T0) / r.Dur, 0, 1)
		self.Giro = r.De + r.Total * (1 - (1 - s) ^ 3)
		if s >= 1 then
			self.Giro = (self.Giro + math.pi) % (2 * math.pi) - math.pi
			self.Rodando = nil
		end
	end
	for raiz, e in self.Escalas do
		local s = math.clamp((self.T - e.T0) / e.Dur, 0, 1)
		e.Aplicar(e.De + (e.Para - e.De) * TweenService:GetValue(s, e.Estilo, e.Dir))
		if s >= 1 then
			self.Escalas[raiz] = nil
		end
	end
	for _, fn in self.Seguidores do
		fn(dt, self.T)
	end
	if self.Raiz then
		local cf
		if self.Motor then
			cf = self.Motor(dt)
		end
		cf = cf or self.Pos.Value * CF(0, math.sin(self.T * 2.2) * self.Flutua, 0)
		self.Raiz.CFrame = cf * ANG(0, self.Giro, 0)
		self.Anim:Passo(self.T, self.Vigor)
	end
	for raiz, vel in self.Giros do
		raiz.CFrame *= ANG(vel.X * dt, vel.Y * dt, vel.Z * dt)
	end
end

-- PONTOS -------------------------------------------------------------------------------------
function Palco:P(x: number, y: number, z: number): Vector3
	return self.S + V3(x, y, z)
end
function Palco:CF(x: number, y: number, z: number): CFrame
	return CF(self.S + V3(x, y, z))
end

-- CÂMERA ----------------------------------------------------------------------------------------
-- p:Cam(de, para, tempo, campo de visão): pontos relativos ao palco
function Palco:Cam(de: Vector3, para: Vector3, t: number?, fov: number?, estilo, dir)
	Camera.Ir(CFrame.lookAt(self.S + de, self.S + para), t, fov, estilo, dir)
end
-- Gira devagar em volta de um ponto.
function Palco:Orbitar(centro: Vector3, raio: number, altura: number, vel: number, inicio: number?, fov: number?, suave: number?)
	local a = inicio or 0
	local c = self.S + centro
	Camera.Seguir(function(dt)
		a += vel * dt
		return CFrame.lookAt(c + V3(math.sin(a) * raio, altura, math.cos(a) * raio), c)
	end, suave or 5, fov)
end
function Palco:Tremer(forca: number, t: number)
	Camera.Tremer(forca, t)
end

-- TEMPO -----------------------------------------------------------------------------------------------
function Palco:Esperar(t: number)
	task.wait(t)
end
function Palco:Depois(t: number, fn, ...)
	table.insert(self.Fios, task.delay(t, fn, ...))
end

-- PEÇAS --------------------------------------------------------------------------------------------------
function Palco:Peca(forma: string, tam: Vector3, cf: CFrame, cor, o): BasePart
	o = o or {}
	o.Pai = o.Pai or self.Pasta
	return Peca.Nova(forma, tam, cf, cor, o)
end
-- Conjunto que se move junto: devolve a raiz e uma função para soldar peças nela.
function Palco:Grupo(cf: CFrame): (BasePart, (string, Vector3, CFrame, any, any?) -> BasePart)
	local m, raiz = Peca.Modelo("Grupo", cf, self.Pasta)
	return raiz, function(forma, tam, rel, cor, o)
		o = o or {}
		o.Pai = m
		o.Solda = raiz
		return Peca.Nova(forma, tam, rel, cor, o)
	end
end
function Palco:Anima(i: Instance, t: number, props, estilo, dir, atraso: number?): Tween
	return Fx.Anima(i, t, props, estilo, dir, atraso)
end
function Palco:Girar(raiz: BasePart, vel: Vector3)
	self.Giros[raiz] = vel
end
function Palco:Sumir(i: Instance, t: number)
	self:Depois(t, function()
		i:Destroy()
	end)
end
-- Cresce ou encolhe um grupo inteiro (1 = tamanho original).
function Palco:Escalar(raiz: BasePart, de: number, para: number, t: number, estilo, dir)
	local itens = self.Originais[raiz]
	if not itens then
		itens = {}
		for _, d in (raiz.Parent :: Instance):GetDescendants() do
			if d:IsA("Weld") and d.Part0 == raiz then
				table.insert(itens, { S = d, P = d.Part1, C0 = d.C0, T = (d.Part1 :: BasePart).Size })
			end
		end
		self.Originais[raiz] = itens
	end
	local function aplicar(e: number)
		e = math.max(e, 0.01)
		for _, i in itens do
			i.S.C0 = CF(i.C0.Position * e) * i.C0.Rotation
			i.P.Size = i.T * e
		end
	end
	aplicar(de)
	self.Escalas[raiz] = { Aplicar = aplicar, De = de, Para = para, T0 = self.T, Dur = t, Estilo = estilo or Enum.EasingStyle.Back, Dir = dir or Enum.EasingDirection.Out }
end
-- Cilindro em pé com a base parada em (x, y, z): use p:Crescer para mudar raio e altura.
function Palco:Coluna(base: Vector3, raio: number, alt: number, cor, o): BasePart
	return self:Peca("cil", V3(raio * 2, alt, raio * 2), self:CF(base.X, base.Y + alt / 2, base.Z), cor, o)
end
function Palco:Crescer(col: BasePart, base: Vector3, raio: number, alt: number, t: number, estilo, dir, atraso: number?): Tween
	return Fx.Anima(col, t, { Size = V3(alt, raio * 2, raio * 2), CFrame = self:CF(base.X, base.Y + alt / 2, base.Z) * ANG(0, 0, math.pi / 2) }, estilo, dir, atraso)
end
-- Faz um grupo boiar; devolve uma função que dá um empurrão (negativo = afunda).
function Palco:Boiar(raiz: BasePart, base: CFrame): (number) -> ()
	local y, v = 0, 0
	self:Sempre(function(dt, t)
		v += (-y * 60 - v * 5) * math.min(dt, 0.05)
		y += v * math.min(dt, 0.05)
		raiz.CFrame = base * CF(0, y + math.sin(t * 2) * 0.12, 0) * ANG(math.sin(t * 1.5) * 0.025 + y * 0.05, 0, math.cos(t * 1.8) * 0.03)
	end)
	return function(f: number)
		v += f * 8
	end
end
function Palco:Nuvem(x: number, y: number, z: number, k: number, cor, o): BasePart
	o = o or {}
	local raiz, por = self:Grupo(self:CF(x, y, z))
	local c2 = o.Sombra or cor
	for i, d in { { 0, 0, 0, 5.4, 3.4, 4 }, { 3, -0.4, 0.4, 4.4, 2.6, 3.4 }, { -3.1, -0.5, 0.2, 4.2, 2.4, 3.4 }, { 1.2, 0.9, -0.3, 3.4, 2.8, 3 }, { -1.5, -0.8, 1, 4.4, 2, 3 } } do
		por("elip", V3(d[4], d[5], d[6]) * k, CF(V3(d[1], d[2], d[3]) * k), if i % 2 == 0 then c2 else cor, { Transp = o.Transp })
	end
	return raiz
end
-- Raios de sol num plano de frente para a câmera.
function Palco:Raios(cf: CFrame, n: number, r: number, c1, c2, transp: number?): BasePart
	local raiz, por = self:Grupo(cf)
	local tr = transp or 0.35
	for i = 0, n - 1 do
		local g = ANG(0, 0, i / n * math.pi * 2)
		local larg = r * math.pi / n * 0.62
		local c = if i % 2 == 0 then c1 else c2
		por("bloco", V3(larg * 0.55, r * 0.45, 0.12), g * CF(0, r * 0.34, 0), c, { Mat = Enum.Material.Neon, Transp = tr })
		por("bloco", V3(larg, r * 0.45, 0.12), g * CF(0, r * 0.78, -0.1), c, { Mat = Enum.Material.Neon, Transp = tr + 0.25 })
	end
	return raiz
end
-- Esfera de luz que estoura, com anel e pedaços.
function Palco:Explodir(ponto: Vector3, k: number, cores, o)
	o = o or {}
	local pos = self.S + ponto
	for i = 1, 2 do
		local b = self:Peca("bola", V3(1, 1, 1) * k * 0.6, CF(pos), cores[i] or cores[1], { Mat = Enum.Material.Neon, Transp = 0.1 * i })
		Fx.Anima(b, 0.35 + 0.15 * i, { Size = V3(1, 1, 1) * k * (2.6 + i), Transparency = 1 }, Enum.EasingStyle.Quart)
		self:Sumir(b, 0.7)
	end
	self:Anel(ponto, k * 0.6, k * 4, 0.6, cores[1], { Larg = 0.35 * k })
	self:Pedacos(ponto, o.N or 14, k * 3.2, k * 0.35, cores, { Mat = o.Mat, Forma = o.Forma or "bloco", Tempo = o.Tempo or 0.9 })
end
function Palco:Anel(ponto: Vector3, r0: number, r1: number, t: number, cor, o)
	o = o or {}
	o.Pai = self.Pasta
	return Fx.Anel(self.S + ponto, r0, r1, t, cor, o)
end
function Palco:Pedacos(ponto: Vector3, n: number, forca: number, tam: number, cores, o)
	o = o or {}
	o.Pai = self.Pasta
	Fx.Pedacos(self.S + ponto, n, forca, tam, cores, o)
end
function Palco:Respingo(ponto: Vector3, k: number, cor)
	Fx.Respingo(self.S + ponto, k, cor, { Pai = self.Pasta })
end
function Palco:Raio(a: Vector3, b: Vector3, cor, esp: number, t: number, o)
	o = o or {}
	o.Pai = self.Pasta
	return Fx.Raio(self.S + a, self.S + b, cor, esp, t, o)
end
function Palco:Estouro(ponto: Vector3, tex: string, n: number, o)
	o.Pai = self.Pasta
	return Fx.Estouro(self.S + ponto, tex, n, o)
end

-- Chama fn(dt, t) a cada quadro até a cena acabar.
function Palco:Sempre(fn)
	table.insert(self.Seguidores, fn)
end

-- O ANIMAL ---------------------------------------------------------------------------------------------------
-- raio: tamanho em cena (o animal é escalado para caber nesse raio)
function Palco:Bicho(raio: number, silhueta: boolean?)
	local fator = math.clamp(self.Fator, 0.8, 1.6) ^ 0.3
	local escala = raio * fator / ConstrutorAnimal.RaioBase(self.Animal.Id)
	local m = ConstrutorAnimal.Criar(self.Animal.Id, self.Mutacao, { Escala = escala, Silhueta = silhueta })
	if self.Modelo then
		self.Modelo:Destroy()
	end
	self.Modelo = m
	self.Raiz = m.PrimaryPart
	self.Anim = Animador.Novo(m)
	self.Chao = m:GetAttribute("Chao")
	self.Topo = m:GetAttribute("Topo")
	self.Raio = m:GetAttribute("Raio")
	self.Raiz.CFrame = self.Pos.Value * ANG(0, self.Giro, 0)
	m.Parent = self.Pasta
	return m
end
-- Coloca o animal num ponto, virado para a câmera (giro em graus).
function Palco:Por(ponto: Vector3, giro: number?)
	self.Motor = nil
	self.Pos.Value = CF(self.S + ponto) * MEIA_VOLTA * ANG(0, math.rad(giro or 0), 0)
	if self.Raiz then
		self.Raiz.CFrame = self.Pos.Value * ANG(0, self.Giro, 0)
	end
end
function Palco:Voar(ponto: Vector3, t: number, estilo, dir, giro: number?): Tween
	self.Motor = nil
	return Fx.Anima(self.Pos, t, { Value = CF(self.S + ponto) * MEIA_VOLTA * ANG(0, math.rad(giro or 0), 0) }, estilo, dir)
end
-- Salto em arco com cambalhotas.
function Palco:Pular(a: Vector3, b: Vector3, altura: number, t: number, voltas: number?)
	local inicio = self.T
	self.Motor = function()
		local s = math.clamp((self.T - inicio) / t, 0, 1)
		local pos = self.S + a:Lerp(b, s) + V3(0, 4 * altura * s * (1 - s), 0)
		if s >= 1 then
			self.Pos.Value = CF(pos) * MEIA_VOLTA
			self.Motor = nil
		end
		return CF(pos) * MEIA_VOLTA * ANG(-(voltas or 1) * math.pi * 2 * s, 0, 0)
	end
end

-- Gira sobre si mesmo e termina de frente. Aceita frações (0.04 = uma viradinha).
function Palco:Rodopio(voltas: number, t: number)
	self.GiroVel = 0
	self.Rodando = { De = self.Giro, Total = voltas * math.pi * 2, T0 = self.T, Dur = t }
end
-- O animal passa a acompanhar um grupo (jangada, folha, pedestal), com os pés em y.
function Palco:Prender(raiz: BasePart, y: number)
	local rel = CF(0, y + self.Chao, 0) * MEIA_VOLTA
	self.Motor = function()
		return raiz.CFrame * rel
	end
	self.Preso, self.PresoY = raiz, y
end

-- TELA --------------------------------------------------------------------------------------------------------------
function Palco:Clarao(cor, t: number, inicio: number?)
	local f = Kit.Novo("Frame", { Name = "Clarao", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Fx.CorDe(cor), BackgroundTransparency = inicio or 0, BorderSizePixel = 0, ZIndex = 8, Parent = self.Gui })
	Fx.Anima(f, t, { BackgroundTransparency = 1 })
	self:Sumir(f, t + 0.05)
	return f
end
-- Cobre a tela e fica (devolve o quadro para animar depois).
function Palco:Cobrir(cor, t: number, z: number?)
	local f = Kit.Novo("Frame", { Name = "Cobrir", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Fx.CorDe(cor), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = z or 7, Parent = self.Gui })
	Fx.Anima(f, t, { BackgroundTransparency = 0 })
	return f
end
-- Faixas pretas de cinema.
function Palco:Barras()
	for _, y in { 0, 1 } do
		local f = Kit.Novo("Frame", { Name = "Barra", Size = UDim2.fromScale(1, 0), Position = UDim2.fromScale(0, y), AnchorPoint = Vector2.new(0, y), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 6, Parent = self.Gui })
		Fx.Anima(f, 0.45, { Size = UDim2.fromScale(1, 0.09) })
	end
end
function Palco:Letreiro(texto: string, cor, o)
	o = o or {}
	local t = Kit.Texto({ Nome = "Letreiro", Texto = texto, Cor = Fx.CorDe(cor), Max = o.Max or 70, Esp = o.Esp or 5, Borda = o.Borda, Tam = UDim2.fromScale(0.86, 0.16), Pos = UDim2.fromScale(0.5, o.Y or 0.2), Ancora = Vector2.new(0.5, 0.5), Z = 9, Pai = self.Gui })
	local e = Kit.Novo("UIScale", { Scale = o.De or 1.8, Parent = t })
	Fx.Anima(e, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	return t
end

-- Nome da raridade em letras garrafais.
function Palco:Titulo(o)
	return self:Letreiro(Formatar.Maiusculas(self.Raridade.Nome) .. "!", self.Cor, o)
end

function Palco:Ceu(tabela, t: number?)
	Ambiente.Camada("cena", tabela, t or 0.8)
end
function Palco:Som(nome: string, o)
	return Sons.Tocar(nome, o)
end
function Palco:Nota(n: number, vol: number?)
	return Sons.Nota(n, vol)
end

-- Fecha a cena com o animal em destaque, enquanto a ficha aparece ao lado.
function Palco:Heroi(t: number?)
	if not self.Modelo then
		self:Bicho(self.RaioCena or 6)
	end
	t = t or 0.45
	self.GiroVel = 0
	local alvo
	if self.Preso then
		alvo = self.Preso.CFrame.Position - self.S + V3(0, self.PresoY + self.Chao, 0)
	else
		alvo = self.PontoHeroi or V3(0, math.max(self.Chao + 1, 5), 0)
		self.Flutua = 0.3
		self:Voar(alvo, t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	end
	self:Rodopio((math.rad(-16) - self.Giro) / (2 * math.pi), t)
	local centro = self.S + alvo + V3(0, self.Modelo:GetAttribute("Centro").Y, 0)
	local dist = math.max(15, self.Raio * 2.75)
	local a = 0.1
	Camera.Seguir(function(dt)
		a = math.min(a + dt * 0.05, 0.5)
		-- mira um pouco para o lado: sobra espaço para a ficha à direita
		local de = centro + V3(math.sin(a) * dist, dist * 0.16, math.cos(a) * dist)
		return CFrame.lookAt(de, centro) * CF(dist * 0.24, 0, 0)
	end, 4, 60)
end

-- Interrompe a cinemática no meio (jogador tocou para pular) e deixa só o animal.
function Palco:Cortar()
	for _, f in self.Fios do
		pcall(task.cancel, f)
	end
	table.clear(self.Fios)
	table.clear(self.Seguidores)
	table.clear(self.Giros)
	table.clear(self.Escalas)
	self.Motor, self.Preso, self.PontoHeroi, self.Rodando = nil, nil, nil, nil
	self.Pasta:ClearAllChildren()
	self.Gui:ClearAllChildren()
	self.Modelo = nil
	self.Raiz = nil
	self.Giro, self.GiroVel, self.Vigor = 0, 0, 1.4
	self:Ceu(nil, 0.3)
	self:Bicho(self.RaioCena or 6)
	self:Por(V3(0, math.max(self.Chao + 1, 5), 0))
end

function Palco:Limpar()
	if not self.Vivo then
		return
	end
	self.Vivo = false
	self.Relogio:Disconnect()
	for _, f in self.Fios do
		pcall(task.cancel, f)
	end
	for _, d in self.Escondidas do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = 0
		else
			d.Enabled = true
		end
	end
	self.Pasta:Destroy()
	self.Gui:Destroy()
	self.Pos:Destroy()
	Ambiente.Camada("cena", nil, 0.8)
end

return Palco
