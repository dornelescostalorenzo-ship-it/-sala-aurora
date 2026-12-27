--!native
--!nonstrict
--[[
	Emblemas em malha (ic_<nome>): áreas do mar, climas, mutações e sinais da interface.
	Mesma regra dos Simbolos: caixa de uns 4 x 4, de frente para -Z, legíveis com 34 pixels.
]]
local Malha = require(script.Parent.Parent.Malha)
local Obra = require(script.Parent.Obra)
local Tinta = Malha.Tinta

local vec, unit = vector.create, vector.normalize
local sin, cos, pi, abs, floor = math.sin, math.cos, math.pi, math.abs, math.floor
local tom, cor, mistura = Tinta.Tom, Tinta.De, Tinta.Mistura
local Y, Z = vec(0, 1, 0), vec(0, 0, 1)
local No, Em, por = Obra.No, Obra.Em, Malha.Por

local T = {}
local LISO = "SmoothPlastic"
local function frente(x, y, z, rz)
	return Em(x, y, z, 0, 180, rz or 0)
end
local function fio(o, mat, pts, r, c, lados, extra)
	local op = extra or {}
	op.Lados, op.Fecha = lados or 8, true
	o:De(mat):Tubo(Malha.Suave(pts, 4), r, c, op)
end
local function bola(o, mat, x, y, z, r, c, u, v, ry, rz)
	o:De(mat):Bola(Em(x, y, z), r, ry or r, rz or r, c, { U = u or 14, V = v or 9 })
end
local function agua(o, y, r, c)
	o:De("Glass0"):Torno(Em(0, y, 0), { { 0, 0 }, { r, 0 }, { r * 1.05, 0.14 }, { r * 0.96, 0.3 }, { 0, 0.36 } }, 22, function(t)
		return if t > 0.7 then tom(c, 0.2) else c
	end, { Treme = function(_, j)
		return 1 + 0.05 * sin(j * 1.9)
	end })
end
local function nuvem(o, y, c, k)
	k = k or 1
	for _, b in { { 0, 0.35, 0, 1.05 }, { -1.05, -0.02, 0.1, 0.78 }, { 1.05, 0, 0.05, 0.84 }, { -0.45, 0.62, 0.3, 0.72 }, { 0.62, 0.56, 0.25, 0.7 }, { 0.1, -0.12, -0.4, 0.8 }, { -1.6, -0.22, 0.1, 0.46 }, { 1.66, -0.2, 0.1, 0.5 } } do
		o:De(LISO):Bola(Em(b[1] * k, y + b[2] * k, b[3] * k), b[4] * k, b[4] * 0.9 * k, b[4] * 0.86 * k, function(_, ny)
			return tom(c, 0.2 * ny - 0.02)
		end, { U = 14, V = 9 })
	end
end
local RAIO = { { 0.35, 2 }, { -0.95, -0.12 }, { -0.1, -0.12 }, { -0.5, -2 }, { 1.05, 0.5 }, { 0.16, 0.5 }, { 0.95, 2 } }
local function raio(o, q, k, c)
	local p = {}
	for i, v in RAIO do
		p[#RAIO - i + 1] = { v[1] * k, v[2] * k }
	end
	-- contorno anti-horário
	local area = 0
	for i, a in p do
		local b = p[i % #p + 1]
		area += a[1] * b[2] - b[1] * a[2]
	end
	if area < 0 then
		local r = {}
		for i, v in p do
			r[#p - i + 1] = v
		end
		p = r
	end
	o:De(LISO):Recorte(q, p, 0.62 * k, c, { Chanfro = 0.12 * k, Lado = tom(c, -0.35) })
end
local function floco(o, q, k, c)
	local m = o:De("Glass0")
	for i = 0, 5 do
		local b = No(q, 0, 0, 0, 0, 0, i * 60)
		m:Caixa(No(b, 0, 0.98 * k, 0), 0.26 * k, 1.96 * k, 0.26 * k, c, 0.06 * k)
		for _, s in { -1, 1 } do
			m:Caixa(No(No(b, 0, 1.12 * k, 0, 0, 0, 52 * s), 0, 0.36 * k, 0), 0.2 * k, 0.72 * k, 0.22 * k, tom(c, 0.25), 0.05 * k)
			m:Caixa(No(No(b, 0, 0.58 * k, 0, 0, 0, 52 * s), 0, 0.26 * k, 0), 0.18 * k, 0.52 * k, 0.2 * k, tom(c, 0.12), 0.05 * k)
		end
		m:Cristal(por(b, 0, 1.86 * k, 0), b[3], 0.16 * k, 0.4 * k, tom(c, 0.45), 5)
	end
	m:Cristal(por(q, 0, 0, -0.1 * k), q[4], 0.34 * k, 0.5 * k, tom(c, 0.5), 6)
	m:Cristal(por(q, 0, 0, 0.1 * k), -q[4], 0.34 * k, 0.5 * k, tom(c, 0.5), 6)
end
local function estrelinha(o, x, y, z, r, c, pontas)
	o:De("Neon"):Recorte(frente(x, y, z), Malha.Estrela(pontas or 4, r, r * (if pontas == 5 then 0.46 else 0.24)), 0.1, c)
end

-- ÁREAS -----------------------------------------------------------------------------------------------------------------------
T.ic_recife = function(o)
	o:De("Sand"):Pedra(Em(0, -1.75, 0), 1.9, 0.45, 1.3, cor("#FFE0A4"), 0.06, o.R, true)
	local rosa, lar, rox = cor("#FF4F8A"), cor("#FF9A3C"), cor("#A45CFF")
	-- coral em galhos
	local function galho(p, d, r, h, n)
		local q = p + d * h
		o:De(LISO):Tubo({ p, p + d * h * 0.5 + vec(0.05, 0, 0), q }, function(t)
			return r * (1 - 0.3 * t)
		end, function(t)
			return mistura(rosa, cor("#FFB0CC"), t * (4 - n) / 4)
		end, { Lados = 8, Fecha = true })
		if n > 0 then
			for _, s in { -1, 1 } do
				galho(q, unit(d + vec(0.78 * s, 0.16, 0.26 * s)), r * 0.76, h * 0.74, n - 1)
			end
		else
			bola(o, LISO, q.x, q.y, q.z, r * 0.92, cor("#FFD9E6"), 8, 6)
		end
	end
	galho(vec(0.1, -1.5, 0.15), unit(vec(0.02, 1, 0)), 0.3, 1.2, 3)
	-- esponjas em tubo
	for i, t in { { -1.15, 1.35, 0.3, -9 }, { -0.72, 0.95, 0.25, 6 }, { -1.5, 0.8, 0.22, -20 } } do
		o:De(LISO):Torno(Em(t[1], -1.55, -0.45 + i * 0.12, 0, 0, -t[4]), { { t[3] * 0.8, 0 }, { t[3], t[2] * 0.6 }, { t[3] * 1.24, t[2] }, { t[3] * 1.05, t[2] + 0.06 }, { t[3] * 0.72, t[2] - 0.1 }, { 0, t[2] * 0.5 } }, 12, function(k)
			return if k > 0.75 then cor("#7A3A08") else mistura(lar, cor("#FFD070"), k)
		end)
	end
	-- coral-cérebro
	o:De(LISO):Bola(Em(1.12, -1.45, -0.5), 0.62, 0.5, 0.6, function(x, y, z)
		return if sin(x * 9 + sin(z * 6) * 2 + y * 5) > 0 then rox else tom(rox, 0.4)
	end, { U = 26, V = 14 })
end

T.ic_aberto = function(o)
	agua(o, -1.95, 2, cor("#2E9BFF"))
	-- casco: três seções ligadas
	local casco = {}
	for i = 0, 8 do
		local t = i / 8 * 2 - 1
		local l = 0.72 * (1 - abs(t) ^ 2.6)
		local x, alto = t * 1.75, -0.92 + 0.28 * t * t
		casco[i] = { vec(x, alto, -l), vec(x * 0.94, -1.5, -l * 0.62), vec(x * 0.86, -1.7, 0), vec(x * 0.94, -1.5, l * 0.62), vec(x, alto, l) }
	end
	for i = 0, 7 do
		local a, b = casco[i], casco[i + 1]
		for k = 1, 4 do
			o:De("Wood"):Quad(a[k], b[k], b[k + 1], a[k + 1], if k == 1 or k == 4 then cor("#F0383C") else cor("#FFFFFF"))
		end
		o:De("WoodPlanks"):Quad(a[1], a[5], b[5], b[1], cor("#C98A4C"))
	end
	fio(o, "Wood", { vec(0.1, -1.1, 0), vec(0.1, 0.4, 0), vec(0.1, 2.05, 0) }, 0.085, cor("#8A5430"))
	-- velas enfunadas
	local function vela(a, b, c, fundo, c1, c2)
		local n = 6
		local function P(u, v)
			local p = a + (b - a) * u + (c - a) * v
			local w = u * v * (1 - u - v) * 27
			return p + vec(0, 0, -fundo * w)
		end
		for i = 0, n - 1 do
			for j = 0, n - 1 - i do
				local p, q, r = P(i / n, j / n), P((i + 1) / n, j / n), P(i / n, (j + 1) / n)
				local k = if j % 2 == 0 then c1 else c2
				o:De("Fabric"):Tri(p, r, q, k)
				o:De("Fabric"):Tri(p, q, r, tom(k, -0.12))
				if i + j < n - 1 then
					local s = P((i + 1) / n, (j + 1) / n)
					o:De("Fabric"):Tri(q, r, s, k)
					o:De("Fabric"):Tri(q, s, r, tom(k, -0.12))
				end
			end
		end
	end
	vela(vec(0.2, -0.62, 0), vec(1.62, -0.62, 0), vec(0.2, 1.9, 0), 0.4, cor("#FFFFFF"), cor("#DCEBFF"))
	vela(vec(0, -0.55, 0), vec(-1.4, -0.55, 0), vec(0, 1.6, 0), 0.34, cor("#FFD23F"), cor("#FFE890"))
	o:De("Fabric"):Recorte(frente(-0.22, 2, 0), { { -0.34, 0 }, { 0.36, -0.2 }, { 0.36, 0.2 } }, 0.05, cor("#F0383C"))
end

T.ic_naufragio = function(o)
	local osso = cor("#FFF4DC")
	for _, s in { -1, 1 } do -- ossos cruzados
		local a, b = vec(-1.75 * s, -1.75, 0.35), vec(1.75 * s, 0.15, 0.35)
		o:De(LISO):Tubo({ a, (a + b) * 0.5, b }, 0.22, osso, { Lados = 9, Fecha = true })
		for _, p in { a, b } do
			for _, k in { -1, 1 } do
				bola(o, LISO, p.x + 0.17 * k, p.y + 0.2 * k * (if p.x * s < 0 then -s else -s), p.z, 0.29, osso, 10, 7)
			end
		end
	end
	o:De(LISO):Bola(Em(0, 0.1, 0), 1.28, 1.16, 1.05, function(_, y)
		return tom(osso, 0.06 * y - 0.02)
	end, { U = 24, V = 15 })
	o:De(LISO):Caixa(Em(0, -1.08, -0.18), 1.36, 0.86, 1.1, tom(osso, -0.05), 0.24)
	for _, s in { -1, 1 } do
		o:De(LISO):Bola(Em(0.48 * s, -0.12, -0.86, 0, 0, 10 * s), 0.38, 0.42, 0.28, cor("#1A1026"), { U = 14, V = 9 })
		o:De("Neon"):Bola(Em(0.46 * s, -0.16, -1.1), 0.1, 0.1, 0.08, cor("#FF4C4C"), { U = 8, V = 6 })
	end
	o:De(LISO):Recorte(frente(0, -0.68, -1.02), { { -0.15, -0.14 }, { 0.15, -0.14 }, { 0, 0.2 } }, 0.16, cor("#1A1026"))
	for i = -2, 2 do
		o:De(LISO):Caixa(Em(i * 0.24, -1.26, -0.73), 0.05, 0.4, 0.06, cor("#3A2A30"), 0)
	end
	-- chapéu de pirata
	local pr, ou = cor("#2A2350"), cor("#FFD23F")
	o:De("Fabric"):Recorte(frente(0, 0.62, -0.72, 0), { { -1.95, 0.1 }, { -0.9, -0.12 }, { 0.9, -0.12 }, { 1.95, 0.1 }, { 1.35, 0.62 }, { 0.62, 1.26 }, { 0, 1.46 }, { -0.62, 1.26 }, { -1.35, 0.62 } }, 0.34, pr, { Chanfro = 0.1 })
	o:De("Fabric"):Recorte(frente(0, 0.62, 0.62, 0), { { -1.95, 0.1 }, { -0.9, -0.12 }, { 0.9, -0.12 }, { 1.95, 0.1 }, { 1.35, 0.62 }, { 0.62, 1.1 }, { 0, 1.3 }, { -0.62, 1.1 }, { -1.35, 0.62 } }, 0.34, tom(pr, -0.2), { Chanfro = 0.1 })
	o:De("Fabric"):Bola(Em(0, 0.95, 0), 1.2, 0.8, 0.85, pr, { U = 16, V = 9 })
	fio(o, LISO, { vec(-1.9, 0.78, -0.92), vec(-0.9, 0.52, -0.96), vec(0, 0.5, -0.98), vec(0.9, 0.52, -0.96), vec(1.9, 0.78, -0.92) }, 0.075, ou, 6)
	estrelinha(o, 0, 1.3, -0.94, 0.42, ou, 5)
end

T.ic_gelo = function(o)
	agua(o, -1.95, 2.05, cor("#3FB8F0"))
	local c = cor("#9FE6FF")
	local m = o:De("Glass0")
	for i, p in { { 0, 0, 1.02, 3.5, 0, 0 }, { -1.08, -0.1, 0.72, 2.1, -0.24, -0.06 }, { 1.12, -0.05, 0.78, 2.5, 0.22, -0.04 }, { -0.35, -0.85, 0.6, 1.4, -0.1, -0.3 }, { 0.7, -0.85, 0.5, 1.1, 0.16, -0.36 } } do
		local d = unit(vec(p[5], 1, p[6]))
		m:Cristal(vec(p[1], -1.75, p[2]), d, p[3], p[4], tom(c, (i % 3) * 0.1 - 0.06), 6, o.R)
		-- capuz de neve
		local t = vec(p[1], -1.75, p[2]) + d * p[4]
		o:De("Snow"):Cone(t - d * p[4] * 0.3, d, p[3] * 0.72, p[4] * 0.36, cor("#FFFFFF"), cor("#FFFFFF"), 8)
	end
	for _, p in { { -1.7, 1.2 }, { 1.75, 1.5 }, { -1, 1.9 } } do
		floco(o, frente(p[1], p[2], -0.4), 0.2, cor("#E6FAFF"))
	end
end

T.ic_vulcao = function(o)
	local pedra, lava = cor("#5A3A44"), cor("#FF7A1E")
	o:De("Rock"):Torno(Em(0, -2, 0), { { 0, 0 }, { 2.1, 0 }, { 1.72, 0.5 }, { 1.3, 1.25 }, { 0.98, 2.05 }, { 0.86, 2.4 }, { 0.62, 2.42 }, { 0.5, 2.1 }, { 0, 2.05 } }, 18, function(t, a, _, j)
		return if t > 0.72 then cor("#FFB52E") else tom(pedra, (if j % 2 == 0 then 0.1 else -0.08) - t * 0.1)
	end, { Treme = function(i, j)
		return if i > 1 and i < 6 then 1 + 0.07 * sin(j * 2.4 + i * 1.7) else 1
	end })
	bola(o, "Neon", 0, 0.12, 0, 0.62, cor("#FFD23F"), 12, 6, 0.24)
	for i, a in { -26, 30, 78, 196, 250 } do -- rios de lava
		local r = math.rad(a)
		local d = vec(sin(r), 0, -cos(r))
		local comp = if i % 2 == 0 then 0.75 else 1
		fio(o, "Neon", { d * 0.7 + Y * 0.42, d * 1.06 + Y * 0.02, d * (1.06 + 0.42 * comp) + Y * (-0.95 * comp), d * (1.06 + 0.85 * comp) + Y * (-1.65 * comp) }, function(t)
			return 0.15 + 0.1 * t
		end, lava, 7)
	end
	for _, b in { { 0.05, 1.05, 0.52 }, { 0.5, 1.5, 0.44 }, { -0.42, 1.52, 0.4 }, { 0.1, 1.9, 0.36 } } do
		bola(o, LISO, b[1], b[2], 0.1, b[3], cor("#7A6A80"), 12, 8)
	end
	for _, p in { { -1.05, 1.15, 0.2 }, { 1.15, 1, 0.24 }, { -0.7, 1.95, 0.15 }, { 0.95, 1.9, 0.15 } } do
		o:De("Neon"):Cristal(vec(p[1], p[2], -0.35), unit(vec(p[1], 1, 0)), p[3], p[3] * 2.2, cor("#FFA42E"), 5)
	end
end

T.ic_abismo = function(o)
	local rx = cor("#7A3CF0")
	o:De("Glass0"):Torno(Em(0, -2, 0), { { 0, 0 }, { 2, 0 }, { 2.05, 0.16 }, { 1.3, 0.3 }, { 0, 0.1 } }, 22, function(t)
		return if t > 0.6 then cor("#120A34") else cor("#2A1870")
	end)
	local pts = Malha.Suave({ vec(-0.4, -1.95, 0), vec(-1.15, -0.8, 0), vec(-0.75, 0.6, 0), vec(0.4, 1.5, 0), vec(1.45, 0.95, 0), vec(1.35, -0.1, 0), vec(0.55, -0.3, 0), vec(0.3, 0.35, 0) }, 6)
	o:De(LISO):Tubo(pts, function(t)
		return 0.68 * (1 - t) ^ 0.75 + 0.1
	end, function(t, a)
		return tom(rx, 0.2 * sin(a * 2 * pi) - t * 0.05)
	end, { Lados = 12, Fecha = true })
	-- ventosas na parte de dentro da curva
	local n = #pts
	for i = 3, n - 3, 3 do
		local d = unit(pts[i + 1] - pts[i - 1])
		local dentro = vec(d.y, -d.x, 0)
		local t = (i - 1) / (n - 1)
		local r = 0.68 * (1 - t) ^ 0.75 + 0.1
		local p = pts[i] + unit(dentro + vec(0, 0, -0.9)) * r * 0.95
		o:De(LISO):Toro(Malha.Apoiar(p, unit(dentro + vec(0, 0, -0.9))), r * 0.34, r * 0.13, 12, 6, cor("#FFB6F0"))
	end
	for _, p in { { -1.6, 0.9, 0.16 }, { 0.95, 0.42, 0.13 }, { -1.75, -0.5, 0.11 }, { 1.7, -1, 0.17 }, { -0.1, 1.95, 0.12 } } do
		bola(o, "Neon", p[1], p[2], -0.2, p[3], cor("#6FF6FF"), 9, 6)
	end
end

T.ic_atlantida = function(o)
	local ouro = cor("#FFC93A")
	o:Tridente(frente(0, 0.12, 0), 0.76, ouro, cor("#3FF0C0"))
	fio(o, LISO, { vec(0, 0.4, 0), vec(0, -1, 0), vec(0, -2.1, 0) }, 0.13, ouro, 10)
	for i = 0, 3 do
		o:De(LISO):Toro(Em(0, -0.5 - i * 0.42, 0), 0.17, 0.07, 14, 6, tom(ouro, -0.14))
	end
	-- concha e algas ao pé
	for i = -3, 3 do
		o:De(LISO):Lasca(vec(0, -2, -0.35), unit(vec(i * 0.32, 1, -0.15)), -Z, 1.15 - abs(i) * 0.09, 0.42, 0.14, 0.1, cor("#FF86B4"), cor("#FFE0EE"))
	end
	for _, s in { -1, 1 } do
		fio(o, LISO, { vec(0.9 * s, -2, 0.1), vec(1.3 * s, -1.2, 0.1), vec(1 * s, -0.5, 0.1), vec(1.45 * s, 0.1, 0.1) }, function(t)
			return 0.15 * (1 - t) + 0.05
		end, cor("#2FD08A"), 6, { Achata = 0.4 })
	end
end

T.ic_cosmico = function(o)
	local a, b = cor("#C04CFF"), cor("#FF7AD0")
	local q = Em(0, 0, 0, 18, 0, -20)
	o:De(LISO):Bola(q, 1.35, 1.35, 1.35, function(x, y)
		local f = sin(y * 9 + sin(x * 4) * 0.7)
		return if f > 0.3 then b elseif f > -0.4 then a else cor("#6A2AE0")
	end, { U = 30, V = 22 })
	for i, r in { 1.82, 2.12, 2.4 } do
		o:De(LISO):Toro(q, r, 0.11, 40, 5, if i == 2 then cor("#FFE27A") else cor("#8AF0FF"), { Alto = 0.05 })
	end
	bola(o, LISO, 1.5, 1.45, -0.5, 0.32, cor("#FFE9B0"), 12, 8)
	estrelinha(o, -1.6, 1.5, -0.5, 0.46, cor("#FFFFFF"))
	estrelinha(o, 1.7, -1.5, -0.5, 0.36, cor("#FFF0A0"))
	estrelinha(o, -1.75, -1.3, -0.5, 0.26, cor("#A0F6FF"))
end

T.ic_origem = function(o)
	for i, c in { "#FF5CD6", "#5CF6FF", "#FFE45C" } do
		o:De("Neon"):Toro(Em(0, 0, 0, 74, 0, i * 60), 1.95, 0.07, 44, 6, cor(c))
		local r = math.rad(i * 60 + 24)
		bola(o, "Neon", cos(r) * 1.92, sin(r) * 1.92, -0.2, 0.2, cor(c), 10, 7)
	end
	local cores = { cor("#FF6AD8"), cor("#8A5CFF"), cor("#5CE6FF"), cor("#FFE27A") }
	o:De("Glass0"):Bola(Em(0, 0, 0), 0.98, 0.98, 0.98, function(x, y, z)
		local v = (sin(x * 3 + y * 5) + sin(z * 4 - y * 3) + 2) / 4 * 3
		local i = floor(v)
		return mistura(cores[i + 1], cores[(i + 1) % 4 + 1], v - i)
	end, { U = 26, V = 18 })
	estrelinha(o, 0, 0, -1.02, 0.72, cor("#FFFFFF"))
end

-- CLIMAS E MUTAÇÕES ------------------------------------------------------------------------------------------------------------
T.ic_raio = function(o)
	raio(o, frente(0, 0, 0, -6), 0.96, cor("#FFD42E"))
end
T.ic_tempestade = function(o)
	nuvem(o, 0.75, cor("#7C86B8"), 1.08)
	raio(o, frente(-0.1, -0.95, -0.75, -8), 0.62, cor("#FFDE3A"))
	for _, x in { -1.25, 1.2 } do
		for i = 0, 1 do
			o:De("Glass0"):Lasca(vec(x + i * 0.35, -0.45 - i * 0.6, -0.1), unit(vec(-0.25, -1, 0)), -Z, 0.62, 0.17, 0.12, 0, cor("#4DB4FF"), cor("#A8DEFF"))
		end
	end
end
T.ic_nevasca = function(o)
	nuvem(o, 0.8, cor("#D6E8FF"), 1.08)
	floco(o, frente(-0.05, -1.2, -0.5, 10), 0.42, cor("#7FDBFF"))
	floco(o, frente(-1.35, -0.85, -0.2), 0.26, cor("#A6E8FF"))
	floco(o, frente(1.35, -0.95, -0.2, 20), 0.28, cor("#A6E8FF"))
end
T.ic_floco = function(o)
	floco(o, frente(0, 0, 0), 0.98, cor("#7FDCFF"))
end
T.ic_sol = function(o)
	local c = cor("#FFC52E")
	for i = 0, 11 do
		local r = i / 12 * 2 * pi
		local d = vec(sin(r), cos(r), 0)
		o:De("Neon"):Lasca(d * 1.02 + vec(0, 0.25, 0.2), d, -Z, if i % 2 == 0 then 1.05 else 0.7, 0.62, 0.2, 0, cor("#FF9A1E"), cor("#FFE27A"))
	end
	o:De(LISO):Bola(Em(0, 0.25, 0), 1.12, 1.12, 0.62, c, { U = 26, V = 14 })
	-- ondas douradas na frente
	for k = 0, 1 do
		local pts = {}
		for i = 0, 8 do
			pts[i + 1] = vec(-1.95 + i * 0.49, -1.2 - k * 0.55 + (if (i + k) % 2 == 0 then 0.2 else -0.12), -0.6 - k * 0.12)
		end
		fio(o, "Glass0", pts, 0.26, if k == 0 then cor("#38B6FF") else cor("#7FDCFF"), 8)
	end
end
T.ic_cadente = function(o)
	for i, t in { { 0.62, 0.35, 3.1, "#FFE27A" }, { 0.28, 0.62, 2.6, "#7FE9FF" }, { 0.92, 0.02, 2.5, "#FF8AE0" } } do
		o:De("Neon"):Lasca(vec(-t[1] + 0.05, -t[2] + 0.05, 0.12 + i * 0.05), unit(vec(1, 0.92, 0)), -Z, t[3], 0.5, 0.18, 0, cor(t[4]), tom(cor(t[4]), 0.5), false)
	end
	local p = Malha.Estrela(5, 1.4, 0.68)
	o:De(LISO):Recorte(frente(-0.62, -0.62, -0.1, 14), p, 0.6, cor("#FFD23F"), { Chanfro = 0.2, Lado = cor("#E08A1C") })
end
T.ic_lua = function(o)
	local c = cor("#F0404E")
	o:De(LISO):Bola(Em(0, 0, 0), 1.75, 1.75, 1.2, function(x, y)
		return tom(c, 0.16 * y - 0.1 * x)
	end, { U = 30, V = 20 })
	for _, k in { { -0.6, 0.7, 0.46 }, { 0.55, 0.15, 0.6 }, { -0.35, -0.75, 0.42 }, { 0.75, -0.95, 0.28 }, { 0.6, 1.12, 0.26 } } do
		local z = -math.sqrt(math.max(1 - (k[1] / 1.75) ^ 2 - (k[2] / 1.75) ^ 2, 0.05)) * 1.2
		local n = unit(vec(k[1] / 3.06, k[2] / 3.06, z / 1.44))
		o:De(LISO):Torno(Malha.Apoiar(vec(k[1], k[2], z), n), { { k[3] * 1.15, -0.06 }, { k[3], 0.08 }, { k[3] * 0.8, 0.05 }, { 0, 0.06 } }, 16, function(t)
			return if t > 0.6 then tom(c, -0.42) else tom(c, 0.28)
		end)
	end
end
T.ic_sombra = function(o)
	local c = cor("#4A1E96")
	o:De("Glass0"):Bola(Em(0, -0.15, 0), 1.35, 1.35, 1.2, function(x, y)
		return mistura(cor("#1A0A3C"), c, (y - x + 1.6) / 3)
	end, { U = 24, V = 16 })
	for i = 0, 6 do
		local r = i / 7 * 2 * pi + 0.3
		local d = vec(sin(r), cos(r), 0)
		fio(o, LISO, { d * 1.2 + vec(0, -0.15, 0), d * 1.6 + vec(0.1, 0.1, 0), d * 1.85 + vec(-0.05, 0.42, 0) }, function(t)
			return 0.3 * (1 - t) + 0.02
		end, cor("#6A32D0"), 7)
	end
	for _, s in { -1, 1 } do
		o:De("Neon"):Lasca(vec(0.18 * s, -0.22, -1.2), unit(vec(s, 0.55, 0)), -Z, 0.62, 0.36, 0.1, 0, cor("#E08AFF"), cor("#FFFFFF"))
	end
end
T.ic_arcoiris = function(o)
	for i, h in { "#FF4C5E", "#FF9A2E", "#FFE03A", "#4CD84A", "#3FA8FF", "#A45CFF" } do
		o:De(LISO):Toro(No(Em(0, -0.95, 0, -90, 0, 0), 0, 0, 0, 0, -90, 0), 2.02 - i * 0.22, 0.125, 30, 6, cor(h), { Ate = 0.5 })
	end
	for _, s in { -1, 1 } do
		for _, b in { { 0, 0, 0.6 }, { -0.5, -0.12, 0.42 }, { 0.5, -0.12, 0.42 }, { 0.05, 0.12, 0.5 } } do
			bola(o, LISO, 1.3 * s + b[1], -1.05 + b[2], -0.25, b[3], cor("#FFFFFF"), 12, 8)
		end
	end
end

-- SINAIS -----------------------------------------------------------------------------------------------------------------------
T.ic_moeda = function(o)
	local ouro = cor("#FFC52E")
	local q = Em(0, 0, 0, -82, -14, 0)
	o:De(LISO):Torno(q, { { 0, -0.3 }, { 1.75, -0.3 }, { 1.85, -0.18 }, { 1.85, 0.18 }, { 1.75, 0.3 }, { 1.46, 0.3 }, { 1.4, 0.18 }, { 0, 0.18 } }, 32, function(t, _, _, j)
		return if t > 0.8 then cor("#F5B020") elseif t > 0.3 and t < 0.6 and j % 2 == 0 then tom(ouro, -0.22) else ouro
	end)
	local f = No(q, 0, 0.26, 0, 90, 0, 180)
	o:De(LISO):Recorte(No(f, 0, 0, 0), Malha.Estrela(5, 1.08, 0.52), 0.3, cor("#FFE98A"), { Chanfro = 0.1, Lado = cor("#C27F12") })
end
T.ic_anzol = function(o)
	-- boia de pesca com anzol
	o:De(LISO):Bola(Em(0, 0.75, 0), 0.98, 1.02, 0.98, function(_, y)
		return if y > 0.06 then cor("#F0383C") elseif y > -0.08 then cor("#2A2350") else cor("#FFFFFF")
	end, { U = 24, V = 18 })
	o:De(LISO):Torno(Em(0, 1.7, 0), { { 0.26, 0 }, { 0.22, 0.26 }, { 0.09, 0.3 }, { 0.09, 0.62 }, { 0, 0.62 } }, 12, cor("#C2CDE2"))
	local aco = cor("#D4DEF0")
	o:De(LISO):Toro(Em(0, -0.42, 0, 90, 0, 0), 0.16, 0.06, 14, 6, aco)
	fio(o, LISO, { vec(0, -0.55, 0), vec(0, -1.2, 0), vec(0.08, -1.75, 0), vec(0.55, -2, 0), vec(1.02, -1.72, 0), vec(1.08, -1.15, 0) }, 0.1, aco, 8)
	o:De(LISO):Cone(vec(1.08, -1.2, 0), unit(vec(-0.12, 1, 0)), 0.13, 0.5, aco, tom(aco, 0.3), 6)
	o:De(LISO):Cone(vec(1.08, -1.05, 0), unit(vec(-1, -0.7, 0)), 0.1, 0.38, aco, tom(aco, 0.3), 5)
end
T.ic_musica = function(o)
	local c = cor("#FF5CC4")
	for _, x in { -1.05, 1.05 } do
		o:De("Glass0"):Bola(Em(x - 0.1, -1.3 + (if x > 0 then 0.25 else 0), 0, 0, 0, 22), 0.68, 0.5, 0.42, c, { U = 18, V = 11 })
		o:De("Glass0"):Caixa(Em(x + 0.42, 0.1 + (if x > 0 then 0.25 else 0), 0), 0.24, 2.7, 0.26, tom(c, -0.06), 0.07)
	end
	o:De("Glass0"):Recorte(frente(0.42, 1.42, 0), { { -1.18, 0 - 0.02 }, { -1.18, -0.42 + 0.28 }, { 1.18, -0.42 }, { 1.18, 0.16 }, { -1.18, 0.42 } }, 0.34, tom(c, 0.16), { Chanfro = 0.07 })
end
T.ic_som = function(o)
	o:De(LISO):Caixa(Em(1.05, 0, 0), 0.9, 1.2, 0.9, cor("#5B6CB8"), 0.16)
	o:De(LISO):Torno(Em(0.85, 0, 0, 0, 0, 90), { { 0.3, 0 }, { 0.55, 0.2 }, { 1.35, 1.1 }, { 1.4, 1.3 }, { 1.2, 1.3 }, { 0.45, 0.6 }, { 0, 0.55 } }, 22, function(t)
		return if t > 0.72 then cor("#2A2F60") else cor("#8C9CE8")
	end)
	for i, r in { 0.75, 1.25, 1.75 } do
		local pts = {}
		for k = -4, 4 do
			local a = k / 4 * 0.72
			pts[k + 5] = vec(-0.25 - cos(a) * r, sin(a) * r, -0.1)
		end
		fio(o, "Neon", pts, 0.11, if i % 2 == 0 then cor("#FFD84A") else cor("#50DCFF"), 7)
	end
end
T.ic_filme = function(o)
	local p = cor("#2C2A5C")
	o:De(LISO):Caixa(Em(0, -0.55, 0), 3.6, 2.2, 0.5, p, 0.12)
	for i, y in { -0.2, -0.75, -1.2 } do
		o:De(LISO):Caixa(Em(if i == 3 then 0.6 else 0, y, -0.27), if i == 3 then 1.6 else 2.8, 0.14, 0.06, cor("#B8B2F4"), 0)
	end
	local function regua(q)
		for i = 0, 5 do
			local a, b = -1.8 + i * 0.6, -1.2 + i * 0.6
			local c = if i % 2 == 0 then cor("#FFFFFF") else p
			o:De(LISO):Recorte(q, { { a, -0.25 }, { b, -0.25 }, { b + 0.18 - (if i == 5 then 0.18 else 0), 0.25 }, { a + (if i == 0 then 0 else 0.18), 0.25 } }, 0.56, c)
		end
	end
	regua(frente(0, 0.78, 0))
	regua(No(No(frente(1.8, 1.14, 0), 0, 0, 0, 0, 0, 17), 1.8, 0.1, 0))
end
T.ic_certo = function(o)
	o:De("Glass0"):Recorte(frente(0, 0, 0), { { -1.75, 0.05 }, { -0.5, -1.4 }, { 1.8, 1.15 }, { 1.2, 1.7 }, { -0.46, -0.2 }, { -1.15, 0.64 } }, 0.7, cor("#4CE04A"), { Chanfro = 0.16, Lado = cor("#1E8A2A") })
end
T.ic_seta = function(o)
	o:De(LISO):Recorte(frente(0, 0, 0), { { 0, -1.85 }, { 1.72, -0.05 }, { 0.78, -0.05 }, { 0.78, 1.8 }, { -0.78, 1.8 }, { -0.78, -0.05 }, { -1.72, -0.05 } }, 0.8, cor("#FFD23F"), { Chanfro = 0.2, Lado = cor("#D98A0E") })
end
T.ic_escudo = function(o)
	local f = { { 0, -2 }, { 1.05, -1.2 }, { 1.65, 0 }, { 1.75, 1.4 }, { 0.9, 1.55 }, { 0, 1.95 }, { -0.9, 1.55 }, { -1.75, 1.4 }, { -1.65, 0 }, { -1.05, -1.2 } }
	o:De(LISO):Recorte(frente(0, 0, 0.1), f, 0.7, cor("#DCE6F8"), { Chanfro = 0.16, Lado = cor("#7E8CAA") })
	local g = {}
	for i, p in f do
		g[i] = { p[1] * 0.76, p[2] * 0.76 }
	end
	o:De("Glass0"):Recorte(frente(0, 0, -0.32), g, 0.3, cor("#2E8BFF"), { Chanfro = 0.1 })
	estrelinha(o, 0, 0.05, -0.55, 0.75, cor("#FFD84A"), 5)
end

return T
