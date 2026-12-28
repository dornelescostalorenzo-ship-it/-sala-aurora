--!native
--!nonstrict
-- Bichos de quatro patas: vaca, cavalo, ovelha, bode, capivara, coelho, urso, elefante, cão, gato.
local Escultor = require(script.Parent.Escultor)
local Malha, Forma, Tinta = Escultor.Malha, Escultor.Forma, Escultor.Malha.Tinta

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, abs, max, min, floor, rad = math.sin, math.cos, math.pi, math.abs, math.max, math.min, math.floor, math.rad
local tom, cor, mist = Tinta.Tom, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local ruido = math.noise

local function suave(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- pelagem: costas, barriga e desenho (manchas ou listras) com bordas irregulares
local function pelagem(e, d, o)
	o = o or {}
	local c1, c2 = cor(o.C1 or d.c1), cor(o.C2 or d.c2 or d.c1)
	local man, lis = d.manchas and cor(d.manchas), d.listras and cor(d.listras)
	local escuro = tom(c1, -0.22)
	local seed = #d.c1 * 7.3 + (o.Semente or 0)
	return function(p, n, s, f)
		local g = ruido(p.x * 1.1 + seed, p.y * 1.1, p.z * 1.1) * 0.35
		local k = suave(-0.05, -0.62, n.y + g)
		local c = mist(c1, c2, k)
		if n.y > 0.35 then
			c = mist(c, escuro, suave(0.35, 1, n.y + g) * (o.Dorso or 0.5))
		end
		if man and ruido(p.x * 0.62 + seed + 3, p.y * 0.62 + 9, p.z * 0.62 + (if p.x > 0 then 5 else 0)) > (o.Corte or 0.13) then
			c = man
		elseif lis then
			local w = sin(p.z * 4.2 + abs(p.y) * 1.3 + g * 3)
			if w > 0.55 and n.y > -0.35 then
				c = lis
			end
		end
		return c
	end
end

-- CABEÇAS ------------------------------------------------------------------------------------------------------------------
local Cabecas = {}

local K = Escultor.Escalar
local PERFIL = Escultor.PERFIL
local PRETO = cor("#1B1620")

-- argola, coleira e outros enfeites pequenos ficam perto de quem usa
local function narinas(e, x: number, y: number, z: number, r: number, c, dir: vector?)
	if e.Q < 1 then
		return
	end
	for _, l in { 1, -1 } do
		local d = unit(vec((dir and dir.x or 0.35) * l, dir and dir.y or 0.12, dir and dir.z or -1))
		local q = Malha.Apoiar(vec(x * l, y, z), d, Y)
		e:M():Bola(q, r, r * 0.35, r * 0.72, cor(c), { U = e:N(10, 6), V = e:N(6, 4) })
		if e.Q >= 3 then
			e:M():Toro(q, r * 0.94, r * 0.17, 14, 5, tom(cor(c), 0.2))
		end
	end
end

local function chifreCurvo(e, l: number, k: number, pts, r0: number, r1: number, n: number, c, ponta)
	e:Gomos(vec(pts[1][1] * l, pts[1][2], pts[1][3]) * k, vec(pts[2][1] * l, pts[2][2], pts[2][3]) * k, vec(pts[3][1] * l, pts[3][2], pts[3][3]) * k, vec(pts[4][1] * l, pts[4][2], pts[4][3]) * k, n, r0 * k, r1 * k, c, nil, { Ponta = ponta, Lados = 10, Abre = 1.12, Expo = 1.1 })
end

-- VACA, TOURO
function Cabecas.vaca(e, d, k, corFn)
	local nariz = cor(d.nariz or "#F7B5B0")
	local c1, c2 = cor(d.c1), cor(d.c2 or d.c1)
	local bravo = d.chifre == "touro"
	local cranio = Forma.Nova(K(k, {
		{ 0, -0.3, -1.5, 0.5, 0.4, 0.36, 2.4 },
		{ 0, -0.16, -1.15, 0.54, 0.5, 0.48, 2.4 },
		{ 0, 0.06, -0.7, 0.66, 0.62, 0.58, 2.4 },
		{ 0, 0.2, -0.2, 0.78, 0.72, 0.68, 2.3 },
		{ 0, 0.14, 0.25, 0.68, 0.64, 0.64, 2.2 },
		{ 0, 0.05, 0.55, 0.44, 0.42, 0.44, 2 },
	}))
	e:Cobrir(cranio, "mosaico", 0.17 * k, function(p, n, s, f)
		if d.manchas and abs(p.x) < (0.13 + 0.05 * sin(p.z * 5)) * k and n.y > 0.1 then
			return c2
		end
		return corFn(p, n, s, f)
	end, { Mat = "Leather" })
	local foc = Forma.Nova(K(k, {
		{ 0, -0.36, -1.9, 0.44, 0.24, 0.28, 2.6 },
		{ 0, -0.33, -1.68, 0.63, 0.4, 0.4, 2.7 },
		{ 0, -0.28, -1.36, 0.58, 0.43, 0.42, 2.5 },
	}), { Capa0 = 0.55, Capa1 = 0.05 })
	e:Cobrir(foc, "mosaico", 0.15 * k, nariz, { Var = 0.05, Mat = "Leather" })
	narinas(e, 0.27 * k, -0.24 * k, -2.02 * k, 0.13 * k, tom(nariz, -0.62), vec(0.4, 0.3, -1))
	e:Risco(foc, { { 0.7, 0.3 }, { 0.42, 0.34 }, { 0.2, 0.42 }, { 0.16, 0.5 }, { 0.2, 0.58 }, { 0.42, 0.66 }, { 0.7, 0.7 } }, 0.045 * k, tom(nariz, -0.55))
	e:OlhosEm(cranio, 0.5, 0.155, 0.215 * k, { Frente = 0.5, Pele = tom(c1, -0.12), Salta = 0.4, Tam = 46 })
	-- orelhas de folha, caídas para os lados
	for _, l in { 1, -1 } do
		e:Orelha(vec(0.66 * l, 0.5, 0.02) * k, vec(l, -0.12, 0.12), vec(0.1 * l, -0.35, -1), 1.02 * k, 0.6 * k, if d.manchas then cor(d.manchas) else tom(c1, -0.1), d.nariz and tom(nariz, -0.15) or "#F7B5B0", { Curva = -0.12, Tufo = c2, Mat = "Leather" })
	end
	local cc = d.chifreCor or "#EADFC6"
	for _, l in { 1, -1 } do
		if bravo then
			e:M():Toro(Malha.Apoiar(vec(0.5 * l, 0.72, 0.05) * k, vec(l, 0.35, 0)), 0.19 * k, 0.07 * k, e:N(14), e:N(6, 4), tom(c1, -0.35))
			chifreCurvo(e, l, k, { { 0.46, 0.7, 0.05 }, { 1.3, 0.85, 0.1 }, { 1.95, 0.95, -0.75 }, { 1.55, 1.75, -1.2 } }, 0.21, 0.035, 20, cc, "#FFF6DE")
		elseif d.chifre then
			chifreCurvo(e, l, k, { { 0.36, 0.76, 0 }, { 0.75, 0.95, 0 }, { 0.98, 1.2, -0.08 }, { 0.78, 1.58, -0.18 } }, 0.15, 0.03, 13, cc, "#FFFFFF")
		end
	end
	-- topete
	e:Mecha(vec(0, 0.86, -0.28) * k, vec(0, -0.12, -1), 16, 0.62 * k, 0.24 * k, { d.jubaCor or (if d.manchas then d.c2 else tom(c1, -0.2)), d.jubaCor2 or (if d.manchas then d.c1 else c1) }, { Abre = 0.8, Raio = 0.24 * k })
	if bravo then
		-- argola de ouro no focinho
		e:M("Metal"):Toro(Malha.Girado(vec(0, -0.56, -2.0) * k, 72, 0, 0), 0.2 * k, 0.042 * k, e:N(22), e:N(8, 4), cor("#FFC93C"))
	else
		-- coleira com sininho
		local cq = Malha.Girado(vec(0, -0.12, 0.42) * k, 66, 0, 0)
		e:M("Leather"):Toro(cq, 0.72 * k, 0.085 * k, e:N(26), e:N(6, 4), function(t)
			return tom(cor(d.c3), if floor(t * 26) % 2 == 0 then -0.1 else 0.06)
		end, { Alto = 1.5 })
		local s = vec(0, -0.92, 0.02) * k
		e:M("Metal"):Torno({ s, X, Y, Z }, { { 0.001, 0.02 * k }, { 0.23 * k, 0 }, { 0.25 * k, 0.05 * k }, { 0.19 * k, 0.16 * k }, { 0.16 * k, 0.32 * k }, { 0.08 * k, 0.4 * k }, { 0.001, 0.42 * k } }, e:N(16, 6), cor("#FFC93C"))
		e:M("Metal"):Bola({ s - Y * 0.03 * k, X, Y, Z }, 0.075 * k, 0.075 * k, 0.075 * k, cor("#8A5A12"), { U = 8, V = 6 })
	end
	return cranio, { Topo = vec(0, 0.84, 0.02) * k, R = 0.72 * k, Centro = vec(0, 0.05, -0.55) * k, Raio = 1.35 * k }
end

-- CAVALO: pescoço arqueado, cabeça comprida, crina em duas cores
function Cabecas.cavalo(e, d, k, corFn)
	local c1, c2 = cor(d.c1), cor(d.c2 or d.c1)
	local pesc = Forma.Nova(K(k, {
		{ 0, -0.55, 0.35, 0.66, 0.85, 1.0 },
		{ 0, 0.15, 0.02, 0.54, 0.72, 0.76 },
		{ 0, 0.9, -0.34, 0.42, 0.55, 0.52 },
		{ 0, 1.5, -0.62, 0.36, 0.42, 0.4 },
	}), { Cima = vec(0, 0.3, 1), Capa0 = 0.2, Capa1 = 0.6 })
	e:Cobrir(pesc, "mosaico", 0.17 * k, corFn, { Mat = "Leather" })
	local cab = Forma.Nova(K(k, {
		{ 0, 1.56, -0.36, 0.32, 0.32, 0.36, 2.1 },
		{ 0, 1.58, -0.76, 0.43, 0.42, 0.56, 2.2 },
		{ 0, 1.38, -1.24, 0.39, 0.37, 0.47, 2.3 },
		{ 0, 1.08, -1.74, 0.29, 0.29, 0.31, 2.4 },
		{ 0, 0.88, -2.08, 0.31, 0.27, 0.28, 2.5 },
		{ 0, 0.79, -2.26, 0.26, 0.21, 0.23, 2.4 },
	}))
	local foc = mist(c2, cor(d.jubaCor2 or d.c3), 0.25)
	e:Cobrir(cab, "mosaico", 0.145 * k, function(p, n, s, f)
		if s > 0.76 then
			return foc
		end
		return corFn(p, n, s, f)
	end, { Mat = "Leather" })
	narinas(e, 0.17 * k, 0.9 * k, -2.42 * k, 0.085 * k, tom(foc, -0.6), vec(0.75, 0.25, -1))
	e:Risco(cab, { { 0.74, 0.31 }, { 0.86, 0.34 }, { 0.95, 0.4 }, { 0.975, 0.5 }, { 0.95, 0.6 }, { 0.86, 0.66 }, { 0.74, 0.69 } }, 0.035 * k, tom(foc, -0.5))
	e:OlhosEm(cab, 0.33, 0.2, 0.185 * k, { Frente = 0.34, Pele = tom(c1, -0.14), Salta = 0.4, Tam = 48 })
	for _, l in { 1, -1 } do
		e:Orelha(vec(0.2 * l, 1.88, -0.52) * k, vec(0.22 * l, 1, 0.05), vec(0.3 * l, 0, -1), 0.52 * k, 0.28 * k, c1, d.jubaCor2 or "#F7B5B0", { Mat = "Leather" })
	end
	-- crina
	local j1, j2 = cor(d.jubaCor or d.c3), cor(d.jubaCor2 or d.jubaCor or d.c3)
	local M, rnd = e:M(if d.olhar == "brilho" then "Neon" else "Fabric"), e.rnd
	local n = e:N(17, 6)
	for i = 0, n do
		local s = 1 - i / n * 0.9
		local p = pesc:Pele(s, 0)
		for lad = -1, 1 do
			for c = 1, if e.Q >= 3 then 2 else 1 do
				local f = unit(vec(lad * rnd(0.55, 0.9) + rnd(-0.1, 0.1), if lad == 0 then 0.5 else rnd(-0.75, -0.35), rnd(0.45, 0.9)))
				local no = unit(vec(lad * 0.9, 0.6, 0.35))
				no = unit(no - f * dot(no, f))
				local cr = Tinta.Varia(if (i + lad + c) % 2 == 0 then j1 else j2, rnd(), rnd(), 0.1)
				local L = k * rnd(0.62, 0.95) * (0.75 + 0.35 * sin((1 - s) * pi))
				M:Lasca(p + vec(lad * 0.06 * k, -0.03 * k, rnd(-0.05, 0.05) * k), f, no, L, k * rnd(0.24, 0.36), k * 0.07, -L * 0.22, tom(cr, -0.16), tom(cr, 0.15), e.Q < 3)
			end
		end
	end
	-- franja
	e:Mecha(vec(0, 1.94, -0.62) * k, vec(0, 0.05, -1), 13, 0.72 * k, 0.24 * k, { j1, j2 }, { Abre = 0.55, Raio = 0.15 * k, Mat = if d.olhar == "brilho" then "Neon" else nil })
	if d.chifre == "unicornio" then
		-- chifre torcido de ouro com fita de luz
		local a, b = vec(0, 1.94, -0.92) * k, vec(0, 3.25, -1.5) * k
		local pts = {}
		for i = 0, e:N(26, 8) do
			pts[i + 1] = a + (b - a) * (i / e:N(26, 8))
		end
		e:M("Metal"):Tubo(pts, function(t)
			return k * (0.155 * (1 - t) + 0.012)
		end, function(t, an, i)
			return tom(cor("#FFD34D"), if (floor(an * 8) + i) % 3 == 0 then 0.45 else -0.02)
		end, { Gomos = true, Lados = e:N(10, 5), Abre = 1.16, Torce = 1.5 })
	end
	return cab, { Topo = vec(0, 1.98, -0.6) * k, R = 0.42 * k, Centro = vec(0, 1.3, -1.15) * k, Raio = 1.25 * k, K = 0.62 }
end

-- OVELHA, BODE
function Cabecas.ovelha(e, d, k, corFn)
	local cara = cor(d.cara or d.pele or d.c2)
	local cranio = Forma.Nova(K(k, {
		{ 0, -0.34, -1.3, 0.32, 0.24, 0.26, 2.3 },
		{ 0, -0.26, -1.1, 0.42, 0.36, 0.35, 2.3 },
		{ 0, -0.06, -0.74, 0.53, 0.5, 0.47, 2.2 },
		{ 0, 0.12, -0.35, 0.62, 0.58, 0.54, 2.1 },
		{ 0, 0.14, 0.1, 0.6, 0.56, 0.54, 2 },
		{ 0, 0.05, 0.45, 0.42, 0.4, 0.42, 2 },
	}))
	local claro = mist(cara, cor("#FFFFFF"), 0.28)
	e:Cobrir(cranio, "mosaico", 0.15 * k, function(p, n, s)
		return if s < 0.2 then claro elseif d.chifre and s > 0.62 then corFn(p, n, s, 0) else cara
	end, { Var = 0.06, Mat = "Leather" })
	narinas(e, 0.1 * k, -0.2 * k, -1.45 * k, 0.055 * k, tom(cara, -0.6), vec(0.5, 0.35, -1))
	-- nariz e boca em Y
	e:Risco(cranio, { { 0.05, 0.98 }, { 0.03, 0.75 }, { 0.05, 0.52 } }, 0.028 * k, tom(cara, -0.55))
	e:Risco(cranio, { { 0.24, 0.32 }, { 0.12, 0.4 }, { 0.07, 0.5 }, { 0.12, 0.6 }, { 0.24, 0.68 } }, 0.032 * k, tom(cara, -0.55))
	e:OlhosEm(cranio, 0.48, 0.165, 0.235 * k, { Frente = 0.52, Pele = tom(cara, 0.1), Salta = 0.42, Tam = 48, Pupila = if d.chifre then "barra" else nil })
	for _, l in { 1, -1 } do
		e:Orelha(vec(0.54 * l, 0.36, 0.0) * k, vec(l, -0.28, 0.1), vec(0, -0.3, -1), 0.82 * k, 0.42 * k, cara, "#F2A9A9", { Curva = -0.15, Mat = "Leather" })
	end
	if d.la then
		-- gorro de lã
		local gorro = Forma.Nova(K(k, {
			{ 0, 0.42, -0.7, 0.34, 0.3, 0.2 },
			{ 0, 0.48, -0.3, 0.62, 0.42, 0.3 },
			{ 0, 0.4, 0.15, 0.72, 0.46, 0.5 },
			{ 0, 0.2, 0.55, 0.62, 0.5, 0.62 },
		}))
		e:Cobrir(gorro, "la", 0.26 * k, cor(d.la))
	end
	if d.chifre == "bode" then
		for _, l in { 1, -1 } do
			chifreCurvo(e, l, k, { { 0.24, 0.6, -0.12 }, { 0.42, 1.55, 0.05 }, { 0.75, 1.7, 1.0 }, { 0.98, 0.72, 1.12 } }, 0.2, 0.05, 26, d.chifreCor or "#8A7250", "#D9C29A")
		end
		e:Mecha(vec(0, 0.62, -0.38) * k, vec(0, 0.1, -1), 14, 0.5 * k, 0.2 * k, { d.c1, d.c2 }, { Abre = 0.8, Raio = 0.2 * k })
	end
	if d.barba then
		e:Mecha(vec(0, -0.56, -1.05) * k, vec(0, -1, 0.12), 22, 1.05 * k, 0.24 * k, { d.barba, d.c2 }, { Abre = 0.34, Raio = 0.2 * k, Curva = -0.05 })
	end
	return cranio, { Topo = vec(0, if d.la then 0.92 else 0.7, 0) * k, R = 0.66 * k, Centro = vec(0, 0.02, -0.55) * k, Raio = 1.1 * k }
end

-- CAPIVARA: caixa simpática
function Cabecas.capivara(e, d, k, corFn)
	local c1, c2 = cor(d.c1), cor(d.c2)
	local cranio = Forma.Nova(K(k, {
		{ 0, -0.12, -1.66, 0.42, 0.42, 0.42, 3 },
		{ 0, -0.08, -1.46, 0.55, 0.56, 0.52, 3.2 },
		{ 0, 0, -1.0, 0.61, 0.64, 0.58, 3.2 },
		{ 0, 0.06, -0.45, 0.67, 0.68, 0.62, 3 },
		{ 0, 0.06, 0.1, 0.65, 0.62, 0.62, 2.6 },
		{ 0, 0, 0.5, 0.52, 0.48, 0.52, 2.2 },
	}), { Capa0 = 0.35 })
	e:Cobrir(cranio, "pelo", 0.21 * k, function(p, n, s, f)
		if s < 0.17 then
			return tom(c1, -0.18)
		end
		return corFn(p, n, s, f)
	end, { Comp = 1.75, Larg = 1.1, Cai = 0.2, Ergue = 0.12, Bagunca = 0.2, Alt = 0.2, Var = 0.1, De = 0.05 })
	-- focinho largo e escuro
	local fz = tom(c1, -0.52)
	local nariz = Forma.Nova(K(k, { { 0, 0.14, -1.85, 0.33, 0.17, 0.2, 3 }, { 0, 0.16, -1.72, 0.45, 0.28, 0.27, 3 }, { 0, 0.17, -1.5, 0.46, 0.36, 0.3, 3 } }), { Capa0 = 0.35 })
	e:Cobrir(nariz, "mosaico", 0.11 * k, fz, { Var = 0.08, Mat = "Leather", Folga = 0.05 })
	narinas(e, 0.2 * k, 0.16 * k, -1.91 * k, 0.085 * k, "#120C10", vec(0.4, 0.15, -1))
	e:Risco(cranio, { { 0.44, 0.33 }, { 0.26, 0.35 }, { 0.13, 0.4 }, { 0.09, 0.5 }, { 0.13, 0.6 }, { 0.26, 0.65 }, { 0.44, 0.67 } }, 0.045 * k, tom(c1, -0.62), { Sobe = 0.06 * k })
	e:M():Tubo({ vec(0, -0.1, -1.92) * k, vec(0, -0.3, -1.93) * k }, 0.03 * k, tom(c1, -0.62), { Lados = 5 })
	if e.Q >= 2 then
		for _, l in { 1, -1 } do
			e:M():Caixa({ vec(0.075 * l, -0.38, -1.84) * k, X, Y, Z }, 0.13 * k, 0.2 * k, 0.07 * k, cor("#FFF3D6"), 0.025 * k)
		end
	end
	e:OlhosEm(cranio, 0.6, 0.128, 0.19 * k, { Frente = 0.42, Pele = tom(c1, -0.22), Salta = 0.62, Tam = 50 })
	for _, l in { 1, -1 } do
		e:Orelha(vec(0.46 * l, 0.6, 0.16) * k, vec(0.55 * l, 1, 0.1), vec(0.35 * l, 0, -1), 0.4 * k, 0.4 * k, tom(c1, -0.22), tom(c1, -0.5), { Perfil = PERFIL.redonda, Mat = "Leather" })
	end
	e:Bigodes(0.42 * k, -0.18 * k, -1.5 * k, 0.55 * k, tom(c2, 0.35), 4)
	return cranio, { Topo = vec(0, 0.7, 0.12) * k, R = 0.66 * k, Centro = vec(0, 0.02, -0.62) * k, Raio = 1.32 * k }
end

-- COELHO
function Cabecas.coelho(e, d, k, corFn)
	local c1, c2 = cor(d.c1), cor(d.c2)
	local rosa = cor(d.c3)
	local cranio = Forma.Nova(K(k, {
		{ 0, -0.16, -1.05, 0.34, 0.3, 0.3 },
		{ 0, -0.06, -0.8, 0.58, 0.48, 0.48 },
		{ 0, 0.08, -0.35, 0.76, 0.72, 0.64 },
		{ 0, 0.12, 0.1, 0.72, 0.7, 0.62 },
		{ 0, 0.02, 0.45, 0.46, 0.44, 0.44 },
	}))
	e:Cobrir(cranio, "pelo", 0.19 * k, corFn, { Comp = 2, Larg = 1.15, Cai = 0.2, Ergue = 0.16, Alt = 0.24, Var = 0.07 })
	for _, l in { 1, -1 } do
		-- bochechas fofas e orelhas compridas
		local boch = Forma.Nova(K(k, { { 0.24 * l, -0.24, -1.12, 0.16, 0.16, 0.16 }, { 0.32 * l, -0.22, -0.92, 0.3, 0.26, 0.26 }, { 0.4 * l, -0.18, -0.64, 0.26, 0.24, 0.24 } }))
		e:Cobrir(boch, "pelo", 0.15 * k, c2, { Comp = 1.8, Larg = 1.1, Cai = 0.15, Ergue = 0.2, Alt = 0.24, Var = 0.05 })
		e:Orelha(vec(0.32 * l, 0.66, 0.02) * k, vec(0.24 * l, 1, 0.12), vec(0.22 * l, 0.1, -1), 1.75 * k, 0.56 * k, c1, tom(rosa, 0.4), { Perfil = PERFIL.coelho, Curva = 0.05, Concha = 0.3, Mat = "Fabric" })
	end
	e:M():Pedra(Malha.Apoiar(vec(0, -0.02, -1.24) * k, unit(vec(0, 0.5, -1)), Y), 0.13 * k, 0.07 * k, 0.09 * k, rosa, 0, e.rnd, true)
	e:M():Tubo({ vec(0, -0.08, -1.28) * k, vec(0, -0.24, -1.27) * k }, 0.022 * k, tom(rosa, -0.5), { Lados = 5 })
	for _, l in { 1, -1 } do
		e:M():Caixa({ vec(0.07 * l, -0.38, -1.2) * k, X, Y, Z }, 0.12 * k, 0.24 * k, 0.06 * k, cor("#FFFFFF"), 0.02 * k)
	end
	e:OlhosEm(cranio, 0.46, 0.17, 0.225 * k, { Frente = 0.42, Pele = tom(c1, -0.06), Salta = 0.45, Tam = 50 })
	e:Bigodes(0.4 * k, -0.14 * k, -1.1 * k, 0.75 * k, "#FFFFFF", 3)
	if d.chifre == "coral" then
		-- galhada de coral com pontas claras
		local cc = cor(d.chifreCor or "#FF7A5C")
		local M, rnd = e:M("Slate"), e.rnd
		local function galho(p: vector, dir: vector, comp: number, r: number, nivel: number)
			local pts = Malha.Bezier(p, p + dir * comp * 0.35, p + dir * comp * 0.7 + Y * comp * 0.1, p + dir * comp + Y * comp * 0.2, e:N(5, 2))
			M:Tubo(pts, function(t)
				return r * (1 - t * 0.4)
			end, function(t)
				return tom(cc, -0.12 + t * 0.2 + rnd(-0.05, 0.05))
			end, { Lados = e:N(7, 4), Bico = r * 0.5 })
			local q = pts[#pts]
			if nivel > 0 then
				local lado = unit(cross(dir, vec(0.3, 0, 1)))
				for i = 1, if nivel > 1 then 3 else 2 do
					galho(pts[max(1, #pts - i + 1)], unit(dir + lado * (i - 1.7) * 0.85 + vec(0, 0.2, (i - 2) * 0.4)), comp * rnd(0.55, 0.72), r * 0.66, nivel - 1)
				end
			else
				e:M():Pedra({ q, X, Y, Z }, r * 0.95, r * 0.95, r * 0.95, tom(cc, 0.5), 0.1, rnd)
			end
		end
		for _, l in { 1, -1 } do
			galho(vec(0.4 * l, 0.7, -0.3) * k, unit(vec(0.75 * l, 1, -0.1)), 0.62 * k, 0.1 * k, if e.Q >= 2 then 2 else 1)
		end
	end
	return cranio, { Topo = vec(0, 0.78, -0.1) * k, R = 0.66 * k, Centro = vec(0, 0.1, -0.3) * k, Raio = 1.05 * k }
end

-- URSO
function Cabecas.urso(e, d, k, corFn)
	local c1, c2 = cor(d.c1), cor(d.c2)
	local cranio = Forma.Nova(K(k, {
		{ 0, 0, -0.8, 0.5, 0.42, 0.44 },
		{ 0, 0.1, -0.5, 0.74, 0.68, 0.64 },
		{ 0, 0.12, 0, 0.84, 0.78, 0.74 },
		{ 0, 0.05, 0.45, 0.62, 0.58, 0.58 },
	}))
	e:Cobrir(cranio, "pelo", 0.2 * k, corFn, { Comp = 2.1, Larg = 1.15, Cai = 0.25, Ergue = 0.18, Alt = 0.26, Var = 0.07 })
	local foc = Forma.Nova(K(k, {
		{ 0, -0.2, -1.36, 0.28, 0.23, 0.24, 2.3 },
		{ 0, -0.17, -1.12, 0.38, 0.32, 0.32, 2.4 },
		{ 0, -0.1, -0.68, 0.48, 0.42, 0.42, 2.3 },
	}))
	e:Cobrir(foc, "mosaico", 0.13 * k, tom(c2, 0.02), { Var = 0.05, Mat = "Fabric" })
	e:M("Leather"):Bola({ vec(0, -0.04, -1.46) * k, X, Y, Z }, 0.2 * k, 0.14 * k, 0.14 * k, function(_, y)
		return tom(PRETO, 0.06 + max(0, y) * 0.25)
	end, { U = e:N(16, 8), V = e:N(9, 5) })
	e:Risco(foc, { { 0.5, 0.33 }, { 0.28, 0.39 }, { 0.17, 0.5 }, { 0.28, 0.61 }, { 0.5, 0.67 } }, 0.036 * k, PRETO)
	e:OlhosEm(cranio, 0.42, 0.115, 0.17 * k, { Frente = 0.6, Pele = tom(c1, -0.12), Salta = 0.5, Tam = 52, Iris = d.iris or "#3A2416" })
	for _, l in { 1, -1 } do
		e:Orelha(vec(0.55 * l, 0.62, 0.02) * k, vec(0.62 * l, 1, 0), vec(0.2 * l, 0, -1), 0.5 * k, 0.56 * k, c1, d.orelhaInt or tom(c1, -0.3), { Perfil = PERFIL.redonda, Tufo = c2, Mat = "Fabric" })
	end
	return cranio, { Topo = vec(0, 0.92, 0.12) * k, R = 0.62 * k, Centro = vec(0, 0.05, -0.35) * k, Raio = 1.2 * k }
end

-- CÃO, LOBO, RAPOSA
function Cabecas.cao(e, d, k, corFn)
	local c1, c2 = cor(d.c1), cor(d.c2)
	local mau = d.olhar == "brilho" or d.olhar == "bravo"
	local cranio = Forma.Nova(K(k, {
		{ 0, 0.06, -0.78, 0.44, 0.38, 0.4 },
		{ 0, 0.15, -0.42, 0.7, 0.56, 0.56 },
		{ 0, 0.14, 0.05, 0.72, 0.62, 0.62 },
		{ 0, 0.04, 0.5, 0.5, 0.46, 0.52 },
	}))
	local function pelagemCara(p, n, s, f)
		if n.y < -0.05 or (abs(p.x) > 0.5 * k and p.y < 0.05 * k) then
			return c2
		end
		return corFn(p, n, s, f)
	end
	e:Cobrir(cranio, "pelo", 0.18 * k, pelagemCara, { Comp = 2.2, Larg = 1.1, Cai = 0.18, Ergue = 0.16, Alt = 0.24, Var = 0.1 })
	-- focinho em cunha
	local foc = Forma.Nova(K(k, {
		{ 0, -0.08, -1.68, 0.15, 0.13, 0.1, 2.4 },
		{ 0, -0.04, -1.4, 0.22, 0.2, 0.15, 2.5 },
		{ 0, 0.02, -1.0, 0.33, 0.32, 0.24, 2.5 },
		{ 0, 0.08, -0.55, 0.48, 0.44, 0.36, 2.3 },
	}))
	e:Cobrir(foc, "mosaico", 0.13 * k, function(p, n, s, f)
		return if n.y > 0.25 then corFn(p, n, s, f) else c2
	end, { Var = 0.08, Mat = "Fabric" })
	-- queixo com língua
	local ab = if mau then 0.17 else 0.05
	local queixo = Forma.Nova(K(k, {
		{ 0, -0.26 - ab, -1.5, 0.11, 0.05, 0.08, 2.4 },
		{ 0, -0.25 - ab * 0.8, -1.2, 0.17, 0.07, 0.11, 2.4 },
		{ 0, -0.22 - ab * 0.4, -0.8, 0.25, 0.09, 0.17, 2.3 },
		{ 0, -0.2, -0.45, 0.32, 0.12, 0.24, 2.2 },
	}))
	e:Cobrir(queixo, "mosaico", 0.12 * k, c2, { Var = 0.07, Mat = "Fabric" })
	if e.Q >= 1 then
		e:M():Tubo(Malha.Bezier(vec(0, -0.17 - ab * 0.4, -0.7) * k, vec(0, -0.16 - ab * 0.6, -1) * k, vec(0, -0.16 - ab, -1.3) * k, vec(0.02, -0.24 - ab, -1.52) * k, e:N(8, 3)), function(t)
			return k * 0.05 * (1 - t * 0.3)
		end, cor("#FF6B81"), { Lados = 8, Achata = 2, Liso = true })
	end
	-- dentes de cima e de baixo
	for _, l in { 1, -1 } do
		e:Dentes(7, function(t)
			return vec((0.12 + 0.17 * t) * l, -0.13 + 0.02 * t, -1.56 + 0.9 * t) * k
		end, function()
			return vec(0.05 * l, -1, 0)
		end, 0.034 * k, (if mau then 0.13 else 0.07) * k, "#FFF8E6", function(t)
			return if t < 0.2 then 1.9 else 1
		end)
		if mau then
			e:Dentes(6, function(t)
				return vec((0.08 + 0.13 * t) * l, -0.21 - ab + 0.05 * t, -1.5 + 0.7 * t) * k
			end, function()
				return vec(0.05 * l, 1, 0)
			end, 0.03 * k, 0.11 * k, "#FFF8E6", function(t)
				return if t < 0.22 then 1.6 else 0.9
			end)
		end
	end
	-- nariz
	e:M("Leather"):Bola({ vec(0, 0.0, -1.76) * k, X, Y, Z }, 0.13 * k, 0.105 * k, 0.11 * k, function(_, y)
		return tom(PRETO, 0.05 + max(0, y) * 0.3)
	end, { U = e:N(14, 7), V = e:N(8, 5) })
	e:OlhosEm(cranio, 0.34, 0.13, 0.165 * k, { Frente = 0.55, Pele = tom(c1, -0.25), Salta = 0.42, Tam = 48, Pupila = if d.focinho == "cao" and not mau then "fenda" else nil })
	-- orelhas em ponta com tufos
	for _, l in { 1, -1 } do
		e:Orelha(vec(0.42 * l, 0.52, 0) * k, vec(0.34 * l, 1, 0.08), vec(0.35 * l, 0.05, -1), 0.95 * k, 0.6 * k, c1, d.orelhaInt or c2, { Perfil = PERFIL.ponta, Concha = 0.4, Tufo = c2, Mat = "Fabric" })
	end
	-- bochechas abertas para trás
	for _, l in { 1, -1 } do
		for i = 0, e:N(11) do
			local a = i / e:N(11)
			local p = vec(0.58 * l, 0.12 - a * 0.52, -0.3 + a * 0.12) * k
			local f = unit(vec(0.75 * l, -0.12 - a * 0.7, 0.8))
			local no = unit(vec(l, 0.1, -0.5))
			no = unit(no - f * dot(no, f))
			local c = Tinta.Varia(if i % 2 == 0 then c2 else cor(d.jubaCor or d.c1), e.rnd(), e.rnd(), 0.1)
			e:M("Fabric"):Lasca(p, f, no, k * e.rnd(0.5, 0.72), k * 0.24, k * 0.06, -k * 0.08, tom(c, -0.14), tom(c, 0.12), e.Q < 3)
		end
	end
	if d.jubaCor and e.Q >= 1 then
		-- topete e nuca
		e:Mecha(vec(0, 0.72, -0.1) * k, vec(0, 0.45, 1), 18, 0.85 * k, 0.26 * k, { d.jubaCor, d.jubaCor2 or d.jubaCor }, { Abre = 0.8, Raio = 0.34 * k })
	end
	return cranio, { Topo = vec(0, 0.74, 0) * k, R = 0.62 * k, Centro = vec(0, 0.02, -0.55) * k, Raio = 1.25 * k }
end

-- GATO
function Cabecas.gato(e, d, k, corFn)
	local c1, c2 = cor(d.c1), cor(d.c2)
	local cranio = Forma.Nova(K(k, {
		{ 0, 0, -0.78, 0.46, 0.4, 0.42 },
		{ 0, 0.06, -0.48, 0.76, 0.6, 0.6 },
		{ 0, 0.08, 0, 0.82, 0.7, 0.66 },
		{ 0, 0.02, 0.42, 0.56, 0.5, 0.52 },
	}))
	e:Cobrir(cranio, "pelo", 0.18 * k, function(p, n, s, f)
		if d.listras and n.y > 0.3 and abs(p.x) < 0.34 * k and s < 0.6 and sin(p.x / k * 24) > 0.35 then
			return cor(d.listras)
		end
		return corFn(p, n, s, f)
	end, { Comp = 2, Larg = 1.1, Cai = 0.15, Ergue = 0.15, Alt = 0.22, Var = 0.09 })
	for _, l in { 1, -1 } do
		local foc = Forma.Nova(K(k, { { 0.13 * l, -0.2, -0.98, 0.13, 0.12, 0.12 }, { 0.17 * l, -0.2, -0.84, 0.23, 0.2, 0.2 }, { 0.2 * l, -0.18, -0.6, 0.24, 0.2, 0.2 } }))
		e:Cobrir(foc, "mosaico", 0.09 * k, tom(c2, 0.2), { Var = 0.05, Mat = "Fabric" })
		e:Orelha(vec(0.48 * l, 0.5, -0.02) * k, vec(0.42 * l, 1, 0.05), vec(0.35 * l, 0.05, -1), 0.8 * k, 0.68 * k, c1, d.orelhaInt or "#FFB3C1", { Perfil = PERFIL.ponta, Concha = 0.4, Tufo = c2, Mat = "Fabric" })
	end
	local nz = cor(d.c3)
	e:M():Pedra(Malha.Apoiar(vec(0, -0.06, -1.02) * k, unit(vec(0, 0.4, -1)), Y), 0.1 * k, 0.06 * k, 0.075 * k, nz, 0, e.rnd, true)
	e:M():Tubo(Malha.Suave({ vec(-0.24, -0.3, -0.98) * k, vec(-0.12, -0.36, -1.05) * k, vec(0, -0.24, -1.08) * k, vec(0.12, -0.36, -1.05) * k, vec(0.24, -0.3, -0.98) * k }, 3), 0.022 * k, tom(c1, -0.5), { Lados = 5 })
	for _, l in { 1, -1 } do
		e:M():Cone(vec(0.13 * l, -0.34, -1.02) * k, vec(0, -1, -0.05), 0.035 * k, 0.16 * k, cor("#FFFFFF"), nil, 5)
	end
	e:OlhosEm(cranio, 0.4, 0.15, 0.225 * k, { Frente = 0.55, Pele = tom(c1, -0.2), Salta = 0.4, Tam = 54, Pupila = "fenda" })
	e:Bigodes(0.32 * k, -0.18 * k, -0.95 * k, 0.95 * k, tom(c2, 0.5), 3)
	return cranio, { Topo = vec(0, 0.78, -0.05) * k, R = 0.7 * k, Centro = vec(0, 0.02, -0.25) * k, Raio = 1.12 * k }
end

local function elefante(e, d, k, pele)
	local c1 = cor(d.cara or d.c1)
	local escuro, claro = tom(c1, -0.28), tom(c1, 0.16)
	local cranio = Forma.Nova({
		{ 0, -0.2 * k, -1.5 * k, 0.42 * k, 0.36 * k, 0.4 * k },
		{ 0, 0.02 * k, -1.24 * k, 0.66 * k, 0.72 * k, 0.6 * k },
		{ 0, 0.2 * k, -0.86 * k, 0.86 * k, 1.04 * k, 0.8 * k },
		{ 0, 0.24 * k, -0.4 * k, 0.94 * k, 1.12 * k, 0.94 * k },
		{ 0, 0.12 * k, 0.1 * k, 0.84 * k, 0.95 * k, 0.9 * k },
		{ 0, 0, 0.4 * k, 0.6 * k, 0.66 * k, 0.7 * k },
	})
	e:Cobrir(cranio, "mosaico", 0.2 * k, function(p, n)
		local g = ruido(p.x * 1.6 + 4, p.y * 1.6, p.z * 1.6)
		return if g > 0.22 then escuro elseif g < -0.24 then claro else c1
	end, { Var = 0.1, Longo = 1.3, Salto = 0.12 })
	-- sobrancelha pesada
	for _, l in { 1, -1 } do
		e:M():Tubo(Malha.Bezier(vec(0.3 * k * l, 0.52 * k, -1.27 * k), vec(0.5 * k * l, 0.68 * k, -1.22 * k), vec(0.74 * k * l, 0.62 * k, -1.02 * k), vec(0.88 * k * l, 0.4 * k, -0.78 * k), e:N(8)), function(t)
			return k * (0.06 + 0.07 * sin(t * pi))
		end, function(t, a, i)
			return tom(escuro, (i % 2) * 0.08)
		end, { Lados = e:N(8, 4) })
	end
	e:OlhosEm(cranio, 0.36, 0.205, 0.2 * k, { Iris = d.iris or "#E6A100", Pele = escuro, Frente = 0.42, Salta = 0.4, Alto = 40, Tam = 46 })
	-- tromba: 28 gomos em S
	local a, b = cor(d.trombaA or tom(c1, -0.16)), cor(d.trombaB or tom(c1, 0.06))
	local p3 = vec(0.1 * k, 0.55 * k, -3.05 * k)
	e:Abrir("Tromba", vec(0, 0, 0), function()
		e:Gomos(vec(0, -0.16 * k, -1.42 * k), vec(0, -1.25 * k, -2.05 * k), vec(0, -1.45 * k, -3.35 * k), p3, 30, 0.45 * k, 0.15 * k, a, b, { Lados = 14, Abre = 1.09, Expo = 0.72, Bico = -0.02, Var = 0.08 })
		-- narinas
		for _, l in { 1, -1 } do
			e:M():Bola({ p3 + vec(0.055 * k * l, 0.0, 0) + unit(vec(0, 2, 0.3)) * 0.02, X, unit(vec(0, 2, 0.3)), Z }, 0.04 * k, 0.03 * k, 0.05 * k, cor("#2A1210"), { U = 8, V = 5 })
		end
	end)
	-- presas em gomos de marfim
	local g = d.presasG or 1
	for _, l in { 1, -1 } do
		local base = vec(0.42 * k * l, -0.42 * k, -1.26 * k)
		e:M():Toro({ base, X, unit(vec(0.2 * l, -0.7, -0.75)), Z }, 0.2 * k, 0.07 * k, e:N(12), e:N(6, 4), escuro)
		e:Gomos(base, vec(0.72 * k * l, -1.05 * k * g, -1.7 * k * g), vec(1.05 * k * l, -1.15 * k * g, -2.75 * k * g), vec(0.62 * k * l, 0.1 * k * g, -3.0 * k * g), 26, 0.2 * k * g ^ 0.5, 0.05 * k, d.marfim or "#EAD9B0", d.marfim2 or "#D6BF90", { Lados = 9, Ponta = "#FFFDF4", Abre = 1.08, Expo = 1.25 })
	end
	-- boca
	e:M():Tubo(Malha.Bezier(vec(-0.36 * k, -0.62 * k, -1.02 * k), vec(-0.2 * k, -0.86 * k, -1.32 * k), vec(0.2 * k, -0.86 * k, -1.32 * k), vec(0.36 * k, -0.62 * k, -1.02 * k), e:N(10)), 0.13 * k, tom(c1, -0.1), { Lados = e:N(8, 4) })
	-- orelhas
	local ot = (d.orelhaT or 1) * 1.25 * k
	local fio, dentro = cor(d.c1), cor(d.orelhaInt or tom(c1, 0.25))
	for _, l in { 1, -1 } do
		e:Abrir(if l == 1 then "OrelhaD" else "OrelhaE", { vec(0.82 * k * l, 0.42 * k, -0.42 * k), X, Y, Z }, function()
			local function base(t)
				return vec(0, (0.5 - t) * ot * 0.95, 0)
			end
			local function ponta(t)
				local ang = rad(62 - t * 150)
				local r = ot * (0.98 + 0.12 * sin(t * pi * 2.2))
				return vec(cos(ang) * r * 0.72 * l, sin(ang) * r * 0.8, r * 0.5 * cos(ang))
			end
			e:Barbatana(base, ponta, dentro, tom(fio, 0.05), { Raios = 9, Grosso = 0.05 * k, Recorte = 0.05, CorRaio = tom(fio, -0.12), Curva = function(t, w)
				return sin(w * pi) * ot * 0.12 + sin(t * 9) * w * ot * 0.03
			end })
			if d.longo then
				-- franja de pelo comprido por cima da orelha
				local M, rnd = e:M("Fabric"), e.rnd
				for i = 1, e:N(46) do
					local t, w = rnd(), rnd(0.1, 1)
					local p = base(t) + (ponta(t) - base(t)) * w + vec(0.05 * k * l, 0, 0)
					local f = unit(vec(l * 0.35, -1, rnd(-0.1, 0.4)))
					local n = unit(vec(l, 0.35, -0.2))
					n = unit(n - f * dot(n, f))
					local c = Tinta.Varia(if rnd() < 0.3 then cor(d.saia or escuro) else c1, rnd(), rnd(), 0.16)
					M:Lasca(p, f, n, k * rnd(0.4, 0.66), k * rnd(0.13, 0.2), k * 0.05, -k * 0.04, tom(c, -0.15), tom(c, 0.12))
				end
			end
		end)
	end
	-- topete
	if d.franja or d.longo then
		local M, rnd = e:M("Fabric"), e.rnd
		local cf = cor(d.franja or d.c1)
		for i = 1, e:N(56) do
			local s, f = rnd(0.36, 0.82), rnd(-0.14, 0.14)
			local p, n = cranio:Pele(s, f)
			local dir = unit(vec((rnd() - 0.5) * 0.9 + n.x * 1.4, -0.1, if s < 0.58 then -1 else 1))
			dir = unit(dir - n * (dot(dir, n) - 0.18))
			local no = unit(n - dir * dot(n, dir))
			local c = Tinta.Varia(if rnd() < 0.35 then cor(d.saia or escuro) else cf, rnd(), rnd(), 0.14)
			M:Lasca(p, dir, no, k * rnd(0.55, 0.95), k * rnd(0.17, 0.27), k * 0.07, -k * 0.16, tom(c, -0.16), tom(c, 0.14))
		end
	end
	return cranio, { Topo = vec(0, 1.32, -0.42) * k, R = 0.95 * k, Centro = vec(0, 0.1, -0.7) * k, Raio = 1.5 * k }
end
Cabecas.elefante = elefante


-- CORPO ----------------------------------------------------------------------------------------------------------------------
-- { y / H, z / L, meia largura / W, para cima / H, para baixo / H, quadratura }
local TRONCO = {
	elefante = { { 0.1, -0.5, 0.36, 0.42, 0.42 }, { 0.1, -0.36, 0.48, 0.52, 0.5 }, { 0.05, -0.08, 0.52, 0.49, 0.55 }, { 0, 0.2, 0.5, 0.46, 0.52 }, { 0.02, 0.42, 0.42, 0.42, 0.43 } },
	vaca = { { 0.06, -0.5, 0.3, 0.38, 0.42, 2.4 }, { 0.06, -0.34, 0.44, 0.46, 0.5, 2.5 }, { 0.02, -0.04, 0.49, 0.45, 0.52, 2.6 }, { 0.02, 0.26, 0.48, 0.46, 0.47, 2.5 }, { 0.04, 0.45, 0.36, 0.4, 0.38, 2.3 } },
	cavalo = { { 0.06, -0.5, 0.3, 0.4, 0.44 }, { 0.05, -0.32, 0.42, 0.46, 0.5 }, { 0.02, -0.02, 0.42, 0.4, 0.46 }, { 0.08, 0.26, 0.44, 0.46, 0.44 }, { 0.08, 0.45, 0.34, 0.4, 0.36 } },
	ovelha = { { 0.04, -0.46, 0.34, 0.4, 0.4 }, { 0.04, -0.28, 0.48, 0.48, 0.48 }, { 0.02, 0, 0.52, 0.5, 0.5 }, { 0.02, 0.26, 0.49, 0.48, 0.47 }, { 0.02, 0.44, 0.36, 0.38, 0.38 } },
	capivara = { { 0.04, -0.5, 0.34, 0.4, 0.4, 2.6 }, { 0.05, -0.34, 0.47, 0.47, 0.47, 2.8 }, { 0.02, 0, 0.5, 0.48, 0.5, 2.8 }, { 0.02, 0.28, 0.5, 0.49, 0.48, 2.6 }, { -0.02, 0.48, 0.4, 0.42, 0.4, 2.3 } },
	coelho = { { 0.02, -0.46, 0.3, 0.36, 0.36 }, { 0, -0.28, 0.42, 0.42, 0.42 }, { 0.04, 0.06, 0.5, 0.5, 0.48 }, { 0.08, 0.3, 0.5, 0.54, 0.5 }, { 0.02, 0.46, 0.36, 0.4, 0.38 } },
	urso = { { 0.06, -0.5, 0.36, 0.42, 0.42 }, { 0.1, -0.32, 0.5, 0.52, 0.5 }, { 0.04, 0, 0.52, 0.48, 0.52 }, { 0.02, 0.28, 0.5, 0.47, 0.5 }, { 0, 0.46, 0.38, 0.4, 0.4 } },
	cao = { { 0.1, -0.5, 0.3, 0.4, 0.42 }, { 0.08, -0.32, 0.45, 0.48, 0.52 }, { 0.06, -0.02, 0.4, 0.4, 0.42 }, { 0.08, 0.26, 0.4, 0.4, 0.36 }, { 0.08, 0.46, 0.3, 0.33, 0.32 } },
	gato = { { 0.08, -0.5, 0.3, 0.38, 0.4 }, { 0.06, -0.32, 0.42, 0.44, 0.46 }, { 0.04, 0, 0.41, 0.41, 0.42 }, { 0.06, 0.28, 0.42, 0.42, 0.38 }, { 0.06, 0.46, 0.32, 0.34, 0.33 } },
}
local TEXTURA = { ovelha = "pelo", capivara = "pelo", coelho = "pelo", urso = "pelo", cao = "pelo", gato = "pelo" }
-- raio da coxa e da canela (em larguras) e tamanho da cabeça (em alturas)
local PERNA = { elefante = { 0.27, 0.235 }, vaca = { 0.21, 0.115 }, cavalo = { 0.2, 0.095 }, ovelha = { 0.19, 0.1 }, capivara = { 0.2, 0.13 }, coelho = { 0.2, 0.13 }, urso = { 0.25, 0.19 }, cao = { 0.19, 0.105 }, gato = { 0.18, 0.11 } }
local CABECA = { elefante = 0.52, vaca = 0.47, cavalo = 0.47, ovelha = 0.5, capivara = 0.45, coelho = 0.55, urso = 0.47, cao = 0.52, gato = 0.55 }
local UNGULADO = { vaca = true, cavalo = true, ovelha = true }

return function(e, d)
	local L, H, W, P = d.comp or 3.6, d.alt or 2.4, d.larg or 2.2, d.perna or 1.2
	local foc = d.focinho
	local tex = if d.la then "la" else d.tex or TEXTURA[foc] or "mosaico"
	local corFn = pelagem(e, d)
	local longo = d.longo
	local est = {}
	for i, q in TRONCO[foc] do
		est[i] = { 0, q[1] * H, q[2] * L, q[3] * W, q[4] * H, q[5] * H, q[6] }
	end
	local corpo = Forma.Nova(est, { Capa0 = 0.5, Capa1 = 0.7 })
	e.Corpo = corpo
	local saia, alto, neve = d.saia and cor(d.saia), d.alto and cor(d.alto), d.neve and cor(d.neve)
	local rnd = e.rnd
	local function pelo(p, n, s, f)
		local c = corFn(p, n, s, f)
		if saia or alto then
			local r = rnd()
			if saia and (r < 0.3 or p.y < -0.32 * H) then
				c = if r < 0.75 then saia else c
			elseif alto and r > 0.8 then
				c = alto
			end
		end
		if neve and n.y > -0.1 and rnd() < 0.055 then
			return neve, neve
		end
		return c
	end
	local passo = if longo then 0.34 else 0.25
	local op = if longo
		then { Comp = 3.1, Larg = 1.55, Cai = 1.15, Ergue = 0.24, Bagunca = 0.32, Alt = 0.34, Var = 0.16 }
		elseif foc == "capivara" then { Comp = 2.3, Larg = 1.1, Cai = 0.4, Ergue = 0.14, Bagunca = 0.26, Alt = 0.22, Var = 0.12 }
		else { Comp = 2.4, Larg = 1.2, Cai = 0.35, Ergue = 0.17, Alt = 0.26, Var = 0.1 }
	if tex == "la" then
		e:Cobrir(corpo, "la", 0.36, cor(d.la), { Fino = false })
	elseif tex == "pelo" then
		e:Cobrir(corpo, "pelo", passo, pelo, op)
	else
		e:Cobrir(corpo, "mosaico", 0.25, corFn, { Mat = "Leather" })
	end
	-- PERNAS
	local chao = -0.42 * H - P
	local rp = PERNA[foc]
	local tipoPe = if foc == "elefante" then "unhas" elseif UNGULADO[foc] then "casco" else "pata"
	local pernaCor = if tex == "la" then cor(d.pele or d.cara or d.c1) else nil
	for _, q in { { 1, -1, "DF" }, { -1, -1, "EF" }, { 1, 1, "DT" }, { -1, 1, "ET" } } do
		local x, z = q[1] * (0.46 - rp[1] * 0.62) * W, q[2] * 0.32 * L
		e:Abrir("Pata" .. q[3], vec(x, -0.2 * H, z), function()
			local tras = q[2] > 0
			e:Perna(vec(0, 0, 0), vec(0, chao + 0.2 * H, (if tras then 0.02 else -0.02) * L), {
				Raio = rp[1] * W * (if tras and foc ~= "elefante" then 1.18 else 1), Canela = rp[2] * W,
				Joelho = if foc == "elefante" then 0 elseif tras then 0.09 * H else -0.04 * H,
				Pe = tipoPe, CorPe = d.casco or d.c3,
				RaioPe = rp[2] * W * (if tipoPe == "unhas" then 1.1 elseif tipoPe == "casco" then 1.2 else 1.35),
				AltoPe = if foc == "elefante" then 0.42 else 0.34, Dedos = if foc == "elefante" then 5 else 4, TamDedo = 0.5, Leque = 150,
				Tipo = if tex == "la" then "mosaico" else tex, Passo = if tex == "pelo" then passo else 0.2,
				Cor = pernaCor or (if tex == "pelo" then pelo else corFn),
				Pelo = if longo then { Comp = 2.9, Larg = 1.5, Cai = 0.9, Ergue = 0.22, Bagunca = 0.3, Alt = 0.34, Var = 0.16, Ate = 0.86 } elseif tex == "pelo" then { Comp = 2, Larg = 1.15, Cai = 0.5, Ergue = 0.12, Alt = 0.24, Var = 0.1 } else { Mat = "Leather" },
			})
			if foc == "cavalo" and e.Q >= 1 then
				-- pelos caindo sobre o casco
				local c = cor(d.jubaCor2 or d.c2)
				for i = 1, e:N(12) do
					local a = i / e:N(12) * 2 * pi
					local dx, dz = sin(a), cos(a)
					local f = unit(vec(dx * 0.65, -1, dz * 0.65))
					local no = unit(vec(dx, 0.65, dz))
					e:M("Fabric"):Lasca(vec(dx * 0.1 * W, chao + 0.2 * H + 0.55, dz * 0.1 * W), f, no, 0.46, 0.24, 0.05, -0.05, tom(c, -0.12), tom(c, 0.12), e.Q < 3)
				end
			end
			if d.barbatanas and e.Q >= 1 then
				-- barbatana de fora em cada canela
				e:Nadadeira(vec(q[1] * rp[2] * W * 0.8, (chao + 0.2 * H) * 0.58, 0.06), vec(q[1] * 0.75, 0.35, 0.35), vec(0, -0.4, 1), 0.72, 0.62, tom(cor(d.barbatanas), -0.12), d.barbatanas, { Raios = 5 })
			end
		end)
	end
	-- CAUDA
	local fim = est[#est]
	if d.cauda == "peixe" then
		local cc = cor(d.caudaCor or d.c3)
		e:CaudaPeixe(vec(0, 0.02 * H, 0.42 * L), {
			Comp = 0.56 * L, Raio = 0.36 * min(W, H), Sobe = 0.3, Garfo = 0.45, Leque = 1.05, Passo = 0.27,
			Cor = function(p, n, s)
				return mist(corFn(p, n, s, 0), cc, suave(0.02, 0.4, s)), tom(cc, 0.3)
			end,
			C1 = tom(cc, -0.12), C2 = tom(cc, 0.28),
		})
	elseif d.cauda == "felpuda" then
		e:Abrir("Cauda", vec(0, 0.14 * H, 0.47 * L), function()
			local j1, j2 = cor(d.jubaCor or d.c1), cor(d.jubaCor2 or d.c2)
			local rabo = Forma.Nova({ { 0, -0.05, -0.1, 0.16 * W, 0.16 * H, 0.16 * H }, { 0, 0.12 * H, 0.18 * L, 0.24 * W, 0.24 * H, 0.24 * H }, { 0, 0.5 * H, 0.44 * L, 0.32 * W, 0.32 * H, 0.32 * H }, { 0, 1.0 * H, 0.52 * L, 0.24 * W, 0.24 * H, 0.24 * H }, { 0, 1.3 * H, 0.42 * L, 0.06 * W, 0.06 * H, 0.06 * H } })
			e:Cobrir(rabo, "pelo", 0.27, function(p, n, s)
				local c = if s > 0.72 then cor(d.c2) elseif s > 0.4 then (if rnd() < 0.5 then j1 else j2) else corFn(p, n, s, 0)
				return c
			end, { Comp = 3, Larg = 1.25, Cai = 0, Ergue = 0.24, Bagunca = 0.3, Alt = 0.3, Var = 0.12 })
		end)
	elseif d.cauda == "toco" then
		e:Abrir("Cauda", vec(0, 0.14 * H, 0.5 * L), function()
			if tex == "la" then
				e:M("Fabric"):Pedra({ vec(0, 0, 0.12), X, Y, Z }, 0.36, 0.36, 0.36, cor(d.la), 0.08, rnd, true)
			else
				e:Mecha(vec(0, 0, 0), vec(0, if longo then -0.8 else 0.1, 1), if longo then 26 else 18, if longo then 1.2 else 0.55, if longo then 0.34 else 0.24, { d.c1, d.saia or d.c2 or d.c1 }, { Abre = 0.7, Raio = 0.16 })
			end
		end)
	else
		e:Abrir("Cauda", vec(0, 0.22 * H, 0.5 * L), function()
			if foc == "cao" or foc == "gato" or foc == "urso" then
				e:Mecha(vec(0, 0, 0), vec(0, 0.35, 1), 26, 1.3, 0.34, { d.c1, d.c3 }, { Abre = 0.45, Raio = 0.2 })
			else
				local p3 = vec(0, -0.72 * H, 0.32 * L)
				e:M("Leather"):Tubo(Malha.Bezier(vec(0, 0, -0.1), vec(0, 0.15, 0.4), vec(0, -0.1, 0.34 * L), p3, e:N(10, 4)), function(t)
					return 0.13 * (1 - t * 0.5)
				end, tom(cor(d.c1), -0.1), { Lados = e:N(8, 4) })
				e:Mecha(p3, vec(0, -1, 0.1), 16, 0.7, 0.22, { d.jubaCor or d.c3, d.jubaCor2 or tom(cor(d.c1), -0.3) }, { Abre = 0.35, Raio = 0.09 })
			end
		end)
	end
	-- juba do pescoço para lobos, raposas e o minotauro
	if d.jubaCor and foc ~= "cavalo" and e.Q >= 1 then
		local j1, j2 = cor(d.jubaCor), cor(d.jubaCor2 or d.jubaCor)
		local n = e:N(20, 8)
		for cam = 0, if e.Q >= 2 then 2 else 0 do
			for i = 0, n - 1 do
				local a = (i + cam * 0.5) / n * 2 * pi
				local s = 0.13 + cam * 0.055
				local p, no, t = corpo:Pele(s, a / (2 * pi))
				local f = unit(t + no * 0.42 + vec(0, -0.12, 0))
				local nn = unit(no - f * dot(no, f))
				local c = Tinta.Varia(if (i + cam) % 2 == 0 then j1 else j2, rnd(), rnd(), 0.12)
				e:M("Fabric"):Lasca(p - no * 0.05, f, nn, H * rnd(0.34, 0.5), H * rnd(0.15, 0.22), 0.08, -H * 0.05, tom(c, -0.16), tom(c, 0.14), e.Q < 3)
			end
		end
	end
	if d.barbatanas and e.Q >= 1 then
		-- vela no dorso
		e:Abrir("Dorsal", vec(0, 0, 0), function()
			local b = cor(d.barbatanas)
			e:Barbatana(function(t)
				return (corpo:Ponto(0.3 + 0.5 * t, 0)) - Y * 0.06
			end, function(t)
				local p = corpo:Ponto(0.3 + 0.5 * t, 0)
				return p + vec(0, H * (0.12 + 0.36 * sin(pi * min(1, t * 1.1 + 0.05)) ^ 0.8), 0.22 * L * (0.4 + 0.6 * t))
			end, tom(b, -0.16), tom(b, 0.16), { Raios = 9, Grosso = 0.05 })
		end)
	end
	-- CABEÇA (uma ou três)
	local k = H * CABECA[foc]
	local pc = if foc == "cavalo" then vec(0, 0.2 * H, -0.42 * L) elseif foc == "elefante" then vec(0, 0.3 * H, -0.5 * L) else vec(0, 0.36 * H, -0.5 * L - 0.12 * k)
	if (d.cabecas or 1) >= 3 then
		for i, l in { 1, -1 } do
			e:Abrir("Cabeca" .. (i + 1), Malha.Girado(pc + vec(0.5 * W * l, -0.1 * H, 0.1 * L), 0, -42 * l, 0), function()
				Cabecas[foc](e, d, k * 0.86, corFn)
			end)
		end
	end
	e:Abrir("Cabeca", pc, function()
		if foc ~= "elefante" and foc ~= "cavalo" and tex ~= "la" then
			-- pescoço
			local pes = Forma.Nova({ { 0, 0.05 * k, 0.1 * k, 0.6 * k, 0.6 * k, 0.6 * k }, { 0, -0.12 * k, 0.55 * k, 0.72 * k, 0.72 * k, 0.8 * k }, { 0, -0.3 * k, 1.0 * k, 0.8 * k, 0.82 * k, 0.95 * k } })
			e:Cobrir(pes, tex, if tex == "pelo" then passo else 0.22, if tex == "pelo" then pelo else corFn, if tex == "pelo" then op else { Mat = "Leather" })
		end
		local _, info = Cabecas[foc](e, d, k, corFn)
		info.Junta = e.Junta
		e.Cabeca = info
	end)
	e.Chao = chao
	e.Dorso = vec(0, 0.5 * H, 0)
	e.LarguraDorso = 0.42 * W
	e.Gola = { vec(0, 0.12 * H, -0.42 * L), 0.42 * W }
	e.Porte = max(L, H + P) * 0.9
end
