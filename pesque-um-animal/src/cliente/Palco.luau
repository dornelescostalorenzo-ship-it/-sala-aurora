--!nonstrict
--[[
	PALCO — onde as cinemáticas acontecem, no mar bem na frente do jogador.
	Coordenadas: (0, 0, 0) é a superfície da água; +Z aponta para a praia (onde fica a câmera), -Z para o mar aberto.
	Cada cinemática recebe um palco "p" e usa os métodos abaixo; tudo que ela cria some em p:Limpar().
]]
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local ConstrutorAnimal = require(C.ConstrutorAnimal)
local Peca = require(C.Peca)
local Raridades = require(C.Raridades)
local Adereco = require(script.Parent.Adereco)
local Ambiente = require(script.Parent.Ambiente)
local Animador = require(script.Parent.Animador)
local Camera = require(script.Parent.Camera)
local Cenario = require(script.Parent.Cenario)
local Fx = require(script.Parent.Fx)
local Kit = require(script.Parent.Kit)
local Letras = require(script.Parent.Letras)
local Ondas = require(script.Parent.Ondas)
local Sons = require(script.Parent.Sons)

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local NEON = Enum.Material.Neon
local BRANCO, PRETO = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local MEIA_VOLTA = ANG(0, math.pi, 0)
local celular = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local Palco = { Detalhe = if celular then 2 else 3 } -- detalhe do animal em cena
Palco.__index = Palco

-- o chão, a água e os paredões ficam; boias, ilhotas e barquinhos perto da cena somem
local FICA = {
	Fundo = true, Agua = true, AguaXadrez = true, Espuma = true, Penhasco = true, Topo = true, Xadrez = true, Franja = true,
	Cais = true, Letras = true, LinhaVermelha = true, BordaBranca = true, Barreira = true, Paredao = true, Duna = true, Capim = true,
}

-- o: Animal, Mutacao, Fator, X (posição do jogador na praia)
function Palco.Novo(o)
	local animal = Animais.PorId[o.Animal]
	local rar = Raridades.PorId[animal.Raridade]
	local self = setmetatable({
		Animal = animal, Mutacao = o.Mutacao, Fator = o.Fator or 1, Raridade = rar, Cor = Raridades.CorTexto(rar.Id), Cor2 = rar.Cor2,
		S = V3(math.clamp(o.X or 0, -150, 150), Config.NivelAgua, Config.LinhaVermelhaZ - 34),
		Pasta = Instance.new("Folder"), Fios = {}, Giros = {}, Escondidas = {}, Seguidores = {}, Extras = {}, Leve = celular,
		Giro = 0, GiroVel = 0, Flutua = 0, Vigor = 1.4, T = 0, Vivo = true, Escalas = {}, Originais = {},
	}, Palco)
	self.Pasta.Name = "Cinematica"
	self.Pasta.Parent = workspace
	self.Gui = Kit.Novo("Frame", { Name = "Cena", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = Kit.Efeitos })
	self.Pos = Instance.new("CFrameValue")
	self.Pos.Value = CF(self.S - V3(0, 60, 0))
	Cenario.Segurar(true)
	self:_esconder()
	Ondas.Calmar(self.S, 46)
	self.Relogio = RunService.RenderStepped:Connect(function(dt)
		self:_passo(dt)
	end)
	return self
end

-- Some com placas, corais e enfeites do mapa que ficariam na frente ou no fundo da cena.
function Palco:_esconder()
	local mapa = workspace:FindFirstChild("Mapa")
	local function some(item: Instance)
		for _, d in if item:IsA("BasePart") then { item } else item:GetDescendants() do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = 1
				table.insert(self.Escondidas, d)
			elseif d:IsA("SurfaceGui") then
				d.Enabled = false
				table.insert(self.Escondidas, d)
			end
		end
		if item:IsA("BasePart") then
			for _, g in item:GetChildren() do
				if g:IsA("SurfaceGui") then
					g.Enabled = false
					table.insert(self.Escondidas, g)
				end
			end
		end
	end
	local function tentar(pasta, meia: number, zMin: number)
		for _, item in pasta and pasta:GetChildren() or {} do
			if not FICA[item.Name] then
				local pos = if item:IsA("BasePart") then item.Position elseif item:IsA("Model") then item:GetPivot().Position else nil
				if pos and pos.Z < 4 and pos.Z > zMin and math.abs(pos.X - self.S.X) < meia and math.abs(pos.X) < 168 then
					some(item)
				end
			end
		end
	end
	local oceano = mapa and mapa:FindFirstChild("Oceano")
	if oceano then
		tentar(mapa:FindFirstChild("Praia"), 26, -30)
		for _, area in oceano:GetChildren() do
			tentar(area, 400, -330) -- o corredor do mar fica livre; só sobram os paredões
			for _, item in area:GetChildren() do
				if item.Name == "PortalArea" then
					some(item)
				end
			end
		end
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
		if not raiz.Parent then
			self.Giros[raiz], self.Escalas[raiz], self.Originais[raiz] = nil, nil, nil
			continue
		end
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
-- Põe uma malha pronta (ver Adereco) num grupo. Falso = ainda não ficou pronta: monte em blocos.
function Palco:Vestir(raiz: BasePart, nome: string, o): boolean
	return Adereco.Vestir(raiz, nome, o) ~= nil
end
-- A mesma coisa com as peças ancoradas; devolve a lista ou nil.
function Palco:Solto(nome: string, cf: CFrame, o): { BasePart }?
	return Adereco.Solto(nome, cf, o, self.Pasta)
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
-- Cresce ou encolhe um grupo inteiro (1 = tamanho original). Vale também para o animal (raiz = p.Raiz).
function Palco:_medir(raiz: BasePart)
	local itens = {}
	for _, d in (raiz.Parent :: Instance):GetDescendants() do
		if d:IsA("Weld") and d.Part1 then
			-- quem posiciona as juntas é o Animador; aqui só mudam de tamanho
			table.insert(itens, { S = if raiz == self.Raiz and d:GetAttribute("Junta") then nil else d, P = d.Part1, C0 = d.C0, T = (d.Part1 :: BasePart).Size })
		end
	end
	self.Originais[raiz] = itens
end
function Palco:Escalar(raiz: BasePart, de: number, para: number, t: number, estilo, dir)
	if not self.Originais[raiz] then
		self:_medir(raiz)
	end
	local anim = if raiz == self.Raiz then self.Anim else nil
	local function aplicar(e: number)
		e = math.max(e, 0.01)
		for _, i in self.Originais[raiz] or {} do
			if i.S then
				i.S.C0 = CF(i.C0.Position * e) * i.C0.Rotation
			end
			i.P.Size = i.T * e
		end
		if anim then
			anim.Escala = e
		end
	end
	aplicar(de)
	if raiz == self.Raiz then
		self.Aplicar = aplicar
	end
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
	for i, d in { { 0, 0, 0, 7, 2.6, 5 }, { 0.6, 1.5, -0.2, 4.4, 2.4, 3.6 }, { 4, -0.4, 0.5, 4.2, 1.9, 3.8 }, { -4.2, -0.5, 0.2, 4, 1.8, 3.4 }, { -1.7, 1, 0.9, 3, 1.8, 3.4 } } do
		por("bloco", V3(d[4], d[5], d[6]) * k, CF(V3(d[1], d[2], d[3]) * k), if i % 2 == 0 then c2 else cor, { Transp = o.Transp })
	end
	return raiz
end
-- Raios de sol num plano de frente para a câmera.
function Palco:Raios(cf: CFrame, n: number, r: number, c1, c2, transp: number?): BasePart
	local raiz, por = self:Grupo(cf)
	if self:Vestir(raiz, "raios", { Escala = r / 10, Tinge = { Fx.CorDe(c1), Fx.CorDe(c2) }, Sombra = false }) then
		return raiz
	end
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

-- FORMAS EM BLOCOS (por = função de soldar devolvida por p:Grupo) -----------------------------
-- Disco de oito lados.
function Palco.Oito(por, d: number, alt: number, cf: CFrame, cor, o)
	for i = 0, 3 do
		por("bloco", V3(d, alt, d * 0.4142), cf * ANG(0, rad(i * 45), 0), cor, o and table.clone(o))
	end
end
-- Cristal pontudo, comprido no eixo Y do cf: corpo facetado, miolo aceso.
function Palco.Cristal(por, cf: CFrame, k: number, cor, cor2)
	local claro = Fx.CorDe(cor):Lerp(Fx.CorDe(cor2), 0.45)
	por("bloco", V3(1.16, 2.5, 1.16) * k, cf * ANG(0, rad(45), 0), Fx.CorDe(cor):Lerp(PRETO, 0.12))
	por("bloco", V3(0.96, 3.2, 0.96) * k, cf * ANG(0, rad(12), 0), claro)
	por("bloco", V3(0.62, 4, 0.62) * k, cf * ANG(0, rad(45), 0), cor2, { Mat = NEON })
	por("bloco", V3(0.26, 4.7, 0.26) * k, cf, "#FFFFFF", { Mat = NEON })
end
-- Pedregulho: três blocos atravessados.
function Palco.Rocha(por, cf: CFrame, tam: Vector3, cor, cor2)
	por("bloco", tam, cf, cor)
	por("bloco", V3(tam.X * 0.84, tam.Y * 1.16, tam.Z * 0.84), cf * ANG(0, rad(38), rad(5)), cor2)
	por("bloco", V3(tam.X * 1.18, tam.Y * 0.7, tam.Z * 0.76), cf * ANG(rad(7), rad(-24), 0), cor)
end
-- Tufo de nuvem facetado, com d de diâmetro.
function Palco.Tufo(por, cf: CFrame, d: number, cor, cor2)
	por("bloco", V3(d, d * 0.62, d * 0.66), cf, cor)
	por("bloco", V3(d * 0.66, d * 0.62, d), cf * ANG(0, rad(8), 0), cor)
	por("bloco", V3(d * 0.72, d * 0.84, d * 0.72), cf * ANG(0, rad(45), 0), cor2)
end
-- Labaredas de blocos que não param quietas.
function Palco:Chama(ponto: Vector3, k: number, cores)
	local base = self:CF(ponto.X, ponto.Y, ponto.Z)
	local lista = {}
	local malha = Peca.Buscar and Peca.Buscar("chama") ~= nil
	for i, d in if malha then { { 0, 0, 3, 4.9, 3 }, { 0.3, 0.25, 2.1, 3.7, 2 }, { -0.35, -0.1, 1.9, 3.1, 2 }, { 0, 0.5, 1.3, 2.4, 1 } } else { { 0, 0, 1.9, 2.6, 3 }, { 0.55, 0.35, 1.2, 3.8, 2 }, { -0.6, -0.25, 1.1, 3.3, 2 }, { 0, 0.1, 0.9, 4.9, 1 } } do
		local tr = if malha then ({ 0.45, 0.25, 0.25, 0 })[i] elseif i == 1 then 0.15 else 0
		lista[i] = { P = self:Peca("chama", V3(1, 1, 1), base, cores[d[5]], { Mat = NEON, Transp = tr }), D = d, F = i * 2.1 + ponto.X }
	end
	self:Sempre(function(_, t)
		for _, l in lista do
			local d = l.D
			local h = d[4] * k * (0.82 + 0.26 * math.sin(t * 12 + l.F) + 0.1 * math.sin(t * 23 + l.F * 2))
			l.P.Size = V3(d[3] * k, h, d[3] * k)
			l.P.CFrame = base * CF(d[1] * k, h / 2, d[2] * k) * ANG(0, t * 2 + l.F, 0)
		end
	end)
end
-- Brasas, bolhas ou faíscas subindo sem parar em volta do palco.
function Palco:Subindo(porSegundo: number, r: number, alt: number, cores, o)
	o = o or {}
	local conta, n = 0, 0
	if celular then
		porSegundo *= 0.6
	end
	self:Sempre(function(dt)
		conta += dt * porSegundo
		while conta > 1 do
			conta -= 1
			n += 1
			local a, raio, k = math.random() * 6.28, (o.Dentro or 0.3) * r + math.random() * r * 0.7, (o.Tam or 0.35) * (0.6 + math.random() * 0.8)
			local t = (o.Tempo or 1.8) * (0.8 + math.random() * 0.4)
			local de = V3(math.sin(a) * raio, o.Y or 0.4, math.cos(a) * raio)
			local forma = o.Forma or "estrela"
			local plana = forma == "estrela" and Peca.Buscar ~= nil and Peca.Buscar(forma) ~= nil -- a estrela olha para a câmera
			local b = self:Peca(forma, if plana then V3(k * 2.2, k * 2.2, k * 0.2) else V3(k, k, k), self:CF(de.X, de.Y, de.Z) * (if plana then ANG(0, 0, n) else ANG(n, n * 2, 0)), cores[n % #cores + 1], { Mat = o.Mat or NEON })
			self:Anima(b, t, { CFrame = self:CF(math.sin(a + 0.5) * raio, de.Y + alt * (0.7 + math.random() * 0.5), math.cos(a + 0.5) * raio) * (if plana then ANG(0, 0, n + 2) else ANG(n + 3, n + 4, 2)), Transparency = 1 }, Enum.EasingStyle.Linear)
			self:Sumir(b, t)
		end
	end)
end

-- CENÁRIOS DE LUZ ----------------------------------------------------------------------------
-- Disco branco e brilhante onde o animal pousa (use com p:Prender(raiz, 0.25)).
function Palco:Disco(ponto: Vector3, r: number, cor, cor2): BasePart
	local raiz, por = self:Grupo(self:CF(ponto.X, ponto.Y, ponto.Z))
	por("cil", V3(r * 2.9, 0.2, r * 2.9), CF(0, -0.3, 0), cor, { Mat = NEON, Transp = 0.72 })
	por("cil", V3(r * 2.36, 0.3, r * 2.36), CF(0, -0.2, 0), cor, { Mat = NEON, Transp = 0.35 })
	por("cil", V3(r * 2.12, 0.42, r * 2.12), CF(0, -0.1, 0), cor2, { Mat = NEON })
	por("cil", V3(r * 1.96, 0.5, r * 1.96), CF(0, 0, 0), "#FFFFFF", { Mat = NEON })
	return raiz
end
-- Lâminas de rocha em volta de um ponto: nascem fechadas e se abrem como uma flor.
function Palco:Petalas(ponto: Vector3, n: number, r: number, alt: number, cor, luz, o)
	o = o or {}
	local escura = Fx.CorDe(cor)
	for i = 0, n - 1 do
		local a = (i + (o.Fase or 0)) / n * math.pi * 2
		local frente = math.clamp(-math.cos(a) * 1.7 + 0.3, 0, 1) -- 1 = virada para a câmera: fica baixa e deitada
		local k = (0.72 + (i * 7 % 5) * 0.13) * (1 - frente * 0.62)
		local h, w, e = alt * k, alt * 0.44 * (0.85 + (i * 3 % 4) * 0.11) * (1 - frente * 0.3), alt * 0.15 * (1 - frente * 0.4)
		local pe = self:CF(ponto.X, ponto.Y, ponto.Z) * ANG(0, a, 0) * CF(0, -0.4, -r)
		local raiz, por = self:Grupo(pe * CF(0, -h * 1.1, 0) * ANG(rad(16), 0, 0))
		if not self:Vestir(raiz, if i % 2 == 0 then "petala1" else "petala2", { Escala = V3(w / 4.4, h / 10, e / 1.05) }) then
			local tom = if i % 2 == 0 then escura else escura:Lerp(BRANCO, 0.12)
			por("bloco", V3(w, h * 0.6, e), CF(0, h * 0.3, 0), tom)
			por("cunha", V3(e, h * 0.4, w / 2), CFrame.fromMatrix(V3(w / 4, h * 0.8, 0), V3(0, 0, 1), V3(0, 1, 0), V3(-1, 0, 0)), tom)
			por("cunha", V3(e, h * 0.4, w / 2), CFrame.fromMatrix(V3(-w / 4, h * 0.8, 0), V3(0, 0, -1), V3(0, 1, 0), V3(1, 0, 0)), tom)
			por("bloco", V3(w * 0.14, h * 0.7, 0.12), CF(w * 0.12, h * 0.36, e / 2 + 0.02) * ANG(0, 0, rad(if i % 2 == 0 then 13 else -13)), luz, { Mat = NEON })
			por("bloco", V3(w * 0.1, h * 0.34, 0.12), CF(-w * 0.2, h * 0.24, e / 2 + 0.02) * ANG(0, 0, rad(if i % 2 == 0 then -28 else 28)), luz, { Mat = NEON })
		end
		Fx.Anima(raiz, o.T or 0.5, { CFrame = pe * ANG(rad(-(o.Abre or 40) - (i * 5 % 3) * 7 - frente * 30), 0, 0) }, Enum.EasingStyle.Back, nil, (o.Atraso or 0) + (i * 3 % n) * 0.012)
	end
end
-- Fitas de luz que sobem em espiral em volta de um ponto e ficam girando.
function Palco:Fitas(centro: Vector3, n: number, r: number, alt: number, cores, o): BasePart
	o = o or {}
	local raiz, por = self:Grupo(self:CF(centro.X, centro.Y, centro.Z))
	local passos = o.Passos or 15
	local vestida = o.Malha and self:Vestir(raiz, o.Malha, { Escala = r / (o.RaioMalha or 8), Sombra = false })
	for f = 0, if vestida then -1 else n - 1 do
		local a0 = f / n * math.pi * 2
		local antes
		for k = 0, passos do
			local s = k / passos
			local a = a0 + s * math.pi * 2 * (o.Voltas or 0.8)
			local raio = r * (0.78 + 0.34 * math.sin(s * math.pi))
			local q = V3(math.sin(a) * raio, (s - 0.5) * alt, math.cos(a) * raio)
			if antes then
				local d = q - antes
				local larg = (o.Larg or 0.9) * math.sin(math.clamp(s, 0.06, 0.97) * math.pi) ^ 0.7
				por("bloco", V3(0.1, larg, d.Magnitude * 1.12), CFrame.lookAt((q + antes) / 2, q), cores[f % #cores + 1], { Mat = NEON, Transp = 0.12 })
			end
			antes = q
		end
	end
	self:Girar(raiz, V3(0, o.Vel or 2.6, 0))
	return raiz
end
-- Círculo mágico deitado: anéis, estrela de oito pontas e runas.
function Palco:Circulo(ponto: Vector3, r: number, cor, cor2): BasePart
	local raiz, por = self:Grupo(self:CF(ponto.X, ponto.Y, ponto.Z))
	if self:Vestir(raiz, "circulo", { Escala = r / 10, Sombra = false }) then
		return raiz
	end
	local function anel(raio: number, larg: number, n: number, c, falha: number?)
		for i = 0, n - 1 do
			if not falha or i % falha ~= 0 then
				por("bloco", V3(raio * 6.4 / n, 0.12, larg), ANG(0, i / n * math.pi * 2, 0) * CF(0, 0, -raio), c, { Mat = NEON })
			end
		end
	end
	anel(r, r * 0.035, 28, cor2)
	anel(r * 0.93, r * 0.016, 28, cor)
	anel(r * 0.66, r * 0.026, 20, cor2)
	anel(r * 0.3, r * 0.03, 12, cor)
	local lado = r * 0.66 * math.sqrt(2)
	for q = 0, 1 do
		for i = 0, 3 do
			por("bloco", V3(lado, 0.1, r * 0.02), ANG(0, rad(q * 45 + i * 90), 0) * CF(0, 0, -lado / 2), if q == 0 then cor2 else cor, { Mat = NEON })
		end
	end
	for i = 0, 11 do -- runas
		local g = ANG(0, rad(i * 30), 0) * CF(0, 0, -r * 0.8)
		local k = r * 0.05
		por("bloco", V3(k * 0.4, 0.1, k * 2.6), g, cor2, { Mat = NEON })
		por("bloco", V3(k * 0.4, 0.1, k * (1 + i % 3 * 0.5)), g * CF(k * 0.55, 0, (i % 4 - 1.5) * k * 0.4) * ANG(0, rad(if i % 2 == 0 then 48 else -48), 0), cor2, { Mat = NEON })
		if i % 3 ~= 0 then
			por("bloco", V3(k * 0.4, 0.1, k * 1.1), g * CF(-k * 0.55, 0, (i % 3 - 1) * k * 0.7) * ANG(0, rad(if i % 2 == 0 then -48 else 48), 0), cor2, { Mat = NEON })
		end
	end
	return raiz
end
-- Rachaduras de luz que correm pelo chão a partir de um ponto.
function Palco:Rachaduras(ponto: Vector3, n: number, r: number, cor, o)
	o = o or {}
	for i = 0, n - 1 do
		local a = (i + 0.3 * math.sin(i * 5)) / n * math.pi * 2
		local antes, larg = ponto, (o.Larg or 0.7)
		for k = 1, 4 do
			local raio = r * (k / 4) ^ 0.9 * (0.75 + (i * 7 % 4) * 0.12)
			a += math.sin(i * 3.7 + k * 2.3) * 0.2
			local q = ponto + V3(math.sin(a) * raio, 0, math.cos(a) * raio)
			local p = Peca.Barra(self.S + antes, self.S + q, larg * (1.1 - k * 0.22), cor, { Mat = NEON, Pai = self.Pasta })
			local tam = p.Size
			p.Size = V3(0.05, 0.05, 0.05)
			Fx.Anima(p, 0.09, { Size = V3(tam.X, 0.16, tam.Z * 1.04) }, nil, nil, (k - 1) * 0.05)
			if o.Dura then
				Fx.Anima(p, 0.4, { Transparency = 1 }, nil, nil, o.Dura)
				self:Sumir(p, o.Dura + 0.45)
			end
			antes = q
		end
	end
end
-- Feixe de luz do céu até o ponto: desce fino e engorda.
function Palco:Feixe(ponto: Vector3, r: number, cor, cor2, t: number, alt: number?)
	local h = alt or 120
	local lista = {}
	for i, d in { { 0.34, "#FFFFFF", 0 }, { 0.66, cor2, 0.4 }, { 1, cor, 0.68 } } do
		local f = self:Peca("cil", V3(0.5, 1, 0.5), self:CF(ponto.X, ponto.Y + h, ponto.Z), d[2], { Mat = NEON, Transp = d[3] })
		Fx.Anima(f, t, { Size = V3(h, 0.7 * i, 0.7 * i), CFrame = self:CF(ponto.X, ponto.Y + h / 2, ponto.Z) * ANG(0, 0, rad(90)) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		Fx.Anima(f, 0.45, { Size = V3(h, r * 2 * d[1], r * 2 * d[1]) }, Enum.EasingStyle.Back, nil, t)
		table.insert(lista, f)
	end
	return lista
end
-- Planetas nascendo no horizonte.
function Palco:Planetas(lista, t: number?)
	for i, d in lista do -- { x, y, z, raio, cor, cor2, anel? }
		local raiz, por = self:Grupo(self:CF(d[1], d[2] - 60, d[3]) * ANG(rad(12 * i), 0, rad(16 - i * 11)))
		if not self:Vestir(raiz, "planeta" .. (i - 1) % 3 + 1, { Escala = d[4] * 2, Sombra = false }) then
			por("bola", V3(2, 2, 2) * d[4], CF(), d[5])
			for k = -1, 1 do
				local y = d[4] * 0.42 * k
				local r = math.sqrt(d[4] * d[4] - y * y)
				por("cil", V3(r * 2.03, d[4] * (0.16 + (k + 1) * 0.05), r * 2.03), CF(0, y, 0), if k == 0 then d[6] else Fx.CorDe(d[5]):Lerp(PRETO, 0.22))
			end
			if d[7] then
				for j = 0, 23 do
					por("bloco", V3(d[4] * 0.46, 0.2, d[4] * 0.42), ANG(0, rad(j * 15), 0) * CF(0, 0, -d[4] * 1.72), if j % 2 == 0 then d[6] else d[7], { Transp = 0.1 })
				end
			end
		end
		Fx.Anima(raiz, t or 1.4, { CFrame = raiz.CFrame + V3(0, 60, 0) }, Enum.EasingStyle.Quart, nil, (i - 1) * 0.12)
		self:Girar(raiz, V3(0, 0.16, 0))
	end
end

-- Chama fn(dt, t) a cada quadro até a cena acabar.
function Palco:Sempre(fn)
	table.insert(self.Seguidores, fn)
end

-- O ANIMAL ---------------------------------------------------------------------------------------------------
-- raio: tamanho em cena (o animal é escalado para caber nesse raio); id: outro animal (sombras da escada)
function Palco:Bicho(raio: number, silhueta: boolean?, id: string?, detalhe: number?)
	local fator = if id then 1 else math.clamp(self.Fator, 0.8, 1.6) ^ 0.3
	local quem = id or self.Animal.Id
	local mutacao = if id and id ~= self.Animal.Id then nil else self.Mutacao
	local escala = raio * fator / ConstrutorAnimal.RaioBase(quem)
	local q = detalhe or Palco.Detalhe
	-- o molde costuma estar pronto; se não estiver, espera um instante e aceita o melhor que houver
	if not ConstrutorAnimal.Esperar(quem, mutacao, q, 1.2) then
		q = ConstrutorAnimal.MelhorPronto(quem, mutacao, q) or q
	end
	local m = ConstrutorAnimal.Criar(quem, mutacao, { Escala = escala, Silhueta = silhueta, Detalhe = q, Prioridade = 1 })
	if self.Modelo then
		self.Escalas[self.Raiz], self.Originais[self.Raiz] = nil, nil
		self.Modelo:Destroy()
	end
	self.Modelo = m
	self.Raiz = m.PrimaryPart
	self.Anim = Animador.Novo(m)
	self.Chao = m:GetAttribute("Chao")
	self.Topo = m:GetAttribute("Topo")
	self.TamBicho = m:GetAttribute("Raio")
	self.Meio = m:GetAttribute("Centro")
	self.Raiz.CFrame = self.Pos.Value * ANG(0, self.Giro, 0)
	m.Parent = self.Pasta
	if not m:GetAttribute("Pronto") then
		m:GetAttributeChangedSignal("Pronto"):Once(function()
			if self.Modelo == m and self.Originais[self.Raiz] then
				self:_medir(self.Raiz)
				self.Aplicar(self.Anim.Escala)
			end
		end)
	end
	return m
end
-- Pontos da superfície do animal em cena, no mundo.
function Palco:Pontos(): { Vector3 }
	local lista = {}
	local locais = ConstrutorAnimal.Pontos(self.Animal.Id, self.Mutacao)
	if locais then
		local k = self.TamBicho / ConstrutorAnimal.RaioBase(self.Animal.Id)
		for i, v in locais do
			lista[i] = self.Raiz.CFrame * (v * k)
		end
	else
		for _, x in self.Modelo:GetDescendants() do
			if x:IsA("BasePart") and x.Transparency < 1 then
				table.insert(lista, x.Position)
			end
		end
	end
	return lista
end
-- Tira o animal de cena e deixa o palco pronto para a cinemática.
function Palco:Guardar()
	if self.Modelo then
		self.Escalas[self.Raiz], self.Originais[self.Raiz] = nil, nil
		self.Modelo:Destroy()
	end
	self.Modelo, self.Raiz, self.Anim = nil, nil, nil
	self.Motor, self.Rodando = nil, nil
	self.Giro, self.GiroVel, self.Flutua, self.Vigor = 0, 0, 0, 1.4
end
-- Contorno luminoso em volta do animal (nil = tira).
function Palco:Contorno(cor, fundo: number?)
	local h = self.Modelo:FindFirstChildOfClass("Highlight")
	if not cor then
		if h then
			h:Destroy()
		end
		return nil
	end
	if not h then
		h = Instance.new("Highlight")
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Adornee = self.Modelo
		h.Parent = self.Modelo
	end
	h.OutlineColor = Fx.CorDe(cor)
	h.FillColor = Color3.fromRGB(8, 8, 13)
	h.FillTransparency = fundo or 1
	return h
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

-- Nome da raridade em letras garrafais, uma por uma.
function Palco:Titulo(o)
	o = o or {}
	local f = Letras.Nova({ Texto = Formatar.Maiusculas(self.Raridade.Nome) .. "!", Cor = o.Cor or self.Cor, Cor2 = o.Cor2 or self.Cor2, Max = o.Max or 92, Esp = o.Esp or 6, Pos = UDim2.fromScale(0.5, o.Y or 0.17), Z = 9, Pai = self.Gui })
	Letras.Bater(f, 0.045, o.Som ~= false)
	return f
end

local function risco(pai, a: Vector2, b: Vector2, esp: number, cor, transp: number, z: number)
	local d = b - a
	local m = (a + b) / 2
	return Kit.Novo("Frame", {
		Name = "Risco", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(math.round(m.X), math.round(m.Y)), Size = UDim2.fromOffset(math.round(d.Magnitude + esp), math.max(1, math.round(esp))),
		Rotation = math.deg(math.atan2(d.Y, d.X)), BackgroundColor3 = cor, BackgroundTransparency = transp, BorderSizePixel = 0, ZIndex = z, Parent = pai,
	})
end
-- Rachaduras de vidro na tela, a partir de um ponto (0 a 1). Devolve o quadro.
function Palco:Vidro(x: number, y: number, cor, o)
	o = o or {}
	local w, h = Kit.Medida()
	local quadro = Kit.Novo("Frame", { Name = "Vidro", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 9, Parent = self.Gui })
	local centro, alcance = Vector2.new(x * w, y * h), math.max(w, h) * (o.Raio or 0.75)
	local n, c = o.N or 11, Fx.CorDe(cor or BRANCO)
	local voltas = {}
	for i = 1, n do
		local a = i / n * math.pi * 2 + math.sin(i * 7) * 0.22
		local antes = centro
		voltas[i] = {}
		for k = 1, 4 do
			a += math.sin(i * 5 + k * 3) * 0.13
			local q = centro + Vector2.new(math.cos(a), math.sin(a)) * alcance * ({ 0.1, 0.27, 0.56, 1 })[k]
			risco(quadro, antes, q, 5 - k, c, 0.05 + k * 0.08, 9)
			voltas[i][k] = q
			antes = q
		end
	end
	for i = 1, n do
		for k = 1, 3 do
			if (i * 3 + k) % 4 ~= 0 then
				risco(quadro, voltas[i][k], voltas[i % n + 1][k], 3.4 - k * 0.7, c, 0.12 + k * 0.12, 9)
			end
		end
	end
	return quadro
end
-- Linhas de velocidade em volta da tela; ficam tremendo até a função devolvida ser chamada (ou até acabar o tempo).
function Palco:Linhas(cor, o): () -> ()
	return Fx.Linhas(self.Gui, cor, o)
end
-- Quadros de impacto: preto e branco, contraste no talo e a tela riscada. Demora uns 0,2 s.
function Palco:Impacto(cor, n: number?)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "Impacto"
	cc.Parent = Lighting
	table.insert(self.Extras, cc)
	local tampa = Kit.Novo("Frame", { Name = "Tampa", Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, ZIndex = 7, Parent = self.Gui })
	for i = 1, n or 3 do
		local claro = i % 2 == 1
		cc.Saturation, cc.Contrast, cc.Brightness = -1, 1.4, if claro then 0.12 else -0.1
		tampa.BackgroundColor3 = if claro then BRANCO else PRETO
		tampa.BackgroundTransparency = if claro then 0.72 else 0.3
		local parar = self:Linhas(if claro then PRETO else BRANCO, { N = 34, Forca = 1, Z = 8 })
		self:Tremer(0.5 + i * 0.25, 0.1)
		task.wait(0.055)
		parar()
	end
	tampa:Destroy()
	cc:Destroy()
	if cor then
		self:Clarao(cor, 0.35, 0.1)
	end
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

-- Fecha a cena com o animal em destaque, no centro e um pouco acima, para o texto caber embaixo.
function Palco:Heroi(t: number?)
	if not self.Modelo then
		self:Bicho(self.RaioCena or 6)
	end
	self:Contorno(nil)
	for _, i in self.Gui:GetChildren() do -- o letreiro final repete a raridade embaixo
		if i.Name == "Letras" then
			i:Destroy()
		end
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
	self:Rodopio((rad(-22) - self.Giro) / (2 * math.pi), t)
	local centro = self.S + alvo + V3(0, self.Modelo:GetAttribute("Centro").Y, 0)
	local dist = math.max(11, self.TamBicho * (self.Longe or 2.2))
	local a, vai = -0.12, 1
	Camera.Seguir(function(dt)
		a += dt * 0.09 * vai
		if math.abs(a) > 0.34 then
			vai = -vai
			a = math.clamp(a, -0.34, 0.34)
		end
		local de = centro + V3(math.sin(a) * dist, dist * 0.1, math.cos(a) * dist)
		return CFrame.lookAt(de, centro) * CF(0, -dist * 0.13, 0)
	end, 4, 60)
end

-- Aparição rápida (cinemáticas desligadas ou puladas): o animal salta da água para um disco de luz.
function Palco:Prato()
	local r = 5.4
	local disco = self:Disco(V3(0, 0.3, 0), r * 0.92, self.Cor, self.Cor2)
	self:Escalar(disco, 0.05, 1, 0.3)
	self:Bicho(r)
	self:Por(V3(0, -r * 2, 0))
	self:Respingo(V3(0, 0.1, 0), 1.5)
	self:Som("agua")
	self:Anel(V3(0, 0.4, 0), r * 0.8, r * 2.2, 0.5, self.Cor2, { Larg = 0.8 })
	if self.Raridade.Ordem >= 3 then
		local raios = self:Raios(self:CF(0, r, -r - 3), 16, r * 2.6, self.Cor, self.Cor2, 0.4)
		self:Escalar(raios, 0.05, 1, 0.45)
		self:Girar(raios, V3(0, 0, 0.3))
	end
	self.PontoHeroi = V3(0, self.Chao + 0.8, 0)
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
	self.Motor, self.Preso, self.PontoHeroi, self.Rodando, self.Longe = nil, nil, nil, nil, nil
	for _, e in self.Extras do
		e:Destroy()
	end
	table.clear(self.Extras)
	table.clear(self.Originais)
	self.Pasta:ClearAllChildren()
	self.Gui:ClearAllChildren()
	self.Modelo = nil
	self.Raiz = nil
	self.Giro, self.GiroVel, self.Vigor = 0, 0, 1.4
	self:Ceu(nil, 0.3)
	self:Prato()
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
	for _, e in self.Extras do
		e:Destroy()
	end
	Ondas.Calmar(nil)
	Cenario.Segurar(false)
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
