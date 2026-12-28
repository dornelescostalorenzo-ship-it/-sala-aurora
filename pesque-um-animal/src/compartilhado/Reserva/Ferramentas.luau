--!nonstrict
--[[
	Caixa de ferramentas para montar animais com peças: cada animal é feito de MASSAS (volumes
	cobertos por ladrilhos, tufos de pelo, escamas, lã ou placas), CADEIAS (chifres, trombas,
	caudas em gomos) e LEQUES (barbatanas e asas em lâminas).
	Q é o nível de detalhe: 3 = cena principal, 2 = perto, 1 = longe, 0 = bem longe.
]]
local Ferramentas = {}

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local sin, cos, pi, sqrt = math.sin, math.cos, math.pi, math.sqrt
local BRANCO, PRETO = Color3.new(1, 1, 1), Color3.fromRGB(26, 22, 34)
local NOITE = Color3.fromRGB(10, 6, 20)
local LISO, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
Ferramentas.Preto, Ferramentas.Branco, Ferramentas.Neon = PRETO, BRANCO, NEON

local function hex(c)
	return if type(c) == "string" then Color3.fromHex(c) else c
end
Ferramentas.Hex = hex

-- clareia (k > 0) ou escurece (k < 0)
local function tom(c, k: number): Color3
	c = hex(c)
	return if k >= 0 then c:Lerp(BRANCO, k) else c:Lerp(NOITE, -k)
end
Ferramentas.Tom = tom

local Ctx = {}
Ctx.__index = Ctx
Ferramentas.Ctx = Ctx

-- MUTAÇÕES: recolorem a peça mantendo claro e escuro ----------------------------------------
local function tingir(ctx, cor: Color3, fixo: boolean?, pos: Vector3): Color3
	if ctx.Silhueta then
		return Color3.fromRGB(9, 9, 14)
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
		-- as cores correm pelo corpo, da cabeça à cauda
		return Color3.fromHSV((pos.Z * 0.12 + pos.Y * 0.08 + 0.5) % 1, 0.5 + s * 0.2, 0.74 + v * 0.26)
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

-- PEÇAS -----------------------------------------------------------------------------------------
-- moldes prontos: clonar é bem mais rápido do que criar e configurar uma por uma
local MOLDES: { [string]: BasePart } = {}
for forma, classe in { bloco = "Part", cunha = "WedgePart", canto = "CornerWedgePart", cil = "Part", bola = "Part", elip = "Part" } do
	local p: any = Instance.new(classe)
	if forma == "cil" then
		p.Shape = Enum.PartType.Cylinder
	elseif forma == "bola" then
		p.Shape = Enum.PartType.Ball
	elseif forma == "elip" then
		local malha = Instance.new("SpecialMesh")
		malha.MeshType = Enum.MeshType.Sphere
		malha.Parent = p
	end
	p.Name = forma
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Material = LISO
	p.Anchored = false
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	p.Massless = true
	p.CastShadow = false
	local s = Instance.new("Weld")
	s.Name = "Solda"
	s.Parent = p
	MOLDES[forma] = p
end

local VAZIO = {}
-- Cria uma peça presa à junta atual; cf é relativo à junta.
function Ctx:peca(forma: string, tam: Vector3, cf: CFrame, cor, o): BasePart
	o = o or VAZIO
	local e = self.Escala
	local base = self.Junta.Parte
	local p: any = MOLDES[forma]:Clone()
	local rel = CF(cf.Position * e) * cf.Rotation
	local final = base.CFrame * rel
	p.Size = V3(math.max(tam.X * e, 0.05), math.max(tam.Y * e, 0.05), math.max(tam.Z * e, 0.05))
	p.Color = tingir(self, hex(cor), o.Fixo, final.Position / e)
	p.CFrame = final
	if self.Orbitando then
		p.Name = "Astro" -- anéis e satélites não contam na medida do corpo
	elseif o.Nome then
		p.Name = o.Nome
	end
	if not self.Silhueta then
		if o.Mat then
			p.Material = o.Mat
		end
		if o.Transp then
			p.Transparency = o.Transp
		end
		if self.Mutacao == "diamante" and not o.Fixo then
			p.Reflectance = 0.18
		elseif o.Reflexo then
			p.Reflectance = o.Reflexo
		end
	end
	if o.Sombra then
		p.CastShadow = true
	end
	local s = p.Solda
	s.Part0, s.Part1, s.C0 = base, p, rel
	p.Parent = self.Modelo
	return p
end

local function girar(rx, ry, rz)
	return ANG(0, rad(ry or 0), 0) * ANG(rad(rx or 0), 0, 0) * ANG(0, 0, rad(rz or 0))
end
-- bloco(x, y, z, larg, alt, comp, cor, giros em graus, opções)
function Ctx:bloco(x, y, z, sx, sy, sz, cor, rx, ry, rz, o)
	return self:peca("bloco", V3(sx, sy, sz), if rx or ry or rz then CF(x, y, z) * girar(rx, ry, rz) else CF(x, y, z), cor, o)
end
function Ctx:elip(x, y, z, sx, sy, sz, cor, rot, o)
	return self:peca("elip", V3(sx, sy, sz), if rot then CF(x, y, z) * rot else CF(x, y, z), cor, o)
end
-- Repete a peça nos dois lados (espelhada no X).
function Ctx:par(forma, x, y, z, sx, sy, sz, cor, rx, ry, rz, o)
	rx, ry, rz = rx or 0, ry or 0, rz or 0
	local t = V3(sx, sy, sz)
	self:peca(forma, t, CF(x, y, z) * girar(rx, ry, rz), cor, o)
	self:peca(forma, t, CF(-x, y, z) * girar(rx, -ry, -rz), cor, o)
end

-- Abre uma junta animável (Cauda, Cabeca, AsaD...) e desenha dentro dela.
function Ctx:junta(nome: string, cf: CFrame, desenhar)
	local e = self.Escala
	local anterior = self.Junta
	local parte: any = MOLDES.bloco:Clone()
	parte.Name = "Junta" .. nome
	parte.Size = V3(0.1, 0.1, 0.1)
	parte.Transparency = 1
	local rel = CF(cf.Position * e) * cf.Rotation
	parte.CFrame = anterior.Parte.CFrame * rel
	local s = parte.Solda
	s.Name = nome
	s.Part0, s.Part1, s.C0 = anterior.Parte, parte, rel
	s:SetAttribute("Junta", nome)
	parte.Parent = self.Modelo
	self.Junta = { Parte = parte }
	local antes = self.Orbitando
	self.Orbitando = antes or nome == "Orbita"
	desenhar(self)
	self.Orbitando = antes
	self.Junta = anterior
	return parte
end

-- MASSA: elipsoide coberto por uma textura feita de peças ---------------------------------------------
local TONS = { -0.09, -0.03, 0.03, 0.1 }
-- inverte uma tabela acumulada: devolve o índice fracionário (0 a n) onde ela vale s
local function achar(tab: { number }, s: number): number
	local lo, hi = 1, #tab
	while hi - lo > 1 do
		local m = (lo + hi) // 2
		if tab[m] <= s then
			lo = m
		else
			hi = m
		end
	end
	local d = tab[hi] - tab[lo]
	return lo - 1 + (if d > 0 then (s - tab[lo]) / d else 0)
end

--[[ o: Tex (mosaico, pelo, escama, la, placas), C1, C2 (barriga), Ventre (altura -1..1 onde a barriga começa),
	Passo (tamanho do ladrilho), Var (variação de tom), Padrao(x, y, z) → cor ou nil (e, se quiser, outra textura), Corta(x, y, z) → true para pular,
	Nucleo (cor das frestas), Longo (pelo comprido), Nome. x, y, z vão de -1 a 1. ]]
function Ctx:massa(cf: CFrame, tam: Vector3, o)
	o = o or VAZIO
	local q = self.Q
	local c1 = hex(o.C1 or self.D.c1)
	local c2 = if o.C2 then hex(o.C2) else c1
	local a, b, c = tam.X / 2, tam.Y / 2, tam.Z / 2
	local ventre = o.Ventre or -0.3
	if q <= 0 then
		self:peca("bloco", V3(tam.X * 0.86, tam.Y * 0.84, tam.Z * 0.88), cf, c1, { Nome = o.Nome, Sombra = true })
		if o.C2 then
			self:peca("bloco", V3(tam.X * 0.88, tam.Y * 0.26, tam.Z * 0.82), cf * CF(0, -b * 0.66, 0), c2)
		end
		return
	end
	if q == 1 then
		self:peca("bloco", V3(tam.X * 0.98, tam.Y * 0.62, tam.Z * 0.74), cf, c1, { Nome = o.Nome, Sombra = true })
		self:peca("bloco", V3(tam.X * 0.72, tam.Y * 0.98, tam.Z * 0.76), cf, tom(c1, 0.07))
		self:peca("bloco", V3(tam.X * 0.74, tam.Y * 0.68, tam.Z), cf, tom(c1, -0.06))
		if o.C2 then
			self:peca("bloco", V3(tam.X * 0.86, tam.Y * 0.36, tam.Z * 0.86), cf * CF(0, -b * 0.62, 0), c2)
		end
		if o.Padrao then
			-- amostra o desenho em alguns pontos e cola manchas grandes
			for _, z in { -0.5, 0, 0.5 } do
				for _, x in { -1, 1 } do
					local cor = o.Padrao(x * 0.86, 0.1, z)
					if cor then
						self:peca("bloco", V3(tam.X * 0.06, tam.Y * 0.4, tam.Z * 0.26), cf * CF(x * a * 0.97, tam.Y * 0.04, z * c), cor)
					end
				end
				local cor = o.Padrao(0, 0.86, z)
				if cor then
					self:peca("bloco", V3(tam.X * 0.5, tam.Y * 0.06, tam.Z * 0.26), cf * CF(0, b * 0.97, z * c), cor)
				end
			end
		end
		return
	end

	local tex = o.Tex or self.Tex
	local passo = (o.Passo or 0.5) * (if q >= 3 then 1 else 1.7)
	local rnd = self.Rnd
	-- núcleo: aparece nas frestas e dá profundidade
	self:peca("elip", tam * 0.94, cf, o.Nucleo or tom(c1, -0.24), { Nome = o.Nome, Sombra = true })
	if o.C2 and not o.Nucleo then
		self:peca("elip", V3(tam.X * 0.935, tam.Y * 0.68, tam.Z * 0.92), cf * CF(0, -tam.Y * 0.13, 0), tom(c2, -0.16))
	end
	-- comprimento de arco do perfil (de -Z a +Z) e da volta (em torno do Z)
	local R = (a + b) / 2
	local perfil, volta = { 0 }, { 0 }
	for i = 1, 24 do
		local t = (i - 0.5) / 24 * pi
		perfil[i + 1] = perfil[i] + sqrt((R * cos(t)) ^ 2 + (c * sin(t)) ^ 2) * pi / 24
		local f = (i - 0.5) / 24 * 2 * pi
		volta[i + 1] = volta[i] + sqrt((a * cos(f)) ^ 2 + (b * sin(f)) ^ 2) * 2 * pi / 24
	end
	local total, giro = perfil[25], volta[25]
	local op = if o.Transp then { Transp = o.Transp } else nil
	local ritmo = if tex == "escama" then 0.74 elseif tex == "pena" then 0.8 elseif tex == "pelo" then 0.86 else 1
	local fileiras = math.max(3, math.floor(total / (passo * ritmo) + 0.5))
	local alt = total / fileiras
	for k = 1, fileiras do
		local th = achar(perfil, (k - 0.5) / fileiras * total) / 24 * pi
		local st, ct = sin(th), cos(th)
		local A, B = a * st, b * st
		local per = pi * (3 * (A + B) - sqrt((3 * A + B) * (A + 3 * B)))
		local m = math.floor(per / passo + 0.5)
		if m < 4 then
			-- pontas do elipsoide: uma tampa só
			local lado = if ct > 0 then -1 else 1
			if not (o.Corta and o.Corta(0, 0, lado)) then
				local cor = o.Padrao and o.Padrao(0, 0, lado) or c1
				self:peca("bloco", V3(A * 2.3 + passo * 0.3, B * 2.3 + passo * 0.3, passo * 0.5), cf * CF(0, 0, -c * ct * 1.0 - lado * passo * 0.1), tom(cor, 0.03))
			end
			continue
		end
		local larg = per / m
		for j = 1, m do
			local ph = achar(volta, ((j - 0.5 + (k % 2) * 0.5) / m % 1) * giro) / 24 * 2 * pi
			local sp, cp = sin(ph), cos(ph)
			local px, py, pz = A * sp, B * cp, -c * ct
			local ux, uy, uz = px / a, py / b, pz / c
			if o.Corta and o.Corta(ux, uy, uz) then
				continue
			end
			local n = V3(ux / a, uy / b, uz / c).Unit
			local t = V3(a * ct * sp, b * ct * cp, c * st).Unit
			-- cor: desenho > barriga > costas, com variação de tom
			local cor, outra
			if o.Padrao then
				cor, outra = o.Padrao(ux, uy, uz)
			end
			local tex = outra or tex
			if cor then
				cor = hex(cor)
			elseif o.C2 and uy < ventre - 0.13 then
				cor = c2
			elseif o.C2 and uy < ventre + 0.13 then
				cor = c1:Lerp(c2, 0.5)
			else
				cor = c1
			end
			cor = tom(cor, TONS[rnd:NextInteger(1, 4)] * (o.Var or 1) + uy * 0.05)
			local pos = V3(px, py, pz)
			if tex == "pelo" then
				-- tufo: cunha deitada na pele, ponta para trás e para baixo, levemente solta
				local desce = V3(0, -1, 0) - n * -n.Y
				local f = (t * 0.85 + desce * (o.Cai or 0.55)).Unit
				local comp = alt * (if o.Longo then 2.9 else 2.15) * rnd:NextNumber(0.85, 1.2)
				local tilt = 0.26
				local f2, n2 = f * cos(tilt) + n * sin(tilt), n * cos(tilt) - f * sin(tilt)
				local z = n2:Cross(f2)
				if (j + k) % 2 == 0 then
					n2, z = -n2, -z
				end
				local esp = passo * 0.42
				self:peca("cunha", V3(esp, comp, larg * 1.3), cf * CFrame.fromMatrix(pos + f2 * comp * 0.24 + n * esp * 0.1, n2, f2, z), cor)
			elseif tex == "escama" then
				local tilt = 0.17
				local t2, n2 = t * cos(tilt) + n * sin(tilt), n * cos(tilt) - t * sin(tilt)
				local s = larg * 0.98
				self:peca("bloco", V3(s, passo * 0.3, s), cf * CFrame.fromMatrix(pos, n2:Cross(t2), n2, t2) * ANG(0, pi / 4, 0), cor, op)
			elseif tex == "pena" then
				local tilt = 0.24
				local t2, n2 = t * cos(tilt) + n * sin(tilt), n * cos(tilt) - t * sin(tilt)
				local s = larg * 0.92
				self:peca("bloco", V3(s, passo * 0.24, s * 1.12), cf * CFrame.fromMatrix(pos + t * alt * 0.2, n2:Cross(t2), n2, t2) * ANG(0, pi / 4, 0), cor, op)
			elseif tex == "la" then
				local s = passo * rnd:NextNumber(0.95, 1.3)
				self:peca("bloco", V3(s, s * 0.8, s), cf * CFrame.fromMatrix(pos, n:Cross(t), n, t) * ANG(rnd:NextNumber(-0.4, 0.4), rnd:NextNumber(0, 1.5), rnd:NextNumber(-0.4, 0.4)), cor)
			elseif tex == "placas" then
				local base = cf * CFrame.fromMatrix(pos, n:Cross(t), n, t)
				self:peca("bloco", V3(larg * 0.9, passo * 0.34, alt * 0.9), base, cor)
				if q >= 3 then
					self:peca("bloco", V3(larg * 0.62, passo * 0.34, alt * 0.62), base * CF(0, passo * 0.1, 0), tom(cor, 0.12))
				end
			else
				self:peca("bloco", V3(larg * 1.03, passo * 0.4, alt * 1.03), cf * CFrame.fromMatrix(pos - n * passo * (0.12 - rnd:NextNumber(0, 0.09)), n:Cross(t), n, t), cor, op)
			end
		end
	end
end

-- Tufo solto: cunha pontuda saindo de "pos" na direção "dir".
function Ctx:tufo(pos: Vector3, dir: Vector3, comp: number, larg: number, cor, vira: boolean?, esp: number?)
	dir = dir.Unit
	local x = dir:Cross(if math.abs(dir.Y) > 0.9 then V3(0, 0, 1) else V3(0, 1, 0)).Unit
	local z = x:Cross(dir)
	if vira then
		x, z = -x, -z
	end
	return self:peca("cunha", V3(esp or larg * 0.45, comp, larg), CFrame.fromMatrix(pos + dir * comp * 0.5, x, dir, z), cor)
end

-- CADEIA: gomos ao longo de uma curva de Bézier, afinando de r0 a r1 e alternando duas cores ------------------
function Ctx:cadeia(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, n: number, r0: number, r1: number, corA, corB, o): Vector3
	o = o or VAZIO
	local q = self.Q
	n = if q >= 3 then n elseif q == 2 then math.max(3, math.ceil(n * 0.62)) elseif q == 1 then math.max(2, math.ceil(n * 0.36)) else 2
	corB = corB or tom(corA, -0.1)
	local ant = p0
	for i = 1, n do
		local t = i / n
		local u = 1 - t
		local p = p0 * (u * u * u) + p1 * (3 * u * u * t) + p2 * (3 * u * t * t) + p3 * (t * t * t)
		local r = r0 + (r1 - r0) * ((i - 0.5) / n) ^ (o.Curva or 1)
		local d = p - ant
		if d.Magnitude > 0.01 then
			local cima = o.Cima or (if math.abs(d.Unit.Y) > 0.9 then V3(0, 0, 1) else V3(0, 1, 0))
			local cf = CFrame.lookAt((ant + p) / 2, p, cima)
			local k = if i % 2 == 0 and o.Anel then 1.14 else 1
			self:peca("bloco", V3(r * (o.Larg or 1) * k, r * k, d.Magnitude * 1.24), if o.Losango then cf * ANG(0, 0, pi / 4) else cf, if i % 2 == 1 then corA else corB, o)
			if o.Ventre and q >= 2 then
				self:peca("bloco", V3(r * (o.Larg or 1) * 0.7, r * 0.4, d.Magnitude * 0.8), cf * CF(0, -r * 0.42, 0), o.Ventre, o)
			end
		end
		ant = p
	end
	if o.Ponta and q >= 2 then
		local d = (p3 - p2).Unit
		self:tufo(p3 - d * r1 * 0.2, d, r1 * 2.2, r1 * 0.9, o.Ponta, false, r1 * 0.9)
	end
	return ant
end
local function esp(v: Vector3)
	return V3(-v.X, v.Y, v.Z)
end
function Ctx:parCadeia(p0, p1, p2, p3, n, r0, r1, corA, corB, o)
	self:cadeia(p0, p1, p2, p3, n, r0, r1, corA, corB, o)
	self:cadeia(esp(p0), esp(p1), esp(p2), esp(p3), n, r0, r1, corA, corB, o)
end

-- LEQUE: lâminas em cunha abrindo a partir de um ponto. No plano YZ do cf: 0° = para trás (+Z), 90° = para cima.
-- forma(t) dá o comprimento relativo de cada lâmina (t de 0 a 1).
function Ctx:leque(cf: CFrame, raio: number, a0: number, a1: number, n: number, corA, corB, o)
	o = o or VAZIO
	local q = self.Q
	n = if q >= 3 then n elseif q == 2 then math.max(2, math.ceil(n * 0.7)) elseif q == 1 then math.max(2, math.ceil(n * 0.45)) else (if math.abs(a1 - a0) > 50 then 2 else 1)
	corB = corB or tom(corA, -0.12)
	local passo = rad((a1 - a0) / n)
	for i = 1, n do
		local t = (i - 0.5) / n
		local comp = raio * (if o.Forma then o.Forma(t) else 1)
		local larg = comp * math.tan(math.min(math.abs(passo), 0.95))
		local lam = cf * ANG(-(rad(a0) + (i - 1) * passo), 0, 0)
		if passo < 0 then
			lam *= ANG(0, 0, pi)
		end
		self:peca("cunha", V3(o.Esp or 0.2, larg, comp), lam * CF((i % 2) * 0.03, larg / 2, comp / 2), if i % 2 == 1 then corA else corB, o)
		if q >= 3 and o.Raios then
			self:peca("bloco", V3((o.Esp or 0.2) * 1.5, raio * 0.05, comp * 1.02), lam * CF(0, 0, comp / 2), o.Raios, o)
		end
	end
end

-- Nadadeiras dos lados: leque deitado, com junta para bater.
function Ctx:nadadeiras(nome: string, x: number, y: number, z: number, raio: number, cor, cor2, o)
	o = o or VAZIO
	for _, lado in { 1, -1 } do
		self:junta(nome .. (if lado == 1 then "D" else "E"), CF(x * lado, y, z) * ANG(0, 0, rad((o.Cai or 22) * -lado)), function(c)
			c:leque(ANG(0, 0, rad(-90 * lado)), raio, o.De or 12, o.Ate or 86, o.N or 4, cor, cor2, { Esp = o.Esp or 0.24, Forma = o.Forma or function(t)
				return 0.62 + 0.38 * t
			end, Raios = o.Raios })
		end)
	end
end

-- Rabo de peixe dos híbridos: gomos com escamas que afinam e um leque duplo na ponta.
function Ctx:raboDePeixe(z: number, y: number, larg: number, alt: number, comp: number, cor, corLeque)
	self:junta("Cauda", CF(0, y, z), function(c)
		c:massa(CF(0, 0, comp * 0.16), V3(larg * 0.94, alt * 0.9, comp * 0.8), { Tex = "escama", C1 = cor, C2 = tom(cor, 0.35), Passo = 0.46 })
		c:massa(CF(0, 0.1, comp * 0.56) * ANG(rad(-10), 0, 0), V3(larg * 0.66, alt * 0.64, comp * 0.72), { Tex = "escama", C1 = tom(cor, -0.06), C2 = tom(cor, 0.35), Passo = 0.42 })
		c:cadeia(V3(0, 0.2, comp * 0.78), V3(0, 0.26, comp * 0.92), V3(0, 0.4, comp * 1), V3(0, 0.5, comp * 1.08), 3, larg * 0.36, larg * 0.22, cor, tom(cor, 0.14))
		local raio = alt * 0.95
		local ponta = CF(0, 0.45, comp * 1.02)
		c:leque(ponta, raio, 8, 74, 4, corLeque, tom(corLeque, 0.2), { Esp = larg * 0.12, Forma = function(t)
			return 0.7 + 0.42 * t
		end })
		c:leque(ponta, raio * 0.92, -4, -66, 4, corLeque, tom(corLeque, 0.2), { Esp = larg * 0.12, Forma = function(t)
			return 0.7 + 0.4 * t
		end })
		c:leque(CF(0, alt * 0.36, comp * 0.12), alt * 0.6, 14, 86, 3, corLeque, tom(corLeque, 0.2), { Esp = larg * 0.09 })
	end)
end

-- VOLUMES PEQUENOS ---------------------------------------------------------------------------------------------------
-- caixa chanfrada: três blocos cruzados de perto, um só de longe
function Ctx:vol(x, y, z, sx, sy, sz, cor, rx, ry, rz, o)
	local cf = if rx or ry or rz then CF(x, y, z) * girar(rx, ry, rz) else CF(x, y, z)
	if self.Q <= 1 then
		return self:peca("bloco", V3(sx * 0.92, sy * 0.92, sz * 0.92), cf, cor, o)
	end
	self:peca("bloco", V3(sx, sy * 0.62, sz * 0.72), cf, cor, o)
	self:peca("bloco", V3(sx * 0.72, sy, sz * 0.74), cf, tom(cor, 0.06), o)
	return self:peca("bloco", V3(sx * 0.74, sy * 0.7, sz), cf, tom(cor, -0.05), o)
end
function Ctx:parVol(x, y, z, sx, sy, sz, cor, rx, ry, rz, o)
	self:vol(x, y, z, sx, sy, sz, cor, rx or 0, ry or 0, rz or 0, o)
	self:vol(-x, y, z, sx, sy, sz, cor, rx or 0, -(ry or 0), -(rz or 0), o)
end
-- triângulo em pé: base no cf, ponta para +Y, espessura em Z (orelhas, espinhos, dentes de serra)
function Ctx:triangulo(cf: CFrame, base: number, alt: number, grosso: number, cor, o)
	local t = V3(grosso, alt, base / 2)
	self:peca("cunha", t, cf * CF(-base / 4, alt / 2, 0) * ANG(0, pi / 2, 0), cor, o)
	self:peca("cunha", t, cf * CF(base / 4, alt / 2, 0) * ANG(0, -pi / 2, 0), tom(cor, -0.08), o)
end
-- disco deitado (chapéus, focinhos)
function Ctx:disco(cf: CFrame, diam: number, alt: number, cor, o)
	return self:peca("cil", V3(alt, diam, diam), cf * ANG(0, 0, pi / 2), cor, o)
end
-- pena: lâmina com ponta. "face" é a direção para onde ela mostra o lado largo
function Ctx:pena(pos: Vector3, dir: Vector3, face: Vector3, comp: number, larg: number, cor, vira: boolean?)
	dir = dir.Unit
	local x = (face - dir * face:Dot(dir)).Unit
	local z = x:Cross(dir)
	if vira then
		x, z = -x, -z
	end
	local cf = CFrame.fromMatrix(pos, x, dir, z)
	if self.Q >= 3 then
		self:peca("bloco", V3(0.13, comp * 0.8, larg), cf * CF(0, comp * 0.4, 0), cor)
		self:peca("cunha", V3(0.13, comp * 0.24, larg), cf * CF(0, comp * 0.91, 0), tom(cor, 0.12))
	else
		self:peca("bloco", V3(0.14, comp, larg * 1.05), cf * CF(0, comp * 0.5, 0), cor)
	end
end
-- coroa de tufos em volta do eixo Z do cf, apontando para +Z e abrindo "abre" graus (golas e jubas)
function Ctx:gola(cf: CFrame, raioX: number, raioY: number, n: number, comp: number, larg: number, abre: number, corA, corB)
	if self.Q <= 1 then
		n = math.max(4, math.ceil(n * 0.45))
		larg *= 1.9
	elseif self.Q == 2 then
		n = math.ceil(n * 0.7)
		larg *= 1.35
	end
	local s, k = sin(rad(abre)), cos(rad(abre))
	for i = 1, n do
		local a = i / n * 2 * pi
		local fora = V3(sin(a), cos(a), 0)
		local dir = fora * s + V3(0, 0, k)
		local lado = V3(cos(a), -sin(a), 0)
		local x = dir:Cross(lado)
		if i % 2 == 0 then
			x, lado = -x, -lado
		end
		local pos = V3(fora.X * raioX, fora.Y * raioY, 0) + dir * comp * 0.42
		self:peca("cunha", V3(larg * 0.42, comp * self.Rnd:NextNumber(0.88, 1.14), larg), cf * CFrame.fromMatrix(pos, x, dir, lado), if i % 2 == 0 then corA else (corB or tom(corA, -0.12)))
	end
end

-- ROSTO ------------------------------------------------------------------------------------------------------------
-- estilo: normal, bravo, sono, brilho, vazio. gira = quantos graus o olho aponta para o lado.
function Ctx:olhos(x, y, z, r, estilo, corIris, gira)
	estilo = estilo or "normal"
	local g = rad(gira or 12)
	local dir, esq = CF(x, y, z) * ANG(0, -g, 0), CF(-x, y, z) * ANG(0, g, 0)
	local pele = tom(self.D.cara or self.D.c1, -0.12)
	local function p(forma, dx, dy, dz, sx, sy, sz, cor, rz, o)
		local t = V3(sx * r, sy * r, sz * r)
		self:peca(forma, t, dir * CF(dx * r, dy * r, dz * r) * ANG(0, 0, rad(rz or 0)), cor, o)
		self:peca(forma, t, esq * CF(-dx * r, dy * r, dz * r) * ANG(0, 0, rad(-(rz or 0))), cor, o)
	end
	if self.Q <= 0 then
		local brilha = estilo == "brilho" and corIris
		p("bloco", 0, 0, -0.35, 1.5, 1.9, 0.9, if brilha then corIris else "#17121F", 0, { Fixo = true, Nome = "Olho", Mat = if brilha then NEON else nil })
		return
	end
	if estilo == "brilho" then
		p("elip", 0, 0, 0.1, 2.3, 2.3, 1.3, "#120A1C", 0, { Fixo = true, Nome = "Orbita" })
		p("bola", 0, 0, -0.24, 1.4, 1.4, 1.4, corIris or "#FFFFFF", 0, { Mat = NEON, Fixo = true, Nome = "Olho" })
		p("bloco", 0.05, 1, -0.4, 2.5, 0.52, 1.5, pele, 20, { Nome = "Sobrancelha" })
		return
	end
	if estilo == "vazio" then
		p("elip", 0, 0, 0, 1.8, 2, 1.3, PRETO, 0, { Fixo = true, Nome = "Olho" })
		p("bola", 0, 0, -0.45, 0.6, 0.6, 0.6, corIris, 0, { Mat = NEON, Fixo = true, Nome = "Pupila" })
		return
	end
	p("elip", 0, 0, 0, 2, 2.2, 1.4, BRANCO, 0, { Fixo = true, Nome = "Olho" })
	if corIris then
		p("elip", -0.06, -0.02, -0.34, 1.5, 1.72, 1, corIris, 0, { Fixo = true, Nome = "Iris" })
	end
	p("elip", -0.08, -0.02, if corIris then -0.5 else -0.38, if corIris then 0.92 else 1.35, if corIris then 1.15 else 1.6, 0.9, PRETO, 0, { Fixo = true, Nome = "Pupila" })
	p("elip", 0.14, 0.36, -0.86, 0.48, 0.5, 0.24, BRANCO, 0, { Fixo = true, Nome = "Reflexo" })
	if self.Q >= 3 then
		p("elip", -0.3, -0.4, -0.84, 0.24, 0.24, 0.2, BRANCO, 0, { Fixo = true, Nome = "Reflexo" })
	end
	if estilo == "bravo" then
		p("bloco", -0.05, 0.98, -0.3, 2.5, 0.62, 1.6, pele, 24, { Nome = "Sobrancelha" })
	elseif estilo == "sono" then
		p("elip", 0, 0.42, -0.14, 2.12, 1.6, 1.62, pele, 0, { Nome = "Palpebra" })
	else
		p("bloco", 0.04, 1.02, -0.1, 1.75, 0.3, 1.1, pele, -9, { Nome = "Palpebra" })
	end
end

function Ctx:bochechas(x, y, z, r)
	if self.Q >= 2 then
		self:par("elip", x, y, z, r * 1.7, r * 1.1, r * 0.6, "#FF8FA8", 0, -25, 0, { Transp = 0.12 })
	end
end
function Ctx:sorriso(y, z, larg)
	if self.Q >= 1 then
		self:bloco(0, y, z, larg * 0.7, larg * 0.14, 0.12, "#4A1C2C", 0, 0, 0, { Fixo = true })
		self:par("bloco", larg * 0.42, y + larg * 0.08, z + 0.02, larg * 0.28, larg * 0.14, 0.12, "#4A1C2C", 0, 0, 32, { Fixo = true })
	end
end
-- fileira de dentes em cunha; para = -1 (para baixo) ou 1 (para cima)
function Ctx:dentes(y, z, larg, n, tam, para)
	if self.Q <= 0 then
		return
	end
	n = if self.Q == 1 then math.ceil(n / 2) else n
	para = para or -1
	for i = 1, n do
		local x = (i - (n + 1) / 2) * larg / n
		self:peca("cunha", V3(tam * 0.7, tam * 1.7, tam * 0.7), CF(x, y, z + math.abs(x) * 0.28) * (if para < 0 then ANG(pi, 0, 0) else ANG(0, pi, 0)), "#FFFFFF", { Fixo = true })
	end
end

-- DESENHOS para usar em Padrao ---------------------------------------------------------------------------------------
-- manchas redondas em volta de direções { graus em volta do Y (0 = frente), graus de altura, raio }
function Ferramentas.Manchas(cor, lista)
	cor = hex(cor)
	local pts = {}
	for i, m in lista do
		local t, f = rad(m[1]), rad(m[2])
		pts[i] = { sin(t) * cos(f), sin(f), -cos(t) * cos(f), m[3] * m[3] }
	end
	return function(x, y, z)
		for _, p in pts do
			local dx, dy, dz = x - p[1], y - p[2], z - p[3]
			if dx * dx + dy * dy + dz * dz < p[4] then
				return cor
			end
		end
		return nil
	end
end
-- anéis em volta do corpo: lista de posições z (-1 a 1)
function Ferramentas.Listras(cor, posicoes, meia: number, onda: number?)
	cor = hex(cor)
	return function(x, y, z)
		local w = z + (onda or 0) * math.abs(y)
		for _, p in posicoes do
			if math.abs(w - p) < meia then
				return cor
			end
		end
		return nil
	end
end

-- PARTÍCULAS -----------------------------------------------------------------------------------------------------------
local PARTICULAS = {
	brilho = { Tex = "sparkles_main", Taxa = 5, Vida = { 0.8, 1.4 }, Vel = { 0.4, 1.2 }, Tam = 0.5, Luz = 1 },
	fogo = { Tex = "fire_main", Taxa = 12, Vida = { 0.5, 0.9 }, Vel = { 2, 4 }, Tam = 1.5, Luz = 1, Subir = true },
	bolhas = { Tex = "sparkles_main", Taxa = 4, Vida = { 1.2, 2 }, Vel = { 1, 2 }, Tam = 0.35, Luz = 0.4, Subir = true },
	neve = { Tex = "sparkles_main", Taxa = 6, Vida = { 1.2, 2 }, Vel = { 0.5, 1 }, Tam = 0.3, Luz = 0.6 },
	raios = { Tex = "sparkles_main", Taxa = 14, Vida = { 0.15, 0.35 }, Vel = { 3, 6 }, Tam = 0.6, Luz = 1 },
	trevas = { Tex = "smoke_main", Taxa = 6, Vida = { 1, 1.8 }, Vel = { 0.6, 1.4 }, Tam = 2.2, Luz = 0, Subir = true },
	estrelas = { Tex = "sparkles_main", Taxa = 8, Vida = { 1, 2 }, Vel = { 0.3, 0.8 }, Tam = 0.7, Luz = 1 },
}
Ferramentas.Particulas = PARTICULAS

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
	p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, d.Tam * e), NumberSequenceKeypoint.new(1, 0) })
	p.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	p.Color = ColorSequence.new(cor, cor2)
	p.LightEmission = d.Luz
	p.Rotation = NumberRange.new(0, 360)
	p.RotSpeed = NumberRange.new(-60, 60)
	p.SpreadAngle = if d.Subir then Vector2.new(25, 25) else Vector2.new(180, 180)
	p.EmissionDirection = Enum.NormalId.Top
	p.Parent = self.Raiz
end

return Ferramentas
