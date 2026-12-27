--!nonstrict
--[[
	Os corpos: uma função por tipo (campo T em Animais.luau). Todos os animais olham para -Z.
	Cada função desenha o corpo e devolve o ponto do topo da cabeça, onde vão chapéus e coroas.
]]
local F = require(script.Parent.Ferramentas)

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local sin, cos, pi = math.sin, math.cos, math.pi
local tom, NEON, PRETO = F.Tom, F.Neon, F.Preto
local CREME, BOCA = "#FFF3DA", "#4A1C2C"
local FIXO = { Fixo = true }

local T = {}

local function olho(c, x, y, z, r)
	c.Olho = { X = x, Y = y, Z = z, R = r }
end

---------------------------------------------------------------------- nadadores

function T.peixe(c, d)
	local L, A, W = d.comp or 4, d.alt or 2.6, d.larg or 1.7
	c.Porte, c.Dorso, c.K, c.Centro = L, V3(0, A * 0.48, 0.1), W * 0.6, V3(0, 0, 0)
	local desenho, noRosto
	if d.listras then
		desenho = F.Listras(d.listras, d.listrasZ or { 0.02, 0.44, 0.84 }, d.listrasE or 0.1, 0.12)
		noRosto = F.Listras(d.listras, { 0.36 }, (d.listrasE or 0.1) * 2.1, 0.2)
	elseif d.pintas then
		desenho = F.Manchas(d.pintas, { { 95, 35, 0.4 }, { 130, 0, 0.34 }, { 160, 45, 0.36 }, { -95, 35, 0.4 }, { -130, 0, 0.34 }, { -160, 45, 0.36 }, { 0, 80, 0.36 } })
	end
	if d.espinhosBaiacu then
		c:massa(CF(), V3(W, A, L), { Tex = "mosaico", C2 = d.c2, Ventre = -0.18, Passo = 0.5, Nome = "Corpo" })
	else
		c:massa(CF(0, 0, L * 0.03), V3(W, A, L * 0.96), { Tex = "escama", C2 = d.c2, Ventre = -0.32, Passo = 0.46, Padrao = desenho, Nome = "Corpo", Corta = function(_, _, z)
			return z < -0.4
		end })
		c:massa(CF(0, 0, -L * 0.27), V3(W * 1, A * 0.9, L * 0.47), { Tex = "mosaico", C1 = tom(d.c1, 0.06), C2 = d.c2, Ventre = -0.36, Passo = 0.4, Padrao = noRosto, Corta = function(_, _, z)
			return z > 0.62
		end })
		if c.Q >= 2 then
			c:par("bloco", W * 0.48, -A * 0.04, -L * 0.1, 0.14, A * 0.4, 0.16, tom(d.c1, -0.3), 0, 0, 0)
		end
	end
	local leq = d.leque or 1
	local claro = tom(d.c3, 0.22)
	c:junta("Cauda", CF(0, 0, L * 0.43), function(q)
		q:vol(0, 0, 0.08, W * 0.4, A * 0.36, 0.8, d.c1)
		local ponta, raio = CF(0, 0, L * 0.04), L * 0.42 * leq
		q:leque(ponta, raio, 6, 64, 4, d.c3, claro, { Esp = W * 0.12, Forma = function(t)
			return 0.68 + 0.4 * t
		end })
		q:leque(ponta, raio, -6, -64, 4, d.c3, claro, { Esp = W * 0.12, Forma = function(t)
			return 0.68 + 0.4 * t
		end })
	end)
	if not d.semDorsal then
		c:leque(CF(0, A * 0.36, -L * 0.14), L * 0.44, 12, 78, 5, d.c3, claro, { Esp = W * 0.12, Forma = function(t)
			return 1 - 0.32 * t
		end })
		c:leque(CF(0, -A * 0.34, L * 0.08), L * 0.26, -14, -76, 3, d.c3, claro, { Esp = W * 0.1 })
	end
	c:nadadeiras("Nad", W * 0.44, -A * 0.14, -L * 0.08, L * 0.3, d.c3, claro, { N = 4, Cai = 28 })
	local r = d.olho or math.clamp(A * 0.165, 0.34, 0.52)
	local ox, oy, oz = W * 0.42, A * 0.1, -L * 0.34
	if d.espinhosBaiacu then
		ox, oy, oz = W * 0.27, A * 0.14, -L * 0.42
	end
	olho(c, ox, oy, oz, r)
	c:olhos(ox, oy, oz, r, d.olhar, d.iris, if d.espinhosBaiacu then 16 else 40)
	if d.bico then -- espada
		c:cadeia(V3(0, 0, -L * 0.45), V3(0, 0, -L * 0.7), V3(0, 0.02, -L * 0.9), V3(0, 0.05, -L * 1.12), 7, 0.42, 0.1, d.corBico or d.c1, tom(d.corBico or d.c1, -0.16))
		c:bloco(0, -A * 0.16, -L * 0.47, W * 0.4, 0.1, 0.3, BOCA, 0, 0, 0, FIXO)
	elseif d.bocao then -- peixe-lanterna: uma boca maior que o juízo
		c:bloco(0, -A * 0.16, -L * 0.4, W * 0.84, A * 0.34, L * 0.24, "#2B0F1E", 0, 0, 0, FIXO)
		c:vol(0, -A * 0.36, -L * 0.42, W * 0.92, A * 0.18, L * 0.34, d.c1, 6)
		c:vol(0, A * 0.05, -L * 0.45, W * 0.86, A * 0.14, L * 0.22, tom(d.c1, 0.08), -8)
		c:dentes(-A * 0.08, -L * 0.54, W * 0.8, 6, 0.34, -1)
		c:dentes(-A * 0.22, -L * 0.57, W * 0.76, 5, 0.38, 1)
	elseif d.focinhoPorco then
		c:disco(CF(0, -A * 0.06, -L * 0.52) * ANG(pi / 2, 0, 0), 1.15, 0.5, d.c3)
		c:disco(CF(0, -A * 0.06, -L * 0.555) * ANG(pi / 2, 0, 0), 0.9, 0.5, tom(d.c3, 0.16))
		c:par("bloco", 0.2, -A * 0.05, -L * 0.62, 0.2, 0.34, 0.1, "#7A2E45", 0, 0, 0, FIXO)
		c:sorriso(-A * 0.27, -L * 0.45, 0.8)
	else
		local l = d.labio or d.c3
		c:vol(0, -A * 0.06, -L * 0.495, W * 0.5, A * 0.1, 0.42, l)
		c:vol(0, -A * 0.22, -L * 0.475, W * 0.42, A * 0.1, 0.42, tom(l, -0.1))
		c:bloco(0, -A * 0.14, -L * 0.48, W * 0.38, A * 0.1, 0.3, BOCA, 0, 0, 0, FIXO)
	end
	if not d.semBochecha and not d.bocao then
		c:bochechas(ox * 1.02, -A * 0.12, oz + r * 0.2, r * 0.62)
	end
	if d.espinhosBaiacu then
		local n = if c.Q >= 3 then 34 elseif c.Q == 2 then 20 else 10
		for i = 1, n do
			local y = 1 - (i - 0.5) / n * 1.7
			local a = i * 2.4
			local s = math.sqrt(math.max(0, 1 - y * y))
			local v = V3(sin(a) * s, y, cos(a) * s)
			if v.Z > -0.72 then
				c:tufo(V3(v.X * W * 0.47, v.Y * A * 0.47, v.Z * L * 0.47), v, 0.78, 0.36, if i % 3 == 0 then d.c3 else d.c2, i % 2 == 0, 0.24)
			end
		end
	end
	if d.orelhaPorco then
		for _, l in { 1, -1 } do
			c:triangulo(CF(W * 0.28 * l, A * 0.4, -L * 0.24) * ANG(rad(-24), 0, rad(-24 * l)), 1, 0.95, 0.28, d.c3)
			c:triangulo(CF(W * 0.28 * l, A * 0.42, -L * 0.265) * ANG(rad(-24), 0, rad(-24 * l)), 0.6, 0.62, 0.24, tom(d.c3, 0.3))
		end
	end
	return V3(0, A * 0.45, -L * 0.2)
end

function T.tubarao(c, d)
	local L, A, W = d.comp or 6.4, d.alt or 2.4, d.larg or 2.3
	c.Porte, c.Dorso, c.K, c.Centro = L, V3(0, A * 0.48, 0), 0.9, V3(0, 0, 0)
	local e = A / 2.4
	local desenho = d.listras and F.Listras(d.listras, { -0.28, 0.02, 0.32, 0.62 }, 0.07, -0.16)
	c:massa(CF(), V3(W, A, L), { Tex = "mosaico", C2 = d.c2, Ventre = -0.16, Passo = 0.56 * e, Padrao = desenho, Nome = "Corpo", Corta = function(x, y, z)
		return z < -0.6 and y < -0.04
	end })
	-- focinho e boca aberta
	c:vol(0, A * 0.1, -L * 0.46, W * 0.6, A * 0.34, L * 0.2, d.c1, -4)
	c:bloco(0, -A * 0.16, -L * 0.36, W * 0.72, A * 0.3, L * 0.24, "#5A1A2E", 0, 0, 0, FIXO)
	c:bloco(0, -A * 0.27, -L * 0.37, W * 0.4, A * 0.06, L * 0.2, "#E0587A", 4, 0, 0, FIXO)
	c:vol(0, -A * 0.36, -L * 0.36, W * 0.76, A * 0.16, L * 0.27, d.c2, 7)
	c:dentes(-A * 0.06, -L * 0.475, W * 0.6, 6, 0.27 * e, -1)
	c:dentes(-A * 0.24, -L * 0.465, W * 0.62, 6, 0.24 * e, 1)
	if c.Q >= 3 then
		for i = 0, 2 do -- dentes laterais
			c:par("cunha", W * 0.32, -A * 0.08, -L * 0.42 + i * 0.34 * e, 0.18 * e, 0.4 * e, 0.2 * e, "#FFFFFF", 180, 0, 0, FIXO)
		end
	end
	if c.Q >= 2 then
		for i = 0, 2 do -- guelras
			c:par("bloco", W * 0.485, -A * 0.02, -L * 0.18 + i * 0.3 * e, 0.12, 0.72 * e, 0.12, tom(d.c1, -0.42), 0, 0, 10, FIXO)
		end
	end
	-- barbatanas
	c:bloco(0, 0, 0, 0.1, 0.1, 0.1, d.c1)
	c:peca("cunha", V3(0.36 * e, A * 0.9, L * 0.26), CF(0, A * 0.82, L * 0.03), d.c1)
	c:peca("cunha", V3(0.24 * e, A * 0.56, L * 0.17), CF(0, A * 0.7, L * 0.1), tom(d.c1, -0.18))
	c:peca("cunha", V3(0.26 * e, A * 0.3, L * 0.09), CF(0, A * 0.42, L * 0.33), d.c1)
	c:junta("Cauda", CF(0, 0, L * 0.4), function(q)
		q:vol(0, 0, L * 0.05, W * 0.42, A * 0.42, L * 0.2, d.c1)
		q:cadeia(V3(0, 0, L * 0.1), V3(0, 0.1, L * 0.14), V3(0, 0.1, L * 0.17), V3(0, 0.1, L * 0.2), 2, A * 0.3, A * 0.2, d.c1, tom(d.c1, 0.08))
		q:leque(CF(0, 0, L * 0.13), L * 0.34, 28, 66, 3, d.c1, tom(d.c1, 0.1), { Esp = 0.3 * e, Forma = function(t)
			return 0.62 + 0.42 * t
		end })
		q:leque(CF(0, 0, L * 0.13), L * 0.24, -24, -64, 3, d.c1, tom(d.c1, 0.1), { Esp = 0.3 * e, Forma = function(t)
			return 0.6 + 0.4 * t
		end })
	end)
	c:nadadeiras("Nad", W * 0.42, -A * 0.2, -L * 0.08, L * 0.34, d.c1, tom(d.c1, 0.12), { N = 3, De = 16, Ate = 62, Cai = 26, Esp = 0.32 * e })
	local ox, oy, oz, r = W * 0.42, A * 0.14, -L * 0.33, d.olho or 0.4
	olho(c, ox, oy, oz, r)
	c:olhos(ox, oy, oz, r, d.olhar or "bravo", d.iris, 36)
	if c.Q >= 2 and not d.crista then
		c:par("bloco", W * 0.16, A * 0.12, -L * 0.565, 0.16 * e, 0.12 * e, 0.1, tom(d.c1, -0.5), 0, 0, 0, FIXO)
	end
	if d.chifres then
		c:parCadeia(V3(W * 0.2, A * 0.34, -L * 0.24), V3(W * 0.62, A * 0.5, -L * 0.24), V3(W * 0.98, A * 0.72, -L * 0.28), V3(W * 0.84, A * 1.24, -L * 0.38), 7, 0.6, 0.16, "#F6ECD2", "#D9C49A", { Ponta = "#FFFFFF" })
		if c.Q >= 2 then -- argola no focinho
			for i = 0, 7 do
				local a = i / 8 * 2 * pi
				c:bloco(sin(a) * 0.36, -A * 0.02 + cos(a) * 0.36, -L * 0.575, 0.3, 0.12, 0.12, "#FFC93C", 0, 0, -math.deg(a), FIXO)
			end
		end
	end
	if d.crista then
		for i = 0, 4 do
			c:triangulo(CF(0, A * 0.4 - math.abs(i - 1.6) * 0.06, -L * 0.42 + i * 0.4) * ANG(0, pi / 2, 0) * ANG(0, 0, rad(-14)), 0.66, 1.15 - math.abs(i - 1.5) * 0.16, 0.34, "#F0453A")
		end
		c:parVol(0.2, -A * 0.5, -L * 0.42, 0.34, 0.85, 0.4, "#F0453A", 8, 0, 6)
		-- bico
		c:peca("cunha", V3(0.72, 0.5, 1.1), CF(0, A * 0.14, -L * 0.6), "#FFB52E")
		c:peca("cunha", V3(0.58, 0.32, 0.85), CF(0, -A * 0.06, -L * 0.57) * ANG(0, 0, pi), "#F09A1E")
		if c.Q >= 2 then -- penacho de galo na cauda
			for i, cor in { "#1F8A70", "#2A5BD0", "#F0453A", "#FFB52E" } do
				local x = (i - 2.5) * 0.2
				c:cadeia(V3(x, A * 0.32, L * 0.34), V3(x * 1.4, A * 1.1, L * 0.36), V3(x * 2, A * 1.3 + i * 0.1, L * 0.56), V3(x * 2.4, A * 0.5, L * 0.66), 5, 0.42, 0.16, cor, tom(cor, 0.16))
			end
		end
	end
	return V3(0, A * 0.46, -L * 0.26)
end

function T.baleia(c, d)
	local L, A, W = d.comp or 7, d.alt or 3.5, d.larg or 3.5
	c.Porte, c.Dorso, c.K, c.Centro = L, V3(0, A * 0.5, 0), 1.15, V3(0, 0, 0)
	local manchas = d.pintas and F.Manchas(d.pintas, { { 70, 42, 0.26 }, { 95, 22, 0.2 }, { 120, 45, 0.28 }, { 150, 20, 0.22 }, { -70, 42, 0.26 }, { -95, 22, 0.2 }, { -120, 45, 0.28 }, { -150, 20, 0.22 }, { 0, 66, 0.22 }, { 180, 62, 0.26 } })
	local c2, sulco = F.Hex(d.c2), tom(d.c2, -0.2)
	c:massa(CF(0, 0, -L * 0.05), V3(W, A, L * 0.88), { Tex = "mosaico", C2 = d.c2, Ventre = -0.24, Passo = 0.62, Nome = "Corpo", Padrao = function(x, y, z)
		if y < -0.34 and z < 0.25 then -- sulcos da barriga
			return if math.floor(x * 5 + 0.5) % 2 == 0 then sulco else c2
		end
		return manchas and manchas(x, y, z)
	end })
	c:vol(0, -A * 0.2, -L * 0.33, W * 0.82, A * 0.3, L * 0.32, d.c2) -- queixo
	c:junta("Cauda", CF(0, 0, L * 0.3), function(q)
		q:massa(CF(0, 0.05, L * 0.09), V3(W * 0.56, A * 0.52, L * 0.42), { Tex = "mosaico", C2 = d.c2, Ventre = -0.4, Passo = 0.56 })
		q:cadeia(V3(0, 0.1, L * 0.2), V3(0, 0.2, L * 0.26), V3(0, 0.4, L * 0.3), V3(0, 0.62, L * 0.34), 3, A * 0.32, A * 0.2, d.c1, tom(d.c1, 0.08))
		for _, l in { 1, -1 } do
			q:leque(CF(0, 0.6, L * 0.27) * ANG(0, 0, rad(-90 * l)) * ANG(0, 0, 0), L * 0.4, 22, 82, 4, d.c3 or d.c1, tom(d.c3 or d.c1, 0.14), { Esp = 0.34, Forma = function(t)
				return 0.6 + 0.4 * sin(t * pi * 0.75 + 0.3)
			end })
		end
	end)
	c:nadadeiras("Nad", W * 0.44, -A * 0.24, -L * 0.1, L * 0.34, d.c3 or d.c1, tom(d.c3 or d.c1, 0.14), { N = 4, De = 14, Ate = 70, Cai = 30, Esp = 0.34 })
	local ox, oy, oz, r = W * 0.44, A * 0.02, -L * 0.29, d.olho or 0.44
	olho(c, ox, oy, oz, r)
	c:olhos(ox, oy, oz, r, d.olhar, d.iris, 38)
	c:bochechas(W * 0.45, -A * 0.12, -L * 0.27, 0.34)
	-- boca: linha comprida dos dois lados
	if c.Q >= 1 then
		c:bloco(0, -A * 0.075, -L * 0.485, W * 0.56, 0.14, 0.2, BOCA, 0, 0, 0, FIXO)
		c:par("bloco", W * 0.36, -A * 0.07, -L * 0.42, W * 0.3, 0.14, 0.2, BOCA, 0, -48, 0, FIXO)
	end
	if d.chifreNarval then
		c:cadeia(V3(0, A * 0.14, -L * 0.44), V3(0, A * 0.24, -L * 0.6), V3(0, A * 0.42, -L * 0.78), V3(0, A * 0.72, -L * 1.02), 11, 0.6, 0.14, "#FFF6D8", d.c3 or "#FFD98A", { Anel = true, Losango = true })
	end
	if d.esguicho then
		for i = 0, 5 do
			local a = i / 6 * 2 * pi
			c:cadeia(V3(0, A * 0.46, -L * 0.16), V3(0, A * 0.9, -L * 0.16), V3(sin(a) * 0.7, A * 1.1, -L * 0.16 + cos(a) * 0.7), V3(sin(a) * 1.2, A * 0.75, -L * 0.16 + cos(a) * 1.2), 4, 0.4, 0.16, "#CFF3FF", "#FFFFFF", { Transp = 0.2 })
		end
	end
	return V3(0, A * 0.48, -L * 0.24)
end

function T.golfinho(c, d)
	local L, A, W = d.comp or 5.6, d.alt or 2.1, d.larg or 1.9
	c.Porte, c.Dorso, c.K, c.Centro = L, V3(0, A * 0.48, 0), 0.8, V3(0, 0, 0)
	c:massa(CF(), V3(W, A, L * 0.96), { Tex = "mosaico", C2 = d.c2, Ventre = -0.1, Passo = 0.46, Nome = "Corpo" })
	c:vol(0, -A * 0.06, -L * 0.52, W * 0.44, A * 0.2, L * 0.24, d.c1)
	c:vol(0, -A * 0.2, -L * 0.5, W * 0.38, A * 0.14, L * 0.22, d.c2, 5)
	c:bloco(0, -A * 0.135, -L * 0.52, W * 0.4, 0.08, L * 0.22, BOCA, 0, 0, 0, FIXO)
	c:peca("cunha", V3(0.28, A * 0.6, L * 0.2), CF(0, A * 0.72, L * 0.04), d.c1)
	c:peca("cunha", V3(0.2, A * 0.36, L * 0.13), CF(0, A * 0.64, L * 0.1), d.c3)
	c:junta("Cauda", CF(0, 0, L * 0.4), function(q)
		q:vol(0, 0, L * 0.05, W * 0.42, A * 0.4, L * 0.22, d.c1)
		for _, l in { 1, -1 } do
			q:leque(CF(0, 0.05, L * 0.1) * ANG(0, 0, rad(-90 * l)), L * 0.3, 22, 74, 3, d.c1, d.c3, { Esp = 0.24, Forma = function(t)
				return 0.6 + 0.4 * t
			end })
		end
	end)
	c:nadadeiras("Nad", W * 0.42, -A * 0.22, -L * 0.14, L * 0.26, d.c1, d.c3, { N = 3, De = 14, Ate = 62, Cai = 32 })
	local ox, oy, oz, r = W * 0.42, A * 0.08, -L * 0.34, d.olho or 0.36
	olho(c, ox, oy, oz, r)
	c:olhos(ox, oy, oz, r, d.olhar, d.iris, 34)
	c:bochechas(W * 0.44, -A * 0.12, -L * 0.31, 0.24)
	if d.prancha then -- prancha de surfe
		local y = -A * 0.5 - 0.42
		c.Fundo = y - 0.2
		c:bloco(0, y, 0.1, 2.3, 0.26, 5, "#FF6B57", 0, 0, 0, FIXO)
		c:bloco(0, y + 0.02, 0.1, 0.5, 0.28, 6.4, "#FFF3D6", 0, 0, 0, FIXO)
		for _, l in { 1, -1 } do
			c:peca("cunha", V3(0.26, 1.15, 1.1), CF(0.575 * l, y, -2.95) * ANG(0, 0, rad(-90 * l)), "#FF6B57", FIXO)
			c:peca("cunha", V3(0.26, 1.15, 0.8), CF(0.575 * l, y, 3) * ANG(0, 0, rad(-90 * l)) * ANG(0, pi, 0), "#FF6B57", FIXO)
			c:bloco(0.62 * l, y + 0.02, 0.1, 0.14, 0.28, 4.8, "#38B8C9", 0, 0, 0, FIXO)
		end
		c:peca("cunha", V3(0.14, 0.6, 0.7), CF(0, y - 0.4, 2.6) * ANG(0, 0, pi), "#38B8C9", FIXO)
	end
	return V3(0, A * 0.46, -L * 0.25)
end

function T.raia(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 6, V3(0, 0.62, 0.3), 0.95, V3(0, 0, 0)
	c:massa(CF(), V3(2.8, 1.5, 3.8), { Tex = "mosaico", C2 = d.c2, Ventre = -0.25, Passo = 0.5, Nome = "Corpo", Padrao = F.Manchas(d.c3, { { 180, 50, 0.3 }, { 150, 70, 0.22 }, { -150, 70, 0.22 } }) })
	for _, l in { 1, -1 } do
		c:junta(if l == 1 then "AsaD" else "AsaE", CF(0.9 * l, 0, 0.1), function(q)
			local plano = CF(0, 0, 0) * ANG(0, 0, rad(-82 * l))
			local forma = function(t)
				return 0.5 + 0.5 * sin(math.clamp(t * 1.18, 0, 1) * pi) ^ 0.7
			end
			q:leque(plano * CF(0, 0, 0.4), 3.7, 26, 152, 8, d.c1, tom(d.c1, 0.1), { Esp = 0.42, Forma = forma })
			if q.Q >= 2 then
				q:leque(plano * CF(0.24 * l, 0.1, 0.4), 2.7, 34, 140, 6, tom(d.c1, 0.16), tom(d.c1, 0.04), { Esp = 0.2, Forma = forma })
				q:leque(plano * CF(-0.24 * l, 0.1, 0.4), 3.3, 30, 146, 5, d.c2, tom(d.c2, -0.06), { Esp = 0.16, Forma = forma })
				-- olhos das asas, como nas borboletas
				for _, p in { { 1.7, -0.35, 1.05 }, { 2.45, 0.3, 0.7 }, { 1.05, 0.95, 0.62 } } do
					local cf = CF(p[1] * l, 0.44 + p[1] * 0.1, p[2]) * ANG(0, pi / 4, 0) * ANG(0, 0, rad(8 * l))
					q:peca("bloco", V3(p[3], 0.12, p[3]), cf, d.c3)
					q:peca("bloco", V3(p[3] * 0.6, 0.18, p[3] * 0.6), cf, tom(d.c1, -0.35))
					q:peca("bloco", V3(p[3] * 0.28, 0.24, p[3] * 0.28), cf, "#FFFFFF")
				end
			end
		end)
	end
	c:junta("Cauda", CF(0, 0, 1.6), function(q)
		q:cadeia(V3(0, 0, 0), V3(0, 0, 1.4), V3(0, 0.5, 2.6), V3(0, 0.2, 4.2), 10, 0.5, 0.14, d.c1, tom(d.c1, 0.14))
		q:leque(CF(0, 0.2, 3.9), 0.9, 10, 70, 2, d.c3, nil, { Esp = 0.16 })
		q:leque(CF(0, 0.2, 3.9), 0.7, -10, -60, 2, d.c3, nil, { Esp = 0.16 })
	end)
	-- chifrinhos de jamanta
	c:parVol(0.72, 0, -2, 0.42, 0.34, 1.1, d.c1, 0, 10, 0)
	olho(c, 0.82, 0.42, -1.35, 0.42)
	c:olhos(0.82, 0.42, -1.35, 0.42, d.olhar, d.iris, 20)
	c:sorriso(-0.02, -1.84, 0.9)
	c:bochechas(1.2, 0, -1.4, 0.28)
	return V3(0, 0.7, -0.7)
end

---------------------------------------------------------------------- cascos

local CASCO = {}
function CASCO.placas(c, d)
	c:massa(CF(0, 0.22, 0.1), V3(4, 3, 4.6), { Tex = "placas", C1 = d.placa or d.c1, Passo = 1.02, Nucleo = tom(d.c1, -0.4), Nome = "Casco", Corta = function(_, y)
		return y < -0.12
	end })
end
function CASCO.melancia(c, d)
	c:massa(CF(0, 0.22, 0.1), V3(4, 3, 4.6), { Tex = "mosaico", C1 = d.c1, Passo = 0.46, Nome = "Casco", Nucleo = "#2E7A36", Padrao = function(x, y, z)
		return if math.floor((x + 1) * 4 + sin(z * 7 + y * 3) * 0.28) % 2 == 0 then "#1F6B2E" else nil
	end, Corta = function(_, y)
		return y < -0.12
	end })
	-- talo e folha
	c:cadeia(V3(0, 1.6, 0.1), V3(0, 2.1, 0), V3(0.2, 2.3, 0.3), V3(0.5, 2.2, 0.5), 4, 0.36, 0.18, "#7A5A2E", "#8F6C3A", FIXO)
	c:leque(CF(0, 1.72, 0.1) * ANG(0, 0, rad(70)), 1, 20, 80, 2, "#3DA04A", nil, { Esp = 0.14 })
	-- fatia vermelha aparecendo na borda
	for i = 0, 5 do
		local a = i / 6 * 2 * pi + 0.3
		c:bloco(sin(a) * 1.95, -0.42, 0.1 + cos(a) * 2.25, 0.18, 0.26, 0.12, "#2A1216", 0, math.deg(a), 0, FIXO)
	end
end
function CASCO.vulcao(c, d)
	c:massa(CF(0, 0.22, 0.1), V3(4.1, 2.6, 4.7), { Tex = "placas", C1 = d.c1, Passo = 0.86, Nucleo = "#FF6A1F", Nome = "Casco", Corta = function(_, y)
		return y < -0.12
	end })
	for i, a in { { 2.9, 1.4 }, { 2.3, 2 }, { 1.7, 2.6 } } do -- cone em degraus
		local n = if c.Q >= 3 then 9 elseif c.Q == 2 then 6 else 3
		for k = 1, n do
			local g = (k + i * 0.5) / n * 2 * pi
			c:peca("bloco", V3(a[1] * 3 / n, 0.86, a[1] * 0.42), CF(0, a[2], 0.2) * ANG(0, g, 0) * CF(0, 0, -a[1] * 0.3) * ANG(rad(16), 0, 0), tom(d.c1, ((k + i) % 3 - 1) * 0.08))
		end
	end
	c:disco(CF(0, 2.98, 0.2), 1.05, 0.2, "#FFD23F", { Mat = NEON })
	for i = 1, 5 do -- lava escorrendo
		local a = i / 5 * 2 * pi
		c:cadeia(V3(sin(a) * 0.45, 3, 0.2 + cos(a) * 0.45), V3(sin(a) * 0.9, 2.8, 0.2 + cos(a) * 0.9), V3(sin(a) * 1.1, 2.1, 0.2 + cos(a) * 1.1), V3(sin(a) * 1.65, 1.35, 0.2 + cos(a) * 1.65), 4, 0.42, 0.24, "#FF6A1F", "#FFB02E", { Mat = NEON })
	end
	c.Dorso = V3(0, 3, 0.2)
end
function CASCO.mundo(c, d)
	-- um planeta-fazenda nas costas: mar na borda, colinas, celeiro, moinho e pomar
	c:massa(CF(0, 0.3, 0.1), V3(4.2, 3.1, 4.8), { Tex = "mosaico", C1 = "#6CC24A", Passo = 0.5, Nucleo = "#3E8A34", Nome = "Casco", Padrao = function(x, y, z)
		if y < 0.2 then
			return if (math.floor(x * 5) + math.floor(z * 5)) % 2 == 0 then "#3FA7F0" else "#5CC0FF"
		elseif y < 0.36 then
			return "#F2DFA0"
		end
		return if (math.floor(x * 5) + math.floor(z * 5)) % 2 == 0 then "#6CC24A" else "#83D45E"
	end, Corta = function(_, y)
		return y < -0.12
	end })
	local function casa(x, y, z, k, cor)
		c:bloco(x, y, z, 1 * k, 0.8 * k, 0.9 * k, cor, 0, 0, 0, FIXO)
		c:peca("cunha", V3(1.12 * k, 0.5 * k, 0.52 * k), CF(x, y + 0.65 * k, z - 0.26 * k), "#F7F2E8", FIXO)
		c:peca("cunha", V3(1.12 * k, 0.5 * k, 0.52 * k), CF(x, y + 0.65 * k, z + 0.26 * k) * ANG(0, pi, 0), "#F7F2E8", FIXO)
		c:bloco(x, y - 0.1 * k, z - 0.46 * k, 0.34 * k, 0.56 * k, 0.06, "#FFFFFF", 0, 0, 0, FIXO)
	end
	local function arvore(x, y, z, k, cor)
		c:bloco(x, y + 0.3 * k, z, 0.24 * k, 0.8 * k, 0.24 * k, "#8A5A33", 0, 0, 0, FIXO)
		c:vol(x, y + 1 * k, z, 1 * k, 0.9 * k, 1 * k, cor, 0, 0, 0, FIXO)
	end
	casa(-0.72, 2.02, -0.25, 1, "#D8463C")
	arvore(0.75, 1.75, -0.85, 1, "#4FAE3D")
	arvore(0.35, 1.8, 1.1, 0.9, "#FF9DC4")
	arvore(-1, 1.5, 1.1, 0.8, "#3D9A3A")
	-- moinho
	c:bloco(0.72, 2.2, 0.35, 0.6, 1.3, 0.6, "#F7F2E8", 0, 0, 0, FIXO)
	c:vol(0.72, 3, 0.35, 0.8, 0.4, 0.8, "#D8463C", 0, 0, 0, FIXO)
	for i = 0, 1 do
		c:bloco(0.72, 2.85, -0.05, 0.2, 1.7, 0.08, "#8A5A33", 0, 0, 45 + i * 90, FIXO)
	end
	c:vol(-0.3, 3.4, 0.3, 1, 0.4, 0.7, "#FFFFFF", 0, 0, 0, FIXO) -- nuvem
	c:vol(1.3, 3.7, -0.5, 0.8, 0.34, 0.6, "#FFFFFF", 0, 0, 0, FIXO)
end

function T.tartaruga(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 5.4, V3(0, 1.65, 0.15), 0.8, V3(0, 0.2, 0)
	CASCO[d.casco or "placas"](c, d)
	-- borda e barriga
	local n = if c.Q >= 3 then 18 elseif c.Q == 2 then 12 else 6
	for i = 1, n do
		local a = (i - 0.5) / n * 2 * pi
		c:peca("bloco", V3(14 / n, 0.5, 0.62), CF(sin(a) * 2, -0.18, 0.1 + cos(a) * 2.32) * ANG(0, a, 0) * ANG(rad(14), 0, 0), if i % 2 == 0 then d.c3 else tom(d.c3, -0.14))
	end
	c:vol(0, -0.5, 0.1, 3.5, 0.6, 4.1, d.c2)
	local pele = d.pele or d.c2
	c:junta("Cabeca", CF(0, 0.15, -2.15), function(q)
		q:cadeia(V3(0, 0, 0.3), V3(0, 0.05, -0.1), V3(0, 0.15, -0.3), V3(0, 0.25, -0.6), 3, 1.05, 0.95, pele, tom(pele, -0.1))
		q:massa(CF(0, 0.4, -1.05), V3(1.75, 1.6, 1.75), { Tex = "mosaico", C1 = pele, C2 = tom(pele, 0.3), Ventre = -0.4, Passo = 0.4 })
		q:olhos(0.62, 0.55, -1.52, 0.38, d.olhar, d.iris, 24)
		q:sorriso(0.08, -1.92, 0.6)
		q:bochechas(0.78, 0.18, -1.5, 0.22)
		olho(q, 0.62, 0.55, -1.52, 0.38)
		q:vestir(d.ExtraCabeca, V3(0, 1.18, -1))
	end)
	c:nadadeiras("Nad", 1.6, -0.35, -1.25, 2.5, pele, tom(pele, 0.12), { N = 4, De = 22, Ate = 84, Cai = 16, Esp = 0.4, Forma = function(t)
		return 0.55 + 0.45 * t
	end })
	for _, l in { 1, -1 } do
		c:leque(CF(1.45 * l, -0.45, 1.35) * ANG(0, 0, rad(-104 * l)), 1.5, 10, 72, 3, pele, tom(pele, 0.12), { Esp = 0.36 })
	end
	c:peca("cunha", V3(0.5, 0.4, 0.9), CF(0, -0.35, 2.7) * ANG(0, pi, 0), pele)
	return V3(0, 1.6, 0.2)
end

function T.caranguejo(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.6, V3(0, 1, 0.1), 0.85, V3(0, 0, 0)
	c:massa(CF(0, 0.05, 0), V3(3.7, 2, 2.7), { Tex = "mosaico", C2 = d.c2, Ventre = -0.2, Passo = 0.46, Nome = "Corpo" })
	if c.Q >= 2 then -- calombos e espinhos da carapaça
		for i, p in { { 0.6, 0.98, 0.1 }, { 1.25, 0.72, 0.2 }, { 0.3, 0.92, 0.75 }, { 0.95, 0.8, 0.7 } } do
			c:par("bloco", p[1], p[2], p[3], 0.4, 0.2, 0.4, tom(d.c1, 0.22), 0, 45, 0)
		end
		for i = 0, 2 do
			c:par("cunha", 1.78 - i * 0.12, 0.25, -0.55 + i * 0.45, 0.3, 0.5, 0.36, tom(d.c1, -0.12), 0, 0, -70)
		end
	end
	-- olhos na ponta de hastes
	c:parCadeia(V3(0.55, 0.7, -0.8), V3(0.58, 1.1, -0.85), V3(0.6, 1.3, -0.88), V3(0.62, 1.5, -0.9), 3, 0.34, 0.28, d.c1, tom(d.c1, -0.14))
	c:olhos(0.62, 1.72, -0.95, 0.44, d.olhar, d.iris, 8)
	olho(c, 0.62, 1.72, -0.95, 0.44)
	c:sorriso(-0.05, -1.34, 1)
	c:bochechas(0.95, 0.05, -1.18, 0.28)
	for _, l in { 1, -1 } do
		c:junta(if l == 1 then "GarraD" else "GarraE", CF(1.5 * l, 0.05, -0.7), function(q)
			q:cadeia(V3(0, 0, 0), V3(0.7 * l, -0.1, -0.1), V3(1.15 * l, 0.1, -0.3), V3(1.05 * l, 0.45, -0.7), 4, 0.6, 0.55, d.c1, tom(d.c1, -0.12))
			q:massa(CF(1.05 * l, 0.62, -1.15), V3(1.25, 1.4, 1.45), { Tex = "mosaico", C1 = d.c3, C2 = tom(d.c3, 0.3), Ventre = -0.55, Passo = 0.42 })
			-- pinça: dedo de cima e de baixo, com serrilha
			q:peca("cunha", V3(0.5, 0.75, 1.35), CF(1.05 * l, 0.98, -2.15), d.c3)
			q:peca("cunha", V3(0.42, 0.5, 1.15), CF(1.05 * l, 0.3, -2.05) * ANG(0, 0, pi), tom(d.c3, -0.12))
			if q.Q >= 3 then
				for i = 0, 2 do
					q:peca("cunha", V3(0.26, 0.2, 0.24), CF(1.05 * l, 0.56, -1.85 - i * 0.28) * ANG(0, 0, pi), "#FFFFFF")
				end
			end
		end)
	end
	for i = 0, 2 do
		local z, pe = -0.25 + i * 0.62, -0.7 + i * 1.12
		local x = 2.75 - math.abs(i - 1) * 0.15
		c:parCadeia(V3(1.4, -0.2, z), V3(2.1, 0.35, z), V3(x, 0.25, pe * 0.9), V3(x, -1.15, pe), 5, 0.46, 0.24, d.c1, tom(d.c1, -0.14), { Ponta = tom(d.c1, -0.3) })
		if d.botas then
			c:parVol(x, -1.28, pe - 0.12, 0.56, 0.46, 0.84, "#7A4A28", 0, 0, 0, FIXO)
			c:par("bloco", x, -0.92, pe, 0.54, 0.5, 0.54, "#95602F", 0, 0, 0, FIXO)
			if c.Q >= 2 then
				c:par("bloco", x, -0.7, pe, 0.62, 0.14, 0.62, "#F2C24B", 0, 0, 0, FIXO)
			end
		end
	end
	if d.casa == "bau" then
		-- baú do tesouro aberto, transbordando
		c:bloco(0, 1.45, 0.75, 2.7, 1.2, 1.9, "#8A5630", 0, 0, 0, FIXO)
		if c.Q >= 2 then
			for i = 0, 2 do
				c:bloco(0, 1.08 + i * 0.38, 0.75, 2.74, 0.1, 1.94, "#6E4224", 0, 0, 0, FIXO)
			end
		end
		c:par("bloco", 1.02, 1.46, 0.75, 0.26, 1.28, 2, "#F2C24B", 0, 0, 0, FIXO)
		c:disco(CF(0, 2.75, 1.5) * ANG(rad(-20), 0, 0) * ANG(0, 0, pi / 2), 1.7, 2.7, "#9C6538", FIXO)
		c:bloco(0, 2.72, 1.38, 2.78, 0.24, 1.8, "#F2C24B", 62, 0, 0, FIXO)
		c:massa(CF(0, 2.05, 0.65), V3(2.3, 0.9, 1.6), { Tex = "escama", C1 = "#FFCB3D", Passo = 0.42, Var = 1.6, Nucleo = "#D99A1E", Corta = function(_, y)
			return y < 0
		end })
		c:vol(-0.5, 2.45, 0.35, 0.42, 0.42, 0.42, "#FF4D6D", 20, 30, 0, FIXO)
		c:vol(0.55, 2.4, 0.6, 0.38, 0.38, 0.38, "#4DD8FF", 0, 40, 20, FIXO)
		c:bloco(0, 1.72, -0.24, 0.6, 0.62, 0.2, "#F2C24B", 0, 0, 0, FIXO)
		c:bloco(0, 1.68, -0.35, 0.16, 0.28, 0.06, "#3A2416", 0, 0, 0, FIXO)
		c.Dorso = V3(0, 3.6, 1)
	end
	return V3(0, 1.12, 0.42)
end

function T.aranha(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 5, V3(0, 1.2, 1.4), 0.85, V3(0, 0, 0.4)
	c:massa(CF(0, 0.35, 1.45), V3(2.9, 2.7, 3.2), { Tex = "pelo", C2 = tom(d.c1, -0.2), Ventre = -0.5, Passo = 0.46, Nome = "Corpo", Padrao = F.Manchas(d.c3, { { 180, 78, 0.34 }, { 180, 34, 0.32 }, { 125, 45, 0.24 }, { -125, 45, 0.24 }, { 60, 55, 0.22 }, { -60, 55, 0.22 } }) })
	c:massa(CF(0, 0.05, -0.75), V3(2.2, 1.85, 2.1), { Tex = "mosaico", C2 = d.c2, Ventre = -0.5, Passo = 0.42 })
	c:gola(CF(0, 0.05, -0.2), 0.95, 0.8, 12, 0.7, 0.42, 46, d.c2, d.c1)
	c:olhos(0.44, 0.16, -1.66, 0.42, d.olhar, d.iris, 14)
	c:par("bola", 0.9, 0.5, -1.4, 0.36, 0.36, 0.36, d.iris or "#FF4D8D", 0, 0, 0, { Mat = NEON, Fixo = true })
	if c.Q >= 2 then
		c:par("bola", 0.34, 0.78, -1.4, 0.26, 0.26, 0.26, d.iris or "#FF4D8D", 0, 0, 0, { Mat = NEON, Fixo = true })
		c:par("bola", 0.72, 0.88, -1.05, 0.22, 0.22, 0.22, d.iris or "#FF4D8D", 0, 0, 0, { Mat = NEON, Fixo = true })
	end
	olho(c, 0.44, 0.16, -1.66, 0.42)
	c:parCadeia(V3(0.32, -0.45, -1.55), V3(0.42, -0.7, -1.9), V3(0.4, -1, -1.9), V3(0.22, -1.25, -1.7), 4, 0.38, 0.14, d.c1, "#FFFFFF", { Ponta = "#FFFFFF" })
	for i, q in { { -1.15, -1.5, -2.8 }, { -0.75, -0.6, -1 }, { -0.3, 0.55, 0.9 }, { 0.1, 1.6, 2.9 } } do
		local alt = 1.75 - i * 0.05
		c:parCadeia(V3(0.8, -0.05, q[1]), V3(1.2, 0.8, q[1] * 0.6 + q[2] * 0.4), V3(1.6, 1.4, q[2] * 0.9), V3(2.1, alt, q[2]), 4, 0.46, 0.4, d.c1, d.c3)
		c:parCadeia(V3(2.1, alt, q[2]), V3(2.7, alt - 0.2, q[3] * 0.6), V3(3, 0.3, q[3] * 0.9), V3(3.2, -1.2, q[3]), 5, 0.42, 0.18, d.c1, tom(d.c1, 0.18), { Ponta = d.c3 })
	end
	c.Fundo = -1.3
	return V3(0, 1, -0.75)
end

---------------------------------------------------------------------- tentáculos

function T.polvo(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.8, V3(0, 1.8, 0.7), 1.05, V3(0, 0.4, 0)
	local desenho = d.pintas and F.Manchas(d.pintas, { { 60, 45, 0.34 }, { 120, 40, 0.38 }, { 180, 60, 0.3 }, { -60, 50, 0.3 }, { -120, 35, 0.36 }, { 95, 10, 0.24 }, { -95, 12, 0.26 }, { 0, 74, 0.26 } })
	c:massa(CF(0, 1.05, 0.15), V3(3.3, 3.4, 3.3), { Tex = "mosaico", C1 = d.c1, C2 = tom(d.c1, -0.12), Ventre = -0.55, Passo = 0.5, Padrao = desenho, Nome = "Corpo" })
	c:massa(CF(0, -0.35, 0.05), V3(2.8, 1.5, 2.8), { Tex = "mosaico", C1 = tom(d.c1, -0.08), Passo = 0.5 })
	olho(c, 0.76, 0.6, -1.42, 0.52)
	c:olhos(0.76, 0.6, -1.42, 0.52, d.olhar, d.iris, 20)
	c:sorriso(-0.25, -1.42, 0.8)
	c:bochechas(1.16, 0, -1.22, 0.32)
	local n = d.tentaculos or 8
	local claro = tom(d.c1, 0.12)
	for i = 1, n do
		local a = (i - 0.5) / n * 2 * pi
		c:junta("Tent" .. i, CF(sin(a) * 0.95, -0.7, cos(a) * 0.95) * ANG(0, a, 0), function(q)
			local sobe = if i % 2 == 0 then 0.5 else -0.1
			q:cadeia(V3(0, 0, 0), V3(0, -0.5, 1.1), V3(0, -1.2, 2), V3(0, -0.5 + sobe, 2.9), 7, 1, 0.42, d.c1, claro, { Ventre = d.c2 })
			q:cadeia(V3(0, -0.5 + sobe, 2.9), V3(0, -0.1 + sobe, 3.2), V3(0, 0.35 + sobe, 3), V3(0, 0.3 + sobe, 2.6), 3, 0.4, 0.2, d.c3 or claro, claro)
			if q.Q >= 3 then -- ventosas
				for k = 0, 2 do
					q:disco(CF(0, -0.78 - k * 0.12, 0.85 + k * 0.5) * ANG(rad(-24 + k * 10), 0, 0), 0.42 - k * 0.06, 0.18, tom(d.c2, 0.3))
				end
			end
		end)
	end
	return V3(0, 2.7, 0.1)
end

function T.lula(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 5, V3(0, 1.8, 0.9), 0.9, V3(0, 0.8, 0)
	c:massa(CF(0, 1.9, 0.15) * ANG(-pi / 2, 0, 0), V3(2.5, 2.4, 4.4), { Tex = "mosaico", C1 = d.c1, Passo = 0.48, Nome = "Corpo", Padrao = function(x, y, z)
		-- barriga clara na frente, faixas atrás
		if y < -0.45 then
			return d.c2
		end
		return if math.floor((z + 1) * 4) % 2 == 0 then tom(d.c1, 0.1) else nil
	end })
	c:massa(CF(0, 0, 0), V3(2.4, 1.9, 2.3), { Tex = "mosaico", C1 = tom(d.c1, 0.05), Passo = 0.46 })
	for _, l in { 1, -1 } do
		c:junta(if l == 1 then "AsaD" else "AsaE", CF(0.6 * l, 2.5, 0.3), function(q)
			q:leque(CF(0, 0, 0) * ANG(0, rad(90 * l), 0), 2, -28, 74, 5, d.c3, tom(d.c3, 0.16), { Esp = 0.22, Forma = function(t)
				return 0.7 + 0.3 * sin(t * pi)
			end })
		end)
	end
	olho(c, 0.7, 0.15, -1, 0.54)
	c:olhos(0.7, 0.15, -1, 0.54, d.olhar, d.iris, 22)
	c:sorriso(-0.55, -1.05, 0.6)
	for i = 1, 8 do
		local a = (i - 0.5) / 8 * 2 * pi
		c:junta("Tent" .. i, CF(sin(a) * 0.7, -0.75, cos(a) * 0.7) * ANG(0, a, 0), function(q)
			q:cadeia(V3(0, 0, 0), V3(0, -0.9, 0.1), V3(0, -1.7, 0.4), V3(0, -1.9, 1.3), 6, 0.52, 0.24, d.c1, d.c3, { Ventre = d.c2 })
		end)
	end
	if d.capa then
		local n = if c.Q >= 2 then 10 else 5
		for i = 1, n do
			local a = i / n * 2 * pi
			if cos(a) < -0.7 then
				continue
			end
			c:triangulo(CF(sin(a) * 0.95, -0.55, cos(a) * 0.95) * ANG(0, a, 0) * ANG(rad(-28), 0, 0) * ANG(0, 0, pi), 9.4 / n, 1.9, 0.18, d.capa)
		end
	end
	return V3(0, 3.95, 0.1)
end

function T.medusa(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.6, V3(0, 1.9, 0), 1, V3(0, 0.3, 0)
	c:massa(CF(0, 0.7, 0), V3(4, 3.1, 4), { Tex = "mosaico", C1 = d.c1, Passo = 0.56, Nucleo = d.c2, Transp = 0.12, Nome = "Corpo", Corta = function(_, y)
		return y < -0.32
	end, Padrao = function(x, _, z) -- gomos
		return if math.floor(math.atan2(x, z) / pi * 5 + 0.5) % 2 == 0 then tom(d.c1, 0.3) else nil
	end })
	c:peca("bola", V3(1.5, 1.5, 1.5), CF(0, 0.6, 0.2), d.c3, { Mat = NEON })
	local n = if c.Q >= 3 then 16 elseif c.Q == 2 then 10 else 6
	for i = 1, n do -- babado
		local a = i / n * 2 * pi
		c:triangulo(CF(sin(a) * 1.82, 0.12, cos(a) * 1.82) * ANG(0, a, 0) * ANG(rad(-14), 0, 0) * ANG(0, 0, pi), 12.4 / n, 0.85, 0.3, if i % 2 == 0 then d.c3 else d.c1)
	end
	olho(c, 0.7, 0.6, -1.78, 0.42)
	c:olhos(0.7, 0.6, -1.78, 0.42, d.olhar, d.iris, 18)
	c:sorriso(0.02, -1.98, 0.6)
	c:bochechas(1.1, 0.18, -1.7, 0.26)
	for i = 1, 8 do
		local a = i / 8 * 2 * pi
		local fora = i % 2 == 0
		local r = if fora then 1.25 else 0.55
		c:junta("Tent" .. i, CF(sin(a) * r, -0.35, cos(a) * r) * ANG(0, a, 0), function(q)
			if fora then
				q:cadeia(V3(0, 0, 0), V3(0, -0.9, 0.35), V3(0, -1.6, -0.3), V3(0, -2.6, 0.2), 8, 0.3, 0.12, d.c3, tom(d.c3, 0.3))
			else -- braços de renda no meio
				q:cadeia(V3(0, 0, 0), V3(0, -0.8, -0.3), V3(0, -1.5, 0.35), V3(0, -2.2, 0), 7, 0.62, 0.22, d.c2, d.c1, { Anel = true })
			end
		end)
	end
	return V3(0, 2.25, 0)
end

function T.cavalomarinho(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.8, V3(0, 0.8, 0.75), 0.75, V3(0, 0.3, 0)
	c:massa(CF(0, 0, 0) * ANG(pi / 2, 0, 0), V3(1.85, 1.85, 2.6), { Tex = "placas", C1 = d.c1, Passo = 0.56, Nucleo = d.c3, Nome = "Corpo", Padrao = function(_, y)
		return if y < -0.45 then d.c2 else nil
	end })
	c:cadeia(V3(0, 0.9, 0.05), V3(0, 1.4, 0.35), V3(0, 1.8, 0.35), V3(0, 2.2, 0.1), 4, 1.25, 0.95, d.c1, d.c3)
	c:junta("Cabeca", CF(0, 2.1, 0.05), function(q)
		q:massa(CF(0, 0.3, -0.1), V3(1.6, 1.45, 1.75), { Tex = "mosaico", C2 = d.c2, Ventre = -0.45, Passo = 0.4 })
		q:cadeia(V3(0, 0.1, -0.8), V3(0, 0.05, -1.2), V3(0, -0.02, -1.6), V3(0, -0.05, -1.95), 4, 0.58, 0.52, d.c1, tom(d.c1, -0.1))
		q:vol(0, -0.05, -2, 0.76, 0.76, 0.36, d.c3)
		q:bloco(0, -0.05, -2.2, 0.32, 0.32, 0.08, BOCA, 0, 0, 0, FIXO)
		q:olhos(0.62, 0.42, -0.72, 0.38, d.olhar, d.iris, 36)
		q:bochechas(0.72, 0.02, -0.72, 0.2)
		for i = 0, 3 do -- crina de espinhos
			q:triangulo(CF(0, 0.94 - i * 0.26, -0.15 + i * 0.32) * ANG(rad(10 + i * 26), 0, 0) * ANG(0, pi / 2, 0), 0.5, 0.85, 0.22, d.c3)
		end
		q:vestir(d.ExtraCabeca, V3(0, 0.98, -0.2))
	end)
	c:junta("Cauda", CF(0, -1, 0.15), function(q)
		q:cadeia(V3(0, 0.1, 0), V3(0, -0.9, 0.1), V3(0, -1.6, -0.5), V3(0, -1.6, -1.1), 6, 1.2, 0.68, d.c1, d.c3)
		q:cadeia(V3(0, -1.6, -1.1), V3(0, -1.6, -1.75), V3(0, -0.85, -1.75), V3(0, -0.95, -1.2), 5, 0.62, 0.28, d.c3, d.c1)
	end)
	c:junta("Dorsal", CF(0, 0.1, 0.8), function(q)
		q:leque(CF(0, 0, 0), 1.25, -52, 52, 6, d.c3, tom(d.c3, 0.25), { Esp = 0.16 })
	end)
	return V3(0, 3.1, 0)
end

function T.estrela(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.4, V3(0, 0.6, 0.5), 0.75, V3(0, 0, 0)
	c:massa(CF(), V3(2.4, 2.4, 1.5), { Tex = "mosaico", C1 = d.c1, Passo = 0.42, Nome = "Corpo" })
	for i = 0, 4 do
		local a = rad(90 + i * 72)
		c:junta("Braco" .. i, CF(cos(a) * 0.6, sin(a) * 0.6, 0) * ANG(0, 0, a - pi / 2), function(q)
			q:cadeia(V3(0, 0, 0), V3(0, 0.7, 0), V3(0, 1.3, 0), V3(0, 2.05, -0.12), 5, 1.4, 0.5, d.c1, tom(d.c1, 0.1), { Cima = V3(0, 0, 1) })
			q:tufo(V3(0, 1.95, -0.1), V3(0, 1, -0.1), 0.6, 0.5, tom(d.c1, 0.2), false, 0.5)
			-- placas claras e bolinhas em relevo
			for k = 0, 3 do
				local s = 0.62 - k * 0.12
				q:bloco(0, 0.45 + k * 0.44, -0.66 + k * 0.12, s, s, 0.24, d.c2, 0, 0, 45)
				if q.Q >= 2 then
					q:bloco(0, 0.45 + k * 0.44, -0.8 + k * 0.12, s * 0.42, s * 0.42, 0.16, d.c3, 0, 0, 45)
				end
			end
			if q.Q >= 3 then
				for k = 0, 2 do
					q:par("cunha", 0.62 - k * 0.12, 0.35 + k * 0.5, 0, 0.26, 0.4, 0.3, d.c2, 0, 90, 0)
				end
			end
		end)
	end
	c:vol(0, -0.05, -0.55, 1.75, 1.35, 0.55, tom(d.c1, 0.08))
	olho(c, 0.46, 0.14, -0.85, 0.36)
	c:olhos(0.46, 0.14, -0.85, 0.36, d.olhar, d.iris, 8)
	c:sorriso(-0.42, -0.86, 0.7)
	c:bochechas(0.78, -0.24, -0.8, 0.2)
	return V3(0, 2.4, 0)
end

---------------------------------------------------------------------- serpentes e dragões

local function catmull(a, b, c, d, t)
	return (b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t * t + (b * 3 - a - c * 3 + d) * t * t * t) * 0.5
end

function T.serpente(c, d)
	local g = d.grosso or 1
	c.Porte, c.Dorso, c.K, c.Centro = 6.4, V3(0, 0.9, 0.6), 0.85 * g, V3(0, 0.4, 0.4)
	-- corpo enrolado no chão
	local pts = {
		V3(0, 0, -1), V3(0, -0.3, -0.35), V3(0.85, -0.5, 0.65), V3(0.65, -0.55, 1.95), V3(-0.4, -0.6, 2.75),
		V3(-1.55, -0.65, 2.35), V3(-1.85, -0.72, 1.2), V3(-2.75, -0.72, 0.75), V3(-3.4, -0.45, 1.6), V3(-3.6, 0.2, 2.5),
	}
	local por = if c.Q >= 3 then 3 elseif c.Q == 2 then 2 else 1
	local total = (#pts - 3) * por
	local ant
	local claro, escuro = tom(d.c1, 0.1), tom(d.c1, -0.1)
	for i = 0, total do
		local k = math.min(i // por, #pts - 4)
		local t = i / por - k
		local p = catmull(pts[k + 1], pts[k + 2], pts[k + 3], pts[k + 4], t)
		if ant then
			local f = i / total
			local r = (1.75 - f * 1.05) * g
			local comp = (p - ant).Magnitude * 1.3
			local cf = CFrame.lookAt((p + ant) / 2 + V3(0, (r - 1.7 * g) * 0.45, 0), p + V3(0, (r - 1.7 * g) * 0.45, 0))
			local cor = if d.aneis and i % 2 == 0 then d.c3 else (if i % 2 == 0 then claro else escuro)
			c:peca("bloco", V3(r, r * 0.64, comp), cf, cor, { Sombra = true })
			c:peca("bloco", V3(r * 0.72, r * 0.96, comp * 0.94), cf, if d.aneis and i % 2 == 0 then tom(d.c3, 0.1) else d.c1)
			if c.Q >= 2 then
				c:peca("bloco", V3(r * 0.62, r * 0.3, comp * 0.8), cf * CF(0, -r * 0.4, 0), d.c2)
				if c.Q >= 3 then -- escamas dos lados
					for _, l in { 1, -1 } do
						c:peca("bloco", V3(0.14, r * 0.34, r * 0.34), cf * CF(r * 0.5 * l, r * 0.05, 0) * ANG(pi / 4, 0, 0), tom(cor, 0.16))
					end
				end
			end
			if d.crista ~= false then
				c:peca("cunha", V3(0.2, r * 0.6, comp * 1.05), cf * CF(0, r * 0.7, 0) * ANG(0, pi, 0), d.c3)
			end
		end
		ant = p
	end
	c:leque(CF(-3.35, -0.55, 1.5) * ANG(0, rad(-12), 0), 1.75 * g, 0, 78, 4, d.c3, tom(d.c3, 0.2), { Esp = 0.2 })

	local function cabeca(q)
		q:cadeia(V3(0, 0, 0.3), V3(0, 0.8, 0.9), V3(0, 1.5, 0.75), V3(0, 2.1, 0), if q.Q >= 3 then 6 else 5, 1.62 * g, 1.3 * g, d.c1, if d.aneis then d.c3 else claro, { Ventre = d.c2, Cima = V3(0, 0, -1) })
		q:massa(CF(0, 2.2, -0.4), V3(2.05 * g, 1.7 * g, 2.2 * g), { Tex = "escama", C2 = d.c2, Ventre = -0.45, Passo = 0.44 * g })
		q:vol(0, 2.02, -1.45 * g, 1.45 * g, 0.72 * g, 1.5 * g, d.c1)
		q:vol(0, 1.5, -1.25 * g, 1.3 * g, 0.42 * g, 1.45 * g, d.c2, 9)
		q:bloco(0, 1.72, -1.4 * g, 1.22 * g, 0.24 * g, 1.2 * g, BOCA, 4, 0, 0, FIXO)
		q:par("bloco", 0.34 * g, 2.3 * 1, -2.12 * g, 0.2 * g, 0.16 * g, 0.2, PRETO, 0, 0, 0, FIXO)
		q:dentes(1.7, -2.02 * g, 1.1 * g, if d.dentes then 5 else 2, (if d.dentes then 0.3 else 0.2) * g, -1)
		if d.dentes then
			q:dentes(1.72, -1.84 * g, 1 * g, 4, 0.24 * g, 1)
		else
			q:bochechas(0.95 * g, 1.85, -1 * g, 0.24)
		end
		q:olhos(0.78 * g, 2.5, -1.05 * g, 0.42 * g, d.olhar, d.iris, 28)
		if d.chifres then
			local h = 2.2 + 0.6 * g
			q:parCadeia(V3(0.5 * g, h - 0.1, -0.1), V3(0.8 * g, h + 0.7, 0.1), V3(1.05 * g, h + 0.9, 1.1), V3(0.9 * g, h + 1.7, 1.9), 7, 0.5 * g, 0.14, d.chifres, tom(d.chifres, -0.18), { Ponta = "#FFFFFF" })
		end
		if d.bigodes then
			q:parCadeia(V3(0.6 * g, 1.7, -1.9 * g), V3(1.5 * g, 1.9, -2.2 * g), V3(2.1 * g, 1.2, -1.7 * g), V3(2.7 * g, 1.6, -1.2 * g), 6, 0.2, 0.08, d.bigodes, tom(d.bigodes, 0.3))
		end
		if d.leque then
			for _, l in { 1, -1 } do
				q:leque(CF(0.85 * g * l, 2.2, 0) * ANG(0, rad(48 * l), 0), 1.75, -34, 66, 5, d.c3, tom(d.c3, 0.22), { Esp = 0.16, Raios = tom(d.c1, 0.1) })
			end
		elseif d.crista ~= false then
			for i = 0, 2 do
				q:triangulo(CF(0, 2.95 * 1 - i * 0.08, -0.6 + i * 0.5) * ANG(rad(16), 0, 0) * ANG(0, pi / 2, 0), 0.62, 0.8, 0.2, d.c3)
			end
		end
	end
	local n = d.cabecas or 1
	for i = 1, n do
		local l = i - (n + 1) / 2
		c:junta(if i == 1 then "Cabeca" else "Cabeca" .. i, CF(l * 1.55, -0.4 - math.abs(l) * 0.35, -0.5 - (1 - math.abs(l)) * 0.6) * ANG(0, rad(-l * 32), rad(-l * 20)), function(q)
			cabeca(q)
			if i == math.ceil(n / 2) then
				olho(q, 0.78 * g, 2.5, -1.05 * g, 0.42 * g)
				q:vestir(d.ExtraCabeca, V3(0, 3 + (g - 1) * 0.7, -0.35))
			end
		end)
	end
	return V3(0, 0.6, 0.6)
end

function T.dragao(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 7, V3(0, 1.35, 0.5), 1, V3(0, 0.6, 0)
	local barriga, claro = d.c2, tom(d.c1, 0.12)
	c:massa(CF(), V3(3, 2.9, 4.1), { Tex = "escama", C1 = d.c1, Passo = 0.5, Nome = "Corpo", Var = 1.3 })
	-- placas do peito, uma sobre a outra
	for i = 0, 5 do
		c:vol(0, -1.25 + i * 0.46, -1.25 - sin(i / 5 * pi * 0.6) * 0.62, 1.9 - math.abs(i - 2) * 0.16, 0.44, 0.9, if i % 2 == 0 then barriga else tom(barriga, -0.12), 18 - i * 4)
	end
	c:massa(CF(0, 1.55, -1.5) * ANG(rad(68), 0, 0), V3(1.6, 1.7, 2.9), { Tex = "escama", C1 = d.c1, Passo = 0.46 })
	for i = 0, 3 do
		c:vol(0, 1.05 + i * 0.46, -2.08 - i * 0.14, 1.15 - i * 0.06, 0.42, 0.5, if i % 2 == 0 then tom(barriga, -0.12) else barriga, 12)
	end
	c:junta("Cabeca", CF(0, 2.75, -2.05), function(q)
		q:massa(CF(0, 0.05, 0), V3(2.1, 1.8, 2.2), { Tex = "escama", C1 = d.c1, Passo = 0.42 })
		q:vol(0, 0, -1.35, 1.45, 0.72, 1.7, d.c1)
		q:vol(0, 0.32, -1.95, 1, 0.42, 0.6, claro)
		q:bloco(0, -0.36, -1.35, 1.2, 0.3, 1.45, BOCA, 4, 0, 0, FIXO)
		q:vol(0, -0.62, -1.2, 1.3, 0.4, 1.6, barriga, 10)
		q:par("bloco", 0.32, 0.42, -2.26, 0.2, 0.18, 0.12, PRETO, 0, 0, 0, FIXO)
		q:dentes(-0.36, -2.12, 1.15, 5, 0.28, -1)
		q:dentes(-0.42, -1.9, 1.05, 4, 0.26, 1)
		if q.Q >= 3 then
			for i = 0, 2 do
				q:par("cunha", 0.62, -0.38, -1.75 + i * 0.36, 0.18, 0.36, 0.2, "#FFFFFF", 180, 0, 0, FIXO)
			end
		end
		q:olhos(0.8, 0.42, -0.82, 0.44, d.olhar or "bravo", d.iris, 26)
		local ch = d.chifres or "#F6ECD2"
		q:parCadeia(V3(0.5, 0.7, 0.1), V3(0.9, 1.3, 0.2), V3(1.15, 1.5, 1.3), V3(1, 2.4, 2.2), 8, 0.58, 0.16, ch, tom(ch, -0.2), { Ponta = "#FFFFFF" })
		q:parCadeia(V3(0.95, 0, 0.3), V3(1.35, 0.05, 0.5), V3(1.6, 0.1, 0.9), V3(1.7, 0.4, 1.4), 4, 0.34, 0.12, ch, tom(ch, -0.2))
		for _, l in { 1, -1 } do
			q:leque(CF(0.9 * l, 0.05, 0.2) * ANG(0, rad(46 * l), 0), 1.35, -40, 46, 4, d.c3, tom(d.c3, 0.2), { Esp = 0.16 })
		end
		q:vestir(d.ExtraCabeca, V3(0, 0.95, 0))
	end)
	local n = if c.Q >= 2 then 8 else 4
	for i = 0, n - 1 do -- espinhos do pescoço à cauda
		local t = i / (n - 1)
		c:triangulo(CF(0, 2.75 - t * 1.5 + sin(t * pi) * -0.1, -1.2 + t * 3.1) * ANG(rad(20), 0, 0) * ANG(0, pi / 2, 0), 0.72, 1.05 - math.abs(t - 0.45) * 0.5, 0.26, d.c3)
	end
	c:junta("Cauda", CF(0, -0.15, 1.6), function(q)
		q:massa(CF(0, 0, 0.7), V3(1.9, 1.75, 2.4), { Tex = "escama", C1 = d.c1, Passo = 0.48 })
		q:cadeia(V3(0, 0, 1.4), V3(0, -0.1, 2.4), V3(0, 0, 3.2), V3(0, 0.9, 4.2), 7, 1.35, 0.5, d.c1, claro, { Ventre = barriga })
		for i = 0, 3 do
			q:triangulo(CF(0, 0.75 - i * 0.12 + (if i == 3 then 0.2 else 0), 1.3 + i * 0.62) * ANG(rad(14), 0, 0) * ANG(0, pi / 2, 0), 0.55, 0.7 - i * 0.08, 0.2, d.c3)
		end
		-- ponta em lança
		q:leque(CF(0, 0.8, 4) * ANG(rad(-30), 0, 0), 1.7, 0, 46, 2, d.c3, tom(d.c3, 0.2), { Esp = 0.3 })
		q:leque(CF(0, 0.8, 4) * ANG(rad(-30), 0, 0), 1.7, 0, -46, 2, d.c3, tom(d.c3, 0.2), { Esp = 0.3 })
	end)
	for nome, s in { PataDF = { 1, -1.05 }, PataEF = { -1, -1.05 }, PataDT = { 1.1, 1.05 }, PataET = { -1.1, 1.05 } } do
		c:junta(nome, CF(s[1], -0.75, s[2]), function(q)
			q:vol(0, -0.3, 0.05, 1.15, 1.35, 1.35, d.c1)
			q:vol(0, -0.95, -0.02, 0.95, 0.8, 1, claro)
			q:vol(0, -1.32, -0.25, 1.15, 0.42, 1.4, d.c1)
			for k = -1, 1 do
				q:peca("cunha", V3(0.26, 0.34, 0.5), CF(k * 0.36, -1.36, -1.08), CREME, FIXO)
			end
		end)
	end
	c.Fundo = -2.3
	return V3(0, 3.7, -2)
end

---------------------------------------------------------------------- focinhos, orelhas e chifres

local FOCINHO = {
	porco = function(q, d)
		q:disco(CF(0, -0.22, -1.1) * ANG(pi / 2, 0, 0), 1.1, 0.5, d.nariz or "#FF8FA8")
		q:par("bloco", 0.2, -0.2, -1.38, 0.18, 0.3, 0.1, "#8A2F4A", 0, 0, 0, FIXO)
	end,
	vaca = function(q, d)
		local n = d.nariz or "#FFB3BF"
		q:vol(0, -0.42, -1.02, 1.7, 1.02, 1, n)
		q:par("bloco", 0.4, -0.22, -1.54, 0.26, 0.24, 0.1, tom(n, -0.5), 0, 0, 14, FIXO)
		q:bloco(0, -0.66, -1.53, 0.8, 0.1, 0.1, tom(n, -0.55), 0, 0, 0, FIXO)
		if q.Q >= 2 and d.olhar ~= "bravo" then
			q:bloco(0.2, -0.8, -1.54, 0.3, 0.3, 0.1, "#FF6F91", 0, 0, 0, FIXO)
		end
	end,
	cavalo = function(q, d)
		q:vol(0, -0.3, -0.95, 1.22, 1.15, 1.5, d.c1)
		q:vol(0, -0.5, -1.65, 1.16, 0.86, 0.75, d.nariz or d.c2)
		q:par("bloco", 0.3, -0.36, -2.03, 0.18, 0.22, 0.08, PRETO, 0, 0, 0, FIXO)
		q:bloco(0, -0.74, -2.02, 0.6, 0.08, 0.08, BOCA, 0, 0, 0, FIXO)
		if q.Q >= 2 then -- estrela na testa
			q:bloco(0, 0.32, -1.02, 0.34, 0.12, 1.2, d.c2, 24)
		end
	end,
	cao = function(q, d)
		q:vol(0, -0.3, -1.15, 1.02, 0.76, 1.2, d.c2)
		q:vol(0, 0.06, -1.72, 0.46, 0.34, 0.3, PRETO, 0, 0, 0, FIXO)
		q:bloco(0, -0.5, -1.62, 0.6, 0.12, 0.3, BOCA, 0, 0, 0, FIXO)
		q:dentes(-0.56, -1.68, 0.8, 2, 0.22, -1)
	end,
	gato = function(q, d)
		q:parVol(0.27, -0.36, -1.06, 0.62, 0.5, 0.5, d.c2)
		q:vol(0, -0.12, -1.28, 0.3, 0.22, 0.2, "#FF7D96", 0, 0, 0, FIXO)
		q:bloco(0, -0.6, -1.2, 0.3, 0.12, 0.2, BOCA, 0, 0, 0, FIXO)
		if q.Q >= 2 then
			q:par("bloco", 1.05, -0.28, -1.05, 1.1, 0.06, 0.06, "#FFFFFF", 0, 18, 8)
			q:par("bloco", 1.05, -0.48, -1.05, 1.1, 0.06, 0.06, "#FFFFFF", 0, 18, -8)
		end
	end,
	urso = function(q, d)
		q:vol(0, -0.34, -1.08, 1.2, 0.92, 1, d.c2)
		q:vol(0, 0, -1.55, 0.56, 0.4, 0.34, PRETO, 0, 0, 0, FIXO)
		q:bloco(0, -0.5, -1.58, 0.1, 0.34, 0.08, BOCA, 0, 0, 0, FIXO)
		q:bloco(0, -0.64, -1.57, 0.5, 0.1, 0.08, BOCA, 0, 0, 0, FIXO)
	end,
	coelho = function(q)
		q:parVol(0.24, -0.38, -1.02, 0.56, 0.46, 0.44, "#FFFFFF")
		q:vol(0, -0.14, -1.22, 0.3, 0.22, 0.2, "#FF7D96", 0, 0, 0, FIXO)
		q:par("bloco", 0.11, -0.66, -1.12, 0.19, 0.36, 0.12, "#FFFFFF", 0, 0, 0, FIXO)
	end,
	capivara = function(q, d)
		-- focinho grande e reto: a marca registrada
		q:massa(CF(0, -0.2, -1.1), V3(1.66, 1.5, 1.8), { Tex = "mosaico", C1 = d.c1, C2 = d.c2, Ventre = -0.5, Passo = 0.42 })
		q:vol(0, -0.14, -1.86, 1.42, 1.02, 0.4, tom(d.c1, -0.12))
		q:par("bloco", 0.34, 0.12, -2.08, 0.26, 0.3, 0.08, tom(d.c3, -0.45), 0, 0, 10, FIXO)
		q:bloco(0, -0.3, -2.08, 0.1, 0.4, 0.06, tom(d.c3, -0.45), 0, 0, 0, FIXO)
		q:bloco(0, -0.5, -2.07, 0.72, 0.1, 0.06, tom(d.c3, -0.45), 0, 0, 0, FIXO)
	end,
	ovelha = function(q, d)
		local p = d.pele or d.c2
		q:vol(0, -0.28, -1.02, 1.05, 0.92, 0.95, p)
		q:par("bloco", 0.2, -0.14, -1.51, 0.15, 0.15, 0.08, PRETO, 0, 0, 0, FIXO)
		q:bloco(0, -0.46, -1.51, 0.46, 0.09, 0.08, BOCA, 0, 0, 0, FIXO)
	end,
	elefante = function(q, d)
		q:cadeia(V3(0, 0, -0.75), V3(0, -0.5, -1.75), V3(0, -1.9, -1.5), V3(0, -2.5, -2.2), 10, 1, 0.5, d.trombaA or d.c1, d.trombaB or tom(d.c2, -0.04), { Anel = true, Cima = V3(0, 0, -1) })
		local g = d.presasG or 1
		q:parCadeia(V3(0.72, -0.45, -0.85), V3(1, -1.4 * g, -1.4 * g), V3(1.35, -1.9 * g, -2.8 * g), V3(0.7, -0.5 * g, -3.6 * g), if g > 1 then 10 else 7, 0.44 * g, 0.16, "#FFF6DE", "#E6D3A8", { Ponta = "#FFFFFF" })
	end,
}

local ORELHA = {
	caida = function(q, d)
		q:parVol(1.18, 0.3, 0.15, 1.05, 0.34, 0.72, d.cara or d.c1, 0, 8, -24)
		q:par("bloco", 1.2, 0.26, -0.06, 0.7, 0.2, 0.46, "#FFB3BF", 0, 8, -24)
	end,
	ponta = function(q, d)
		local i = d.orelhaInt or "#FFB3BF"
		for _, l in { 1, -1 } do
			local cf = CF(0.6 * l, 0.68, 0.1) * ANG(rad(6), 0, rad(-14 * l))
			q:triangulo(cf, 0.86, 1.15, 0.36, d.c1)
			q:triangulo(cf * CF(0, 0.06, -0.12), 0.5, 0.78, 0.22, i)
		end
	end,
	redonda = function(q, d)
		q:parVol(0.76, 0.86, 0.14, 0.72, 0.72, 0.4, d.c1, 0, 0, -20)
		q:par("bloco", 0.76, 0.86, -0.08, 0.38, 0.38, 0.14, d.orelhaInt or "#FFB3BF", 0, 0, -20)
	end,
	coelho = function(q, d)
		q:parCadeia(V3(0.4, 0.75, 0.1), V3(0.5, 1.6, 0.15), V3(0.7, 2.3, 0.3), V3(0.78, 3, 0.1), 4, 0.72, 0.5, d.c1, tom(d.c1, 0.05), { Cima = V3(0, 0, -1), Larg = 1 })
		q:par("bloco", 0.55, 1.75, -0.12, 0.34, 1.7, 0.24, "#FFB3BF", -4, 0, -8)
	end,
	elefante = function(q, d)
		local k = d.orelhaT or 1
		for _, l in { 1, -1 } do
			local cf = CF(1.05 * l, 0.25, 0.35) * ANG(0, rad(-32 * l), 0) * CF(0.95 * k * l, 0, 0)
			for i, p in { { 0, 1.5, 2.3 }, { 0.62, 0.75, 1.75 }, { -0.62, 0.7, 1.55 } } do -- três folhas lado a lado
				q:peca("bloco", V3(p[2] * k, p[3] * k, 0.3 - i * 0.03), cf * CF(p[1] * k * l, (if i == 3 then 0.15 else 0) * k, 0), tom(d.c1, ({ 0, 0.07, -0.06 })[i]))
			end
			q:peca("bloco", V3(1.05, 1.62, 0.16) * k, cf * CF(0.1 * k * l, -0.05, -0.12), d.orelhaInt or "#FFB3BF")
			q:peca("bloco", V3(1.35, 1.1, 0.14) * k, cf * CF(0.12 * k * l, -0.05, -0.12), tom(d.orelhaInt or "#FFB3BF", -0.08))
			if d.longo and q.Q >= 2 then -- franja na borda
				for i = -1, 1 do
					q:tufo((cf * CF((0.1 + i * 0.5) * k * l, -0.75 * k, 0)).Position, V3(i * 0.2, -1, 0.2), 0.8 * k, 0.5, tom(d.c1, if i == 0 then 0.1 else -0.1), i > 0)
				end
			end
		end
	end,
	mini = function(q, d)
		q:parVol(0.66, 0.86, 0.3, 0.46, 0.52, 0.34, tom(d.c1, -0.06), 0, 0, -12)
		q:par("bloco", 0.66, 0.84, 0.12, 0.22, 0.28, 0.08, tom(d.c1, -0.4), 0, 0, -12)
	end,
}

local CHIFRE = {
	vaca = function(q, d)
		local a = d.chifreCor or "#F6ECD2"
		q:parCadeia(V3(0.55, 0.72, 0.1), V3(0.95, 0.85, 0.1), V3(1.12, 1.1, 0), V3(1.02, 1.62, -0.15), 5, 0.42, 0.18, a, tom(a, -0.16), { Ponta = tom(a, -0.4) })
	end,
	touro = function(q, d)
		local a = d.chifreCor or "#F6ECD2"
		q:parCadeia(V3(0.7, 0.62, 0.1), V3(1.7, 0.6, 0.15), V3(2.2, 1, -0.1), V3(1.8, 2.25, -0.6), 9, 0.66, 0.18, a, tom(a, -0.18), { Ponta = "#FFFFFF" })
	end,
	bode = function(q, d)
		local a = d.chifreCor or "#CDB68A"
		q:parCadeia(V3(0.42, 0.75, -0.15), V3(0.6, 2.1, -0.1), V3(1, 2.1, 1.6), V3(1.15, 0.6, 1.4), 10, 0.56, 0.2, a, tom(a, 0.2), { Anel = true })
	end,
	coral = function(q, d)
		local a = d.chifreCor or d.c3
		q:parCadeia(V3(0.6, 0.65, 0.3), V3(0.95, 1.4, 0.3), V3(1.1, 2, 0.4), V3(1.25, 2.9, 0.3), 6, 0.36, 0.16, a, tom(a, 0.2), { Ponta = tom(a, 0.4) })
		q:parCadeia(V3(0.98, 1.5, 0.3), V3(1.4, 1.6, 0.25), V3(1.7, 1.9, 0.2), V3(1.8, 2.5, 0.2), 4, 0.28, 0.14, a, tom(a, 0.2), { Ponta = tom(a, 0.4) })
		q:parCadeia(V3(1.08, 2, 0.35), V3(0.8, 2.3, 0.5), V3(0.75, 2.5, 0.6), V3(0.8, 2.8, 0.7), 3, 0.22, 0.12, a, tom(a, 0.2))
	end,
	unicornio = function(q, d)
		q:cadeia(V3(0, 0.8, -0.6), V3(0, 1.4, -0.85), V3(0, 2, -1.1), V3(0, 2.8, -1.4), 8, 0.5, 0.12, d.chifreCor or "#FFE27A", "#FFFFFF", { Fixo = true, Losango = true, Anel = true })
	end,
}

local TEXTURA = { cao = "pelo", gato = "pelo", urso = "pelo", coelho = "pelo", ovelha = "pelo" }
local PATAS = { cao = true, gato = true, urso = true, coelho = true, capivara = true, elefante = true }

-- Vaca, cavalo, capivara, lobo, mamute... com quatro patas ou com rabo de peixe.
function T.quadrupede(c, d)
	local L, A, W = d.comp or 3.6, d.alt or 2.4, d.larg or 2.4
	local pesc, foc = d.pescoco or 0, d.focinho or "cao"
	local tex = d.tex or (if d.la then "la" else (TEXTURA[foc] or "mosaico"))
	c.Porte, c.Dorso, c.K, c.Centro = L + 2, V3(0, A * 0.5, 0.2), 0.9, V3(0, 0.2, 0)
	local desenho
	if d.manchas then
		desenho = F.Manchas(d.manchas, { { 80, 28, 0.42 }, { 135, 5, 0.36 }, { 115, 62, 0.34 }, { -62, 12, 0.36 }, { -115, 30, 0.44 }, { 178, 52, 0.32 }, { 20, 70, 0.26 } })
	elseif d.listras then
		desenho = F.Listras(d.listras, { -0.42, -0.02, 0.38 }, 0.09, 0.14)
	elseif d.saia then -- pelo que escurece para baixo, com pontas claras no alto
		local alto, baixo = d.alto or tom(d.c1, 0.2), d.saia
		desenho = function(x, y)
			local onda = sin(x * 9) * 0.06
			return if y + onda > 0.62 then alto elseif y + onda < -0.12 then baixo else nil
		end
	end
	c:massa(CF(), V3(W * 1.02, A * 1.02, L * 1.06), { Tex = tex, C1 = d.la or d.c1, C2 = if d.la or d.saia then nil else d.c2, Ventre = -0.42, Passo = if tex == "la" then 0.64 else 0.52, Padrao = desenho, Longo = d.longo, Nome = "Corpo" })
	if foc == "capivara" and c.Q >= 2 then -- pelo arrepiado só no lombo
		for i = 0, if c.Q >= 3 then 13 else 7 do
			local t = i / (if c.Q >= 3 then 13 else 7)
			local x = ((i * 7) % 5 / 2 - 1) * W * 0.24
			local z = (t - 0.5) * L * 0.82
			c:tufo(V3(x, A * 0.5 * math.sqrt(math.max(0.1, 1 - (z / L * 1.9) ^ 2 - (x / W * 1.7) ^ 2)), z), V3(x * 0.2, 0.42, 1), 0.72, 0.42, tom(d.c1, (i % 3 - 1) * 0.14), i % 2 == 0)
		end
	end
	if d.saia then -- franja comprida pendurada na barriga
		local n = if c.Q >= 3 then 22 elseif c.Q == 2 then 13 else 6
		for i = 1, n do
			local a = i / n * 2 * pi
			local p = V3(sin(a) * W * 0.42, -A * 0.26, cos(a) * L * 0.42)
			c:tufo(p, V3(sin(a) * 0.22, -1, cos(a) * 0.12), 1.35 * c.Rnd:NextNumber(0.85, 1.15), 11 / n, if i % 3 == 0 then d.c1 else (if i % 3 == 1 then d.saia else tom(d.saia, -0.2)), i % 2 == 0)
		end
	end
	local hy, hz = A * 0.36 + pesc * 0.85, -L * 0.48 - pesc * 0.32
	if pesc > 0 then
		c:massa(CF(0, A * 0.18 + pesc * 0.42, -L * 0.36 - pesc * 0.16) * ANG(rad(70), 0, 0), V3(1.35, 1.6, 1.7 + pesc * 1.1), { Tex = tex, C1 = d.c1, Passo = 0.48 })
	end
	c.Gola = { 0, hy - 0.75, hz + 0.35, 1.3 }
	local topo = V3(0, 0.92, 0.05)
	c:junta("Cabeca", CF(0, hy, hz), function(q)
		q:massa(CF(), V3(d.cabL or 2.05, d.cabA or 1.95, d.cabC or 2.05), { Tex = "mosaico", C1 = d.cara or d.c1, C2 = if d.cara then nil else d.c2, Ventre = -0.55, Passo = 0.42, Padrao = d.manchas and foc == "vaca" and F.Manchas(d.manchas, { { 60, 30, 0.6 } }) or nil })
		if tex == "pelo" and not d.la and pesc == 0 then -- gola de pelo
			q:gola(CF(0, -0.05, 0.35), 0.9, 0.85, 14, 1.05, 0.52, 38, d.c1, tom(d.c1, 0.12))
		end
		FOCINHO[foc](q, d)
		if d.orelha ~= false then
			ORELHA[d.orelha or "ponta"](q, d)
		end
		if d.chifre then
			CHIFRE[d.chifre](q, d)
		end
		local r, gira = d.olho or 0.42, 14
		local ox, oy, oz = 0.54, 0.2, -0.86
		if foc == "capivara" then
			ox, oy, oz, r, gira = 0.8, 0.46, -0.72, d.olho or 0.34, 40
		elseif foc == "cavalo" then
			ox, oy, oz, gira = 0.74, 0.26, -0.68, 36
		elseif foc == "elefante" then
			ox, oy, oz, gira = 0.72, 0.24, -0.72, 30
		end
		q:olhos(ox, oy, oz, r, d.olhar, d.iris, gira)
		olho(q, ox, oy, oz, r)
		q.CentroCabeca, q.RaioCabeca = V3(0, 0, -0.35), 1.5
		if foc ~= "cavalo" and foc ~= "capivara" and foc ~= "elefante" and d.olhar ~= "brilho" then
			q:bochechas(0.92, -0.22, -0.68, 0.24)
		end
		if d.la then -- topete de lã
			q:massa(CF(0, 0.72, 0.3), V3(1.7, 0.95, 1.5), { Tex = "la", C1 = d.la, Passo = 0.5 })
		end
		if d.franja then -- pelo caindo na testa
			for i = -2, 2 do
				q:tufo(V3(i * 0.3, 0.95, -0.35), V3(i * 0.14, -0.35, -1), 0.95 - math.abs(i) * 0.1, 0.5, if i % 2 == 0 then d.franja else tom(d.franja, 0.16), i > 0)
			end
			for i = 0, 5 do
				q:tufo(V3((i - 2.5) * 0.3, 0.85, 0.2), V3((i - 2.5) * 0.2, 1, 0.5 - (i % 2) * 0.4), 0.95, 0.5, if i % 2 == 0 then d.franja else tom(d.franja, 0.16), i % 2 == 0)
			end
		end
		if d.jubaCor then -- crina: tufos em fila dupla do topo até as costas
			local b = d.jubaCor2 or d.jubaCor
			local n = if q.Q >= 3 then 8 elseif q.Q == 2 then 6 else 3
			local livre = not (d.ExtraCabeca and (table.find(d.ExtraCabeca, "coroa") or table.find(d.ExtraCabeca, "gorro")))
			for i = if livre then 0 else math.ceil(n * 0.3), n - 1 do
				local t = i / (n - 1)
				local p = V3(0, 0.85 - t * (0.9 + pesc * 1.1), -0.25 + sin(t * pi * 0.6) * 0.75 + t * (0.5 + pesc * 0.3))
				local dir = V3(0, 0.9 - t, 0.55 + t)
				q:tufo(p + V3(0.12, 0, 0), dir + V3(0.35, 0, 0), 1.15, 0.6, if i % 2 == 0 then d.jubaCor else b, false, 0.3)
				q:tufo(p - V3(0.12, 0, 0), dir - V3(0.35, 0, 0), 1.15, 0.6, if i % 2 == 0 then b else d.jubaCor, true, 0.3)
			end
			if livre then
				for k = -1, 1 do -- topete caindo entre as orelhas
					q:tufo(V3(k * 0.2, 0.92, -0.5), V3(k * 0.3, 0.05, -1), 0.62 - math.abs(k) * 0.08, 0.34, if k == 0 then d.jubaCor else b, k > 0, 0.26)
				end
			end
		end
		if d.barba then
			for i = -1, 1 do
				q:tufo(V3(i * 0.18, -0.7, -1.1), V3(i * 0.12, -1, 0.08), 1.1 - math.abs(i) * 0.25, 0.4, if i == 0 then d.barba else tom(d.barba, -0.12), i > 0)
			end
		end
		q:vestir(d.ExtraCabeca, topo)
	end)
	for i = 2, d.cabecas or 1 do -- cérbero
		local l = if i == 2 then 1 else -1
		c:junta("Cabeca" .. i, CF(l * 1.6, hy - 0.3, hz + 0.45) * ANG(0, rad(-l * 34), 0), function(q)
			q:vol(0, -0.3, 0.9, 1.2, 1.2, 1.8, d.c1)
			q:massa(CF(), V3(1.8, 1.7, 1.8), { Tex = "mosaico", C2 = d.c2, Ventre = -0.55, Passo = 0.42 })
			q:gola(CF(0, -0.05, 0.3), 0.8, 0.75, 10, 0.95, 0.5, 38, d.c1, tom(d.c1, 0.12))
			FOCINHO[foc](q, d)
			ORELHA[d.orelha or "ponta"](q, d)
			q:olhos(0.5, 0.2, -0.76, 0.36, d.olhar, d.iris, 14)
		end)
	end

	local pes, patas = d.casco or d.c3 or d.c1, PATAS[foc]
	local h = d.perna or 1.25
	local corPerna = d.pernaCor or d.c1
	local function perna(nome, x, z)
		c:junta(nome, CF(x, -A * 0.3, z), function(q)
			if tex == "pelo" and q.Q >= 3 then
				q:massa(CF(0, -h * 0.42, 0) * ANG(pi / 2, 0, 0), V3(1.05, 1.1, h * 1.35), { Tex = "pelo", C1 = if d.saia then d.saia else corPerna, Passo = 0.42, Cai = 0, Longo = d.longo })
			else
				q:vol(0, -h * 0.3, 0, 0.98, h * 0.95, 1.05, corPerna)
				q:vol(0, -h * 0.68, 0, 0.78, h * 0.6, 0.84, tom(corPerna, -0.06))
			end
			if patas then
				q:vol(0, -h * 1, -0.1, 1.05, 0.42, 1.2, pes)
				if q.Q >= 1 then
					for k = -1, 1 do
						q:bloco(k * 0.32, -h * 1.02 - 0.02, -0.72, 0.26, 0.26, 0.22, CREME, 0, 0, 0, FIXO)
					end
				end
			else
				q:bloco(0, -h * 0.98, -0.03, 0.96, 0.46, 1.04, pes)
				q:bloco(0, -h * 0.98 + 0.26, -0.02, 0.86, 0.14, 0.94, tom(pes, 0.25))
				if q.Q >= 3 then
					q:bloco(0, -h * 0.98 - 0.02, -0.56, 0.08, 0.36, 0.06, tom(pes, -0.4))
				end
			end
			if d.barbatanas then
				q:leque(CF((if x > 0 then 1 else -1) * 0.5, -h * 0.55, 0.2) * ANG(0, rad((if x > 0 then 1 else -1) * 24), 0), 1.1, 0, 80, 3, d.barbatanas, tom(d.barbatanas, 0.25), { Esp = 0.16 })
			end
		end)
	end
	perna("PataDF", W * 0.3, -L * 0.3)
	perna("PataEF", -W * 0.3, -L * 0.3)
	c.Fundo = -A * 0.3 - h - 0.24
	if d.cauda == "peixe" then
		c:raboDePeixe(L * 0.32, -A * 0.08, W, A, d.caudaC or 2.7, d.caudaCor or d.c1, d.c3)
	else
		perna("PataDT", W * 0.3, L * 0.3)
		perna("PataET", -W * 0.3, L * 0.3)
		c:junta("Cauda", CF(0, A * 0.18, L * 0.48), function(q)
			if d.cauda == "felpuda" then
				q:massa(CF(0, 0.25, 0.55) * ANG(rad(-38), 0, 0), V3(0.95, 0.95, 1.7), { Tex = "pelo", C1 = d.c1, Passo = 0.42, Cai = 0 })
				q:massa(CF(0, 1.15, 1.45) * ANG(rad(-58), 0, 0), V3(1.45, 1.45, 2.4), { Tex = "pelo", C1 = d.c1, Passo = 0.46, Cai = 0, Padrao = function(_, _, z)
					return if z > 0.35 then d.c2 else nil
				end })
			elseif d.cauda == "toco" then
				q:vol(0, 0, 0.12, 0.85, 0.85, 0.8, d.la or d.c1)
				if d.longo then
					q:cadeia(V3(0, 0, 0.3), V3(0, -0.1, 0.7), V3(0, -0.6, 0.9), V3(0, -1.2, 0.8), 4, 0.36, 0.24, d.c1, d.saia)
					q:tufo(V3(0, -1.1, 0.8), V3(0, -1, 0), 0.7, 0.4, d.saia, false, 0.3)
				end
			else
				q:cadeia(V3(0, 0, -0.1), V3(0, 0.5, 0.5), V3(0, 0.2, 1.1), V3(0, -0.5, 1.2), 6, 0.3, 0.2, d.c1, tom(d.c1, -0.1))
				local ponta = d.jubaCor or d.c3 or d.c1
				for i = 0, 3 do
					q:tufo(V3(0, -0.45, 1.2), V3(sin(i * 1.6) * 0.3, -1, cos(i * 1.6) * 0.3), 0.85, 0.36, if i % 2 == 0 then ponta else tom(ponta, 0.16), i % 2 == 0)
				end
			end
		end)
	end
	return V3(0, hy + 0.95, hz)
end

-- Foca, morsa e leão-marinho: corpo deitado que afina.
function T.foca(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 5.2, V3(0, 0.95, 0.7), 0.9, V3(0, 0.2, 0)
	c:massa(CF(), V3(2.8, 2.35, 3.8), { Tex = "mosaico", C2 = d.c2, Ventre = -0.3, Passo = 0.5, Nome = "Corpo", Padrao = if d.presas or d.jubaCor then nil else F.Manchas(d.c3, { { 120, 40, 0.2 }, { 160, 60, 0.18 }, { -130, 35, 0.22 }, { 100, 65, 0.16 }, { -80, 50, 0.18 } }) })
	c:junta("Cauda", CF(0, -0.25, 1.35), function(q)
		q:massa(CF(0, 0, 0.6), V3(1.7, 1.35, 2.3), { Tex = "mosaico", C2 = d.c2, Ventre = -0.4, Passo = 0.48 })
		for _, l in { 1, -1 } do
			q:leque(CF(0.15 * l, 0, 1.4) * ANG(0, 0, rad(-90 * l)), 1.6, 2, 54, 3, d.c3 or d.c1, tom(d.c3 or d.c1, 0.14), { Esp = 0.26 })
		end
	end)
	c:nadadeiras("Nad", 1.1, -0.62, -0.75, 1.95, d.c3 or d.c1, tom(d.c3 or d.c1, 0.14), { N = 4, De = 16, Ate = 82, Cai = 20, Esp = 0.32 })
	c.Gola = { 0, 0.55, -1.15, 1.4 }
	c:junta("Cabeca", CF(0, 0.9, -1.45), function(q)
		if d.jubaCor then -- juba de leão em três camadas
			q:gola(CF(0, 0.12, 0.05), 0.92, 0.92, 16, 1.15, 0.56, 74, d.jubaCor2, d.jubaCor)
			q:gola(CF(0, 0.12, 0.4), 1, 1, 16, 1.35, 0.62, 54, d.jubaCor, d.jubaCor2)
			q:gola(CF(0, 0.08, 0.75), 0.95, 0.95, 14, 1.3, 0.66, 34, tom(d.jubaCor, -0.2), d.jubaCor)
		end
		q:massa(CF(0, 0.15, 0), V3(2.15, 2, 2.05), { Tex = "mosaico", C2 = d.c2, Ventre = -0.6, Passo = 0.42 })
		q:parVol(0.36, -0.18, -1.02, 0.9, 0.74, 0.66, d.c2)
		q:vol(0, 0.16, -1.34, 0.48, 0.36, 0.3, PRETO, 0, 0, 0, FIXO)
		q:bloco(0, -0.5, -1.2, 0.5, 0.1, 0.2, BOCA, 0, 0, 0, FIXO)
		if q.Q >= 2 then
			local b = d.bigode or "#3A3A46"
			q:par("bloco", 1.12, -0.1, -1.1, 1, 0.06, 0.06, b, 0, 18, 8)
			q:par("bloco", 1.12, -0.28, -1.1, 0.95, 0.06, 0.06, b, 0, 18, -6)
			if d.presas then
				q:par("bloco", 1.06, -0.44, -1.1, 0.8, 0.07, 0.07, b, 0, 18, -18)
			end
		end
		q:olhos(0.62, 0.42, -0.84, 0.44, d.olhar, d.iris, 16)
		q:bochechas(1, 0, -0.66, 0.24)
		if d.presas then
			q:parCadeia(V3(0.38, -0.5, -1.15), V3(0.42, -1, -1.25), V3(0.46, -1.5, -1.25), V3(0.42, -2.05, -1.05), 5, 0.36, 0.18, "#FFF6DE", "#E9D8B0", { Ponta = "#FFFFFF" })
		end
		olho(q, 0.62, 0.42, -0.84, 0.44)
		q:vestir(d.ExtraCabeca, V3(0, 1.12, 0.05))
	end)
	return V3(0, 1.2, 0.4)
end

function T.ave(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.4, V3(0, 1.05, 0.5), 0.8, V3(0, 0.3, 0)
	local k = d.empe and 1.25 or 1
	c:massa(CF(), V3(2.7, 2.65 * k, if d.empe then 2.5 else 3.2), { Tex = "pena", C1 = d.c1, C2 = if c.Q <= 1 then d.c2 else nil, Passo = 0.52, Nome = "Corpo", Padrao = function(x, y, z)
		-- peito claro na frente e embaixo
		if z * 0.85 + y * 0.5 < -0.42 then
			return d.c2, "mosaico"
		end
		return nil
	end })
	local hy = 1.38 * k + (d.pescoco or 0)
	if d.pescoco then
		c:cadeia(V3(0, 0.75, -0.55), V3(0, 1.2 + d.pescoco * 0.3, -0.75), V3(0, 1.2 + d.pescoco * 0.7, -0.75), V3(0, hy - 0.25, -0.75), 4, 1.35, 1.05, d.pescCor or d.c1, tom(d.pescCor or d.c1, 0.12))
	end
	c.BoiaY = -0.75
	c.Gola = { 0, hy - 0.85, if d.empe then -0.05 else -0.55, 1.45 }
	c:junta("Cabeca", CF(0, hy, if d.empe then -0.15 else -0.75), function(q)
		q:massa(CF(), V3(1.95, 1.85, 1.9), { Tex = "mosaico", C1 = d.cab or d.c1, Passo = 0.42, Padrao = d.face and function(x, y, z)
			return if z < -0.35 and y < 0.55 and math.abs(x) > 0.12 then d.face else nil
		end or nil })
		if not d.pescoco then
			q:gola(CF(0, -0.35, 0.15) * ANG(rad(60), 0, 0), 0.8, 0.8, 12, 0.7, 0.46, 32, d.cab or d.c1, tom(d.cab or d.c1, 0.1))
		end
		local b = d.bico or "#FFA62B"
		local b2 = tom(b, -0.18)
		if d.bicoTipo == "gancho" then
			q:vol(0, 0.05, -1.12, 0.74, 0.7, 0.85, b, -8)
			q:cadeia(V3(0, 0.1, -1.4), V3(0, 0.05, -1.75), V3(0, -0.25, -1.85), V3(0, -0.6, -1.65), 4, 0.6, 0.22, b, b2, { Ponta = tom(b, 0.3) })
			q:vol(0, -0.42, -1.05, 0.52, 0.28, 0.6, b2, 10)
		elseif d.bicoTipo == "longo" then
			q:cadeia(V3(0, 0, -0.85), V3(0, 0, -1.4), V3(0, -0.02, -2), V3(0, -0.35, -2.5), 7, 0.62, 0.32, b, b2)
			q:vol(0, -0.32, -2.42, 0.4, 0.5, 0.44, d.pontaBico or "#E8513F")
			q:bloco(0, -0.3, -1.45, 0.4, 0.14, 1.3, b2)
		elseif d.bicoTipo == "pato" then
			q:vol(0, -0.05, -1.2, 1.15, 0.3, 1.1, b)
			q:vol(0, -0.3, -1.12, 1, 0.22, 0.95, b2)
		else
			q:peca("cunha", V3(0.72, 0.42, 0.95), CF(0, 0.02, -1.28), b)
			q:peca("cunha", V3(0.56, 0.26, 0.72), CF(0, -0.31, -1.16) * ANG(0, 0, pi), b2)
		end
		local grande = d.bicoTipo == "coruja" or d.olhosGrandes
		local ox, r = if grande then 0.5 else 0.58, if grande then 0.58 else 0.42
		if grande then -- discos de coruja em volta dos olhos
			q:par("bloco", 0.52, 0.16, -0.78, 1.15, 1.15, 0.3, tom(d.c2, -0.12), 0, -12, 45)
			q:par("bloco", 0.52, 0.16, -0.8, 1.2, 1.2, 0.3, d.c2, 0, -12, 0)
		end
		q:olhos(ox, 0.18, if grande then -0.98 else -0.76, r, d.olhar, d.iris, if grande then 10 else 22)
		olho(q, ox, 0.18, if grande then -0.98 else -0.76, r)
		if not grande then
			q:bochechas(0.84, -0.26, -0.7, 0.22)
		end
		if d.crista then
			for i = 0, 4 do
				q:triangulo(CF(0, 0.82 - math.abs(i - 1.5) * 0.05, -0.6 + i * 0.32) * ANG(rad(-14 + i * 12), 0, 0) * ANG(0, pi / 2, 0), 0.5, 0.92 - math.abs(i - 1.5) * 0.12, 0.3, d.crista)
			end
			q:parVol(0.18, -0.8, -0.92, 0.32, 0.72, 0.3, d.crista)
		end
		if d.topete then
			for i = 0, 4 do
				q:tufo(V3((i % 2 - 0.5) * 0.24, 0.78, -0.35 + i * 0.2), V3((i % 2 - 0.5) * 0.3, 1.1 - i * 0.14, 0.3 + i * 0.3), 1.45 - math.abs(i - 1.5) * 0.18, 0.42, if i % 2 == 0 then d.topete else tom(d.topete, 0.2), i % 2 == 0, 0.22)
			end
		end
		if d.orelhas then
			for _, l in { 1, -1 } do
				q:triangulo(CF(0.66 * l, 0.62, -0.1) * ANG(0, 0, rad(-26 * l)), 0.62, 1.05, 0.34, d.orelhas)
			end
		end
		q.CentroCabeca, q.RaioCabeca = V3(0, 0, -0.2), 1.35
		q:vestir(d.ExtraCabeca, V3(0, 0.92, 0))
	end)
	-- asas em três camadas de penas
	local at = d.asaCurta and 0.72 or 1
	local a1, a2 = d.asa or d.c1, d.asa2 or d.c3 or d.c1
	for _, l in { 1, -1 } do
		c:junta(if l == 1 then "AsaD" else "AsaE", CF(1.15 * l, 0.45, -0.35) * ANG(0, 0, rad(-l * (if d.asaCurta then 58 else 16))), function(q)
			local plano = ANG(0, 0, rad(-90 * l))
			local forma = function(t)
				return 0.62 + 0.38 * t
			end
			q:leque(plano, 2.75 * at, 4, 88, 6, a2, tom(a2, 0.14), { Esp = 0.16, Forma = forma })
			q:leque(plano * CF(0.13 * l, 0, 0), 2.05 * at, 0, 90, 5, a1, tom(a1, 0.12), { Esp = 0.18, Forma = forma })
			if q.Q >= 2 then
				q:leque(plano * CF(0.27 * l, 0, 0), 1.3 * at, 0, 92, 4, tom(a1, 0.2), a1, { Esp = 0.2, Forma = forma })
			end
			q:vol(0.8 * at * l, 0.06, -0.05, 1.9 * at, 0.42, 0.42, a1)
		end)
	end
	if d.leque then -- pavão, fênix
		local comp = d.lequeT or 3.2
		local n = if c.Q >= 3 then 13 elseif c.Q == 2 then 9 else 7
		for i = 0, n - 1 do
			local a = rad(-78 + i * 156 / (n - 1))
			local cf = CF(0, 0.2, 1.25 + math.abs(i / (n - 1) - 0.5) * 0.2 + (i % 2) * 0.08) * ANG(rad(12), 0, 0) * ANG(0, 0, -a)
			local cor = if i % 2 == 0 then d.leque else (d.leque2 or d.leque)
			c:peca("bloco", V3(comp * 2.5 / n, comp * 0.92, 0.14), cf * CF(0, comp * 0.5, 0), cor)
			c:triangulo(cf * CF(0, comp * 0.95, 0), comp * 2.5 / n, comp * 0.2, 0.14, tom(cor, 0.12))
			if c.Q >= 1 then
				c:peca("bloco", V3(0.62, 0.62, 0.16), cf * CF(0, comp * 0.84, -0.08) * ANG(0, 0, pi / 4), d.c3)
				c:peca("bloco", V3(0.34, 0.34, 0.16), cf * CF(0, comp * 0.84, -0.14) * ANG(0, 0, pi / 4), d.leque3 or "#2A3FB8")
			end
			if c.Q >= 3 then
				c:peca("bloco", V3(0.1, comp * 0.8, 0.16), cf * CF(0, comp * 0.4, -0.04), tom(d.c3, -0.1))
			end
		end
	end
	if d.cauda == "peixe" then
		c:raboDePeixe(1, -0.15, 1.95, 1.95, 2.2, d.caudaCor or d.c1, d.c3)
	elseif not d.leque then
		c:junta("Cauda", CF(0, 0.2, 1.2), function(q)
			for i = -2, 2 do
				q:pena(V3(i * 0.16, 0.1, 0), V3(i * 0.24, 0.75 - math.abs(i) * 0.12, 1), V3(0, 1, -0.6), 1.7 - math.abs(i) * 0.14, 0.46, if i % 2 == 0 then (d.c3 or d.c1) else a1, i > 0)
			end
		end)
	end
	if not d.semPes then
		local pe, y0 = d.pe or "#FF9A2B", -1.25 * k
		c:parCadeia(V3(0.55, y0 + 0.2, 0.05), V3(0.55, y0 - 0.1, 0.05), V3(0.56, y0 - 0.25, 0), V3(0.58, y0 - 0.55, -0.05), 3, 0.34, 0.26, pe, tom(pe, -0.14))
		for t = -1, 1 do
			c:par("bloco", 0.58 + t * 0.24, y0 - 0.62, -0.42, 0.22, 0.2, 0.85, pe, 0, -t * 20, 0)
		end
		c:par("bloco", 0.58, y0 - 0.62, 0.2, 0.22, 0.2, 0.4, pe)
		c.Fundo = y0 - 0.72
	end
	return V3(0, hy + 0.9, -0.7)
end

---------------------------------------------------------------------- os esquisitos

function T.camarao(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 4.2, V3(0, 1.1, 0.4), 0.7, V3(0, 0.2, 0)
	-- gomos em arco, cada um por cima do seguinte
	for i, s in { { 0.6, -0.85, 1.85, -8 }, { 0.8, 0, 1.8, 6 }, { 0.55, 0.8, 1.62, 30 }, { 0, 1.36, 1.4, 60 }, { -0.68, 1.45, 1.16, 96 }, { -1.22, 1.1, 0.94, 130 } } do
		local cor = if i % 2 == 0 then d.c2 else d.c1
		c:vol(0, s[1], s[2], s[3] * 0.92, s[3], s[3] * 0.72, cor, s[4], 0, 0, { Sombra = true })
		if c.Q >= 2 then
			local cf = CF(0, s[1], s[2]) * ANG(rad(s[4]), 0, 0)
			c:peca("bloco", V3(s[3] * 0.98, s[3] * 0.66, 0.16), cf * CF(0, s[3] * 0.12, s[3] * 0.32), tom(cor, 0.2))
			c:peca("cunha", V3(0.2, 0.32, s[3] * 0.6), cf * CF(0, s[3] * 0.58, 0) * ANG(0, pi, 0), d.c3)
		end
	end
	c:junta("Cauda", CF(0, -1.45, 0.62), function(q)
		for _, l in { 1, -1 } do
			q:leque(CF(0.1 * l, 0, 0) * ANG(0, 0, rad(-90 * l)) * ANG(0, pi, 0), 1.35, 0, 62, 3, d.c3, tom(d.c3, 0.2), { Esp = 0.22 })
		end
	end)
	c:massa(CF(0, 0.72, -1.25), V3(1.55, 1.4, 1.5), { Tex = "mosaico", C1 = d.c1, C2 = d.c2, Ventre = -0.3, Passo = 0.4 })
	c:peca("cunha", V3(0.26, 0.42, 1.1), CF(0, 1.35, -2), d.c3) -- rostro
	olho(c, 0.62, 1, -1.62, 0.42)
	c:olhos(0.62, 1, -1.62, 0.42, d.olhar, d.iris, 24)
	c:sorriso(0.35, -2, 0.5)
	c:bochechas(0.78, 0.55, -1.7, 0.22)
	c:parCadeia(V3(0.32, 1.35, -1.35), V3(0.6, 2.3, -1.7), V3(1.2, 3.2, -1.2), V3(1.7, 3.3, 0.2), 9, 0.2, 0.09, d.c3, tom(d.c3, 0.2))
	c:parCadeia(V3(0.72, 0.62, -1.75), V3(1.2, 0.7, -2.3), V3(1.8, 0.9, -2.5), V3(2.4, 1.5, -2.1), 6, 0.16, 0.08, d.c3, tom(d.c3, 0.2))
	for i = 0, 3 do
		c:parCadeia(V3(0.45, 0.05, -1 + i * 0.42), V3(0.8, -0.2, -1.1 + i * 0.42), V3(0.8, -0.6, -1.15 + i * 0.4), V3(0.6, -0.95, -1.3 + i * 0.4), 3, 0.24, 0.14, d.c3, tom(d.c3, -0.14))
	end
	return V3(0, 1.6, -0.9)
end

function T.axolote(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 5, V3(0, 0.8, 0.6), 0.85, V3(0, 0, 0)
	local desenho = d.pintas and F.Manchas(d.pintas, { { 70, 45, 0.26 }, { 110, 30, 0.22 }, { 150, 55, 0.26 }, { -80, 42, 0.24 }, { -120, 28, 0.26 }, { 0, 80, 0.2 }, { 180, 60, 0.22 } })
	c:massa(CF(0, 0, 0.4), V3(1.95, 1.7, 3.3), { Tex = "mosaico", C2 = d.c2, Ventre = -0.25, Passo = 0.42, Padrao = desenho, Nome = "Corpo" })
	c:junta("Cabeca", CF(0, 0.3, -1.1), function(q)
		q:massa(CF(0, 0, -0.35), V3(3, 1.95, 2.25), { Tex = "mosaico", C2 = d.c2, Ventre = -0.3, Passo = 0.44, Padrao = d.pintas and F.Manchas(d.pintas, { { 100, 55, 0.18 }, { -60, 60, 0.2 } }) or nil })
		q:olhos(0.98, 0.3, -1.12, 0.38, d.olhar, d.iris, 26)
		q:sorriso(-0.26, -1.46, 1.3)
		q:bochechas(1.12, -0.14, -1.12, 0.28)
		for i, s in { { 0.7, 44 }, { 0.2, 8 }, { -0.3, -26 } } do -- guelras em ramos com franjas
			local a = rad(s[2])
			local p0 = V3(1.3, 0.1 + s[1], 0.05)
			local p3 = p0 + V3(cos(a) * 1.8, sin(a) * 1.8, 0.75)
			q:parCadeia(p0, p0 + V3(cos(a) * 0.6, sin(a) * 0.6, 0.1), p3 - V3(cos(a) * 0.5, sin(a) * 0.5 - 0.1, 0.2), p3 + V3(0, 0.2, 0), 5, 0.42, 0.22, d.c3, tom(d.c3, 0.16))
			local n = if q.Q >= 3 then 5 elseif q.Q == 2 then 3 else 0
			for k = 1, n do
				local p = p0:Lerp(p3, k / n)
				for _, l in { 1, -1 } do
					local pe = V3(p.X * l, p.Y, p.Z)
					q:tufo(pe, V3(-sin(a) * l * 0.9 + 0.3 * l, cos(a) * 0.9 + 0.2, 0.4), 0.72, 0.3, d.guelra2 or d.c3, l == 1)
					q:tufo(pe, V3(sin(a) * l * 0.9 + 0.3 * l, -cos(a) * 0.9, 0.4), 0.6, 0.28, tom(d.guelra2 or d.c3, 0.2), l == -1)
				end
			end
		end
		q:vestir(d.ExtraCabeca, V3(0, 0.98, -0.3))
	end)
	c:junta("Cauda", CF(0, 0, 1.75), function(q)
		q:cadeia(V3(0, 0, -0.1), V3(0, 0, 0.7), V3(0, 0.05, 1.4), V3(0, 0.15, 2.2), 6, 1.15, 0.4, d.c1, tom(d.c1, 0.1))
		q:leque(CF(0, 0.15, -0.1), 2.7, 2, 42, 4, d.c3, tom(d.c3, 0.2), { Esp = 0.2, Forma = function(t)
			return 1 - t * 0.45
		end })
		q:leque(CF(0, -0.1, 0.1), 2.4, -2, -34, 3, d.c3, tom(d.c3, 0.2), { Esp = 0.2, Forma = function(t)
			return 1 - t * 0.5
		end })
	end)
	for _, s in { { -0.45, -26 }, { 1.4, 30 } } do
		c:parCadeia(V3(0.75, -0.4, s[1]), V3(1.2, -0.45, s[1]), V3(1.35, -0.7, s[1]), V3(1.4, -0.98, s[1] - 0.1), 3, 0.48, 0.38, d.c1, tom(d.c1, -0.08))
		for k = -1, 1 do
			c:par("bloco", 1.45 + math.abs(k) * -0.05, -1.05, s[1] - 0.3 + k * 0.05, 0.18, 0.16, 0.5, d.c3, 0, s[2] * 0.4 - k * 28, 0)
		end
	end
	return V3(0, 0.9, 0.5)
end

function T.peixeosso(c, d)
	c.Porte, c.Dorso, c.K, c.Centro = 5, V3(0, 0.7, 0.4), 0.9, V3(0, 0, 0)
	c:massa(CF(0, 0.15, -1.4), V3(1.8, 1.9, 2), { Tex = "mosaico", C1 = d.c1, C2 = d.c2, Ventre = -0.6, Passo = 0.42, Nome = "Corpo", Var = 1.5 })
	c:vol(0, -0.72, -1.75, 1.35, 0.36, 1.3, d.c2, 10)
	c:bloco(0, -0.48, -1.7, 1.1, 0.24, 1.1, "#1E1526", 6, 0, 0, FIXO)
	c:olhos(0.6, 0.3, -1.98, 0.46, "vazio", d.iris or "#6CFFB8", 24)
	olho(c, 0.6, 0.3, -1.98, 0.46)
	c:dentes(-0.44, -2.22, 1.1, 5, 0.27, -1)
	c:dentes(-0.52, -2.16, 1, 5, 0.24, 1)
	c:par("bloco", 0.14, -0.02, -2.38, 0.14, 0.2, 0.1, "#1E1526", 0, 0, 0, FIXO)
	-- coluna, costelas e espinhas
	c:cadeia(V3(0, 0.1, -0.5), V3(0, 0.12, 0.6), V3(0, 0.08, 1.6), V3(0, 0.05, 2.6), 9, 0.52, 0.32, d.c1, d.c2, { Anel = true })
	for i = 0, 4 do
		local s, z = 1 - i * 0.15, -0.05 + i * 0.5
		c:parCadeia(V3(0.15, 0.05, z), V3(0.85 * s, 0.05, z + 0.1), V3(1 * s, -0.7 * s, z + 0.2), V3(0.35 * s, -1.1 * s, z + 0.05), 4, 0.24, 0.14, d.c1, d.c2)
		c:tufo(V3(0, 0.2, z), V3(0, 1, 0.45), 1.15 * s, 0.3, d.c1, false, 0.2)
	end
	c:junta("Cauda", CF(0, 0.05, 2.5), function(q)
		for i = -2, 2 do
			q:tufo(V3(0, 0, 0), V3(0, i * 0.42, 1), 1.6 - math.abs(i) * 0.1 + (math.abs(i) == 2 and 0.3 or 0), 0.34, if i % 2 == 0 then d.c1 else d.c2, i > 0, 0.22)
		end
	end)
	if c.Q >= 2 then -- alga presa nos ossos
		c:cadeia(V3(0.2, 0.3, 0.4), V3(0.7, 0.1, 0.6), V3(0.9, -0.8, 0.5), V3(0.6, -1.7, 0.8), 6, 0.3, 0.16, "#3E9A5A", "#57B872", FIXO)
	end
	return V3(0, 1.05, -1.3)
end

return T
