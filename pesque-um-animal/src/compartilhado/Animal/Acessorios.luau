--!nonstrict
--[[ Acessórios: chapéus, coroas, asas, cristais, órbitas... (campos Extra e ExtraCabeca em Animais.luau). ]]
local F = require(script.Parent.Ferramentas)

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local sin, cos, pi = math.sin, math.cos, math.pi
local tom, NEON, VIDRO = F.Tom, F.Neon, Enum.Material.Glass
local FIXO = { Fixo = true }
local OURO = { Fixo = true, Reflexo = 0.12 }

local X = {}

local function anel(c, raio, n, tam, cf, cor, o)
	if c.Q == 2 then
		n = math.max(8, math.ceil(n * 0.7))
	elseif c.Q <= 1 then
		n = 8
	end
	for i = 1, n do
		c:peca("bloco", V3(2 * pi * raio / n * 1.14, tam, tam), cf * ANG(0, i / n * 2 * pi, 0) * CF(0, 0, -raio), cor, o)
	end
end
-- cristal: prisma com ponta em telhado
local function cristal(c, pos, dir, comp, larg, cor)
	dir = dir.Unit
	local x = dir:Cross(if math.abs(dir.Y) > 0.95 then V3(0, 0, 1) else V3(0, 1, 0)).Unit
	local cf = CFrame.fromMatrix(pos, x, dir) * ANG(0, c.Rnd:NextNumber(0, 1.5), 0)
	local o = { Mat = NEON, Transp = 0.08 }
	c:peca("bloco", V3(larg, comp * 0.72, larg), cf * CF(0, comp * 0.36, 0), cor, o)
	c:peca("cunha", V3(larg, comp * 0.34, larg / 2), cf * CF(0, comp * 0.89, -larg / 4), tom(cor, 0.4), o)
	c:peca("cunha", V3(larg, comp * 0.34, larg / 2), cf * CF(0, comp * 0.89, larg / 4) * ANG(0, pi, 0), tom(cor, 0.25), o)
end

---------------------------------------------------------------------- na cabeça

function X.chapeu_palha(c, t)
	local k = c.K
	local b = CF(t.X, t.Y + 0.06, t.Z) * ANG(rad(-7), 0, 0)
	c:disco(b, 2.7 * k, 0.16 * k, "#F0CE6E", FIXO)
	c:disco(b * CF(0, 0.1 * k, 0), 2.1 * k, 0.12 * k, "#E2B850", FIXO)
	c:disco(b * CF(0, 0.45 * k, 0), 1.35 * k, 0.8 * k, "#F3D57C", FIXO)
	c:disco(b * CF(0, 0.24 * k, 0), 1.46 * k, 0.28 * k, "#D8463C", FIXO)
	c:disco(b * CF(0, 0.88 * k, 0), 1.05 * k, 0.16 * k, "#E8BE55", FIXO)
	if c.Q >= 3 then
		for i = 1, 16 do -- pontas de palha soltas na aba
			local a = i / 16 * 2 * pi
			c:peca("bloco", V3(0.34 * k, 0.1 * k, 0.42 * k), b * ANG(0, a, 0) * CF(0, 0, -1.34 * k) * ANG(rad(if i % 2 == 0 then 12 else -10), rad((i % 3 - 1) * 14), 0), if i % 2 == 0 then "#F7DC8A" else "#D9AC46", FIXO)
		end
		c:peca("bloco", V3(0.16 * k, 0.16 * k, 0.5 * k), b * CF(0.72 * k, 0.24 * k, 0.1) * ANG(0, rad(30), rad(-20)), "#D8463C", FIXO)
	end
end

function X.chapeu_pirata(c, t)
	local k = c.K
	local b = CF(t.X, t.Y, t.Z) * ANG(rad(-5), 0, 0)
	c:peca("bloco", V3(1.7, 0.9, 1.3) * k, b * CF(0, 0.45 * k, 0), "#231F2B", FIXO)
	-- aba virada para cima, com friso dourado
	for i = -2, 2 do
		local a = i / 2
		local h = 1.25 - math.abs(a) * 0.42
		local cf = b * CF(a * 1.12 * k, 0.12 * k, (-0.62 + math.abs(a) * 0.3) * k) * ANG(rad(8), rad(-a * 34), rad(a * -8))
		c:peca("bloco", V3(0.78, h, 0.2) * k, cf * CF(0, h * 0.5 * k, 0), if i % 2 == 0 then "#2C2636" else "#231F2B", FIXO)
		c:peca("bloco", V3(0.8, 0.16, 0.28) * k, cf * CF(0, h * k, 0), "#F2C24B", FIXO)
	end
	-- caveira
	local f = b * CF(0, 0.72 * k, -0.76 * k)
	c:peca("bloco", V3(0.52, 0.42, 0.14) * k, f, "#FFFFFF", FIXO)
	c:peca("bloco", V3(0.32, 0.22, 0.14) * k, f * CF(0, -0.28 * k, 0), "#FFFFFF", FIXO)
	if c.Q >= 2 then
		for _, l in { 1, -1 } do
			c:peca("bloco", V3(0.13, 0.15, 0.06) * k, f * CF(0.12 * l * k, 0, -0.07 * k), "#1A1622", FIXO)
			c:peca("bloco", V3(0.95, 0.12, 0.08) * k, f * CF(0, -0.2 * k, 0.05 * k) * ANG(0, 0, rad(28 * l)), "#FFFFFF", FIXO)
		end
		c:cadeia(b * V3(0.8 * k, 0.6 * k, 0.2 * k), b * V3(1.5 * k, 1.7 * k, 0.3 * k), b * V3(1.4 * k, 2.1 * k, 1 * k), b * V3(1.9 * k, 1.5 * k, 1.7 * k), 6, 0.42 * k, 0.18 * k, "#E8433A", "#FF6B5C", FIXO)
	end
end

function X.gorro(c, t)
	local k = c.K
	local b = CF(t.X, t.Y - 0.02, t.Z) * ANG(rad(-6), 0, 0)
	c:disco(b * CF(0, 0.1 * k, 0), 2 * k, 0.5 * k, "#FFFFFF", FIXO)
	for i, s in { 1.75, 1.5, 1.15, 0.7 } do
		c:disco(b * CF(0, (0.2 + i * 0.27) * k, i * 0.03 * k), s * k, 0.34 * k, if i % 2 == 1 then "#E2433F" else "#F7F2E8", FIXO)
	end
	c:vol(t.X, t.Y + 1.55 * k, t.Z + 0.1, 0.62 * k, 0.62 * k, 0.62 * k, "#FFFFFF", 0, 0, 0, FIXO)
	if c.Q >= 3 then
		for i = 1, 14 do -- canelado da barra
			local a = i / 14 * 2 * pi
			c:peca("bloco", V3(0.2 * k, 0.52 * k, 0.1 * k), b * ANG(0, a, 0) * CF(0, 0.1 * k, -1 * k), "#DDE8F2", FIXO)
		end
	end
end

function X.coroa(c, t)
	local k = c.K
	local b = CF(t.X, t.Y, t.Z) * ANG(rad(-5), 0, 0)
	c:disco(b * CF(0, 0.28 * k, 0), 1.3 * k, 0.7 * k, "#B3203A", FIXO) -- forro
	local n = if c.Q >= 2 then 8 else 4
	for i = 1, n do
		local cf = b * ANG(0, i / n * 2 * pi, 0) * CF(0, 0, -0.72 * k)
		c:peca("bloco", V3(4.9 * k / n, 0.42 * k, 0.16 * k), cf * CF(0, 0.2 * k, 0), if i % 2 == 0 then "#FFC93C" else "#FFD766", OURO)
		if c.Q >= 2 then
			c:peca("bloco", V3(5.1 * k / n, 0.12 * k, 0.24 * k), cf * CF(0, 0.02 * k, 0), "#E0A21E", OURO)
		end
		c:triangulo(cf * CF(0, 0.38 * k, 0) * ANG(rad(6), 0, 0), 4.6 * k / n, 0.62 * k, 0.16 * k, "#FFC93C", OURO)
		if c.Q >= 2 then
			c:peca("bola", V3(0.2, 0.2, 0.2) * k, cf * CF(0, 1.05 * k, 0.06 * k), "#FFF2B8", { Fixo = true, Mat = NEON })
			if i % 2 == 0 then
				c:peca("bloco", V3(0.22, 0.22, 0.12) * k, cf * CF(0, 0.24 * k, -0.08 * k) * ANG(0, 0, pi / 4), if i % 4 == 0 then "#FF4D6D" else "#4DD8FF", { Fixo = true, Mat = NEON })
			end
		end
	end
end

function X.halo(c, t)
	c:junta("Halo", CF(t.X, t.Y + 1.05 * c.K, t.Z) * ANG(rad(-10), 0, 0), function(q)
		anel(q, 0.95 * c.K, 14, 0.2 * c.K, CF(), "#FFF2A8", { Fixo = true, Mat = NEON })
		if q.Q >= 3 then
			for i = 1, 6 do
				q:peca("bloco", V3(0.12, 0.12, 0.42) * c.K, ANG(0, i / 6 * 2 * pi, 0) * CF(0, 0, -1.25 * c.K), "#FFFFFF", { Fixo = true, Mat = NEON })
			end
		end
	end)
end

function X.oculos(c)
	local o = c.Olho
	if not o then
		return
	end
	local r = o.R
	local z = o.Z - r * 1.05
	for _, l in { 1, -1 } do
		c:bloco(o.X * l, o.Y - r * 0.05, z, r * 2.5, r * 1.9, 0.2, "#15151F", 0, -10 * l, 0, FIXO)
		c:bloco(o.X * l, o.Y + r * 0.92, z, r * 2.7, r * 0.34, 0.26, "#FFC93C", 0, -10 * l, 0, FIXO)
		c:bloco((o.X - r * 0.4) * l, o.Y + r * 0.2, z - 0.1, r * 0.34, r * 1.2, 0.06, "#8FD8FF", 0, -10 * l, -24, FIXO)
		c:bloco((o.X + r * 1.2) * l, o.Y + r * 0.7, z + 0.6, 0.14, r * 0.3, 1.3, "#15151F", 0, 10 * l, 0, FIXO)
	end
	c:bloco(0, o.Y + r * 0.7, z, o.X * 1.2, r * 0.3, 0.2, "#FFC93C", 0, 0, 0, FIXO)
end

function X.tapa_olho(c)
	local o = c.Olho
	if not o then
		return
	end
	c:vol(o.X, o.Y, o.Z - o.R * 0.75, o.R * 2.3, o.R * 2.3, o.R * 0.9, "#1C1C28", 0, -14, 0, FIXO)
	c:bloco(0, o.Y + o.R * 0.9, o.Z - o.R * 0.5, o.X * 3.4, 0.16, 0.16, "#1C1C28", 0, 0, 14, FIXO)
	if c.Q >= 3 then
		c:bloco(o.X, o.Y, o.Z - o.R * 1.25, o.R * 0.7, o.R * 0.7, 0.08, "#E8433A", 0, -14, 45, FIXO)
	end
end

function X.flor(c, t)
	local b = CF(t.X + 0.62, t.Y - 0.1, t.Z - 0.7) * ANG(rad(-20), rad(-24), 0)
	for i = 1, 6 do
		c:peca("bloco", V3(0.46, 0.6, 0.16), b * ANG(0, 0, i / 6 * 2 * pi) * CF(0, 0.42, 0), if i % 2 == 0 then "#FFFFFF" else "#FFE3F1", FIXO)
	end
	c:peca("bloco", V3(0.44, 0.44, 0.3), b * ANG(0, 0, pi / 4), "#FFCB3D", FIXO)
	c:peca("bloco", V3(0.5, 0.26, 0.1), b * CF(0.75, -0.4, 0.05) * ANG(0, 0, rad(-30)), "#4FAE3D", FIXO)
end

-- boina, pincel e paleta do Polvo Artista
function X.boina(c, t)
	local k = c.K
	local b = CF(t.X + 0.15, t.Y - 0.12, t.Z) * ANG(rad(-8), 0, rad(-14))
	c:disco(b * CF(0, 0.12 * k, 0), 1.5 * k, 0.3 * k, "#B3243A", FIXO)
	c:disco(b * CF(0.12 * k, 0.36 * k, 0), 2.2 * k, 0.32 * k, "#E2433F", FIXO)
	c:disco(b * CF(0.12 * k, 0.56 * k, 0), 1.6 * k, 0.24 * k, "#EE6257", FIXO)
	c:peca("bloco", V3(0.16, 0.4, 0.16) * k, b * CF(0.12 * k, 0.82 * k, 0), "#B3243A", FIXO)
end
function X.pincel(c)
	local b = CF(2.35, 0.75, -1.7) * ANG(rad(-20), 0, rad(-26))
	c:peca("bloco", V3(0.2, 2.3, 0.2), b, "#E8B061", FIXO)
	c:peca("bloco", V3(0.28, 0.34, 0.28), b * CF(0, 1.25, 0), "#C9D2DC", FIXO)
	c:peca("bloco", V3(0.4, 0.5, 0.4), b * CF(0, 1.62, 0), "#FFD23F", FIXO)
	c:peca("cunha", V3(0.4, 0.3, 0.4), b * CF(0, 2.02, 0), "#FFE27A", FIXO)
	local p = CF(-2.5, 0.5, -1.7) * ANG(rad(-66), rad(14), 0)
	c:disco(p, 1.9, 0.18, "#C98B4E", FIXO)
	for i, cor in { "#FF4D6D", "#FFD23F", "#4DD8FF", "#7ED957", "#FFFFFF" } do
		local a = i / 5 * 2 * pi
		c:peca("bloco", V3(0.4, 0.16, 0.4), p * CF(sin(a) * 0.6, 0.14, cos(a) * 0.6) * ANG(0, a, 0), cor, FIXO)
	end
end

function X.capacete(c, t)
	local k = c.K
	local cen, r = c.CentroCabeca or V3(0, 0, -0.1), c.RaioCabeca or 1.6
	c:peca("bola", V3(1, 1, 1) * r * 2.7, CF(cen), "#BFE9FF", { Transp = 0.74, Mat = VIDRO, Fixo = true })
	c:disco(CF(cen.X, cen.Y - r * 1.12, cen.Z), r * 1.9, 0.42 * k, "#E9EEF6", FIXO)
	c:disco(CF(cen.X, cen.Y - r * 1.12 - 0.24 * k, cen.Z), r * 2.05, 0.2 * k, "#FF8A3D", FIXO)
	c:bloco(cen.X + r * 0.2, cen.Y + r * 1.02, cen.Z - r * 0.6, 0.5, 0.1, 0.9, "#FFFFFF", -34, 0, 0, { Transp = 0.4, Fixo = true })
	c:cadeia(cen + V3(r * 0.6, r * 1.15, 0.2), cen + V3(r * 0.8, r * 1.4, 0.2), cen + V3(r * 0.8, r * 1.6, 0.2), cen + V3(r * 0.95, r * 1.8, 0.2), 3, 0.16, 0.12, "#E9EEF6", "#FF8A3D", FIXO)
	c:peca("bola", V3(0.36, 0.36, 0.36), CF(cen + V3(r * 0.95, r * 1.88, 0.2)), "#FF4D4D", { Fixo = true, Mat = NEON })
end

---------------------------------------------------------------------- no corpo

function X.boia(c)
	local r = c.D.boiaR or 1.75
	local n = if c.Q >= 3 then 20 elseif c.Q == 2 then 12 else 8
	for i = 1, n do
		local a = i / n * 2 * pi
		local cor = if math.floor((i - 1) / n * 8) % 2 == 0 then "#FF5B50" else "#FFFFFF"
		local cf = CF(sin(a) * r, c.BoiaY or -0.7, cos(a) * r) * ANG(0, a, 0)
		c:peca("bloco", V3(2 * pi * r / n * 1.25, 0.66, 1.05), cf, cor, FIXO)
		if c.Q >= 2 then
			c:peca("bloco", V3(2 * pi * r / n * 1.15, 0.98, 0.7), cf, tom(cor, -0.06), FIXO)
		end
	end
end

function X.cachecol(c)
	local g = c.Gola or { 0, 0.4, -0.6, 1.2 }
	local n = if c.Q >= 2 then 14 else 7
	for i = 1, n do
		local a = i / n * 2 * pi
		c:peca("bloco", V3(g[4] * 5 / n, g[4] * 0.44, g[4] * 0.42), CF(g[1] + sin(a) * g[4] * 0.68, g[2] + (i % 2) * 0.05, g[3] + cos(a) * g[4] * 0.68) * ANG(0, a, 0) * ANG(rad(-14), 0, 0), if i % 2 == 0 then "#E2433F" else "#F7F2E8", FIXO)
	end
	for i = 0, 3 do -- ponta solta
		c:bloco(g[1] + g[4] * 0.36, g[2] - g[4] * (0.3 + i * 0.26), g[3] - g[4] * (0.72 + i * 0.04), g[4] * 0.42, g[4] * 0.28, g[4] * 0.2, if i % 2 == 0 then "#E2433F" else "#F7F2E8", 0, 0, 6, FIXO)
	end
	if c.Q >= 2 then
		for i = -1, 1 do
			c:bloco(g[1] + g[4] * (0.33 + i * 0.13), g[2] - g[4] * 1.28, g[3] - g[4] * 0.84, 0.09, 0.3, 0.09, "#FFC93C", 0, 0, 6, FIXO)
		end
	end
end

function X.aneis(c)
	local r = c.Porte * 0.84
	c:junta("Orbita", CF(c.Centro - V3(0, c.Porte * 0.05, 0)) * ANG(rad(-17), 0, rad(9)), function(q)
		local cor = c.D.corAstro or c.D.c3 or "#FFE27A"
		anel(q, r, 26, 0.24, CF(), cor, { Mat = NEON, Transp = 0.06 })
		if q.Q >= 2 then
			anel(q, r * 1.16, 26, 0.1, CF(), "#FFFFFF", { Mat = NEON, Transp = 0.3 })
			for i = 1, 6 do -- joias encaixadas no anel
				q:peca("bloco", V3(0.5, 0.5, 0.5), ANG(0, i / 6 * 2 * pi, 0) * CF(0, 0, -r) * ANG(pi / 4, 0, pi / 4), if i % 2 == 0 then "#FFFFFF" else tom(cor, 0.3), { Mat = NEON })
			end
		end
	end)
end

function X.orbitas(c)
	local r = c.Porte * 0.76
	c:junta("Orbita", CF(c.Centro) * ANG(rad(-12), 0, rad(-14)), function(q)
		local cor = c.D.corAstro or c.D.c3 or "#FFE27A"
		for i = 1, if q.Q >= 2 then 6 else 3 do
			local a = i / (if q.Q >= 2 then 6 else 3) * 2 * pi
			local p, s = V3(sin(a) * r, sin(a * 2) * 0.5, cos(a) * r), 0.42 + (i % 3) * 0.16
			q:peca("bola", V3(s, s, s), CF(p), if i % 2 == 0 then cor else "#FFFFFF", { Mat = NEON })
			if q.Q >= 3 then -- rastro de cada astro
				for k = 1, 4 do
					local b = a - k * 0.13
					local e = s * (1 - k * 0.2)
					q:peca("bloco", V3(e, e, e) * 0.6, CF(sin(b) * r, sin(b * 2) * 0.5, cos(b) * r) * ANG(k, k, 0), if i % 2 == 0 then tom(cor, 0.3) else cor, { Mat = NEON, Transp = 0.15 + k * 0.17 })
				end
			end
		end
	end)
end

function X.cristais(c)
	local d, cor = c.Dorso, c.D.c3 or "#8EF3FF"
	local lista = { { 0, 0, 2, 0, 0 }, { 0.6, 0.35, 1.45, 28, -8 }, { -0.62, 0.25, 1.6, -26, 6 }, { 0.2, 1, 1.3, 12, 20 }, { -0.25, -0.8, 1.2, -10, -22 }, { 0.85, -0.5, 0.95, 42, -14 }, { -0.8, 1, 1, -36, 22 } }
	for i, q in lista do
		if c.Q <= 1 and i > 3 then
			break
		end
		cristal(c, V3(d.X + q[1], d.Y - 0.2, d.Z + q[2]), V3(sin(rad(q[4])), 1, sin(rad(q[5]))), q[3], 0.24 + q[3] * 0.15, if i % 2 == 0 then cor else tom(cor, 0.25))
	end
end

function X.espinhos(c)
	local d = c.Dorso
	for i = -2, 3 do
		c:triangulo(CF(d.X, d.Y - 0.12 - math.abs(i) * 0.1, d.Z + i * 0.78) * ANG(rad(20), 0, 0) * ANG(0, pi / 2, 0), 0.85, 1.5 - math.abs(i) * 0.18, 0.34, c.D.c3 or "#FFFFFF")
		if c.Q >= 3 and i % 2 == 0 then
			for _, l in { 1, -1 } do
				c:triangulo(CF(d.X + 0.55 * l, d.Y - 0.35, d.Z + i * 0.78 + 0.3) * ANG(rad(16), 0, rad(-30 * l)) * ANG(0, pi / 2, 0), 0.5, 0.75, 0.24, tom(c.D.c3 or "#FFFFFF", -0.2))
			end
		end
	end
end

-- Asas de pena: braço, penas longas e duas camadas de cobertura.
function X.asas(c)
	local d = c.Dorso
	local cor, cor2 = c.D.corAsa or "#FFFFFF", c.D.corAsa2 or c.D.corAsa or "#FFFFFF"
	local t = (c.D.asaT or 1) * 1.12
	for _, l in { 1, -1 } do
		c:junta(if l == 1 then "AsaD" else "AsaE", CF(d.X + 0.5 * l, d.Y - 0.3, d.Z) * ANG(0, rad(-38 * l), 0), function(q)
			local function dir(g)
				return V3(cos(rad(g)) * l, sin(rad(g)), 0)
			end
			if q.Q >= 2 then
				local face = V3(0, 0, -1)
				local punho = dir(56) * 1.55 * t
				q:cadeia(V3(0, 0, 0), dir(40) * 0.6 * t, dir(62) * 1.1 * t, punho, 3, 0.52 * t, 0.42 * t, cor, tom(cor, -0.06))
				local n = if q.Q >= 3 then 8 else 5
				for i = 0, n - 1 do -- penas longas
					local f = i / (n - 1)
					local base = V3(0, 0, 0.16):Lerp(punho + V3(0, 0, 0.16), math.min(1, f * 1.5))
					q:pena(base, dir(-22 + f * 108), face, (1.9 + sin(f * pi * 0.62) * 1.5) * t, (if q.Q >= 3 then 0.52 else 0.8) * t, if i % 2 == 0 then cor2 else tom(cor2, 0.25), l < 0)
				end
				n = if q.Q >= 3 then 6 else 4
				for i = 0, n - 1 do -- cobertura
					local f = i / (n - 1)
					q:pena(V3():Lerp(punho, math.min(1, f * 1.3)), dir(-14 + f * 100), face, (1.25 + sin(f * pi * 0.6) * 0.8) * t, (if q.Q >= 3 then 0.55 else 0.85) * t, if i % 2 == 0 then cor else tom(cor, -0.07), l < 0)
				end
				if q.Q >= 3 then
					for i = 0, 4 do
						local f = i / 4
						q:pena(V3(0, 0, -0.14):Lerp(punho + V3(0, 0, -0.14), f), dir(4 + f * 80), face, (0.72 + f * 0.4) * t, 0.5 * t, tom(cor, if i % 2 == 0 then 0.3 else 0.12), l < 0)
					end
				end
			else
				q:leque(ANG(0, rad(90 * l), 0), 3.3 * t, -12, 86, 5, cor2, tom(cor2, 0.2), { Esp = 0.18, Forma = function(f)
					return 0.6 + 0.4 * f
				end })
				q:leque(CF(0, 0, -0.14) * ANG(0, rad(90 * l), 0), 2.1 * t, -6, 82, 4, cor, tom(cor, -0.06), { Esp = 0.18 })
			end
		end)
	end
end

-- Asas de dragão: membrana em lâminas entre dedos compridos.
function X.asas_dragao(c)
	local d = c.Dorso
	local osso, membrana = c.D.c1, c.D.corAsa or c.D.c3
	local t = (c.D.asaT or 1) * 1.15
	for _, l in { 1, -1 } do
		c:junta(if l == 1 then "AsaD" else "AsaE", CF(d.X + 0.6 * l, d.Y - 0.35, d.Z) * ANG(0, rad(-34 * l), 0), function(q)
			local function dir(g, comp)
				return V3(cos(rad(g)) * comp * l * t, sin(rad(g)) * comp * t, 0)
			end
			local punho = dir(64, 1.9)
			q:cadeia(V3(0, 0, 0), dir(50, 0.6), dir(66, 1.2), punho, 3, 0.5 * t, 0.4 * t, osso, tom(osso, 0.14))
			-- membrana abre do punho para fora e para baixo
			local plano = CF(punho) * ANG(0, rad(90 * l), 0)
			q:leque(plano, 3.6 * t, -100, 40, 8, membrana, tom(membrana, -0.12), { Esp = 0.14, Forma = function(f)
				return if (f * 4) % 1 < 0.5 then 1 - (f - 0.7) ^ 2 * 0.5 else 0.84 - (f - 0.7) ^ 2 * 0.4
			end })
			for i, g in { 40, 5, -30, -64 } do -- dedos
				local comp = 3.75 - (i - 1) * 0.12
				local v = V3(cos(rad(g)) * l, sin(rad(g)), 0) * comp * t
				q:cadeia(punho, punho + v * 0.33 + V3(0, 0.12, 0), punho + v * 0.66 + V3(0, 0.12, 0), punho + v, 4, 0.28 * t, 0.12 * t, osso, tom(osso, 0.16))
				if q.Q >= 2 then
					q:tufo(punho + v, v, 0.36 * t, 0.2 * t, "#FFF6DE", false, 0.16)
				end
			end
			q:tufo(punho, V3(0.3 * l, 1, -0.2), 0.8 * t, 0.34 * t, "#FFF6DE", l < 0) -- garra do punho
		end)
	end
end

function X.jardim(c)
	local d = c.Dorso
	local g = "#6CC24A"
	-- canteiro com terra e grama em xadrez
	for ix = -1, 1 do
		for iz = -2, 2 do
			local h = 0.55 - (math.abs(ix) * 0.14 + math.abs(iz) * 0.08)
			c:bloco(d.X + ix * 0.98, d.Y - 0.12 - math.abs(ix) * 0.14 - math.abs(iz) * 0.06, d.Z + iz * 0.92, 1, h, 0.94, if (ix + iz) % 2 == 0 then g else "#83D45E")
		end
	end
	c:bloco(d.X, d.Y - 0.42, d.Z, 3.1, 0.4, 4.7, "#8A5A33")
	-- macieira
	c:cadeia(V3(d.X, d.Y, d.Z + 0.7), V3(d.X + 0.1, d.Y + 0.6, d.Z + 0.7), V3(d.X - 0.1, d.Y + 1, d.Z + 0.7), V3(d.X, d.Y + 1.6, d.Z + 0.7), 3, 0.5, 0.36, "#8A5A33", "#9C6A3E")
	c:vol(d.X, d.Y + 2.05, d.Z + 0.7, 2.1, 1.25, 2.1, "#4FAE3D")
	c:vol(d.X + 0.1, d.Y + 2.75, d.Z + 0.65, 1.4, 0.9, 1.4, "#63C24E")
	for i, q in { { 0.8, 1.9, 0.05 }, { -0.85, 2.1, 0.3 }, { 0.5, 1.65, 1.65 }, { -0.4, 2.7, -0.05 }, { 0.75, 2.55, 0.9 } } do
		if c.Q >= 2 or i <= 2 then
			c:bloco(d.X + q[1], d.Y + q[2], d.Z + q[3], 0.32, 0.32, 0.32, "#FF4B3E", 0, 20 * i, 0)
		end
	end
	if c.Q >= 2 then
		for i, q in { { 1, -1.2 }, { -1, -0.8 }, { -0.9, 1.6 }, { 1.05, 1.7 }, { 0, -1.7 }, { 0.3, -0.6 } } do -- flores
			local cor = ({ "#FFFFFF", "#FFD23F", "#FF8AC4" })[i % 3 + 1]
			c:bloco(d.X + q[1], d.Y + 0.32, d.Z + q[2], 0.08, 0.4, 0.08, "#3D9A3A")
			c:bloco(d.X + q[1], d.Y + 0.55, d.Z + q[2], 0.36, 0.14, 0.36, cor, 0, 45, 0)
			c:bloco(d.X + q[1], d.Y + 0.6, d.Z + q[2], 0.16, 0.16, 0.16, "#FFB52E")
		end
		for i = -2, 2 do -- cerquinha branca
			for _, l in { 1, -1 } do
				c:bloco(d.X + 1.5 * l, d.Y + 0.1, d.Z + i * 0.9, 0.14, 0.75, 0.22, "#FFFFFF")
			end
		end
		c:par("bloco", d.X + 1.5, d.Y + 0.2, d.Z, 0.1, 0.12, 4, "#FFFFFF")
	end
end

function X.antena(c, t)
	c:junta("Antena", CF(t.X, t.Y - 0.1, t.Z), function(q)
		local cor = c.D.c3 or "#9CFFEA"
		q:cadeia(V3(0, 0, 0), V3(0, 1.3, 0.35), V3(0, 1.9, -0.7), V3(0, 1.15, -1.75), 7, 0.26, 0.14, c.D.c1, tom(c.D.c1, 0.2))
		local luz = q:peca("bola", V3(0.72, 0.72, 0.72), CF(0, 0.85, -1.8), cor, { Mat = NEON, Fixo = true })
		if q.Q >= 2 then
			for i = 0, 3 do
				q:tufo(V3(0, 0.6, -1.8), V3(sin(i * 1.57) * 0.5, -1, cos(i * 1.57) * 0.5), 0.5, 0.18, tom(cor, 0.2), i % 2 == 0)
			end
		end
		if not c.Silhueta and not c.SemParticulas and q.Q >= 2 then
			local pl = Instance.new("PointLight")
			pl.Color = F.Hex(cor)
			pl.Range = 9
			pl.Brightness = 1.6
			pl.Shadows = false
			pl.Parent = luz
		end
	end)
end

function X.moedas(c)
	local d = c.Dorso
	for i, q in { { 0.35, 0.1, -0.6 }, { -0.4, 0.12, 0.1 }, { 0.25, 0.2, 0.85 }, { -0.15, 0.34, -0.2 }, { 0.1, 0.3, 0.45 }, { -0.5, 0.05, 0.9 } } do
		if c.Q >= 2 or i <= 3 then
			local cf = CF(d.X + q[1], d.Y + q[2], d.Z + q[3]) * ANG(rad(20 * i), 0, rad(14 * i))
			c:disco(cf, 0.7, 0.14, "#FFCB3D", OURO)
			if c.Q >= 3 then
				c:disco(cf, 0.46, 0.2, "#FFE27A", OURO)
			end
		end
	end
end

-- Manta listrada com franja dourada e, por cima, uma cabana de madeira com neve e lanternas.
function X.manta(c)
	local d = c.D
	local L, A, W = d.comp or 3.6, d.alt or 2.4, d.larg or 2.4
	local cores = d.mantaCores or { "#C8322E", "#F4E6C8", "#2C4F9E" }
	local n = 7
	for i = 1, n do
		local z = (i - (n + 1) / 2) * L * 0.085
		local cor = cores[(i - 1) % #cores + 1]
		c:bloco(0, A * 0.56, z, W * 0.74, 0.22, L * 0.088, cor, 0, 0, 0, FIXO)
		c:par("bloco", W * 0.49, A * 0.34, z, 0.22, A * 0.44, L * 0.088, cor, 0, 0, 24, FIXO)
		c:par("bloco", W * 0.62, -A * 0.06, z, 0.22, A * 0.48, L * 0.088, cor, 0, 0, 4, FIXO)
		if c.Q >= 2 then
			c:par("bloco", W * 0.63, -A * 0.34, z, 0.26, 0.16, L * 0.09, "#FFC93C", 0, 0, 4, FIXO)
			c:par("bloco", W * 0.64, -A * 0.44, z, 0.14, 0.42, 0.14, "#FFC93C", 0, 0, 4, FIXO)
			c:par("bloco", W * 0.64, -A * 0.52, z, 0.22, 0.14, 0.22, "#E8433A", 0, 0, 4, FIXO)
		end
	end
	c.Dorso = V3(0, A * 0.56 + 0.1, 0)
end

function X.cabana(c)
	local d = c.Dorso
	local y = d.Y
	c:bloco(0, y + 0.12, 0, 2.7, 0.24, 2.7, "#7A4E2C", 0, 0, 0, FIXO)
	if c.Q <= 0 then
		c:bloco(0, y + 0.95, 0, 2.3, 1.7, 2.3, "#9C6538", 0, 0, 0, FIXO)
	end
	for i = 0, if c.Q <= 0 then -1 else 3 do -- toras
		c:par("bloco", 1.02, y + 0.42 + i * 0.36, 0, 0.3, 0.34, 2.3, if i % 2 == 0 then "#9C6538" else "#8A5630", 0, 0, 0, FIXO)
		c:bloco(0, y + 0.42 + i * 0.36, 1, 2.3, 0.34, 0.3, if i % 2 == 0 then "#8A5630" else "#9C6538", 0, 0, 0, FIXO)
		c:par("bloco", 0.78, y + 0.42 + i * 0.36, -1, 0.7, 0.34, 0.3, if i % 2 == 0 then "#8A5630" else "#9C6538", 0, 0, 0, FIXO)
	end
	c:bloco(0, y + 0.85, -0.95, 0.9, 1.4, 0.1, "#FFD98A", 0, 0, 0, { Fixo = true, Mat = NEON })
	for _, l in { 1, -1 } do -- telhado com neve
		c:bloco(0.78 * l, y + 2.18, 0, 2.1, 0.2, 3.1, "#6E4224", 0, 0, -38 * l, FIXO)
		c:bloco(0.8 * l, y + 2.34, 0, 2.1, 0.24, 3.2, "#FFFFFF", 0, 0, -38 * l, FIXO)
		if c.Q >= 2 then
			for i = 0, 4 do -- pingentes de gelo
				c:peca("cunha", V3(0.16, 0.5 - (i % 2) * 0.16, 0.24), CF(1.62 * l, y + 1.42, -1.2 + i * 0.6) * ANG(pi, 0, 0), "#D9F3FF", FIXO)
			end
			c:peca("bloco", V3(0.3, 0.4, 0.3), CF(1.35 * l, y + 0.95, -1.35), "#FFC93C", { Fixo = true, Mat = NEON })
			c:bloco(1.35 * l, y + 1.2, -1.35, 0.4, 0.1, 0.4, "#3A2416", 0, 0, 0, FIXO)
		end
		c:triangulo(CF(0, y + 1.7, 1.05 * l), 2.1, 0.85, 0.2, "#8A5630", FIXO)
	end
	c:bloco(0, y + 2.82, 0, 0.5, 0.24, 3.24, "#FFFFFF", 0, 0, 0, FIXO)
	c:bloco(0.6, y + 2.9, 0.6, 0.4, 0.9, 0.4, "#9AA3AE", 0, 0, 0, FIXO)
end

-- Placas de armadura dourada sobre as costas.
function X.armadura(c)
	local d = c.Dorso
	for i = -1, 2 do
		local z = d.Z + i * 0.85
		c:vol(d.X, d.Y + 0.08 - math.abs(i) * 0.08, z, 1.9 - math.abs(i) * 0.2, 0.4, 0.9, "#FFC93C", 10, 0, 0, OURO)
		c:triangulo(CF(d.X, d.Y + 0.2 - math.abs(i) * 0.08, z) * ANG(rad(16), 0, 0) * ANG(0, pi / 2, 0), 0.6, 0.8, 0.26, "#FFF2B8", OURO)
	end
end

-- Correntes e cracas de quem passou séculos no fundo.
function X.cracas(c)
	local d = c.Dorso
	for i, q in { { 0.6, -0.1, -0.4 }, { -0.7, -0.15, 0.3 }, { 0.3, 0, 0.9 }, { -0.4, 0, -0.9 }, { 0.9, -0.3, 0.5 } } do
		if c.Q >= 2 or i <= 2 then
			local cf = CF(d.X + q[1], d.Y + q[2], d.Z + q[3]) * ANG(rad(q[3] * 14), 0, rad(-q[1] * 28))
			c:disco(cf, 0.62, 0.3, "#D9D2C0", FIXO)
			c:disco(cf * CF(0, 0.12, 0), 0.4, 0.26, "#EFE9DA", FIXO)
			c:disco(cf * CF(0, 0.2, 0), 0.2, 0.14, "#3A3440", FIXO)
		end
	end
end

for nome in F.Particulas do
	X["fx_" .. nome] = function(c)
		c:particula(nome, c.D.fx1 or c.D.c3 or c.D.c1, c.D.fx2)
	end
end

-- Veste uma lista de acessórios na junta atual.
function F.Ctx:vestir(lista, topo: Vector3)
	for _, nome in lista or {} do
		local fn = X[nome]
		assert(fn, "acessório desconhecido: " .. nome)
		fn(self, topo)
	end
end

return X
