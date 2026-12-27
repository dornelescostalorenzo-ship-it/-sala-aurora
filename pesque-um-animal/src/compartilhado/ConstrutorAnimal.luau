--!nonstrict
--[[
	Monta o modelo 3D de cada animal com peças simples (elipses, blocos, cilindros).
	A aparência vem do campo V de cada entrada em Animais.luau:
	  T = tipo de corpo · c1/c2/c3 = cores · Extra = acessórios · demais campos = proporções.
	O animal olha para -Z. As partes ficam soldadas na "Raiz"; mexa só nela.
]]

local Animais = require(script.Parent.Animais)
local Mutacoes = require(script.Parent.Mutacoes)
local Raridades = require(script.Parent.Raridades)

local ConstrutorAnimal = {}

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local BRANCO, PRETO = Color3.new(1, 1, 1), Color3.fromRGB(26, 22, 34)
local LISO, NEON, VIDRO = Enum.Material.SmoothPlastic, Enum.Material.Neon, Enum.Material.Glass

local function hex(texto)
	return if typeof(texto) == "string" then Color3.fromHex(texto) else texto
end

---------------------------------------------------------------------- contexto

local Ctx = {}
Ctx.__index = Ctx

local function tingir(ctx, cor: Color3, fixo: boolean?): Color3
	if ctx.Silhueta then
		return Color3.fromRGB(14, 20, 38)
	end
	local m = ctx.Mutacao
	if not m or fixo then
		return cor
	end
	local h, s, v = cor:ToHSV()
	if m == "dourada" then
		return Color3.fromHSV(0.115 + (h - 0.5) * 0.03, 0.62 + s * 0.3, 0.5 + v * 0.5)
	elseif m == "diamante" then
		return Color3.fromHSV(0.51, 0.12 + s * 0.4, 0.72 + v * 0.28)
	elseif m == "arcoiris" then
		ctx.Matiz = (ctx.Matiz or 0) + 0.083
		return Color3.fromHSV(ctx.Matiz % 1, 0.62, 0.7 + v * 0.3)
	elseif m == "sombria" then
		return Color3.fromHSV(0.76, 0.6, 0.08 + v * 0.22)
	elseif m == "eletrica" then
		return Color3.fromHSV(0.15 - s * 0.03, 0.35 + s * 0.5, 0.55 + v * 0.45)
	elseif m == "estelar" then
		return Color3.fromHSV(0.67 + h * 0.12, 0.55 + s * 0.2, 0.32 + v * 0.55)
	elseif m == "congelada" then
		return Color3.fromHSV(0.545, 0.22 + s * 0.3, 0.72 + v * 0.28)
	elseif m == "sangrenta" then
		return Color3.fromHSV(0.985, 0.7 + s * 0.25, 0.24 + v * 0.62)
	end
	return cor
end

-- Cria uma peça presa a uma junta. cf é relativo à junta.
function Ctx:peca(forma: string, tam: Vector3, cf: CFrame, cor, o)
	o = o or {}
	local e = self.Escala
	local j = self.Junta
	local p
	if forma == "cunha" then
		p = Instance.new("WedgePart")
	else
		p = Instance.new("Part")
		if forma == "cil" then
			p.Shape = Enum.PartType.Cylinder
		elseif forma == "bola" then
			p.Shape = Enum.PartType.Ball
		end
	end
	p.Name = o.Nome or forma
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = if self.Silhueta then LISO else (o.Mat or LISO)
	p.Color = tingir(self, hex(cor), o.Fixo)
	p.Transparency = if self.Silhueta then 0 else (o.Transp or 0)
	p.Reflectance = if self.Mutacao == "diamante" and not o.Fixo and not self.Silhueta then 0.18 else (o.Reflexo or 0)
	p.Size = V3(math.max(tam.X * e, 0.05), math.max(tam.Y * e, 0.05), math.max(tam.Z * e, 0.05))
	p.Anchored = false
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.CastShadow = o.Sombra == true
	if forma == "elip" then
		local malha = Instance.new("SpecialMesh")
		malha.MeshType = Enum.MeshType.Sphere
		malha.Parent = p
	end
	local rel = CF(cf.Position * e) * cf.Rotation
	p.CFrame = j.Parte.CFrame * rel
	local solda = Instance.new("Weld")
	solda.Name = "Solda"
	solda.Part0 = j.Parte
	solda.Part1 = p
	solda.C0 = rel
	solda.Parent = p
	p.Parent = self.Modelo
	return p
end

function Ctx:elip(x, y, z, sx, sy, sz, cor, rot, o)
	local cf = CF(x, y, z)
	if rot then
		cf *= rot
	end
	return self:peca("elip", V3(sx, sy, sz), cf, cor, o)
end

-- Repete a peça nos dois lados (espelhada no X).
function Ctx:par(forma, x, y, z, sx, sy, sz, cor, rx, ry, rz, o)
	rx, ry, rz = rx or 0, ry or 0, rz or 0
	self:peca(forma, V3(sx, sy, sz), CF(x, y, z) * ANG(0, rad(ry), 0) * ANG(rad(rx), 0, 0) * ANG(0, 0, rad(rz)), cor, o)
	self:peca(forma, V3(sx, sy, sz), CF(-x, y, z) * ANG(0, rad(-ry), 0) * ANG(rad(rx), 0, 0) * ANG(0, 0, rad(-rz)), cor, o)
end

-- Liga dois pontos com um elipsoide alongado: serve de osso, chifre, pata ou pena.
-- larg = medida na lateral, alt = medida na direção "cima".
function Ctx:osso(a: Vector3, b: Vector3, larg: number, cor, o, alt: number?, cima: Vector3?)
	local d = b - a
	cima = cima or (if math.abs(d.Unit.Y) > 0.95 then V3(0, 0, 1) else V3(0, 1, 0))
	self:peca("elip", V3(larg, alt or larg, d.Magnitude * 1.28), CFrame.lookAt((a + b) / 2, b, cima), cor, o)
end

-- Cadeia de ossos, sempre emendada, nos dois lados do corpo. pontos = { {x, y, z, largura}, ... }
function Ctx:parOssos(pontos, cor, o)
	for i = 1, #pontos - 1 do
		local a, b = pontos[i], pontos[i + 1]
		self:osso(V3(a[1], a[2], a[3]), V3(b[1], b[2], b[3]), a[4], cor, o)
		self:osso(V3(-a[1], a[2], a[3]), V3(-b[1], b[2], b[3]), a[4], cor, o)
	end
end

-- Abre uma junta animável (Cauda, Cabeca, AsaD...) e desenha dentro dela.
function Ctx:junta(nome: string, cf: CFrame, desenhar)
	local e = self.Escala
	local anterior = self.Junta
	local parte = Instance.new("Part")
	parte.Name = "Junta" .. nome
	parte.Size = V3(0.1, 0.1, 0.1)
	parte.Transparency = 1
	parte.Anchored = false
	parte.CanCollide = false
	parte.CanTouch = false
	parte.CanQuery = false
	parte.Massless = true
	parte.CastShadow = false
	local rel = CF(cf.Position * e) * cf.Rotation
	parte.CFrame = anterior.Parte.CFrame * rel
	local solda = Instance.new("Weld")
	solda.Name = nome
	solda.Part0 = anterior.Parte
	solda.Part1 = parte
	solda.C0 = rel
	solda:SetAttribute("Junta", nome)
	solda.Parent = parte
	parte.Parent = self.Modelo
	self.Junta = { Parte = parte }
	desenhar(self)
	self.Junta = anterior
	return parte
end

-- Particulas discretas, presas na raiz.
local PARTICULAS = {
	brilho = { Tex = "sparkles_main", Taxa = 5, Vida = { 0.8, 1.4 }, Vel = { 0.4, 1.2 }, Tam = 0.5, Luz = 1 },
	fogo = { Tex = "fire_main", Taxa = 12, Vida = { 0.5, 0.9 }, Vel = { 2, 4 }, Tam = 1.5, Luz = 1, Subir = true },
	bolhas = { Tex = "sparkles_main", Taxa = 4, Vida = { 1.2, 2 }, Vel = { 1, 2 }, Tam = 0.35, Luz = 0.4, Subir = true },
	neve = { Tex = "sparkles_main", Taxa = 6, Vida = { 1.2, 2 }, Vel = { 0.5, 1 }, Tam = 0.3, Luz = 0.6 },
	raios = { Tex = "sparkles_main", Taxa = 14, Vida = { 0.15, 0.35 }, Vel = { 3, 6 }, Tam = 0.6, Luz = 1 },
	trevas = { Tex = "smoke_main", Taxa = 6, Vida = { 1, 1.8 }, Vel = { 0.6, 1.4 }, Tam = 2.2, Luz = 0, Subir = true },
	estrelas = { Tex = "sparkles_main", Taxa = 8, Vida = { 1, 2 }, Vel = { 0.3, 0.8 }, Tam = 0.7, Luz = 1 },
}

function Ctx:particula(tipo: string, cor, cor2)
	local d = PARTICULAS[tipo]
	if not d or self.Silhueta or self.SemParticulas then
		return
	end
	cor = hex(cor)
	cor2 = if cor2 then hex(cor2) else cor
	local e = self.Escala
	local p = Instance.new("ParticleEmitter")
	p.Name = "Fx_" .. tipo
	p.Texture = "rbxasset://textures/particles/" .. d.Tex .. ".dds"
	p.Rate = d.Taxa
	p.Lifetime = NumberRange.new(d.Vida[1], d.Vida[2])
	p.Speed = NumberRange.new(d.Vel[1] * e, d.Vel[2] * e)
	p.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, d.Tam * e),
		NumberSequenceKeypoint.new(1, 0),
	})
	p.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1),
	})
	p.Color = ColorSequence.new(cor, cor2)
	p.LightEmission = d.Luz
	p.Rotation = NumberRange.new(0, 360)
	p.RotSpeed = NumberRange.new(-60, 60)
	p.SpreadAngle = if d.Subir then Vector2.new(25, 25) else Vector2.new(180, 180)
	p.EmissionDirection = Enum.NormalId.Top
	p.Parent = self.Raiz
end

------------------------------------------------------------------ rosto e enfeites

-- estilo: normal, bravo, sono, brilho, vazio
function Ctx:olhos(x, y, z, r, estilo, corIris)
	estilo = estilo or "normal"
	corIris = corIris or PRETO
	if estilo == "brilho" then
		self:par("elip", x, y, z + r * 0.12, r * 2, r * 2.1, r * 1.3, "#140A1E", 0, -12, 0, { Fixo = true, Nome = "Orbita" })
		self:par("bola", x, y, z - r * 0.3, r * 1.3, r * 1.3, r * 1.3, corIris, 0, 0, 0, { Mat = NEON, Fixo = true, Nome = "Olho" })
		return
	end
	if estilo == "vazio" then
		self:par("elip", x, y, z, r * 1.5, r * 1.6, r * 1.2, PRETO, 0, 0, 0, { Fixo = true, Nome = "Olho" })
		self:par("bola", x, y, z - r * 0.45, r * 0.45, r * 0.45, r * 0.45, corIris, 0, 0, 0, { Mat = NEON, Fixo = true, Nome = "Pupila" })
		return
	end
	self:par("elip", x, y, z, r * 1.7, r * 1.9, r * 1.4, BRANCO, 0, -12, 0, { Fixo = true, Nome = "Olho" })
	self:par("elip", x + r * 0.02, y, z - r * 0.42, r * 1.05, r * 1.25, r * 0.9, corIris, 0, -12, 0, { Fixo = true, Nome = "Pupila" })
	self:par("elip", x - r * 0.18, y + r * 0.34, z - r * 0.84, r * 0.4, r * 0.4, r * 0.2, BRANCO, 0, 0, 0, { Fixo = true, Nome = "Reflexo" })
	if estilo == "bravo" then
		self:par("elip", x, y + r * 0.82, z - r * 0.3, r * 2, r * 0.65, r * 1.5, self.D.c1, 0, 0, 24, { Nome = "Sobrancelha" })
	elseif estilo == "sono" then
		self:par("elip", x, y + r * 0.5, z - r * 0.18, r * 1.95, r * 1.35, r * 1.6, self.D.c1, 0, 0, 0, { Nome = "Palpebra" })
	end
end

function Ctx:bochechas(x, y, z, r)
	self:par("elip", x, y, z, r * 1.5, r, r * 0.5, "#FF8FA8", 0, -25, 0, { Transp = 0.15 })
end

function Ctx:sorriso(y, z, larg)
	self:elip(0, y, z, larg, larg * 0.32, 0.12, "#5A2436", nil, { Fixo = true })
end

function Ctx:dentes(y, z, larg, n, tam)
	for i = 1, n do
		local x = (i - (n + 1) / 2) * larg / n
		self:elip(x, y, z + math.abs(x) * 0.25, tam * 0.7, tam * 1.6, tam * 0.6, "#FFFFFF", nil, { Fixo = true })
	end
end

-- Pintas espalhadas sobre um elipsoide (raios a, b, c).
function Ctx:pintas(a, b, c, cor, lista, yc, zc)
	for _, q in lista do
		local t, f, r = rad(q[1]), rad(q[2]), q[3]
		local n = V3(math.sin(t) * math.cos(f), math.sin(f), -math.cos(t) * math.cos(f))
		local pos = V3(n.X * a, n.Y * b, n.Z * c)
		local normal = V3(n.X / a, n.Y / b, n.Z / c).Unit
		local cf = CFrame.lookAt(pos + V3(0, yc or 0, zc or 0), pos + V3(0, yc or 0, zc or 0) + normal, if math.abs(normal.Y) > 0.95 then V3(0, 0, 1) else V3(0, 1, 0))
		self:peca("elip", V3(r, r * 0.9, r * 0.28), cf, cor)
	end
end

-- Faixas ao redor do corpo.
function Ctx:listras(a, b, c, cor, posicoes, esp, yc)
	for _, z in posicoes do
		local s = math.sqrt(math.max(0.02, 1 - (z / c) ^ 2))
		self:elip(0, yc or 0, z, a * 2 * s * 1.035, b * 2 * s * 1.035, esp or 0.4, cor)
	end
end

function Ctx:nadadeiraPar(nome, x, y, z, comp, larg, cor, angulo)
	for _, lado in { 1, -1 } do
		self:junta(nome .. (if lado == 1 then "D" else "E"), CF(x * lado, y, z) * ANG(0, 0, rad((angulo or 25) * -lado)), function(c)
			c:elip(comp * 0.42 * lado, 0, larg * 0.12, comp, 0.18, larg, cor, ANG(0, rad(-22 * lado), 0))
		end)
	end
end

-- Rabo de peixe: gomos que afinam, terminando em leque. Usado nos híbridos da fazenda.
function Ctx:raboDePeixe(z, y, larg, alt, comp, cor, corLeque)
	self:junta("Cauda", CF(0, y, z), function(c)
		c:elip(0, -0.05, comp * 0.18, larg * 0.92, alt * 0.88, comp * 0.62, cor)
		c:elip(0, 0.08, comp * 0.48, larg * 0.66, alt * 0.62, comp * 0.55, cor)
		c:elip(0, 0.34, comp * 0.76, larg * 0.42, alt * 0.42, comp * 0.46, cor)
		c:osso(V3(0, 0.36, comp * 0.84), V3(0, 0.5 + alt * 0.52, comp * 1.3), larg * 0.16, corLeque, nil, alt * 0.42)
		c:osso(V3(0, 0.36, comp * 0.84), V3(0, 0.3 - alt * 0.3, comp * 1.3), larg * 0.16, corLeque, nil, alt * 0.38)
		c:elip(0, alt * 0.44, comp * 0.42, larg * 0.12, alt * 0.42, comp * 0.5, corLeque, ANG(rad(28), 0, 0))
	end)
end

local function anel(c, raio, n, tam, cf, cor, o)
	for i = 1, n do
		local a = i / n * math.pi * 2
		c:peca("bloco", V3(2 * math.pi * raio / n * 1.12, tam, tam), cf * CFrame.Angles(0, a, 0) * CF(0, 0, -raio), cor, o)
	end
end

local EXTRAS = {}

function EXTRAS.chapeu_palha(c, t)
	c:elip(t.X, t.Y + 0.05, t.Z, 2.3 * c.K, 0.22 * c.K, 2.3 * c.K, "#F0CE6E", ANG(rad(-6), 0, 0), { Fixo = true })
	c:elip(t.X, t.Y + 0.3 * c.K, t.Z, 1.25 * c.K, 0.95 * c.K, 1.25 * c.K, "#E8BE55", ANG(rad(-6), 0, 0), { Fixo = true })
	c:elip(t.X, t.Y + 0.2 * c.K, t.Z, 1.32 * c.K, 0.32 * c.K, 1.32 * c.K, "#D8463C", ANG(rad(-6), 0, 0), { Fixo = true })
end

function EXTRAS.chapeu_pirata(c, t)
	c:elip(t.X, t.Y + 0.3 * c.K, t.Z, 2.7 * c.K, 0.95 * c.K, 1.1 * c.K, "#231F2B", nil, { Fixo = true })
	c:elip(t.X, t.Y + 0.55 * c.K, t.Z, 1.5 * c.K, 1.15 * c.K, 1.2 * c.K, "#231F2B", nil, { Fixo = true })
	c:elip(t.X, t.Y + 0.12 * c.K, t.Z, 2.4 * c.K, 0.28 * c.K, 1.2 * c.K, "#F2C24B", nil, { Fixo = true })
	c:elip(t.X, t.Y + 0.62 * c.K, t.Z - 0.58 * c.K, 0.48 * c.K, 0.5 * c.K, 0.2 * c.K, "#FFFFFF", nil, { Fixo = true })
end

function EXTRAS.gorro(c, t)
	c:elip(t.X, t.Y + 0.12 * c.K, t.Z, 1.75 * c.K, 0.5 * c.K, 1.75 * c.K, "#FFFFFF", nil, { Fixo = true })
	c:elip(t.X, t.Y + 0.42 * c.K, t.Z, 1.5 * c.K, 1.15 * c.K, 1.5 * c.K, "#E2433F", nil, { Fixo = true })
	c:peca("bola", V3(0.55, 0.55, 0.55) * c.K, CF(t.X, t.Y + 1.1 * c.K, t.Z), "#FFFFFF", { Fixo = true })
end

function EXTRAS.coroa(c, t)
	local k = c.K
	c:peca("cil", V3(0.42 * k, 1.35 * k, 1.35 * k), CF(t.X, t.Y + 0.18 * k, t.Z) * ANG(0, 0, rad(90)), "#FFC93C", { Fixo = true, Reflexo = 0.15 })
	for i = 1, 6 do
		local a = i / 6 * math.pi * 2
		local px, pz = t.X + math.sin(a) * 0.58 * k, t.Z + math.cos(a) * 0.58 * k
		c:elip(px, t.Y + 0.55 * k, pz, 0.26 * k, 0.75 * k, 0.26 * k, "#FFC93C", nil, { Fixo = true })
		c:peca("bola", V3(0.2, 0.2, 0.2) * k, CF(px, t.Y + 0.95 * k, pz), if i % 2 == 0 then "#FF4D6D" else "#4DD8FF", { Fixo = true, Mat = NEON })
	end
end

function EXTRAS.halo(c, t)
	c:junta("Halo", CF(t.X, t.Y + 1.05 * c.K, t.Z) * ANG(rad(-10), 0, 0), function(q)
		anel(q, 0.85 * c.K, 12, 0.17 * c.K, CF(), "#FFF2A8", { Fixo = true, Mat = NEON })
	end)
end

function EXTRAS.boia(c)
	local r = (c.D.boiaR or 1.6)
	for i = 1, 12 do
		local a = i / 12 * math.pi * 2
		c:elip(math.sin(a) * r, c.BoiaY or -0.7, math.cos(a) * r, 1.05, 0.85, 1.05, if i % 4 < 2 then "#FF5B50" else "#FFFFFF", ANG(0, a, 0), { Fixo = true })
	end
end

function EXTRAS.cachecol(c)
	local g = c.Gola or { 0, 0.4, -0.6, 1.2 }
	for i = 1, 10 do
		local a = i / 10 * math.pi * 2
		c:elip(g[1] + math.sin(a) * g[4] * 0.62, g[2], g[3] + math.cos(a) * g[4] * 0.62, g[4] * 0.62, g[4] * 0.42, g[4] * 0.62, if i % 2 == 0 then "#E2433F" else "#F7F2E8", nil, { Fixo = true })
	end
	c:elip(g[1] + g[4] * 0.3, g[2] - g[4] * 0.55, g[3] - g[4] * 0.62, g[4] * 0.4, g[4] * 1, g[4] * 0.22, "#E2433F", ANG(0, 0, rad(10)), { Fixo = true })
end

function EXTRAS.oculos(c)
	local o = c.Olho
	if o then
		c:par("elip", o.X, o.Y, o.Z - o.R * 0.75, o.R * 2.5, o.R * 2, 0.22, "#1C1C28", 0, -10, 0, { Fixo = true })
		c:peca("bloco", V3(o.X * 2, 0.14, 0.14), CF(0, o.Y + o.R * 0.45, o.Z - o.R * 0.85), "#1C1C28", { Fixo = true })
		c:par("elip", o.X - o.R * 0.35, o.Y + o.R * 0.35, o.Z - o.R * 0.95, o.R * 0.7, o.R * 0.4, 0.12, "#8FD8FF", 0, -10, 20, { Fixo = true })
	end
end

function EXTRAS.tapa_olho(c)
	local o = c.Olho
	if o then
		c:elip(o.X, o.Y, o.Z - o.R * 0.6, o.R * 2.3, o.R * 2.3, o.R * 0.9, "#1C1C28", nil, { Fixo = true })
		c:peca("bloco", V3(o.X * 3.4, 0.13, 0.13), CF(0, o.Y + o.R * 1.05, o.Z - o.R * 0.35) * ANG(0, 0, rad(-12)), "#1C1C28", { Fixo = true })
	end
end

function EXTRAS.flor(c, t)
	for i = 1, 6 do
		local a = i / 6 * math.pi * 2
		c:elip(t.X + 0.45 + math.sin(a) * 0.32, t.Y + 0.1 + math.cos(a) * 0.32, t.Z - 0.35, 0.42, 0.42, 0.16, "#FFFFFF", nil, { Fixo = true })
	end
	c:elip(t.X + 0.45, t.Y + 0.1, t.Z - 0.45, 0.34, 0.34, 0.2, "#FFCB3D", nil, { Fixo = true })
end

function EXTRAS.capacete(c, t)
	local k = c.K
	local cen = c.CentroCabeca or V3(0, 0, 0)
	c:peca("bola", V3(1, 1, 1) * (c.RaioCabeca or 1.6) * 2.5, CF(cen), "#BFE9FF", { Transp = 0.72, Mat = VIDRO, Fixo = true })
	c:elip(cen.X, cen.Y - (c.RaioCabeca or 1.6) * 1.05, cen.Z, 2.2 * k, 0.4 * k, 2.2 * k, "#E9EEF6", nil, { Fixo = true })
	c:peca("cil", V3(0.7, 0.1, 0.1), CF(t.X + 0.6 * k, t.Y + 0.85 * k, t.Z) * ANG(0, 0, rad(80)), "#E9EEF6", { Fixo = true })
	c:peca("bola", V3(0.28, 0.28, 0.28), CF(t.X + 0.66 * k, t.Y + 1.25 * k, t.Z), "#FF4D4D", { Fixo = true, Mat = NEON })
end

function EXTRAS.aneis(c)
	local r = c.Porte * 0.78
	c:junta("Orbita", CF(c.Centro) * ANG(rad(22), 0, rad(14)), function(q)
		anel(q, r, 22, 0.2, CF(), c.D.c3 or "#FFE27A", { Mat = NEON, Transp = 0.1 })
		anel(q, r * 1.16, 22, 0.1, CF(), "#FFFFFF", { Mat = NEON, Transp = 0.35 })
	end)
end

function EXTRAS.orbitas(c)
	local r = c.Porte * 0.74
	c:junta("Orbita", CF(c.Centro) * ANG(rad(16), 0, rad(-12)), function(q)
		for i = 1, 6 do
			local a = i / 6 * math.pi * 2
			q:peca("bola", V3(1, 1, 1) * (0.28 + (i % 3) * 0.12), CF(math.sin(a) * r, math.sin(a * 2) * 0.4, math.cos(a) * r), if i % 2 == 0 then (c.D.c3 or "#FFE27A") else "#FFFFFF", { Mat = NEON })
		end
	end)
end

function EXTRAS.cristais(c)
	local d = c.Dorso
	for i, q in { { 0, 0, 1.5, 0 }, { 0.55, 0.45, 1.1, 24 }, { -0.55, 0.35, 1.2, -22 }, { 0.2, 1.1, 0.95, 12 }, { -0.25, -0.75, 0.9, -10 } } do
		c:peca("bloco", V3(0.42, q[3], 0.42), CF(d.X + q[1], d.Y + q[3] * 0.32, d.Z + q[2]) * ANG(rad(8 * i - 20), rad(45), rad(-q[4])), c.D.c3 or "#8EF3FF", { Mat = NEON, Transp = 0.12 })
	end
end

function EXTRAS.espinhos(c)
	local d = c.Dorso
	for i = -2, 3 do
		c:elip(d.X, d.Y + 0.2 - math.abs(i) * 0.12, d.Z + i * 0.72, 0.28, 1.25 - math.abs(i) * 0.14, 0.5, c.D.c3 or "#FFFFFF", ANG(rad(-22), 0, 0))
	end
end

-- Asas de pena: um leque de penas longas atrás e outro de penas curtas na frente.
function EXTRAS.asas(c)
	local d = c.Dorso
	local cor = c.D.corAsa or "#FFFFFF"
	local cor2 = c.D.corAsa2 or cor
	local t = (c.D.asaT or 1)
	for _, lado in { 1, -1 } do
		c:junta(if lado == 1 then "AsaD" else "AsaE", CF(d.X + 0.5 * lado, d.Y - 0.35, d.Z) * ANG(0, rad(-42 * lado), 0), function(q)
			for i, pena in { { 80, 2.9 }, { 58, 3.2 }, { 37, 2.9 }, { 17, 2.4 }, { -4, 1.8 } } do
				local a, comp = rad(pena[1]), pena[2] * t
				local dir = V3(math.cos(a) * lado, math.sin(a), 0)
				q:osso(dir * 0.35 + V3(0, 0, 0.05 * i), dir * comp + V3(0, 0, 0.05 * i), 0.86 * t, cor2, nil, 0.2, V3(0, 0, 1))
				q:osso(dir * 0.2 + V3(0, 0, 0.05 * i - 0.16), dir * comp * 0.62 + V3(0, 0, 0.05 * i - 0.16), 0.8 * t, cor, nil, 0.24, V3(0, 0, 1))
			end
			q:elip(0.45 * t * lado, 0.45 * t, -0.1, 1.35 * t, 1.35 * t, 0.5, cor)
		end)
	end
end

-- Asas de dragão: três dedos com membrana entre eles.
function EXTRAS.asas_dragao(c)
	local d = c.Dorso
	local cor, cor2 = c.D.c1, c.D.corAsa or c.D.c3
	local t = (c.D.asaT or 1)
	for _, lado in { 1, -1 } do
		c:junta(if lado == 1 then "AsaD" else "AsaE", CF(d.X + 0.55 * lado, d.Y - 0.35, d.Z) * ANG(0, rad(-40 * lado), 0), function(q)
			local function dir(graus, comp)
				local a = rad(graus)
				return V3(math.cos(a) * comp * lado * t, math.sin(a) * comp * t, 0)
			end
			for i, m in { { 58, 3.4 }, { 30, 3.1 }, { 4, 2.4 } } do
				q:osso(dir(m[1], 0.3) + V3(0, 0, 0.04 * i), dir(m[1], m[2]) + V3(0, 0, 0.04 * i), 1.9 * t, cor2, nil, 0.14, V3(0, 0, 1))
			end
			for _, m in { { 74, 3.7 }, { 45, 3.6 }, { 17, 3 }, { -10, 2.1 } } do
				q:osso(dir(m[1], 0.1), dir(m[1], m[2]), 0.3, cor)
			end
			q:osso(dir(74, 3.55), dir(76, 4.3), 0.26, "#FFFFFF")
		end)
	end
end

function EXTRAS.jardim(c)
	local d = c.Dorso
	c:elip(d.X, d.Y - 0.35, d.Z + 0.2, 2.9, 0.9, 3.6, "#6CC24A")
	c:peca("cil", V3(1.2, 0.34, 0.34), CF(d.X, d.Y + 0.55, d.Z + 0.6) * ANG(0, 0, rad(90)), "#8A5A33")
	c:elip(d.X, d.Y + 1.55, d.Z + 0.6, 1.8, 1.5, 1.8, "#4FAE3D")
	for i, q in { { 0.4, 1.6, 0.05 }, { -0.5, 1.35, 0.35 }, { 0.15, 2, 1.1 }, { -0.2, 1.4, -0.2 } } do
		c:peca("bola", V3(0.3, 0.3, 0.3), CF(d.X + q[1], d.Y + q[2] - (i % 2) * 0.1, d.Z + q[3]), "#FF4B3E")
	end
	for i, q in { { 0.8, -0.7 }, { -0.85, -0.35 }, { -0.7, 1.4 }, { 0.85, 1.35 } } do
		c:elip(d.X + q[1], d.Y + 0.02, d.Z + q[2], 0.42, 0.3, 0.42, if i % 2 == 0 then "#FFFFFF" else "#FFD23F")
	end
end

function EXTRAS.antena(c, t)
	c:junta("Antena", CF(t.X, t.Y, t.Z), function(q)
		q:peca("cil", V3(1.15, 0.13, 0.13), CF(0, 0.45, -0.25) * ANG(0, rad(90), 0) * ANG(0, 0, rad(62)), c.D.c1)
		q:peca("cil", V3(1, 0.12, 0.12), CF(0, 0.92, -0.95) * ANG(0, rad(90), 0) * ANG(0, 0, rad(8)), c.D.c1)
		local luz = q:peca("bola", V3(0.62, 0.62, 0.62), CF(0, 0.72, -1.55), c.D.c3 or "#9CFFEA", { Mat = NEON, Fixo = true })
		if not c.Silhueta and not c.SemParticulas then
			local pl = Instance.new("PointLight")
			pl.Color = hex(c.D.c3 or "#9CFFEA")
			pl.Range = 9
			pl.Brightness = 1.6
			pl.Parent = luz
		end
	end)
end

function EXTRAS.moedas(c)
	local d = c.Dorso
	for i, q in { { 0.3, 0, -0.5 }, { -0.35, 0.05, 0.1 }, { 0.2, 0.1, 0.8 }, { -0.15, 0.22, -0.2 } } do
		c:peca("cil", V3(0.12, 0.62, 0.62), CF(d.X + q[1], d.Y + q[2], d.Z + q[3]) * ANG(rad(20 * i), 0, rad(90 + 14 * i)), "#FFCB3D", { Fixo = true, Reflexo = 0.2 })
	end
end

-- Efeitos de partícula usados como "Extra"
for nome in PARTICULAS do
	EXTRAS["fx_" .. nome] = function(c)
		c:particula(nome, c.D.fx1 or c.D.c3 or c.D.c1, c.D.fx2)
	end
end

------------------------------------------------------------------ tipos de corpo

local T = {}

function T.peixe(c, d)
	local L, A, W = d.comp or 4, d.alt or 2.6, d.larg or 1.7
	c.Porte, c.Dorso, c.K = L, V3(0, A * 0.46, 0.1), W * 0.55
	c.Centro = V3(0, 0, 0)
	c:elip(0, 0, 0, W, A, L, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -A * 0.12, -L * 0.03, W * 0.93, A * 0.82, L * 0.86, d.c2)
	c:elip(0, A * 0.08, 0.02, W * 1.03, A * 0.88, L * 0.93, d.c1)
	if d.listras then
		c:listras(W / 2, A / 2, L / 2, d.listras, d.listrasZ or { -L * 0.2, L * 0.08, L * 0.32 }, d.listrasE)
	end
	if d.pintas then
		c:pintas(W * 0.52, A * 0.46, L * 0.47, d.pintas, { { 70, 20, 0.5 }, { 110, 5, 0.42 }, { 95, 38, 0.36 }, { 130, 25, 0.34 }, { -70, 20, 0.5 }, { -110, 5, 0.42 }, { -95, 38, 0.36 }, { -130, 25, 0.34 } }, 0, 0)
	end
	local leq = d.leque or 1
	c:junta("Cauda", CF(0, 0, L * 0.45), function(q)
		q:elip(0, 0, 0.1, W * 0.34, A * 0.34, 0.9, d.c1)
		q:elip(0, A * 0.3 * leq, L * 0.17, 0.2, A * 0.42 * leq, L * 0.4 * leq, d.c3, ANG(rad(42), 0, 0))
		q:elip(0, -A * 0.3 * leq, L * 0.17, 0.2, A * 0.42 * leq, L * 0.4 * leq, d.c3, ANG(rad(-42), 0, 0))
	end)
	if not d.semDorsal then
		c:elip(0, A * 0.5, L * 0.06, 0.2, A * 0.5, L * 0.42, d.c3, ANG(rad(-14), 0, 0))
		c:elip(0, -A * 0.46, L * 0.16, 0.18, A * 0.34, L * 0.22, d.c3, ANG(rad(20), 0, 0))
	end
	c:nadadeiraPar("Nad", W * 0.44, -A * 0.12, -L * 0.06, L * 0.27, L * 0.2, d.c3, 22)
	local ox, oy, oz, r = W * 0.37, A * 0.13, -L * 0.33, d.olho or 0.36
	c.Olho = { X = ox, Y = oy, Z = oz, R = r }
	c:olhos(ox, oy, oz, r, d.olhar, d.iris)
	if d.bico then -- espada
		c:peca("cil", V3(L * 0.62, 0.24, 0.24), CF(0, -A * 0.02, -L * 0.74) * ANG(0, rad(90), 0), d.corBico or d.c1)
		c:elip(0, -A * 0.02, -L * 1.05, 0.16, 0.16, 0.5, d.corBico or d.c1)
	elseif d.bocao then -- anglerfish
		c:elip(0, -A * 0.2, -L * 0.42, W * 0.82, A * 0.4, L * 0.22, "#2B0F1E", nil, { Fixo = true })
		c:dentes(-A * 0.05, -L * 0.52, W * 0.7, 5, 0.26)
		c:dentes(-A * 0.36, -L * 0.49, W * 0.6, 4, 0.26)
	elseif d.focinhoPorco then
		c:peca("cil", V3(0.42, 0.95, 0.95), CF(0, -A * 0.03, -L * 0.5) * ANG(0, rad(90), 0), d.c3)
		c:par("elip", 0.17, -A * 0.03, -L * 0.5 - 0.2, 0.16, 0.26, 0.1, "#7A2E45", 0, 0, 0, { Fixo = true })
		c:sorriso(-A * 0.28, -L * 0.44, 0.7)
	else
		c:elip(0, -A * 0.12, -L * 0.475, W * 0.34, A * 0.14, 0.4, d.labio or d.c3)
		c:elip(0, -A * 0.12, -L * 0.5, W * 0.18, A * 0.06, 0.4, "#5A2436", nil, { Fixo = true })
	end
	if not d.semBochecha then
		c:bochechas(W * 0.42, -A * 0.08, -L * 0.3, 0.26)
	end
	if d.espinhosBaiacu then
		for i = 1, 14 do
			local a, f = i * 2.4, ((i * 37) % 100) / 100 * 2.2 - 0.9
			local n = V3(math.sin(a) * math.cos(f), math.sin(f), math.cos(a) * math.cos(f) * 0.8 + 0.25).Unit
			local pos = V3(n.X * W * 0.5, n.Y * A * 0.5, n.Z * L * 0.48)
			c:peca("elip", V3(0.2, 0.2, 0.75), CFrame.lookAt(pos, pos + n + V3(0, 0.001, 0)), d.c2)
		end
	end
	if d.orelhaPorco then
		c:par("elip", W * 0.3, A * 0.47, -L * 0.2, 0.75, 0.85, 0.22, d.c3, -20, 0, -28)
	end
	return V3(0, A * 0.47, -L * 0.14)
end

function T.tubarao(c, d)
	local L, A, W = d.comp or 6.4, d.alt or 2.3, d.larg or 2.2
	c.Porte, c.Dorso, c.K, c.Centro = L, V3(0, A * 0.46, 0), 0.85, V3(0, 0, 0)
	c:elip(0, 0, 0, W, A, L, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -A * 0.13, -L * 0.03, W * 0.92, A * 0.8, L * 0.88, d.c2)
	c:elip(0, A * 0.1, 0, W * 1.03, A * 0.84, L * 0.95, d.c1)
	c:elip(0, A * 0.06, -L * 0.4, W * 0.62, A * 0.52, L * 0.3, d.c1)
	c:osso(V3(0, A * 0.3, -0.1), V3(0, A * 1.02, 0.75), 0.24, d.c1, nil, 1.3)
	c:junta("Cauda", CF(0, 0, L * 0.42), function(q)
		q:elip(0, 0, 0.2, W * 0.36, A * 0.36, 1.6, d.c1)
		q:osso(V3(0, 0, 0.55), V3(0, A * 0.82, 1.55), 0.22, d.c1, nil, 0.92)
		q:osso(V3(0, 0, 0.55), V3(0, -A * 0.48, 1.2), 0.22, d.c1, nil, 0.75)
	end)
	c:nadadeiraPar("Nad", W * 0.42, -A * 0.18, -0.35, 1.9, 0.95, d.c1, 24)
	c:elip(0, -A * 0.24, -L * 0.36, W * 0.64, A * 0.3, L * 0.18, "#4A1626", nil, { Fixo = true })
	c:dentes(-A * 0.14, -L * 0.45, W * 0.52, 6, 0.22)
	c:dentes(-A * 0.36, -L * 0.42, W * 0.44, 5, 0.18)
	for i = 0, 2 do
		c:par("elip", W * 0.49, -A * 0.02, -L * 0.16 + i * 0.28, 0.1, 0.62, 0.1, "#3A4656", 0, 0, 8, { Fixo = true })
	end
	local ox, oy, oz, r = W * 0.38, A * 0.16, -L * 0.33, d.olho or 0.32
	c.Olho = { X = ox, Y = oy, Z = oz, R = r }
	c:olhos(ox, oy, oz, r, d.olhar or "bravo", d.iris)
	if d.listras then
		c:listras(W * 0.515, A * 0.42, L * 0.475, d.listras, { -L * 0.06, L * 0.1, L * 0.25 }, 0.26, A * 0.1)
	end
	if d.chifres then
		c:parOssos({ { W * 0.2, A * 0.3, -L * 0.24, 0.52 }, { W * 0.6, A * 0.56, -L * 0.27, 0.42 }, { W * 0.68, A * 0.86, -L * 0.34, 0.3 }, { W * 0.62, A * 1.08, -L * 0.39, 0.2 } }, "#F6ECD2")
	end
	if d.crista then
		for i = 0, 3 do
			c:elip(0, A * 0.55 - math.abs(i - 1) * 0.08, -L * 0.36 + i * 0.42, 0.24, 0.85, 0.62, "#F0453A", ANG(rad(-14), 0, 0))
		end
		c:elip(0, -A * 0.46, -L * 0.36, 0.34, 0.75, 0.42, "#F0453A")
		c:elip(0, A * 0.02, -L * 0.55, 0.62, 0.42, 0.95, "#FFB52E")
	end
	return V3(0, A * 0.44, -L * 0.26)
end

function T.baleia(c, d)
	local L, A, W = d.comp or 7, d.alt or 3.5, d.larg or 3.5
	c.Porte, c.Dorso, c.K, c.Centro = L, V3(0, A * 0.48, 0.3), 1.05, V3(0, 0, 0)
	c:elip(0, 0, -L * 0.06, W, A, L * 0.86, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -A * 0.12, -L * 0.1, W * 0.94, A * 0.84, L * 0.78, d.c2)
	c:elip(0, A * 0.08, -L * 0.04, W * 1.03, A * 0.88, L * 0.84, d.c1)
	for i = -2, 2 do
		c:elip(i * W * 0.14, -A * 0.44 + math.abs(i) * 0.09, -L * 0.18, 0.12, 0.3, L * 0.42, d.c1, nil, { Transp = 0.35 })
	end
	c:junta("Cauda", CF(0, 0, L * 0.32), function(q)
		q:elip(0, 0.05, 0.35, W * 0.46, A * 0.42, L * 0.34, d.c1)
		q:elip(0, 0.35, L * 0.2, W * 0.24, A * 0.22, L * 0.24, d.c1)
		q:elip(0.95, 0.5, L * 0.32, 2.1, 0.26, 1.05, d.c3 or d.c1, ANG(0, rad(-28), 0))
		q:elip(-0.95, 0.5, L * 0.32, 2.1, 0.26, 1.05, d.c3 or d.c1, ANG(0, rad(28), 0))
	end)
	c:nadadeiraPar("Nad", W * 0.44, -A * 0.2, -L * 0.1, 2.1, 1.05, d.c3 or d.c1, 30)
	local ox, oy, oz, r = W * 0.42, A * 0.0, -L * 0.3, d.olho or 0.34
	c.Olho = { X = ox, Y = oy, Z = oz, R = r }
	c:olhos(ox, oy, oz, r, d.olhar, d.iris)
	c:bochechas(W * 0.44, -A * 0.12, -L * 0.29, 0.3)
	c:sorriso(-A * 0.14, -L * 0.468, W * 0.32)
	if d.pintas then
		c:pintas(W * 0.52, A * 0.47, L * 0.42, d.pintas, { { 60, 35, 0.5 }, { 85, 18, 0.38 }, { 110, 40, 0.55 }, { 130, 15, 0.4 }, { -60, 35, 0.5 }, { -85, 18, 0.38 }, { -110, 40, 0.55 }, { -130, 15, 0.4 }, { 0, 62, 0.45 }, { 170, 58, 0.5 } }, A * 0.06, -L * 0.04)
	end
	if d.chifreNarval then
		for i = 0, 5 do
			c:elip(0, A * 0.18 + i * 0.13, -L * 0.48 - i * 0.42, 0.44 - i * 0.06, 0.44 - i * 0.06, 0.62, if i % 2 == 0 then "#FFF3C9" else (d.c3 or "#FFD98A"), ANG(rad(17), 0, 0))
		end
	end
	if d.esguicho then
		c:elip(0, A * 0.72, -L * 0.18, 0.4, 1.2, 0.4, "#CFF3FF", nil, { Transp = 0.25 })
		c:par("elip", 0.42, A * 0.98, -L * 0.18, 0.95, 0.38, 0.38, "#CFF3FF", 0, 0, -24, { Transp = 0.25 })
	end
	return V3(0, A * 0.47, -L * 0.2)
end

function T.golfinho(c, d)
	local L, A, W = d.comp or 5.4, d.alt or 1.9, d.larg or 1.7
	c.Porte, c.Dorso, c.K, c.Centro = L, V3(0, A * 0.46, 0), 0.75, V3(0, 0, 0)
	c:elip(0, 0, 0, W, A, L, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -A * 0.13, -L * 0.04, W * 0.92, A * 0.8, L * 0.86, d.c2)
	c:elip(0, A * 0.09, 0, W * 1.03, A * 0.85, L * 0.95, d.c1)
	c:elip(0, -A * 0.08, -L * 0.52, W * 0.36, A * 0.28, L * 0.24, d.c1)
	c:elip(0, -A * 0.17, -L * 0.5, W * 0.34, A * 0.16, L * 0.22, d.c2)
	c:elip(0, A * 0.62, 0.15, 0.2, A * 0.75, 0.85, d.c1, ANG(rad(-34), 0, 0))
	c:junta("Cauda", CF(0, 0, L * 0.42), function(q)
		q:elip(0, 0, 0.2, W * 0.32, A * 0.32, 1.2, d.c1)
		q:elip(0.6, 0.1, 0.9, 1.4, 0.2, 0.75, d.c1, ANG(0, rad(-30), 0))
		q:elip(-0.6, 0.1, 0.9, 1.4, 0.2, 0.75, d.c1, ANG(0, rad(30), 0))
	end)
	c:nadadeiraPar("Nad", W * 0.42, -A * 0.2, -L * 0.12, 1.4, 0.65, d.c1, 30)
	local ox, oy, oz, r = W * 0.4, A * 0.08, -L * 0.33, d.olho or 0.3
	c.Olho = { X = ox, Y = oy, Z = oz, R = r }
	c:olhos(ox, oy, oz, r, d.olhar, d.iris)
	c:bochechas(W * 0.42, -A * 0.1, -L * 0.3, 0.22)
	if d.prancha then
		c.Fundo = -A * 0.5 - 0.7
		c:elip(0, -A * 0.5 - 0.5, 0.1, 2.3, 0.28, 6.6, "#FF6B57", nil, { Fixo = true })
		c:elip(0, -A * 0.5 - 0.42, 0.1, 0.5, 0.28, 6.3, "#FFF3D6", nil, { Fixo = true })
	end
	return V3(0, A * 0.45, -L * 0.24)
end

function T.raia(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 6, V3(0, 0.5, 0.2), 0.9, V3(0, 0, 0)
	c:elip(0, 0, 0, 3, 1.3, 3.7, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -0.2, 0, 2.8, 1.05, 3.5, d.c2)
	for _, lado in { 1, -1 } do
		c:junta(if lado == 1 then "AsaD" else "AsaE", CF(1 * lado, 0, 0), function(q)
			q:elip(1.1 * lado, 0.06, -0.1, 3.3, 0.5, 2.7, d.c1, ANG(0, rad(16 * lado), 0))
			q:elip(1.1 * lado, -0.07, -0.1, 3.1, 0.42, 2.5, d.c2, ANG(0, rad(16 * lado), 0))
			q:elip(2.4 * lado, 0.02, 0.35, 1.7, 0.28, 1.1, d.c3, ANG(0, rad(34 * lado), 0))
			q:elip(1.35 * lado, 0.3, -0.35, 0.8, 0.2, 0.8, d.c3)
			q:elip(1.9 * lado, 0.22, 0.25, 0.45, 0.18, 0.45, d.c3)
			q:elip(0.75 * lado, 0.36, 0.6, 0.5, 0.2, 0.5, d.c3)
		end)
	end
	c:junta("Cauda", CF(0, 0, 1.7), function(q)
		q:peca("cil", V3(2.4, 0.26, 0.26), CF(0, 0, 1.1) * ANG(0, rad(90), 0), d.c1)
		q:peca("cil", V3(1.8, 0.15, 0.15), CF(0, 0.12, 3) * ANG(0, rad(90), 0) * ANG(0, 0, rad(-6)), d.c3)
		q:elip(0, 0.3, 3.9, 0.16, 0.6, 0.8, d.c3)
	end)
	c.Olho = { X = 0.72, Y = 0.55, Z = -1.35, R = 0.36 }
	c:olhos(0.72, 0.55, -1.35, 0.36, d.olhar, d.iris)
	c:sorriso(0.02, -1.84, 0.85)
	c:bochechas(1.15, 0.2, -1.42, 0.26)
	return V3(0, 0.62, -0.7)
end

function T.tartaruga(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 5.4, V3(0, 1.45, 0.15), 0.72, V3(0, 0.2, 0)
	c:elip(0, 0.2, 0.1, 3.9, 2.7, 4.5, d.c1, nil, { Sombra = true, Nome = "Casco" })
	c:elip(0, -0.22, 0.1, 4.3, 0.85, 4.9, d.c3)
	c:elip(0, -0.45, 0.1, 3.5, 1, 4.1, d.c2)
	local casco = d.casco or "placas"
	if casco == "placas" then
		c:pintas(1.92, 1.32, 2.2, d.placa or d.c3, { { 0, 88, 1.35 }, { 0, 45, 1.1 }, { 60, 45, 1.05 }, { 120, 45, 1.05 }, { 180, 45, 1.1 }, { -120, 45, 1.05 }, { -60, 45, 1.05 }, { 30, 14, 0.8 }, { 90, 14, 0.8 }, { 150, 14, 0.8 }, { -30, 14, 0.8 }, { -90, 14, 0.8 }, { -150, 14, 0.8 } }, 0.2, 0.1)
	elseif casco == "melancia" then
		for i = -3, 3 do
			local x = i * 0.52
			local s = math.sqrt(1 - (x / 1.98) ^ 2)
			c:elip(x, 0.24, 0.1, 0.22, 2.7 * s * 1.02, 4.5 * s * 1.02, "#1F6B2E")
		end
	elseif casco == "vulcao" then
		c:elip(0, 1.2, 0.2, 2.6, 1.6, 2.7, d.c1)
		c:elip(0, 1.85, 0.2, 1.7, 1.2, 1.7, d.c1)
		c:peca("cil", V3(0.3, 1.1, 1.1), CF(0, 2.36, 0.2) * ANG(0, 0, rad(90)), "#FFB02E", { Mat = NEON })
		for i = 1, 6 do
			local a = i / 6 * math.pi * 2
			c:elip(math.sin(a) * 0.95, 1.55, 0.2 + math.cos(a) * 0.95, 0.26, 1.55, 0.26, "#FF6A1F", ANG(rad(math.cos(a) * -34), 0, rad(math.sin(a) * 34)), { Mat = NEON })
		end
		c.Dorso = V3(0, 2.6, 0.2)
	elseif casco == "mundo" then
		c:elip(0, 0.62, 0.1, 3.7, 2.35, 4.2, "#6CC24A")
		c:elip(0, 1.7, 1, 1.5, 0.7, 1.5, "#8ED163")
		c:peca("bloco", V3(1, 0.8, 0.9), CF(-0.6, 2.05, -0.2), "#D8463C")
		c:peca("cunha", V3(1.1, 0.5, 0.55), CF(-0.6, 2.68, -0.47) , "#F7F2E8")
		c:peca("cunha", V3(1.1, 0.5, 0.55), CF(-0.6, 2.68, 0.07) * ANG(0, rad(180), 0), "#F7F2E8")
		c:peca("cil", V3(0.8, 0.22, 0.22), CF(0.75, 2, -0.5) * ANG(0, 0, rad(90)), "#8A5A33")
		c:elip(0.75, 2.75, -0.5, 1.15, 1.15, 1.15, "#4FAE3D")
		c:peca("cil", V3(0.6, 0.2, 0.2), CF(0.5, 2.1, 0.95) * ANG(0, 0, rad(90)), "#8A5A33")
		c:elip(0.5, 2.7, 0.95, 0.9, 0.95, 0.9, "#3D9A3A")
		c:elip(-0.55, 1.82, 1.15, 0.95, 0.3, 0.8, "#4DC3F0")
	end
	c:junta("Cabeca", CF(0, 0.15, -2.15), function(q)
		q:elip(0, 0.1, -0.35, 1, 0.95, 1.5, d.c2)
		q:elip(0, 0.35, -1, 1.65, 1.5, 1.6, d.pele or d.c2)
		q:olhos(0.52, 0.52, -1.52, 0.3, d.olhar, d.iris)
		q:sorriso(0.12, -1.74, 0.55)
		q:bochechas(0.66, 0.2, -1.45, 0.2)
		q.Olho = { X = 0.52, Y = 0.52, Z = -1.52, R = 0.3 }
		for _, nome in d.ExtraCabeca or {} do
			EXTRAS[nome](q, V3(0, 1.06, -1))
		end
	end)
	c:nadadeiraPar("Nad", 1.65, -0.35, -1.05, 2.2, 1.05, d.pele or d.c2, 18)
	c:par("elip", 1.65, -0.5, 1.55, 1.25, 0.24, 0.8, d.pele or d.c2, 0, 32, -14)
	c:elip(0, -0.3, 2.5, 0.42, 0.3, 0.75, d.pele or d.c2)
	return V3(0, 1.5, 0.2)
end

function T.caranguejo(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.6, V3(0, 0.85, 0.1), 0.75, V3(0, 0, 0)
	c:elip(0, 0, 0, 3.5, 1.9, 2.5, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -0.24, -0.08, 3.2, 1.45, 2.35, d.c2)
	c:elip(0, 0.18, 0.04, 3.56, 1.6, 2.5, d.c1)
	c:par("cil", 0.5, 1.05, -0.78, 0.75, 0.22, 0.22, d.c1, 0, 0, 90)
	c:olhos(0.5, 1.5, -0.85, 0.36, d.olhar, d.iris)
	c.Olho = { X = 0.5, Y = 1.5, Z = -0.85, R = 0.36 }
	c:sorriso(0.02, -1.24, 0.9)
	c:bochechas(0.9, 0.08, -1.1, 0.26)
	for _, lado in { 1, -1 } do
		c:junta(if lado == 1 then "GarraD" else "GarraE", CF(1.5 * lado, 0.1, -0.7), function(q)
			q:elip(0.45 * lado, 0.1, -0.35, 1, 0.5, 0.5, d.c1, ANG(0, rad(35 * lado), rad(18 * lado)))
			q:elip(0.95 * lado, 0.5, -0.95, 1.05, 1.25, 1.35, d.c3)
			q:elip(0.72 * lado, 0.92, -1.62, 0.42, 0.55, 1.15, d.c3, ANG(rad(16), rad(-12 * lado), 0))
			q:elip(1.2 * lado, 0.82, -1.6, 0.36, 0.5, 1.05, d.c3, ANG(rad(10), rad(14 * lado), 0))
		end)
	end
	for i = 0, 2 do
		local z = -0.3 + i * 0.62
		c:parOssos({ { 1.35, -0.2, z, 0.42 }, { 2.15, -0.12, z + i * 0.14, 0.34 }, { 2.5, -1.05, z + i * 0.2, 0.24 } }, d.c1)
		if d.botas then
			c:par("elip", 2.5, -1.24, z + i * 0.2 - 0.12, 0.5, 0.42, 0.86, "#7A4A28", 0, 0, 0, { Fixo = true })
			c:par("cil", 2.48, -0.95, z + i * 0.2, 0.42, 0.5, 0.5, "#95602F", 0, 0, 90, { Fixo = true })
		end
	end
	if d.casa == "bau" then
		c:peca("bloco", V3(2.5, 1.25, 1.8), CF(0, 1.35, 0.75), "#8A5630")
		c:peca("cil", V3(2.5, 1.8, 1.8), CF(0, 1.98, 0.75), "#9C6538")
		c:peca("bloco", V3(2.6, 0.2, 1.92), CF(0, 1.98, 0.75), "#F2C24B")
		c:peca("bloco", V3(0.5, 0.6, 0.2), CF(0, 1.9, -0.2), "#F2C24B")
		c:par("bloco", 0.95, 1.4, 0.75, 0.22, 1.35, 1.9, "#F2C24B")
		c.Dorso = V3(0, 2.9, 0.75)
	end
	return V3(0, 0.95, 0)
end

-- Aranha: cabeça redonda, abdômen grande e oito patas dobradas.
function T.aranha(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 5, V3(0, 0.95, 1.3), 0.8, V3(0, 0, 0.4)
	c:elip(0, 0.25, 1.35, 2.9, 2.6, 3, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, 0.38, 1.4, 2.96, 1.5, 3.04, d.c2)
	c:elip(0, 0.52, 1.36, 2.98, 2.3, 3.02, d.c1)
	c:elip(0, 0, -0.75, 2.1, 1.75, 2, d.c1)
	c:pintas(1.5, 1.3, 1.5, d.c3, { { 90, 42, 0.5 }, { -90, 42, 0.5 }, { 145, 35, 0.6 }, { -145, 35, 0.6 }, { 180, 68, 0.55 }, { 180, 12, 0.7 } }, 0.36, 1.36)
	c:olhos(0.42, 0.18, -1.55, 0.38, d.olhar, d.iris)
	c:par("bola", 0.82, 0.56, -1.32, 0.3, 0.3, 0.3, d.iris or "#FF4D8D", 0, 0, 0, { Mat = NEON, Fixo = true })
	c:par("bola", 0.36, 0.74, -1.4, 0.24, 0.24, 0.24, d.iris or "#FF4D8D", 0, 0, 0, { Mat = NEON, Fixo = true })
	c.Olho = { X = 0.42, Y = 0.18, Z = -1.55, R = 0.38 }
	c:parOssos({ { 0.28, -0.4, -1.5, 0.3 }, { 0.3, -0.85, -1.72, 0.2 } }, "#FFFFFF", { Fixo = true })
	c:bochechas(0.78, -0.18, -1.36, 0.22)
	for i, q in { { -1.15, -1.5, -2.6 }, { -0.75, -0.6, -0.9 }, { -0.3, 0.45, 0.8 }, { 0.1, 1.5, 2.6 } } do
		c:parOssos({ { 0.7, -0.05, q[1], 0.36 }, { 1.9, 1.35 - i * 0.05, q[2], 0.32 }, { 2.75, 0.2, q[3] * 0.92, 0.26 }, { 3.05, -1.15, q[3], 0.18 } }, d.c1)
		c:par("elip", 1.9, 1.4 - i * 0.05, q[2], 0.42, 0.42, 0.42, d.c3)
	end
	c.Fundo = -1.2
	return V3(0, 0.85, -0.75)
end

function T.polvo(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.8, V3(0, 1.6, 0.7), 0.95, V3(0, 0.4, 0)
	c:elip(0, 0.9, 0.1, 3.2, 3.3, 3.1, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -0.15, 0, 2.7, 1.8, 2.6, d.c1)
	c.Olho = { X = 0.72, Y = 0.62, Z = -1.38, R = 0.44 }
	c:olhos(0.72, 0.62, -1.38, 0.44, d.olhar, d.iris)
	c:sorriso(-0.1, -1.36, 0.7)
	c:bochechas(1.12, 0.1, -1.16, 0.3)
	if d.pintas then
		c:pintas(1.62, 1.66, 1.56, d.pintas, { { 60, 45, 0.6 }, { 120, 40, 0.7 }, { 180, 55, 0.55 }, { -60, 48, 0.5 }, { -120, 35, 0.65 }, { 95, 12, 0.45 }, { -95, 14, 0.5 }, { 0, 70, 0.5 } }, 0.9, 0.1)
	end
	local n = d.tentaculos or 8
	for i = 1, n do
		local a = (i - 0.5) / n * math.pi * 2
		c:junta("Tent" .. i, CF(math.sin(a) * 1, -0.75, math.cos(a) * 1) * ANG(0, a, 0), function(q)
			q:elip(0, -0.12, 0.62, 0.78, 0.7, 1.7, d.c1, ANG(rad(16), 0, 0))
			q:elip(0, -0.36, 1.65, 0.58, 0.52, 1.45, d.c1, ANG(rad(-6), 0, 0))
			q:elip(0, -0.05, 2.4, 0.4, 0.4, 1, d.c3 or d.c1, ANG(rad(-46), 0, 0))
			q:elip(0, -0.42, 1.2, 0.42, 0.32, 1.7, d.c2)
		end)
	end
	return V3(0, 2.45, 0)
end

function T.lula(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 5, V3(0, 1.8, 0.8), 0.8, V3(0, 0.8, 0)
	c:elip(0, 1.7, 0.15, 2.3, 4.2, 2.2, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, 0.1, 0, 2.3, 1.9, 2.2, d.c1)
	c:elip(0, 1.6, -0.12, 1.7, 3.4, 1.9, d.c2, nil, { Transp = 0.35 })
	for _, lado in { 1, -1 } do
		c:junta(if lado == 1 then "AsaD" else "AsaE", CF(0.7 * lado, 2.7, 0.2), function(q)
			q:elip(0.7 * lado, 0.1, 0, 1.7, 1.5, 0.22, d.c3, ANG(0, 0, rad(-28 * lado)))
		end)
	end
	c.Olho = { X = 0.62, Y = 0.2, Z = -0.95, R = 0.46 }
	c:olhos(0.62, 0.2, -0.95, 0.46, d.olhar, d.iris)
	c:sorriso(-0.42, -0.98, 0.55)
	for i = 1, 8 do
		local a = (i - 0.5) / 8 * math.pi * 2
		c:junta("Tent" .. i, CF(math.sin(a) * 0.68, -0.75, math.cos(a) * 0.68) * ANG(0, a, 0), function(q)
			q:elip(0, -0.55, 0.2, 0.42, 1.5, 0.42, d.c1, ANG(rad(-14), 0, 0))
			q:elip(0, -1.4, 0.62, 0.32, 1.1, 0.32, d.c3, ANG(rad(-38), 0, 0))
		end)
	end
	if d.capa then
		for i = 1, 8 do
			local a = i / 8 * math.pi * 2
			c:elip(math.sin(a) * 1.05, -1.05, math.cos(a) * 1.05, 0.95, 1.3, 0.16, d.capa, ANG(0, a, 0) * ANG(rad(-22), 0, 0), { Transp = 0.1 })
		end
	end
	return V3(0, 3.6, 0.1)
end

function T.medusa(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.6, V3(0, 1.7, 0), 0.9, V3(0, 0.3, 0)
	c:elip(0, 0.75, 0, 3.9, 2.9, 3.9, d.c1, nil, { Transp = d.transp or 0.18, Nome = "Corpo" })
	c:elip(0, 0.55, 0, 3, 2, 3, d.c2, nil, { Transp = 0.1 })
	c:peca("bola", V3(1.3, 1.3, 1.3), CF(0, 0.75, 0.3), d.c3, { Mat = NEON, Transp = 0.15 })
	for i = 1, 12 do
		local a = i / 12 * math.pi * 2
		c:elip(math.sin(a) * 1.72, -0.15, math.cos(a) * 1.72, 0.95, 0.75, 0.95, if i % 2 == 0 then d.c1 else d.c3)
	end
	c.Olho = { X = 0.66, Y = 0.55, Z = -1.72, R = 0.36 }
	c:olhos(0.66, 0.55, -1.72, 0.36, d.olhar, d.iris)
	c:sorriso(0.05, -1.9, 0.5)
	c:bochechas(1.05, 0.2, -1.6, 0.24)
	for i = 1, 8 do
		local a = i / 8 * math.pi * 2
		local r = if i % 2 == 0 then 1.15 else 0.6
		c:junta("Tent" .. i, CF(math.sin(a) * r, -0.3, math.cos(a) * r), function(q)
			local comp = if i % 2 == 0 then 1 else 1.35
			q:elip(0, -0.7 * comp, 0, 0.3, 1.6 * comp, 0.3, d.c3)
			q:elip(0.1, -1.75 * comp, 0, 0.22, 1.2 * comp, 0.22, d.c1, ANG(0, 0, rad(12)))
		end)
	end
	return V3(0, 2.1, 0)
end

function T.cavalomarinho(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.8, V3(0, 0.8, 0.75), 0.72, V3(0, 0.3, 0)
	c:elip(0, 0, 0, 1.75, 2.4, 1.7, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -0.05, -0.32, 1.4, 2, 1.3, d.c2)
	for i = 0, 3 do
		c:elip(0, 0.65 - i * 0.45, -0.38, 1.5 - math.abs(i - 1.5) * 0.12, 0.16, 1.32, d.c3)
	end
	c:elip(0, 1.4, 0.15, 1.05, 1.7, 1.05, d.c1, ANG(rad(-14), 0, 0))
	c:junta("Cabeca", CF(0, 2.1, 0.05), function(q)
		q:elip(0, 0.25, -0.12, 1.5, 1.35, 1.6, d.c1)
		q:peca("cil", V3(1.15, 0.52, 0.52), CF(0, 0.02, -1.2) * ANG(0, rad(90), 0) * ANG(0, 0, rad(-10)), d.c1)
		q:elip(0, -0.08, -1.78, 0.68, 0.68, 0.34, d.c3)
		q:olhos(0.5, 0.42, -0.72, 0.32, d.olhar, d.iris)
		q:bochechas(0.62, 0.08, -0.66, 0.2)
		for i = 0, 3 do
			q:elip(0, 0.98 - i * 0.28, -0.02 + i * 0.36, 0.2, 0.75, 0.42, d.c3, ANG(rad(20 + i * 24), 0, 0))
		end
		for _, nome in d.ExtraCabeca or {} do
			EXTRAS[nome](q, V3(0, 0.92, -0.2))
		end
	end)
	c:junta("Cauda", CF(0, -1, 0.2), function(q)
		for i, s in { { -0.35, 0.05, 1.25 }, { -0.95, -0.08, 1.02 }, { -1.45, -0.42, 0.85 }, { -1.72, -0.92, 0.7 }, { -1.5, -1.36, 0.56 }, { -1.12, -1.3, 0.46 }, { -1.06, -0.98, 0.36 } } do
			q:elip(0, s[1], s[2], s[3], s[3], s[3], if i % 2 == 0 then d.c3 else d.c1)
		end
	end)
	c:junta("Dorsal", CF(0, 0.1, 0.8), function(q)
		q:elip(0, 0, 0.45, 0.16, 1.5, 1, d.c3)
	end)
	return V3(0, 3, 0)
end

function T.estrela(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.4, V3(0, 0.6, 0.5), 0.7, V3(0, 0, 0)
	c:elip(0, 0, 0, 2.3, 2.3, 1.25, d.c1, nil, { Sombra = true, Nome = "Corpo", Mat = d.neon and NEON or nil })
	for i = 0, 4 do
		local a = rad(90 + i * 72)
		c:junta("Braco" .. i, CF(math.cos(a) * 0.7, math.sin(a) * 0.7, 0) * ANG(0, 0, a - math.pi / 2), function(q)
			q:elip(0, 0.65, 0, 1.35, 2.1, 1, d.c1)
			q:elip(0, 0.72, -0.12, 0.85, 1.6, 0.9, d.c2)
			q:elip(0, 0.35, -0.52, 0.3, 0.3, 0.14, d.c3)
			q:elip(0, 0.85, -0.5, 0.24, 0.24, 0.14, d.c3)
			q:elip(0, 1.25, -0.4, 0.18, 0.18, 0.14, d.c3)
		end)
	end
	c.Olho = { X = 0.44, Y = 0.2, Z = -0.55, R = 0.32 }
	c:elip(0, 0, -0.1, 1.95, 1.95, 1.15, d.c1)
	c:olhos(0.44, 0.2, -0.55, 0.32, d.olhar, d.iris)
	c:sorriso(-0.32, -0.64, 0.75)
	c:bochechas(0.74, -0.15, -0.5, 0.2)
	return V3(0, 2, 0)
end

-- Serpentes, enguias e hidras.
function T.serpente(c, d)
	local g = d.grosso or 1
	c.Porte, c.Dorso, c.K, c.Centro = 6.4, V3(0, 0.9, 0.6), 0.8 * g, V3(0, 0.4, 0.4)
	local pts = {
		{ 0, -0.35, -0.4, 1.7 }, { 0.75, -0.55, 0.65, 1.7 }, { 0.6, -0.62, 1.85, 1.6 }, { -0.35, -0.66, 2.65, 1.45 },
		{ -1.35, -0.7, 2.2, 1.28 }, { -1.75, -0.76, 1.1, 1.1 }, { -1.95, -0.7, 0, 0.9 }, { -2.05, -0.5, -0.9, 0.68 },
	}
	for i, p in pts do
		local prox = pts[i + 1] or { p[1] - 0.05, p[2] + 0.2, p[3] - 0.7, 0.4 }
		local de, ate = V3(p[1], p[2], p[3]), V3(prox[1], prox[2], prox[3])
		local dir = (ate - de)
		c:peca("elip", V3(p[4] * g, p[4] * g * 0.95, dir.Magnitude * 1.75), CFrame.lookAt(de:Lerp(ate, 0.35), ate), if d.aneis and i % 2 == 0 then d.c3 else d.c1, { Sombra = true })
		if d.crista ~= false then
			c:peca("elip", V3(0.18, 0.95 * g, 1), CFrame.lookAt(de + V3(0, p[4] * g * 0.5, 0), ate + V3(0, p[4] * g * 0.5, 0)) * ANG(rad(16), 0, 0), d.c3)
		end
	end
	c:peca("elip", V3(0.2, 1.1, 1.5), CF(-2.1, -0.1, -1.65) * ANG(rad(-30), 0, 0), d.c3)

	local function cabeca(q)
		q:elip(0, 0.95, 0.35, 1.55 * g, 2.2, 1.45 * g, d.c1, ANG(rad(-20), 0, 0))
		q:elip(0, 0.95, 0.1, 1.15 * g, 2, 1.25 * g, d.c2, ANG(rad(-20), 0, 0))
		q:elip(0, 2.15, -0.35, 2 * g, 1.6 * g, 2.1 * g, d.c1)
		q:elip(0, 1.85, -1.2 * g, 1.5 * g, 0.95 * g, 1.6 * g, d.c1)
		q:elip(0, 1.6, -1.05 * g, 1.42 * g, 0.7 * g, 1.6 * g, d.c2)
		q:par("elip", 0.3, 2.1, -1.92 * g, 0.2, 0.18, 0.14, PRETO, 0, 0, 0, { Fixo = true })
		if d.dentes then
			q:par("elip", 0.45 * g, 1.45, -1.62 * g, 0.2, 0.55, 0.2, BRANCO, 0, 0, 0, { Fixo = true })
		else
			q:bochechas(0.8 * g, 1.8, -1 * g, 0.24)
		end
		q:olhos(0.62 * g, 2.42, -1.02 * g, 0.34 * g, d.olhar, d.iris)
		if d.chifres then
			local h = 2.15 + 0.62 * g
			q:parOssos({ { 0.45 * g, h - 0.25, -0.1, 0.46 }, { 0.68 * g, h + 0.45, 0.4, 0.36 }, { 0.78 * g, h + 0.75, 1.15, 0.24 }, { 0.72 * g, h + 1.15, 1.7, 0.16 } }, d.chifres)
		end
		if d.bigodes then
			q:par("elip", 1.1 * g, 1.55, -1.7 * g, 1.5, 0.12, 0.12, d.bigodes, 0, 24, -20)
		end
		if d.leque then
			q:par("elip", 1.15 * g, 2.35, 0.05, 1.05, 1.4, 0.2, d.c3, 0, 38, -16)
		end
	end
	local n = d.cabecas or 1
	for i = 1, n do
		local lado = i - (n + 1) / 2
		c:junta(if i == 1 then "Cabeca" else "Cabeca" .. i, CF(lado * 1.35, -0.35 - math.abs(lado) * 0.2, -0.5 - (1 - math.abs(lado)) * 0.35) * ANG(0, rad(-lado * 24), rad(-lado * 15)), function(q)
			cabeca(q)
			if i == math.ceil(n / 2) then
				q.Olho = { X = 0.62 * g, Y = 2.42, Z = -1.02 * g, R = 0.34 * g }
				for _, nome in d.ExtraCabeca or {} do
					EXTRAS[nome](q, V3(0, 2.9 + (g - 1) * 0.6, -0.35))
				end
			end
		end)
	end
	return V3(0, 0.6, 0.6)
end

-- Focinhos, orelhas e chifres dos animais de fazenda.
local FOCINHO = {
	porco = function(q, d)
		q:peca("cil", V3(0.5, 1.05, 1.05), CF(0, -0.22, -1.12) * ANG(0, rad(90), 0), d.nariz or "#FF8FA8")
		q:par("elip", 0.2, -0.2, -1.38, 0.17, 0.28, 0.1, "#8A2F4A", 0, 0, 0, { Fixo = true })
	end,
	vaca = function(q, d)
		q:elip(0, -0.4, -0.95, 1.65, 1.05, 1.1, d.nariz or "#FFB3BF")
		q:par("elip", 0.38, -0.25, -1.46, 0.24, 0.2, 0.12, "#8A3A52", 0, 0, 0, { Fixo = true })
		q:sorriso(-0.62, -1.42, 0.6)
	end,
	cavalo = function(q, d)
		q:elip(0, -0.42, -0.95, 1.15, 1.1, 1.6, d.c1)
		q:elip(0, -0.55, -1.5, 1.08, 0.85, 0.75, d.nariz or d.c2)
		q:par("elip", 0.28, -0.42, -1.84, 0.17, 0.22, 0.1, PRETO, 0, 0, 0, { Fixo = true })
	end,
	cao = function(q, d)
		q:elip(0, -0.28, -1.05, 0.95, 0.8, 1.3, d.c2)
		q:elip(0, 0, -1.66, 0.42, 0.34, 0.3, PRETO, nil, { Fixo = true })
		q:sorriso(-0.45, -1.42, 0.42)
	end,
	gato = function(q, d)
		q:par("elip", 0.24, -0.35, -0.98, 0.62, 0.5, 0.42, d.c2)
		q:elip(0, -0.16, -1.18, 0.26, 0.2, 0.18, "#FF7D96", nil, { Fixo = true })
		q:par("elip", 0.95, -0.3, -0.95, 1, 0.06, 0.06, "#FFFFFF", 0, 18, 6)
		q:par("elip", 0.95, -0.46, -0.95, 1, 0.06, 0.06, "#FFFFFF", 0, 18, -8)
	end,
	urso = function(q, d)
		q:elip(0, -0.32, -1, 1.15, 0.9, 1.05, d.c2)
		q:elip(0, -0.08, -1.5, 0.5, 0.38, 0.32, PRETO, nil, { Fixo = true })
		q:sorriso(-0.48, -1.42, 0.45)
	end,
	coelho = function(q)
		q:par("elip", 0.2, -0.36, -1, 0.5, 0.42, 0.36, "#FFFFFF")
		q:elip(0, -0.18, -1.16, 0.26, 0.2, 0.18, "#FF7D96", nil, { Fixo = true })
		q:elip(0, -0.62, -1.02, 0.34, 0.34, 0.14, "#FFFFFF", nil, { Fixo = true })
	end,
	capivara = function(q, d)
		q:peca("bloco", V3(1.35, 1.12, 1.35), CF(0, -0.22, -0.95), d.c1)
		q:elip(0, -0.2, -1.55, 1.42, 1.2, 0.65, d.c1)
		q:par("elip", 0.3, 0.02, -1.84, 0.22, 0.3, 0.1, "#3A2416", 0, 0, 0, { Fixo = true })
		q:elip(0, -0.5, -1.86, 0.6, 0.12, 0.1, "#3A2416", nil, { Fixo = true })
	end,
	ovelha = function(q, d)
		q:elip(0, -0.3, -0.98, 0.95, 0.8, 0.9, d.pele or d.c2)
		q:par("elip", 0.18, -0.2, -1.4, 0.14, 0.14, 0.1, PRETO, 0, 0, 0, { Fixo = true })
		q:sorriso(-0.45, -1.34, 0.42)
	end,
	elefante = function(q, d)
		for i, s in { { -0.35, -1.05, 0.85 }, { -0.95, -1.35, 0.74 }, { -1.55, -1.45, 0.64 }, { -2.05, -1.72, 0.56 }, { -2.25, -2.15, 0.5 } } do
			q:elip(0, s[1], s[2], s[3], s[3] * 1.15, s[3], if i % 2 == 0 then d.c2 else d.c1)
		end
		q:par("elip", 0.62, -0.95, -1.35, 0.36, 0.36, 1.3, "#FFF6DE", 20, 0, 0)
		q:par("elip", 0.68, -0.98, -2.1, 0.28, 0.28, 0.95, "#FFF6DE", 52, 0, 0)
	end,
}

local ORELHA = {
	caida = function(q, d)
		q:par("elip", 1.02, 0.25, 0.1, 0.95, 0.4, 0.62, d.c1, 0, 0, -26)
		q:par("elip", 1.05, 0.2, 0, 0.66, 0.26, 0.45, "#FFB3BF", 0, 0, -26)
	end,
	ponta = function(q, d)
		q:par("elip", 0.55, 0.98, 0.08, 0.6, 1.05, 0.34, d.c1, 0, 0, -16)
		q:par("elip", 0.55, 0.95, -0.05, 0.36, 0.72, 0.22, d.orelhaInt or "#FFB3BF", 0, 0, -16)
	end,
	redonda = function(q, d)
		q:par("elip", 0.72, 0.82, 0.12, 0.66, 0.66, 0.36, d.c1)
		q:par("elip", 0.72, 0.82, -0.02, 0.4, 0.4, 0.24, d.orelhaInt or "#FFB3BF")
	end,
	coelho = function(q, d)
		q:par("elip", 0.42, 1.65, 0.12, 0.62, 2.3, 0.42, d.c1, -8, 0, -9)
		q:par("elip", 0.43, 1.62, -0.05, 0.36, 1.8, 0.26, "#FFB3BF", -8, 0, -9)
	end,
	elefante = function(q, d)
		q:par("elip", 1.45, 0.1, 0.25, 1.6, 1.9, 0.26, d.c1, 0, 24, 0)
		q:par("elip", 1.42, 0.08, 0.14, 1.15, 1.45, 0.22, d.orelhaInt or "#FFB3BF", 0, 24, 0)
	end,
	mini = function(q, d)
		q:par("elip", 0.62, 0.86, 0.25, 0.4, 0.46, 0.26, d.c1)
	end,
}

local CHIFRE = {
	vaca = function(q, d)
		q:parOssos({ { 0.52, 0.72, 0.05, 0.42 }, { 0.84, 1.08, 0, 0.32 }, { 0.86, 1.45, -0.1, 0.2 } }, d.chifreCor or "#F6ECD2")
	end,
	touro = function(q, d)
		q:parOssos({ { 0.6, 0.66, 0.05, 0.56 }, { 1.45, 0.78, 0, 0.46 }, { 1.72, 1.4, -0.2, 0.34 }, { 1.6, 1.95, -0.42, 0.2 } }, d.chifreCor or "#F6ECD2")
	end,
	bode = function(q, d)
		q:parOssos({ { 0.36, 0.72, -0.15, 0.5 }, { 0.5, 1.42, 0.25, 0.46 }, { 0.72, 1.5, 1, 0.4 }, { 0.92, 0.95, 1.4, 0.3 }, { 1.05, 0.45, 1.2, 0.2 } }, d.chifreCor or "#CDB68A")
	end,
	coral = function(q, d)
		local cor = d.chifreCor or d.c3
		q:parOssos({ { 0.62, 0.68, 0.25, 0.32 }, { 1.05, 1.45, 0.3, 0.28 }, { 1, 2.25, 0.35, 0.22 }, { 1.2, 2.7, 0.35, 0.16 } }, cor)
		q:parOssos({ { 1.05, 1.45, 0.3, 0.26 }, { 1.62, 1.85, 0.25, 0.2 }, { 1.7, 2.35, 0.25, 0.14 } }, cor)
	end,
	unicornio = function(q, d)
		for i = 0, 4 do
			q:elip(0, 1 + i * 0.34, -0.55 - i * 0.16, 0.46 - i * 0.08, 0.5, 0.46 - i * 0.08, if i % 2 == 0 then (d.chifreCor or "#FFE27A") else "#FFFFFF", ANG(rad(-25), 0, 0), { Fixo = true })
		end
	end,
}

-- Vaca, porco, cavalo, capivara, lobo... com quatro patas ou com rabo de peixe.
function T.quadrupede(c, d)
	local L, A, W = d.comp or 3.6, d.alt or 2.4, d.larg or 2.4
	local pesc = d.pescoco or 0
	c.Porte, c.Dorso, c.K, c.Centro = L + 2, V3(0, A * 0.48, 0.2), 0.8, V3(0, 0.2, 0)
	c:elip(0, 0, 0, W, A, L, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -A * 0.12, 0, W * 0.92, A * 0.82, L * 0.9, d.c2)
	c:elip(0, A * 0.07, 0, W * 1.03, A * 0.9, L * 0.98, d.c1)
	if d.la then
		for i = 1, 16 do
			local a, f = i * 2.4, -0.25 + (i % 4) * 0.42
			c:elip(math.sin(a) * math.cos(f) * W * 0.44, math.sin(f) * A * 0.48 + 0.12, math.cos(a) * math.cos(f) * L * 0.44, 1.35, 1.25, 1.35, d.la)
		end
	end
	if d.manchas then
		c:pintas(W * 0.515, A * 0.47, L * 0.49, d.manchas, { { 75, 30, 1.25 }, { 130, 10, 0.95 }, { 110, 55, 0.85 }, { -60, 15, 1.05 }, { -115, 35, 1.3 }, { 178, 50, 0.9 } }, 0, 0)
	end
	if d.listras then
		c:listras(W * 0.515, A * 0.45, L * 0.49, d.listras, { -L * 0.18, L * 0.02, L * 0.22 }, 0.26, A * 0.07)
	end
	local hy, hz = A * 0.34 + pesc * 0.85, -L * 0.46 - pesc * 0.32
	if pesc > 0 then
		c:elip(0, A * 0.18 + pesc * 0.42, -L * 0.36 - pesc * 0.16, 1.25, 1.5 + pesc * 1.05, 1.35, d.c1, ANG(rad(-20), 0, 0))
	end
	c.Gola = { 0, hy - 0.75, hz + 0.35, 1.25 }
	local topo = V3(0, 0.88, 0.05)
	c:junta("Cabeca", CF(0, hy, hz), function(q)
		q:elip(0, 0, 0, d.cabL or 2, d.cabA or 1.9, d.cabC or 2, d.cara or d.c1)
		FOCINHO[d.focinho or "cao"](q, d)
		if d.orelha ~= false then
			ORELHA[d.orelha or "ponta"](q, d)
		end
		if d.chifre then
			CHIFRE[d.chifre](q, d)
		end
		local r = d.olho or 0.34
		local ox, oy, oz = 0.5, 0.2, -0.8
		if d.focinho == "capivara" then
			ox, oy, oz = 0.72, 0.42, -0.62
		elseif d.focinho == "cavalo" then
			ox, oy, oz = 0.62, 0.25, -0.62
		end
		q:olhos(ox, oy, oz, r, d.olhar, d.iris)
		q.Olho = { X = ox, Y = oy, Z = oz, R = r }
		q.CentroCabeca, q.RaioCabeca = V3(0, 0, -0.35), 1.45
		if d.focinho ~= "cavalo" and d.focinho ~= "capivara" then
			q:bochechas(0.82, -0.18, -0.68, 0.24)
		end
		if d.la then
			for i = 1, 6 do
				local a = i / 6 * math.pi * 2
				q:elip(math.sin(a) * 0.5, 0.82 + (i % 2) * 0.12, 0.2 + math.cos(a) * 0.45, 0.85, 0.75, 0.85, d.la)
			end
		end
		if d.juba == "leao" then
			for i = 1, 12 do
				local a = i / 12 * math.pi * 2
				q:elip(math.sin(a) * 1.05, math.cos(a) * 1.05, 0.3, 0.95, 0.95, 0.9, if i % 2 == 0 then d.jubaCor else d.c3, ANG(0, 0, -a))
			end
		elseif d.jubaCor then
			for i = 0, 4 do
				q:elip(0, 0.98 - i * 0.42, 0.1 + i * 0.36 - (if i == 0 then 0.25 else 0), 0.42, 0.95, 0.85, if i % 2 == 0 then d.jubaCor else (d.jubaCor2 or d.jubaCor), ANG(rad(-30 + i * 10), 0, 0))
			end
			q:elip(0, 0.88, -0.62, 0.45, 0.4, 0.8, d.jubaCor, ANG(rad(24), 0, 0))
		end
		if d.barba then
			q:elip(0, -1.02, -1, 0.4, 0.95, 0.36, d.barba)
		end
		if d.dentao then
			q:par("elip", 0.36, -0.72, -1.38, 0.2, 0.5, 0.2, BRANCO, 0, 0, 0, { Fixo = true })
		end
		for _, nome in d.ExtraCabeca or {} do
			EXTRAS[nome](q, topo)
		end
	end)
	for i = 2, d.cabecas or 1 do
		local lado = if i == 2 then 1 else -1
		c:junta("Cabeca" .. i, CF(lado * 1.55, hy - 0.3, hz + 0.45) * ANG(0, rad(-lado * 34), 0) , function(q)
			q:elip(0, -0.2, 0.9, 1.1, 1.1, 1.8, d.c1)
			q:elip(0, 0, 0, 1.7, 1.6, 1.7, d.c1)
			FOCINHO[d.focinho or "cao"](q, d)
			ORELHA[d.orelha or "ponta"](q, d)
			q:olhos(0.46, 0.2, -0.7, 0.3, d.olhar, d.iris)
		end)
	end
	local pes = d.casco or d.c3 or d.c1
	local alturaPerna = d.perna or 1.25
	local function perna(nome, x, z)
		c:junta(nome, CF(x, -A * 0.3, z), function(q)
			q:elip(0, -alturaPerna * 0.45, 0, 0.82, alturaPerna * 1.25, 0.85, d.c1)
			q:elip(0, -alturaPerna * 0.95, -0.06, 0.86, 0.5, 0.98, pes)
			if d.barbatanas then
				q:elip((if x > 0 then 1 else -1) * 0.42, -alturaPerna * 0.4, 0.3, 0.2, 0.75, 0.95, d.barbatanas, ANG(rad(-30), 0, 0))
			end
		end)
	end
	perna("PataDF", W * 0.3, -L * 0.28)
	perna("PataEF", -W * 0.3, -L * 0.28)
	c.Fundo = -A * 0.3 - alturaPerna * 1.18
	if d.cauda == "peixe" then
		c:raboDePeixe(L * 0.3, -A * 0.08, W, A, d.caudaC or 2.7, d.caudaCor or d.c1, d.c3)
	else
		perna("PataDT", W * 0.3, L * 0.28)
		perna("PataET", -W * 0.3, L * 0.28)
		c:junta("Cauda", CF(0, A * 0.18, L * 0.46), function(q)
			if d.cauda == "felpuda" then
				q:osso(V3(0, -0.1, -0.2), V3(0, 0.35, 0.75), 0.6, d.c1)
				q:osso(V3(0, 0.25, 0.55), V3(0, 1.25, 1.75), 1.05, d.c1)
				q:osso(V3(0, 1, 1.5), V3(0, 1.75, 2.1), 0.8, d.c2)
			elseif d.cauda == "toco" then
				q:elip(0, 0, 0.15, 0.8, 0.8, 0.8, d.c2)
			else
				q:osso(V3(0, 0, -0.1), V3(0, 0.45, 0.95), 0.24, d.c1)
				q:elip(0, 0.6, 1.15, 0.5, 0.6, 0.6, d.jubaCor or d.c3 or d.c1)
			end
		end)
	end
	return V3(0, hy + 0.9, hz)
end

-- Foca, morsa e leão-marinho: corpo deitado que afina.
function T.foca(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 5.2, V3(0, 0.75, 0.7), 0.8, V3(0, 0.2, 0)
	c:elip(0, 0, 0, 2.7, 2.3, 3.6, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -0.25, -0.1, 2.45, 1.95, 3.3, d.c2)
	c:elip(0, 0.13, 0.05, 2.76, 2.05, 3.6, d.c1)
	c:junta("Cauda", CF(0, -0.25, 1.35), function(q)
		q:elip(0, 0, 0.6, 1.6, 1.25, 2.1, d.c1)
		q:elip(0.5, 0.02, 1.8, 0.75, 0.24, 1.4, d.c3 or d.c1, ANG(0, rad(24), 0))
		q:elip(-0.5, 0.02, 1.8, 0.75, 0.24, 1.4, d.c3 or d.c1, ANG(0, rad(-24), 0))
	end)
	c:nadadeiraPar("Nad", 1.1, -0.65, -0.7, 1.7, 0.95, d.c3 or d.c1, 22)
	c.Gola = { 0, 0.55, -1.15, 1.35 }
	c:junta("Cabeca", CF(0, 0.85, -1.4), function(q)
		if d.jubaCor then
			for i = 1, 12 do
				local a = i / 12 * math.pi * 2
				q:elip(math.sin(a) * 1.08, 0.1 + math.cos(a) * 1.08, 0.35, 1, 1.05, 1, if i % 2 == 0 then d.jubaCor else d.jubaCor2)
			end
		end
		q:elip(0, 0.15, 0, 2.1, 1.95, 2, d.c1)
		q:par("elip", 0.32, -0.2, -0.95, 0.85, 0.7, 0.62, d.c2)
		q:elip(0, 0.08, -1.22, 0.42, 0.32, 0.26, PRETO, nil, { Fixo = true })
		q:par("elip", 1.02, -0.18, -1, 0.95, 0.06, 0.06, d.bigode or "#3A3A46", 0, 18, 6)
		q:par("elip", 1, -0.36, -1, 0.9, 0.06, 0.06, d.bigode or "#3A3A46", 0, 18, -10)
		q:olhos(0.56, 0.4, -0.78, 0.36, d.olhar, d.iris)
		q:bochechas(0.92, 0.02, -0.66, 0.24)
		if d.presas then
			q:par("elip", 0.32, -0.95, -1.08, 0.28, 1.35, 0.3, "#FFF6DE", 6, 0, 4)
		end
		q.Olho = { X = 0.56, Y = 0.4, Z = -0.78, R = 0.36 }
		for _, nome in d.ExtraCabeca or {} do
			EXTRAS[nome](q, V3(0, 1.05, 0.05))
		end
	end)
	return V3(0, 1.1, 0.4)
end

function T.ave(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.4, V3(0, 0.95, 0.5), 0.72, V3(0, 0.3, 0)
	local estica = d.empe and 1.25 or 1
	c:elip(0, 0, 0, 2.6, 2.6 * estica, if d.empe then 2.4 else 3.1, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -0.12, -0.28, 2.15, 2.25 * estica, if d.empe then 2.05 else 2.65, d.c2)
	local hy = 1.35 * estica + (d.pescoco or 0)
	if d.pescoco then
		c:elip(0, 1 + d.pescoco * 0.4, -0.75, 1.05, 1.6 + d.pescoco, 1.1, d.pescCor or d.c1)
	end
	c.BoiaY = -0.75
	c.Gola = { 0, hy - 0.8, if d.empe then -0.05 else -0.55, 1.35 }
	c:junta("Cabeca", CF(0, hy, if d.empe then -0.15 else -0.75), function(q)
		q:elip(0, 0, 0, 1.9, 1.8, 1.85, d.cab or d.c1)
		if d.face then
			q:par("elip", 0.42, 0, -0.42, 1.05, 1.25, 1.2, d.face)
		end
		local b = d.bico or "#FFA62B"
		if d.bicoTipo == "gancho" then
			q:elip(0, -0.02, -1.02, 0.66, 0.72, 0.85, b, ANG(rad(-14), 0, 0))
			q:elip(0, -0.36, -1.28, 0.42, 0.62, 0.42, b, ANG(rad(-12), 0, 0))
		elseif d.bicoTipo == "longo" then
			q:elip(0, -0.05, -1.35, 0.46, 0.4, 1.7, b)
			q:elip(0, -0.18, -2.1, 0.36, 0.42, 0.42, d.pontaBico or "#E8513F")
		elseif d.bicoTipo == "pato" then
			q:elip(0, -0.1, -1.15, 1.05, 0.26, 1.15, b)
			q:elip(0, -0.26, -1.05, 0.92, 0.2, 0.95, b)
		else
			q:elip(0, -0.02, -1.05, 0.62, 0.36, 0.85, b)
			q:elip(0, -0.2, -0.98, 0.5, 0.24, 0.66, b)
		end
		local grande = d.bicoTipo == "coruja" or d.olhosGrandes
		q:olhos(if grande then 0.48 else 0.55, 0.18, -0.68, if grande then 0.46 else 0.32, d.olhar, d.iris)
		q.Olho = { X = if grande then 0.48 else 0.55, Y = 0.18, Z = -0.68, R = if grande then 0.46 else 0.32 }
		q:bochechas(0.76, -0.22, -0.62, 0.22)
		if d.crista then
			for i = 0, 2 do
				q:elip(0, 1 - math.abs(i - 1) * 0.1, -0.42 + i * 0.4, 0.26, 0.72, 0.52, d.crista, ANG(rad(-12 + i * 10), 0, 0))
			end
			q:par("elip", 0.16, -0.68, -0.85, 0.28, 0.55, 0.26, d.crista)
		end
		if d.topete then
			for i = 0, 2 do
				q:elip(0, 1.05 + i * 0.16, 0.05 + i * 0.28, 0.2, 1, 0.34, d.topete, ANG(rad(-30 - i * 16), 0, 0))
			end
		end
		if d.orelhas then
			q:par("elip", 0.62, 0.95, 0, 0.36, 0.8, 0.32, d.orelhas, 0, 0, -22)
		end
		q.CentroCabeca, q.RaioCabeca = V3(0, 0, -0.2), 1.3
		for _, nome in d.ExtraCabeca or {} do
			EXTRAS[nome](q, V3(0, 0.86, 0))
		end
	end)
	local at = d.asaCurta and 0.75 or 1
	for _, lado in { 1, -1 } do
		c:junta(if lado == 1 then "AsaD" else "AsaE", CF(1.15 * lado, 0.35, -0.15) * ANG(0, 0, rad(-58 * lado * (d.asaCurta and 1.25 or 0.55))), function(q)
			q:elip(0.95 * at * lado, 0, 0.15, 2.1 * at, 0.34, 1.35, d.asa or d.c1)
			q:elip(1.35 * at * lado, -0.02, 0.5, 1.9 * at, 0.24, 0.95, d.asa2 or d.c3 or d.c1, ANG(0, rad(-18 * lado), 0))
		end)
	end
	if d.leque then -- pavão, fênix
		for i = 0, 8 do
			local a = rad(-64 + i * 16)
			local comp = d.lequeT or 3.2
			c:peca("elip", V3(0.72, comp, 0.2), CF(math.sin(a) * comp * 0.5, 0.3 + math.cos(a) * comp * 0.5, 1.15 + math.abs(i - 4) * 0.05) * ANG(0, 0, -a), if i % 2 == 0 then d.leque else (d.leque2 or d.leque))
			c:peca("elip", V3(0.55, 0.62, 0.22), CF(math.sin(a) * comp * 0.86, 0.3 + math.cos(a) * comp * 0.86, 1.05) * ANG(0, 0, -a), d.c3)
			c:peca("elip", V3(0.28, 0.32, 0.24), CF(math.sin(a) * comp * 0.86, 0.3 + math.cos(a) * comp * 0.86, 1) * ANG(0, 0, -a), d.leque3 or "#2A3FB8")
		end
	end
	if d.cauda == "peixe" then
		c:raboDePeixe(1, -0.15, 1.9, 1.9, 2.1, d.caudaCor or d.c1, d.c3)
	elseif not d.leque then
		c:junta("Cauda", CF(0, 0.2, 1.2), function(q)
			for i = -1, 1 do
				q:elip(i * 0.32, 0.45 - math.abs(i) * 0.1, 0.5, 0.42, 0.3, 1.5, d.c3 or d.c1, ANG(rad(34), rad(i * 14), 0))
			end
		end)
	end
	local pe = d.pe or "#FF9A2B"
	if not d.semPes then
		local y0 = -1.25 * estica
		c:par("cil", 0.55, y0 - 0.12, 0, 0.62, 0.22, 0.22, pe, 0, 0, 90)
		c:par("elip", 0.58, y0 - 0.46, -0.24, 0.72, 0.2, 1.05, pe, 0, -8, 0)
		c.Fundo = y0 - 0.56
	end
	return V3(0, hy + 0.85, -0.7)
end

function T.camarao(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.2, V3(0, 1, 0.4), 0.62, V3(0, 0.2, 0)
	for i, s in { { 0.55, -0.9, 1.75 }, { 0.75, -0.05, 1.72 }, { 0.5, 0.75, 1.55 }, { -0.05, 1.28, 1.32 }, { -0.7, 1.35, 1.08 }, { -1.2, 1, 0.85 } } do
		c:elip(0, s[1], s[2], s[3] * 0.9, s[3], s[3] * 0.86, if i % 2 == 0 then d.c2 else d.c1, nil, { Sombra = true })
	end
	c:junta("Cauda", CF(0, -1.45, 0.6), function(q)
		q:par("elip", 0.32, 0, -0.25, 0.62, 0.2, 1.05, d.c3, 0, 24, 0)
		q:elip(0, 0, -0.32, 0.5, 0.2, 1.1, d.c3)
	end)
	c.Olho = { X = 0.5, Y = 0.95, Z = -1.45, R = 0.34 }
	c:olhos(0.5, 0.95, -1.45, 0.34, d.olhar, d.iris)
	c:sorriso(0.35, -1.72, 0.45)
	c:bochechas(0.66, 0.5, -1.45, 0.2)
	c:par("elip", 0.5, 1.7, -2.1, 0.09, 0.09, 1.9, d.c3, 34, -16, 0)
	c:par("elip", 0.75, 1.05, -2.35, 0.09, 0.09, 1.7, d.c3, 6, -26, 0)
	for i = 0, 3 do
		c:par("elip", 0.5, -0.4, -0.85 + i * 0.4, 0.16, 0.85, 0.2, d.c3, 18, 0, 10)
	end
	return V3(0, 1.45, -0.7)
end

function T.axolote(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 5, V3(0, 0.7, 0.6), 0.75, V3(0, 0, 0)
	c:elip(0, 0, 0.35, 1.8, 1.6, 3.1, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -0.18, 0.3, 1.6, 1.3, 2.9, d.c2)
	c:junta("Cabeca", CF(0, 0.3, -1.1), function(q)
		q:elip(0, 0.05, -0.35, 2.9, 1.9, 2.1, d.c1)
		q:elip(0, -0.22, -0.5, 2.6, 1.3, 1.95, d.c2)
		q:olhos(0.92, 0.3, -1.05, 0.28, d.olhar, d.iris)
		q:sorriso(-0.18, -1.42, 1.05)
		q:bochechas(1.12, -0.05, -1, 0.26)
		for i, s in { { 0.75, 36 }, { 0.25, 4 }, { -0.25, -28 } } do
			q:par("elip", 1.7, 0.2 + s[1], 0.05, 1.5, 0.34, 0.42, d.c3, 0, 22, s[2])
			q:par("elip", 1.95, 0.24 + s[1] * 1.3, 0.12, 0.9, 0.6, 0.2, d.guelra2 or d.c3, 0, 22, s[2] + i * 3)
		end
		for _, nome in d.ExtraCabeca or {} do
			EXTRAS[nome](q, V3(0, 0.92, -0.3))
		end
	end)
	c:junta("Cauda", CF(0, 0, 1.7), function(q)
		q:elip(0, 0, 0.7, 0.85, 1, 2.2, d.c1)
		q:elip(0, 0.12, 0.95, 0.2, 1.7, 2.5, d.c3)
	end)
	c:par("elip", 0.95, -0.72, -0.45, 0.95, 0.42, 0.5, d.c1, 0, -20, -34)
	c:par("elip", 0.95, -0.72, 1.25, 0.95, 0.42, 0.5, d.c1, 0, 24, -34)
	if d.pintas then
		c:pintas(0.9, 0.78, 1.5, d.pintas, { { 60, 40, 0.5 }, { 110, 30, 0.42 }, { 150, 50, 0.45 }, { -70, 42, 0.45 }, { -120, 28, 0.5 }, { 0, 80, 0.4 } }, 0, 0.35)
	end
	return V3(0, 0.8, 0.5)
end

function T.peixeosso(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 5, V3(0, 0.7, 0.4), 0.8, V3(0, 0, 0)
	c:elip(0, 0.05, -1.35, 1.6, 1.9, 1.9, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -0.55, -1.75, 1.2, 0.65, 1.3, d.c1)
	c:olhos(0.5, 0.22, -1.95, 0.36, "vazio", d.iris or "#6CFFB8")
	c:dentes(-0.3, -2.3, 0.95, 5, 0.2)
	c:peca("cil", V3(3, 0.3, 0.3), CF(0, 0.05, 0.9) * ANG(0, rad(90), 0), d.c2)
	for i = 0, 4 do
		local alt = 1.9 - i * 0.28
		c:elip(0, 0.05, -0.1 + i * 0.52, 0.2, alt, 0.24, d.c1, ANG(rad(-14), 0, 0))
		c:elip(0, 0.05, -0.1 + i * 0.52, 0.5, 0.5, 0.34, d.c1)
	end
	c:junta("Cauda", CF(0, 0.05, 2.4), function(q)
		q:elip(0, 0.5, 0.35, 0.2, 0.32, 1.5, d.c1, ANG(rad(-46), 0, 0))
		q:elip(0, -0.5, 0.35, 0.2, 0.32, 1.5, d.c1, ANG(rad(46), 0, 0))
		q:elip(0, 0, 0.42, 0.2, 0.28, 1.1, d.c2)
	end)
	return V3(0, 0.95, -1.3)
end

function T.dragao(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 7, V3(0, 1.25, 0.5), 0.9, V3(0, 0.6, 0)
	c:elip(0, 0, 0, 2.9, 2.8, 3.9, d.c1, nil, { Sombra = true, Nome = "Corpo" })
	c:elip(0, -0.2, -0.22, 2.4, 2.4, 3.5, d.c2)
	for i = 0, 3 do
		c:elip(0, -0.9 + i * 0.5, -1.35 - i * 0.18 + (i == 3 and 0.1 or 0), 2.05 - i * 0.2, 0.2, 1.3, d.c3)
	end
	c:elip(0, 1.45, -1.55, 1.6, 2.7, 1.6, d.c1, ANG(rad(-22), 0, 0))
	c:elip(0, 1.32, -1.8, 1.15, 2.4, 1.2, d.c2, ANG(rad(-22), 0, 0))
	c:junta("Cabeca", CF(0, 2.75, -2.05), function(q)
		q:elip(0, 0, 0, 2, 1.75, 2.1, d.c1)
		q:elip(0, -0.2, -1.2, 1.4, 1, 1.7, d.c1)
		q:elip(0, -0.5, -1.05, 1.3, 0.6, 1.6, d.c2)
		q:par("elip", 0.34, 0.12, -1.92, 0.24, 0.2, 0.2, PRETO, 0, 0, 0, { Fixo = true })
		q:par("elip", 0.45, -0.68, -1.55, 0.2, 0.52, 0.2, BRANCO, 0, 0, 0, { Fixo = true })
		q:olhos(0.62, 0.35, -0.75, 0.36, d.olhar or "bravo", d.iris)
		q:parOssos({ { 0.45, 0.6, 0.1, 0.5 }, { 0.72, 1.2, 0.65, 0.4 }, { 0.86, 1.5, 1.45, 0.28 }, { 0.82, 1.95, 2.05, 0.18 } }, d.chifres or "#F6ECD2")
		q:par("elip", 1.05, 0, 0.42, 0.95, 0.85, 0.2, d.c3, 0, 40, 0)
		for _, nome in d.ExtraCabeca or {} do
			EXTRAS[nome](q, V3(0, 0.8, 0))
		end
	end)
	for i = 0, 6 do
		local t = i / 6
		c:elip(0, 2.4 - t * 1.35 - (i > 2 and (i - 2) * 0.04 or 0), -1.05 + t * 2.9, 0.24, 0.95 - t * 0.2, 0.6, d.c3, ANG(rad(-24), 0, 0))
	end
	c:junta("Cauda", CF(0, -0.15, 1.6), function(q)
		q:elip(0, 0, 0.55, 1.75, 1.6, 2, d.c1)
		q:elip(0, 0.05, 1.7, 1.2, 1.1, 1.9, d.c1)
		q:osso(V3(0, 0.1, 2.2), V3(0, 0.6, 3.3), 0.78, d.c1)
		q:osso(V3(0, 0.55, 3.1), V3(0, 1.75, 4.1), 0.24, d.c3, nil, 1.25)
	end)
	for nome, s in { PataDF = { 0.95, -1.05 }, PataEF = { -0.95, -1.05 }, PataDT = { 1, 1.05 }, PataET = { -1, 1.05 } } do
		c:junta(nome, CF(s[1], -0.75, s[2]), function(q)
			q:elip(0, -0.45, 0, 1.05, 1.5, 1.15, d.c1)
			q:elip(0, -1.1, -0.2, 1.05, 0.55, 1.35, d.c1)
			for k = -1, 1 do
				q:elip(k * 0.3, -1.2, -0.85, 0.22, 0.26, 0.4, "#FFF6DE")
			end
		end)
	end
	c.Fundo = -2.1
	return V3(0, 3.6, -2)
end

------------------------------------------------------------------ montagem final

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

-- Deixa só as peças maiores (versão leve para quem está longe ou em listas grandes).
local function simplificar(modelo: Model, maximo: number)
	local lista = {}
	for _, p in modelo:GetChildren() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local a, b, c = p.Size.X, p.Size.Y, p.Size.Z
			table.insert(lista, { P = p, Area = a * b * c / math.min(a, b, c) })
		end
	end
	table.sort(lista, function(x, y)
		return x.Area > y.Area
	end)
	for i = maximo + 1, #lista do
		lista[i].P:Destroy()
	end
end

--[[ opcoes: Escala (fixa), Fator (tamanho sorteado), Silhueta (tudo escuro), SemParticulas, Maximo (limite de peças) ]]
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
	raiz.CanCollide = false
	raiz.CanTouch = false
	raiz.CanQuery = false
	raiz.CastShadow = false
	raiz.CFrame = CF()
	raiz.Parent = modelo
	modelo.PrimaryPart = raiz

	local d = animal.V
	local ctx = setmetatable({
		Modelo = modelo,
		Raiz = raiz,
		Junta = { Parte = raiz },
		Escala = opcoes.Escala or ConstrutorAnimal.Escala(animalId, opcoes.Fator),
		Mutacao = mutacao,
		Silhueta = opcoes.Silhueta == true,
		SemParticulas = opcoes.SemParticulas == true,
		D = d,
		K = 0.8,
		Porte = 4,
		Dorso = V3(0, 1, 0),
		Centro = V3(0, 0, 0),
	}, Ctx)

	local topo = T[d.T](ctx, d)
	for _, nome in d.Extra or {} do
		local f = EXTRAS[nome]
		assert(f, "acessório desconhecido: " .. nome)
		f(ctx, topo)
	end
	if mutacao then
		local fx = FX_MUTACAO[mutacao]
		ctx:particula(fx[1], fx[2], fx[3])
	end

	-- mede a caixa para saber onde fica o chão e o tamanho em tela
	local minimo, maximo = V3(1, 1, 1) * math.huge, V3(1, 1, 1) * -math.huge
	for _, p in modelo:GetChildren() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local r, s = p.CFrame, p.Size / 2
			local x, y, z = r.XVector, r.YVector, r.ZVector
			local meia
			if p:FindFirstChildOfClass("SpecialMesh") then
				meia = V3(
					math.sqrt((x.X * s.X) ^ 2 + (y.X * s.Y) ^ 2 + (z.X * s.Z) ^ 2),
					math.sqrt((x.Y * s.X) ^ 2 + (y.Y * s.Y) ^ 2 + (z.Y * s.Z) ^ 2),
					math.sqrt((x.Z * s.X) ^ 2 + (y.Z * s.Y) ^ 2 + (z.Z * s.Z) ^ 2)
				)
			else
				meia = V3(
					math.abs(x.X) * s.X + math.abs(y.X) * s.Y + math.abs(z.X) * s.Z,
					math.abs(x.Y) * s.X + math.abs(y.Y) * s.Y + math.abs(z.Y) * s.Z,
					math.abs(x.Z) * s.X + math.abs(y.Z) * s.Y + math.abs(z.Z) * s.Z
				)
			end
			minimo = V3(math.min(minimo.X, r.X - meia.X), math.min(minimo.Y, r.Y - meia.Y), math.min(minimo.Z, r.Z - meia.Z))
			maximo = V3(math.max(maximo.X, r.X + meia.X), math.max(maximo.Y, r.Y + meia.Y), math.max(maximo.Z, r.Z + meia.Z))
		end
	end
	modelo:SetAttribute("Chao", -minimo.Y)
	modelo:SetAttribute("Topo", maximo.Y)
	modelo:SetAttribute("Raio", (maximo - minimo).Magnitude / 2)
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
		local m = ConstrutorAnimal.Criar(animalId, nil, { Escala = 1, SemParticulas = true })
		raios[animalId] = m:GetAttribute("Raio")
		m:Destroy()
	end
	return raios[animalId]
end

ConstrutorAnimal.CorRaridade = function(animalId: string): Color3
	return Raridades.PorId[Animais.PorId[animalId].Raridade].Cor
end

return ConstrutorAnimal
