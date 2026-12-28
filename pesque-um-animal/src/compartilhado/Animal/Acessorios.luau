--!native
--!nonstrict
--[[
	ACESSÓRIOS: chapéus, asas, coroas, cabanas... Cada um é uma função X.nome(e, t):
	e = Escultor (na junta certa), t = medidas da cabeça { Topo, R, Centro, Raio }.
	Os do corpo usam e.Dorso, e.Gola, e.Corpo e e.Porte.
]]
local Escultor = require(script.Parent.Escultor)
local Malha, Forma, Tinta = Escultor.Malha, Escultor.Forma, Escultor.Malha.Tinta

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, abs, max, min, floor, rad, sqrt = math.sin, math.cos, math.pi, math.abs, math.max, math.min, math.floor, math.rad, math.sqrt
local tom, cor, mist = Tinta.Tom, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local OURO = cor("#FFC93C")

local A = {}

-- CABEÇA --------------------------------------------------------------------------------------------------------------------------
function A.chapeu_palha(e, t)
	local r = t.R * 1.02
	local q = Malha.Girado(t.Topo - Y * 0.26 * r, -9, 0, 5)
	local n = e:N(30, 10)
	local a, b = cor("#F0CB6E"), cor("#D9A648")
	local M = e:M("Fabric")
	local function palha(_, _, i, j)
		return if ((i or 0) + (j or 0)) % 2 == 0 then a else b
	end
	-- aba ondulada (cima e baixo) e copa
	local function onda(i, j)
		return 1 + 0.05 * sin(j / n * 2 * pi * 5 + i)
	end
	M:Torno(q, { { 0.001, 0.02 * r }, { 0.9 * r, 0.02 * r }, { 1.25 * r, -0.03 * r }, { 1.62 * r, 0.06 * r }, { 1.66 * r, 0.1 * r }, { 1.6 * r, 0.12 * r }, { 1.42 * r, 0.07 * r }, { 1.2 * r, 0.05 * r }, { 0.98 * r, 0.09 * r }, { 0.94 * r, 0.3 * r }, { 0.9 * r, 0.52 * r }, { 0.8 * r, 0.72 * r }, { 0.58 * r, 0.84 * r }, { 0.3 * r, 0.86 * r }, { 0.001, 0.82 * r } }, n, palha, { Treme = onda })
	-- fita com nó
	M:Torno(q, { { 0.99 * r, 0.1 * r }, { 1.02 * r, 0.12 * r }, { 0.99 * r, 0.32 * r }, { 0.94 * r, 0.33 * r } }, n, function(_, an)
		return tom(cor("#D8342F"), (floor(an * n) % 2) * 0.1 - 0.04)
	end)
	if e.Q >= 2 then
		local rnd = e.rnd
		for i = 1, e:N(26) do -- palhas soltas na beirada
			local an = rnd() * 2 * pi
			local d = q[2] * sin(an) + q[4] * cos(an)
			local p = Malha.Por(q, sin(an) * 1.6 * r, 0.1 * r, cos(an) * 1.6 * r)
			M:Cone(p, unit(d + q[3] * rnd(-0.5, 0.5) + cross(d, q[3]) * rnd(-0.7, 0.7)), 0.03 * r, r * rnd(0.14, 0.3), b, a, 3)
		end
		-- margarida
		local f = Malha.Dentro(q, Malha.Girado(vec(0.72 * r, 0.24 * r, -0.72 * r), 0, -45, 0))
		for i = 0, 7 do
			local an = i / 8 * 2 * pi
			local d = f[2] * cos(an) + f[3] * sin(an)
			M:Pena(f[1] - f[4] * 0.04 * r, d, -f[4], 0.26 * r, 0.15 * r, 0, cor("#FFFFFF"), cor("#FFFFFF"), 3)
		end
		M:Bola({ f[1] - f[4] * 0.05 * r, f[2], f[3], f[4] }, 0.09 * r, 0.09 * r, 0.07 * r, OURO, { U = 10, V = 6 })
	end
end

function A.coroa(e, t)
	local r = t.R * 0.72
	local q = Malha.Girado(t.Topo - Y * 0.12 * r, -4, 0, 0)
	local n = e:N(32, 12)
	local M = e:M("Metal")
	local ouro, claro, esc = OURO, cor("#FFE69A"), cor("#D98E1F")
	M:Torno(q, { { 0.93 * r, 0 }, { 1.05 * r, 0.02 * r }, { 1.07 * r, 0.1 * r }, { 1.0 * r, 0.13 * r }, { 1.02 * r, 0.34 * r }, { 1.08 * r, 0.37 * r }, { 1.08 * r, 0.45 * r }, { 1.0 * r, 0.48 * r }, { 0.93 * r, 0.46 * r }, { 0.93 * r, 0 } }, n, function(tt, a, i)
		return if i <= 3 or (i >= 6 and i <= 8) then claro else tom(ouro, (floor(a * n) % 2) * 0.08)
	end)
	local pontas = if e.Q >= 2 then 8 else 5
	local gemas = { "#FF3D5E", "#3FC1FF", "#5CE88A", "#C27BFF" }
	for i = 0, pontas - 1 do
		local a = i / pontas * 2 * pi
		local d = q[2] * sin(a) + q[4] * cos(a)
		local lado = cross(q[3], d)
		local base = q[1] + q[3] * (0.45 * r)
		local grande = i % 2 == 0
		local h = (if grande then 0.86 else 0.56) * r
		local w = 0.36 * r
		local topo = base + d * (1.1 * r) + q[3] * h
		local p1, p2 = base + d * (1.03 * r) - lado * w, base + d * (1.03 * r) + lado * w
		local m1 = base + d * (1.09 * r) + q[3] * (h * 0.42)
		local d1, d2 = p1 - d * 0.1 * r, p2 - d * 0.1 * r
		-- ponta curva em losangos
		M:Tri(p1, p2, m1, esc, esc, ouro)
		M:Tri(p2, topo, m1, esc, claro, ouro)
		M:Tri(topo, p1, m1, claro, esc, ouro)
		M:Tri(d2, d1, topo, esc)
		M:Quad(p2, d2, topo, topo + d * 0.001, esc)
		M:Quad(d1, p1, topo + d * 0.001, topo, esc)
		if e.Q >= 1 then
			M:Bola({ topo + q[3] * 0.05 * r, X, Y, Z }, 0.1 * r, 0.1 * r, 0.1 * r, claro, { U = e:N(10, 6), V = e:N(7, 4) })
			-- joia
			local j = q[1] + d * (1.03 * r) + q[3] * (0.24 * r)
			local g = cor(gemas[i % 4 + 1])
			e:M("Glass0"):Cristal(j - d * 0.03 * r, d, 0.115 * r, 0.15 * r, g, 8)
			M:Toro(Malha.Apoiar(j, d, q[3]), 0.115 * r, 0.026 * r, e:N(12, 6), 4, claro)
		end
	end
	-- veludo por dentro
	e:M("Fabric"):Bola({ q[1] + q[3] * 0.2 * r, q[2], q[3], q[4] }, 0.92 * r, 0.5 * r, 0.92 * r, function(_, y)
		return tom(cor("#B3203A"), y * 0.15 - 0.06)
	end, { U = e:N(18, 8), V = e:N(6, 3), De = 0 })
end

function A.halo(e, t)
	local r = t.R * 0.8
	local c = cor(e.D.corHalo or "#FFE27A")
	e:Abrir("Halo", Malha.Girado(t.Topo + Y * 0.8 * t.R, -24, 0, 6), function()
		e:M("Neon"):Toro({ vec(0, 0, 0), X, Y, Z }, r, 0.085 * r, e:N(44, 14), e:N(10, 5), c)
		e:M("Neon"):Toro({ vec(0, 0.02 * r, 0), X, Y, Z }, 1.2 * r, 0.028 * r, e:N(44, 14), e:N(6, 4), c)
		if e.Q >= 2 then
			for i = 0, 7 do -- raios de luz
				local a = i / 8 * 2 * pi
				local d = vec(sin(a), 0, cos(a))
				e:M("Neon"):Cristal(d * 1.12 * r, d, 0.045 * r, (if i % 2 == 0 then 0.42 else 0.24) * r, cor("#FFF6CF"), 4)
			end
		end
	end)
end

-- óculos escuros: uma lente por olho, ponte e hastes
function A.oculos(e, t)
	local o = e.Rosto
	if not o then
		return
	end
	local M = e:M()
	local arma = cor("#1B1B24")
	local bordas = {}
	for _, l in { 1, -1 } do
		local d = unit(vec(o.D.x * l, o.D.y, o.D.z))
		local c = vec(o.X * l, o.Y, o.Z) + d * o.R * 1.22
		local x = unit(cross(Y, d)) -- (x, y, d) destro: a lente abre para d
		local y = cross(d, x)
		local pts = {}
		local n = e:N(20, 8)
		for i = 0, n - 1 do
			local a = i / n * 2 * pi
			local sx, sy = cos(a), sin(a)
			local k = (abs(sx) ^ 3.4 + abs(sy) ^ 3.4) ^ (-1 / 3.4)
			pts[i + 1] = { sx * k * o.R * 1.22, sy * k * o.R * (if sy > 0 then 0.86 else 1.02) }
		end
		local q = { c, x, y, d }
		M:Recorte(q, pts, o.R * 0.22, arma, { Chanfro = o.R * 0.07 })
		local lente = {}
		for i, p in pts do
			lente[i] = { p[1] * 0.82, p[2] * 0.82 }
		end
		e:M("Glass0"):Recorte({ c + d * o.R * 0.1, x, y, d }, lente, o.R * 0.08, cor("#3A2E6B"), { Chanfro = o.R * 0.03 })
		if e.Q >= 2 then -- reflexo
			for i, w in { 0.2, 0.09 } do
				local ox = -0.35 + i * 0.32
				M:Quad(Malha.Por(q, (ox - w) * o.R, -0.5 * o.R, 0.17 * o.R), Malha.Por(q, (ox + w * 0.4) * o.R, -0.5 * o.R, 0.17 * o.R), Malha.Por(q, (ox + w * 0.4 + 0.45) * o.R, 0.5 * o.R, 0.17 * o.R), Malha.Por(q, (ox - w + 0.45) * o.R, 0.5 * o.R, 0.17 * o.R), cor("#B9A8FF"))
			end
		end
		-- lado de dentro (nariz) e de fora
		local dentro = if (x.x * l) < 0 then 1 else -1
		bordas[l] = c + x * (dentro * o.R * 1.18) + y * o.R * 0.35
		local fora = c - x * (dentro * o.R * 1.2) + y * o.R * 0.35
		M:Tubo(Malha.Suave({ fora, fora + vec(0.35 * l, 0.05, 0.5) * o.R, fora + vec(0.3 * l, 0.12, 2.6) * o.R }, 3), o.R * 0.11, arma, { Lados = 6 })
	end
	local alto = max(0, (t and t.Ponte or 0))
	local m = (bordas[1] + bordas[-1]) / 2 + vec(0, 0.25 * o.R + alto, -0.25 * o.R)
	M:Tubo(Malha.Suave({ bordas[1], m, bordas[-1] }, 5), o.R * 0.12, arma, { Lados = 6 })
end

function A.chapeu_pirata(e, t)
	local r = t.R * 1.06
	local q = Malha.Girado(t.Topo - Y * 0.2 * r, -6, 0, 3)
	local M = e:M("Leather")
	local base, forro = cor("#2B2433"), cor("#3C3347")
	local n, m = e:N(40, 14), e:N(6, 3)
	-- aba de bicorne: sobe reta na frente e atrás, plana dos lados
	local function aba(a: number, w: number, esp: number): vector
		local frente = abs(cos(a)) ^ 0.8
		local alto = frente * 0.92 * sin(min(1, w * 1.05) * pi / 2)
		local rr = 0.86 + w * (0.86 * (1 - frente) + 0.2 * frente)
		return Malha.Por(q, sin(a) * r * (rr + (1 - frente) * 0.12 * w), (alto + (1 - frente) * -0.1 * w + esp) * r, cos(a) * r * (rr * 0.92 + esp * frente * -1.2))
	end
	for i = 0, n - 1 do
		local a0, a1 = i / n * 2 * pi, (i + 1) / n * 2 * pi
		for j = 0, m - 1 do
			local w0, w1 = j / m, (j + 1) / m
			local c = tom(base, ((i + j) % 2) * 0.05)
			M:Quad(aba(a0, w0, -0.02), aba(a0, w1, -0.02), aba(a1, w1, -0.02), aba(a1, w0, -0.02), tom(c, 0.04))
			M:Quad(aba(a0, w0, 0.05), aba(a1, w0, 0.05), aba(a1, w1, 0.05), aba(a0, w1, 0.05), forro)
		end
		-- galão dourado
		local p0, p1, p2, p3 = aba(a0, 1.04, -0.05), aba(a1, 1.04, -0.05), aba(a1, 1.04, 0.09), aba(a0, 1.04, 0.09)
		local g0, g1 = aba(a0, 0.9, -0.05), aba(a1, 0.9, -0.05)
		local h0, h1 = aba(a0, 0.9, 0.09), aba(a1, 0.9, 0.09)
		local o = tom(OURO, (i % 2) * 0.14 - 0.05)
		local G = e:M("Metal")
		G:Quad(g0, p0, p1, g1, o)
		G:Quad(p0, p3, p2, p1, tom(o, 0.15))
		G:Quad(p3, h0, h1, p2, o)
	end
	M:Bola({ q[1] + q[3] * 0.1 * r, q[2], q[3], q[4] }, 0.9 * r, 0.86 * r, 0.84 * r, function(_, y)
		return tom(base, y * 0.1)
	end, { U = e:N(20, 8), V = e:N(8, 4), De = -5 })
	if e.Q >= 1 then
		-- caveira
		local c = Malha.Por(q, 0, 0.5 * r, -1.02 * r)
		local osso = cor("#F7F1E1")
		local S = e:M()
		S:Bola({ c, q[2], q[3], q[4] }, 0.25 * r, 0.23 * r, 0.1 * r, osso, { U = e:N(16, 8), V = e:N(10, 5) })
		S:Caixa({ c - q[3] * 0.22 * r, q[2], q[3], q[4] }, 0.26 * r, 0.16 * r, 0.12 * r, osso, 0.03 * r)
		for _, l in { 1, -1 } do
			S:Bola({ c + q[2] * (0.095 * l * r) - q[3] * 0.01 * r - q[4] * 0.075 * r, q[2], q[3], q[4] }, 0.068 * r, 0.075 * r, 0.04 * r, cor("#17121F"), { U = 10, V = 6 })
			local o1, o2 = c + (q[2] * (-0.42 * l) - q[3] * 0.36) * r + q[4] * 0.02 * r, c + (q[2] * (0.42 * l) + q[3] * 0.02) * r + q[4] * 0.02 * r
			S:Tubo({ o1, o1 + (o2 - o1) * 0.5, o2 }, 0.045 * r, osso, { Lados = 6 })
			for _, p in { o1, o2 } do
				for _, s in { 1, -1 } do
					S:Bola({ p + q[3] * (0.045 * s * r), X, Y, Z }, 0.055 * r, 0.055 * r, 0.05 * r, osso, { U = 8, V = 5 })
				end
			end
		end
		S:Pedra({ c - q[3] * 0.08 * r - q[4] * 0.09 * r, q[2], q[3], q[4] }, 0.025 * r, 0.045 * r, 0.03 * r, cor("#17121F"), 0, e.rnd)
		-- pluma
		local pl = Malha.Por(q, 0.8 * r, 0.3 * r, 0.1 * r)
		e:M("Fabric"):Pena(pl, unit(q[2] * 0.55 + q[3] * 0.8 + q[4] * 0.5), unit(q[2] * 0.7 - q[3] * 0.5), 1.35 * r, 0.42 * r, -0.55 * r, cor(e.D.corPluma or "#E8433A"), tom(cor(e.D.corPluma or "#E8433A"), 0.25), if e.Q >= 3 then 9 else 5)
	end
end

function A.tapa_olho(e, t)
	local o = e.Rosto
	if not o then
		return
	end
	local l = 1
	local d = unit(vec(o.D.x * l, o.D.y, o.D.z))
	local c = vec(o.X * l, o.Y, o.Z)
	local M = e:M("Leather")
	local preto = cor("#1C1822")
	local q = Malha.Apoiar(c + d * o.R * 0.55, d, Y)
	M:Bola(q, o.R * 1.35, o.R * 0.95, o.R * 1.35, function(x, y, z)
		return tom(preto, 0.04 + max(0, y) * 0.1)
	end, { U = e:N(18, 8), V = e:N(6, 3), De = 4 })
	M:Toro(q, o.R * 1.32, o.R * 0.1, e:N(20, 8), 5, tom(preto, 0.22))
	-- correia em volta da cabeça, colada na pele
	for _, tira in o.Tiras or {} do
		local pts = { c + d * o.R * 0.5 }
		for i, w in tira do
			local p, n = o.Forma:Pele(math.clamp(w[1], 0.02, 0.98), w[2])
			if (p.x < 0) ~= (pts[1].x < 0) and i == 1 then
				p, n = vec(-p.x, p.y, p.z), vec(-n.x, n.y, n.z)
				o.Espelha = true
			elseif o.Espelha then
				p, n = vec(-p.x, p.y, p.z), vec(-n.x, n.y, n.z)
			end
			pts[#pts + 1] = p + n * o.R * 0.2
		end
		o.Espelha = nil
		M:Tubo(Malha.Suave(pts, 5), o.R * 0.13, preto, { Lados = 5, Achata = 1.6 })
	end
end

function A.gorro(e, t)
	local r = t.R * 1.04
	local q = Malha.Girado(t.Topo - Y * 0.42 * r, -8, 0, 7)
	local n = e:N(36, 12)
	local M = e:M("Fabric")
	local c1, c2, c3 = cor("#E2433F"), cor("#F7F2E8"), cor("#2F6FD0")
	local perfil = {}
	local an = e:N(12, 5)
	for i = 0, an do
		local a = i / an * pi / 2
		perfil[i + 1] = { max(0.001, cos(a) * 0.98 * r), (0.2 + sin(a) * 0.98) * r }
	end
	M:Torno(q, perfil, n, function(tt, a, i, j)
		local k = floor(tt * 6)
		local c = if k == 1 or k == 3 then c2 elseif k == 2 then c3 else c1
		return tom(c, if (j or 0) % 2 == 0 then 0.1 else -0.1)
	end, { Treme = function(_, j)
		return if j % 2 == 0 then 1.03 else 0.97
	end })
	-- barra dobrada, tricotada
	M:Torno(q, { { 0.9 * r, 0.02 * r }, { 1.08 * r, 0 }, { 1.13 * r, 0.14 * r }, { 1.09 * r, 0.3 * r }, { 0.96 * r, 0.33 * r } }, n, function(_, _, i, j)
		return tom(c2, if ((j or 0)) % 2 == 0 then 0 else -0.14)
	end, { Treme = function(_, j)
		return if j % 2 == 0 then 1.02 else 0.96
	end })
	-- pompom de fios
	local p = Malha.Por(q, 0, 1.28 * r, 0)
	M:Pedra({ p, X, Y, Z }, 0.22 * r, 0.22 * r, 0.22 * r, tom(c2, -0.1), 0.05, e.rnd, true)
	local k = e:N(60, 12)
	for i = 0, k - 1 do
		local y = 1 - (i + 0.5) / k * 2
		local rr = sqrt(1 - y * y)
		local a = i * 2.39996
		local d = vec(cos(a) * rr, y, sin(a) * rr)
		M:Cone(p + d * 0.14 * r, d, 0.075 * r, r * e.rnd(0.2, 0.28), tom(c2, -0.1), c2, 4)
	end
end

function A.boina(e, t)
	local r = t.R * 1.1
	local q = Malha.Girado(t.Topo - Y * 0.2 * r, -10, 0, -15)
	local M = e:M("Fabric")
	local c = cor("#E2433F")
	M:Torno(q, { { 0.7 * r, 0 }, { 0.86 * r, 0.04 * r }, { 0.84 * r, 0.18 * r }, { 1.18 * r, 0.26 * r }, { 1.3 * r, 0.4 * r }, { 1.16 * r, 0.56 * r }, { 0.78 * r, 0.68 * r }, { 0.36 * r, 0.72 * r }, { 0.001, 0.7 * r } }, e:N(30, 10), function(tt, a, i, j)
		return if i <= 3 then tom(cor("#8E1F2A"), ((j or 0) % 2) * 0.1) else tom(c, sin(a * 2 * pi * 6) * 0.06 - 0.02 + tt * 0.08)
	end, { Treme = function(i, j)
		return if i > 3 and i < 8 then 1 + 0.035 * sin(j / e:N(30, 10) * 2 * pi * 6) else 1
	end })
	M:Tubo({ Malha.Por(q, 0, 0.66 * r, 0), Malha.Por(q, 0.03 * r, 0.86 * r, 0), Malha.Por(q, 0.12 * r, 0.98 * r, 0) }, 0.06 * r, tom(c, -0.2), { Lados = 7 })
end

function A.capacete(e, t)
	local c, r = t.Centro, t.Raio * 1.22
	e:M("Glass0.72"):Bola({ c, X, Y, Z }, r, r, r, function(_, y, z)
		return tom(cor("#BFE9FF"), 0.15 + y * 0.12)
	end, { U = e:N(36, 14), V = e:N(20, 8) })
	local M = e:M("Metal")
	local n = e:N(36, 12)
	local q = { c - Y * r * 0.82, X, Y, Z }
	M:Torno(q, { { 0.5 * r, -0.08 * r }, { 0.7 * r, -0.08 * r }, { 0.76 * r, 0 }, { 0.72 * r, 0.1 * r }, { 0.6 * r, 0.14 * r } }, n, function(tt, a, i, j)
		return if i == 3 then cor("#FF8A3D") else tom(cor("#EEF2F8"), ((j or 0) // 3 % 2) * -0.07)
	end)
	if e.Q >= 2 then
		for i = 0, 7 do
			local a = i / 8 * 2 * pi
			M:Bola({ Malha.Por(q, sin(a) * 0.74 * r, 0.05 * r, cos(a) * 0.74 * r), X, Y, Z }, 0.05 * r, 0.05 * r, 0.05 * r, cor("#5B6474"), { U = 8, V = 5 })
		end
		-- reflexo curvo e antena
		local R = e:M("Glass0.35")
		for i = 0, 6 do
			local a0, a1 = rad(20 + i * 7), rad(27 + i * 7)
			local function P(a, b)
				return c + vec(-sin(b) * cos(a), sin(a), -cos(b) * cos(a)) * r * 1.012
			end
			R:Quad(P(a0, 0.62), P(a0, 0.62 + 0.13 * sin(i / 6 * pi) + 0.03), P(a1, 0.62 + 0.13 * sin((i + 1) / 7 * pi) + 0.03), P(a1, 0.62), cor("#FFFFFF"))
		end
	end
	local b = c + vec(0.62, 0.72, 0.2) * r
	M:Tubo(Malha.Suave({ b, b + vec(0.12, 0.18, 0) * r, b + vec(0.14, 0.42, 0) * r }, 3), 0.03 * r, cor("#C4CCD8"), { Lados = 6 })
	e:M("Neon"):Bola({ b + vec(0.14, 0.48, 0) * r, X, Y, Z }, 0.075 * r, 0.075 * r, 0.075 * r, cor("#FF4D4D"), { U = 12, V = 8 })
end

function A.antena(e, t)
	local r = t.R
	local c = cor(e.D.c3 or "#9CFFEA")
	e:Abrir("Antena", t.Topo - Y * 0.1 * r, function()
		local d1 = cor(e.D.c1)
		local pts = Malha.Bezier(vec(0, -0.1, 0.1) * r, vec(0, 1.7, 0.5) * r, vec(0, 2.3, -1.0) * r, vec(0, 1.15, -1.75) * r, e:N(18, 6))
		e:M():Tubo(pts, function(tt)
			return r * (0.15 - 0.09 * tt)
		end, function(tt, _, i)
			return tom(d1, (i % 2) * 0.14 + tt * 0.15)
		end, { Gomos = true, Lados = e:N(9, 5), Abre = 1.12 })
		local p = vec(0, 0.92, -1.78) * r
		e:M("Neon"):Bola({ p, X, Y, Z }, 0.27 * r, 0.3 * r, 0.27 * r, c, { U = e:N(18, 8), V = e:N(12, 6) })
		e:M("Glass0.6"):Bola({ p, X, Y, Z }, 0.38 * r, 0.42 * r, 0.38 * r, tom(c, 0.3), { U = e:N(18, 8), V = e:N(12, 6) })
		for i = 0, 5 do
			local a = i / 6 * 2 * pi
			local d = vec(cos(a) * 0.6, -1, sin(a) * 0.6)
			e:M():Tubo(Malha.Bezier(p + unit(d) * 0.26 * r, p + d * 0.4 * r, p + vec(cos(a), -2.4, sin(a)) * 0.3 * r, p + vec(cos(a) * 0.4, -3.4, sin(a) * 0.4) * 0.3 * r, 4), function(tt)
				return 0.035 * r * (1 - tt * 0.8)
			end, tom(c, 0.1), { Lados = 4 })
		end
		table.insert(e.Fx, { "luz", e.Junta, p, c, 9 })
	end)
end

-- PESCOÇO E CORPO -------------------------------------------------------------------------------------------------------------------
function A.cachecol(e)
	local g = e.Gola or { vec(0, 0.4, -0.6), 1.2 }
	local p, r = g[1], g[2]
	local M = e:M("Fabric")
	local a, b = cor("#E2433F"), cor("#F7F2E8")
	local n = e:N(44, 14)
	local q = Malha.Girado(p, g[3] or -12, 0, 0)
	for volta = 0, 1 do
		M:Toro({ q[1] + q[3] * (volta * 0.26 * r), q[2], q[3], q[4] }, r * (1.02 - volta * 0.05), 0.24 * r, n, e:N(9, 5), function(tt, w)
			local k = floor(tt * n)
			return tom(if (k // 4) % 2 == 0 then a else b, (k % 2) * -0.12 + (floor(w * 9) % 2) * 0.06)
		end, { Alto = 0.8 })
	end
	-- pontas soltas com franja
	for i, l in { 0.34, 0.62 } do
		local x = l * r
		local z0 = -sqrt(max(0.05, 1 - l * l)) * r * 1.2
		local comp = r * (1.5 - i * 0.24)
		local linhas = e:N(9, 4)
		local larg = 0.42 * r
		local function P(t, w, esp)
			return Malha.Por(q, x + w * larg * 0.5 + 0.1 * r * sin(t * 4) * i, -0.1 * r - comp * t, z0 - 0.12 * r - 0.1 * r * sin(t * 5) - esp)
		end
		for j = 0, linhas - 1 do
			local t0, t1 = j / linhas, (j + 1) / linhas
			local c = if j % 2 == 0 then a else b
			for w = 0, 3 do
				local w0, w1 = -1 + w * 0.5, -0.5 + w * 0.5
				local cc = tom(c, if w % 2 == 0 then 0 else -0.12)
				M:Quad(P(t0, w1, 0.06 * r), P(t0, w0, 0.06 * r), P(t1, w0, 0.06 * r), P(t1, w1, 0.06 * r), cc)
				M:Quad(P(t0, w0, -0.03 * r), P(t0, w1, -0.03 * r), P(t1, w1, -0.03 * r), P(t1, w0, -0.03 * r), tom(cc, -0.2))
			end
			M:Quad(P(t0, -1, 0.06 * r), P(t0, -1, -0.03 * r), P(t1, -1, -0.03 * r), P(t1, -1, 0.06 * r), tom(c, -0.1))
			M:Quad(P(t0, 1, -0.03 * r), P(t0, 1, 0.06 * r), P(t1, 1, 0.06 * r), P(t1, 1, -0.03 * r), tom(c, -0.1))
		end
		if e.Q >= 2 then
			for w = -3, 3 do
				M:Cone(P(1, w / 3.2, 0.01 * r), -q[3] + q[2] * (w * 0.04), 0.045 * r, 0.3 * r, OURO, tom(OURO, 0.3), 4)
			end
		end
	end
end

function A.boia(e)
	local r = e.D.boiaR or e.BoiaR or 1.7
	local c = vec(0, e.BoiaY or -0.6, e.BoiaZ or 0)
	local n = e:N(48, 16)
	local a, b = cor("#FF4B45"), cor("#FFFFFF")
	e:M():Toro({ c, X, Y, Z }, r, 0.52, n, e:N(16, 7), function(t)
		return if floor(t * 8 + 0.25) % 2 == 0 then a else b
	end)
	if e.Q >= 2 then
		-- corda presa em quatro pontos
		local M = e:M("Fabric")
		for i = 0, 3 do
			local a0 = (i / 4 + 0.03) * 2 * pi
			local pts = {}
			for k = 0, 8 do
				local an = a0 + k / 8 * (pi / 2 - 0.38)
				local folga = r + 0.56 + 0.2 * sin(k / 8 * pi)
				pts[k + 1] = c + vec(sin(an) * folga, 0.06 - 0.14 * sin(k / 8 * pi), cos(an) * folga)
			end
			M:Tubo(pts, 0.065, function(_, an, k)
				return tom(cor("#F2DDAA"), ((k + floor(an * 5)) % 2) * -0.2)
			end, { Lados = 5, Torce = 0.6 })
			local an = i / 4 * 2 * pi
			M:Toro(Malha.Apoiar(c + vec(sin(an) * r, 0, cos(an) * r), vec(cos(an), 0, -sin(an))), 0.55, 0.075, e:N(18, 8), 5, cor("#F2DDAA"), { Alto = 2 })
		end
	end
end

function A.asas(e)
	local d = e.D
	local c1, c2 = cor(d.corAsa or "#FFFFFF"), cor(d.corAsa2 or d.corAsa or "#FFFFFF")
	local t = (d.asaT or 1) * (e.EscalaAsa or 1)
	local w = e.LarguraDorso or 0.6
	for _, l in { 1, -1 } do
		e:Abrir(if l == 1 then "AsaD" else "AsaE", e.Dorso + vec(w * 0.62 * l, -0.28, e.AsaZ or 0), function()
			-- aberta em V, com as penas de cobertura viradas para a frente e para fora
			local fora = unit(vec(0.74 * l, 0.88, 0.3))
			local tras = unit(vec(0.55 * l, -0.75, 0.5) - fora * dot(vec(0.55 * l, -0.75, 0.5), fora))
			local cima = cross(tras, fora)
			if cima.z > 0 then
				cima = -cima
			end
			e:Asa({ vec(0, 0, 0), fora, cima, tras }, { Comp = 3.5 * t, N = 13, Cores = { c1, mist(c1, c2, 0.4), c2 }, Ponta = tom(c2, 0.2), Curva = 0.1, Mat = "Fabric" })
		end)
	end
end

function A.asas_dragao(e)
	local d = e.D
	local osso, mem = cor(d.c1), cor(d.corAsa or d.c3)
	local t = (d.asaT or 1) * 1.1
	for _, l in { 1, -1 } do
		e:Abrir(if l == 1 then "AsaD" else "AsaE", e.Dorso + vec((e.LarguraDorso or 0.6) * 0.6 * l, -0.3, e.AsaZ or 0), function()
			local M = e:M("Leather")
			local ombro, cot, punho = vec(0, 0, 0), vec(1.0 * l, 1.25, 0.55) * t, vec(2.0 * l, 2.5, -0.1) * t
			M:Tubo(Malha.Suave({ ombro, cot, punho }, e:N(6, 2)), function(k)
				return (0.24 - 0.1 * k) * t
			end, function(k, _, i)
				return tom(osso, (i % 2) * 0.1)
			end, { Gomos = true, Lados = e:N(9, 5), Abre = 1.08 })
			-- dedos
			local dedos = {
				vec(4.5 * l, 3.0, 0.3) * t,
				vec(4.6 * l, 1.25, 1.3) * t,
				vec(3.7 * l, -0.1, 2.1) * t,
				vec(2.3 * l, -0.75, 2.5) * t,
				vec(0.5 * l, -0.55, 1.9) * t,
			}
			local nd = #dedos
			local cur = {}
			for i, p in dedos do
				local m = (punho + p) / 2 + vec(0.25 * l, 0.42 - i * 0.03, -0.1) * t
				cur[i] = Malha.Suave({ punho, m, p }, 5)
				M:Tubo(cur[i], function(k)
					return (0.11 * (1 - k) + 0.02) * t
				end, tom(osso, 0.12), { Lados = e:N(7, 4) })
				if e.Q >= 1 then
					M:Cone(p, unit(p - m), 0.05 * t, 0.42 * t, cor("#FFF1D0"), cor("#FFFFFF"), 5)
				end
			end
			-- membrana entre os dedos, com recorte e nervuras
			local F = e:M("Fabric")
			local dv = if e.Q >= 3 then 4 else 2
			for i = 1, nd - 1 do
				local a, b = cur[i], cur[i + 1]
				local function P(u: number, v: number): vector
					local x = u * 10
					local k = floor(min(x, 9))
					local f = x - k
					local pa, pb = a[k + 1] + (a[k + 2] - a[k + 1]) * f, b[k + 1] + (b[k + 2] - b[k + 1]) * f
					local s = sin(v * pi)
					local m = pa + (pb - pa) * v
					return m + (punho - m) * (s * 0.16 * u * u) + vec(0.1 * l, 0, -0.16) * (s * u * t)
				end
				local nu = if e.Q >= 3 then 8 else 4
				for u = 0, nu - 1 do
					for v = 0, dv - 1 do
						local p1, p2, p3, p4 = P(u / nu, v / dv), P((u + 1) / nu, v / dv), P((u + 1) / nu, (v + 1) / dv), P(u / nu, (v + 1) / dv)
						local c0 = tom(mem, -0.24 + 0.34 * u / nu + ((u + v) % 2) * 0.05)
						local c1 = tom(mem, -0.24 + 0.34 * (u + 1) / nu + ((u + v) % 2) * 0.05)
						F:Quad(p1, p2, p3, p4, c0, c1)
						F:Quad(p4, p3, p2, p1, tom(c0, -0.1), tom(c0, -0.1))
					end
				end
			end
			M:Cone(punho, vec(0.25 * l, 1, -0.35), 0.13 * t, 0.7 * t, cor("#FFF1D0"), cor("#FFFFFF"), 6, vec(-0.1 * l, 0, 0.2) * t)
		end)
	end
end

-- gemas em órbita
function A.aneis(e)
	local r = e.Porte * 0.86
	local c = cor(e.D.corAstro or e.D.c3 or "#FFE27A")
	e:Abrir("Orbita", Malha.Girado((e.Centro or vec(0, 0, 0)) - Y * e.Porte * 0.05, -17, 0, 9), function()
		local n = e:N(72, 20)
		local q = { vec(0, 0, 0), X, Y, Z }
		e:M("Neon"):Toro(q, r, 0.09, n, e:N(7, 4), c)
		e:M("Neon"):Toro(q, r * 1.13, 0.035, n, 4, cor("#FFFFFF"))
		if e.Q >= 2 then
			-- placas gravadas entre os dois aros
			for i = 0, 35 do
				local a0, a1 = (i + 0.12) / 36 * 2 * pi, (i + 0.88) / 36 * 2 * pi
				local function P(a, k, y)
					return vec(sin(a) * r * k, y, cos(a) * r * k)
				end
				local cc = tom(c, if i % 3 == 0 then 0.4 else -0.08)
				e:M("Foil"):Quad(P(a0, 1.03, 0.03), P(a0, 1.1, 0.03), P(a1, 1.1, 0.03), P(a1, 1.03, 0.03), cc)
				e:M("Foil"):Quad(P(a1, 1.03, -0.03), P(a1, 1.1, -0.03), P(a0, 1.1, -0.03), P(a0, 1.03, -0.03), tom(cc, -0.2))
			end
			for i = 0, 5 do
				local a = i / 6 * 2 * pi
				local d = vec(sin(a), 0, cos(a))
				local g = if i % 2 == 0 then cor("#FFFFFF") else tom(c, 0.25)
				e:M("Neon"):Cristal(d * r, Y, 0.17, 0.44, g, 6)
				e:M("Neon"):Cristal(d * r, -Y, 0.17, 0.44, g, 6)
			end
		end
	end)
end

function A.orbitas(e)
	local r = e.Porte * 0.78
	local c = cor(e.D.corAstro or e.D.c3 or "#FFE27A")
	e:Abrir("Orbita", Malha.Girado(e.Centro or vec(0, 0, 0), -12, 0, -14), function()
		local n = if e.Q >= 2 then 6 else 3
		local rnd = e.rnd
		for i = 1, n do
			local a = i / n * 2 * pi
			local p = vec(sin(a) * r, sin(a * 2) * 0.5, cos(a) * r)
			local s = 0.2 + (i % 3) * 0.1
			local base = if i % 2 == 0 then c else cor("#FFFFFF")
			-- planetinhas: um liso com faixas, um de pedra, um com anel
			if i % 3 == 0 then
				e:M("Slate"):Pedra({ p, X, Y, Z }, s, s, s, tom(base, -0.1), 0.16, rnd, true)
			else
				e:M():Bola({ p, unit(vec(1, 0.4, 0)), unit(vec(-0.4, 1, 0)), Z }, s, s, s, function(_, y)
					return tom(base, sin(y * 9) * 0.16 - 0.05)
				end, { U = e:N(16, 7), V = e:N(12, 5) })
			end
			if i % 3 == 1 then
				e:M("Neon"):Toro(Malha.Girado(p, 24, 0, 18), s * 1.7, s * 0.09, e:N(26, 10), 4, tom(c, 0.3))
			end
			if e.Q >= 3 then
				for k = 1, 6 do
					local b = a - 0.05 - k * 0.09
					e:M("Neon"):Pedra({ vec(sin(b) * r, sin(b * 2) * 0.5, cos(b) * r), X, Y, Z }, s * 0.34 * (1 - k * 0.13), s * 0.34 * (1 - k * 0.13), s * 0.34 * (1 - k * 0.13), tom(c, 0.3), 0, rnd)
				end
			end
		end
	end)
end

function A.cristais(e)
	local d = e.Dorso
	local c = cor(e.D.c3 or "#8EF3FF")
	local lista = { { 0, 0, 2.1, 0, 0 }, { 0.5, 0.35, 1.5, 28, -8 }, { -0.52, 0.25, 1.65, -26, 6 }, { 0.2, 0.95, 1.35, 12, 20 }, { -0.2, -0.75, 1.25, -10, -22 }, { 0.72, -0.45, 1, 42, -14 }, { -0.68, 0.95, 1.05, -36, 22 }, { 0.1, 1.5, 0.8, 5, 40 }, { -0.6, -0.5, 0.8, -44, -20 }, { 0.42, -1.05, 0.7, 26, -38 } }
	local nE = if e.Q >= 3 then #lista elseif e.Q == 2 then 7 else 3
	for i = 1, nE do
		local q = lista[i]
		e:M(if i % 3 == 0 then "Neon" else "Glass0.12"):Cristal(vec(d.x + q[1], d.y - 0.28, d.z + q[2]), vec(sin(rad(q[4])), 1, sin(rad(q[5]))), 0.14 + q[3] * 0.13, q[3], if i % 2 == 0 then c else tom(c, 0.3), if e.Q >= 2 then 7 else 5, e.rnd)
	end
	if e.Q >= 2 then
		for i = 1, 14 do -- pedras na base
			local a = i * 2.4
			local rr = 0.35 + (i % 4) * 0.2
			e:M("Slate"):Pedra({ vec(d.x + sin(a) * rr, d.y - 0.12, d.z + cos(a) * rr * 1.6), X, Y, Z }, 0.17, 0.13, 0.17, tom(cor(e.D.c1), -0.12), 0.2, e.rnd)
		end
	end
end

function A.espinhos(e)
	local c = cor(e.D.corEspinho or e.D.c3 or "#FFFFFF")
	local f = e.Corpo
	local n = e:N(9, 4)
	for i = 0, n - 1 do
		local t = i / (n - 1)
		local p, no, tg
		if f then
			p, no, tg = f:Pele(0.24 + t * 0.62, 0)
		else
			p, no, tg = e.Dorso + vec(0, -0.1, -1.6 + 3.4 * t), Y, Z
		end
		local h = (0.75 + 0.85 * sin(pi * (t * 0.85 + 0.1))) * (e.Porte / 4.4)
		local dir = unit(no + tg * 0.45)
		-- lâmina curva de quatro lados
		e:M("Slate"):Cone(p - no * 0.15, dir, h * 0.24, h, tom(cor(e.D.c1), 0.08), c, if e.Q >= 3 then 6 else 4, tg * h * 0.35)
		if e.Q >= 3 then
			for _, l in { 1, -1 } do
				local p2, n2 = p, no
				if f then
					p2, n2 = f:Pele(0.27 + t * 0.6, 0.085 * l)
				end
				e:M("Slate"):Cone(p2 - n2 * 0.1, unit(n2 + tg * 0.5), h * 0.14, h * 0.5, tom(cor(e.D.c1), 0.05), tom(c, -0.1), 5, tg * h * 0.15)
			end
		end
	end
end

function A.moedas(e)
	local d = e.Dorso
	local M, rnd = e:M("Metal"), e.rnd
	local lista = { { 0.35, 0.02, -0.6 }, { -0.4, 0.04, 0.1 }, { 0.25, 0.1, 0.85 }, { -0.15, 0.2, -0.2 }, { 0.1, 0.18, 0.45 }, { -0.5, -0.02, 0.9 }, { 0.5, 0, 0.2 }, { 0.05, 0.34, 0.1 }, { -0.3, 0.14, -0.7 } }
	for i, q in lista do
		if e.Q >= 2 or i <= 4 then
			local qq = Malha.Girado(vec(d.x + q[1], d.y + q[2], d.z + q[3]), rnd(-28, 28), rnd(0, 360), rnd(-28, 28))
			local r = 0.36
			local lad = e:N(20, 8)
			M:Torno(qq, { { 0.001, -0.06 }, { r * 0.94, -0.06 }, { r, -0.03 }, { r, 0.03 }, { r * 0.94, 0.06 }, { r * 0.76, 0.06 }, { r * 0.72, 0.03 }, { 0.001, 0.03 } }, lad, function(_, a, k)
				return if k == 5 or k == 6 then cor("#FFE69A") elseif k <= 4 then tom(OURO, (floor(a * lad) % 2) * 0.1 - 0.08) else cor("#F0B02A")
			end)
			if e.Q >= 3 then
				local s = { Malha.Por(qq, 0, 0.045, 0), qq[2], -qq[4], qq[3] }
				M:Recorte(s, Malha.Estrela(5, r * 0.52, r * 0.23), 0.05, cor("#FFE69A"), { SemFundo = true })
			end
		end
	end
	if e.Q >= 2 then
		e:M("Glass0"):Cristal(vec(d.x - 0.1, d.y + 0.25, d.z + 0.75), Y, 0.17, 0.32, cor("#FF3D5E"), 8)
		e:M("Glass0"):Cristal(vec(d.x + 0.42, d.y + 0.15, d.z - 0.15), vec(0.3, 1, 0), 0.14, 0.28, cor("#3FC1FF"), 8)
	end
end

function A.pincel(e)
	local r = e.Porte / 4
	local b = Malha.Girado(vec(2.05, 0.55, -1.75) * r, -20, 0, -26)
	local M = e:M("Wood")
	local n = e:N(14, 6)
	M:Torno(b, { { 0.03, -1.25 }, { 0.09, -1.15 }, { 0.115, 0.2 }, { 0.1, 0.95 } }, n, function(t)
		return tom(cor("#E8B061"), -t * 0.1)
	end)
	e:M("Metal"):Torno(b, { { 0.12, 0.92 }, { 0.15, 1 }, { 0.17, 1.28 }, { 0.15, 1.34 } }, n, cor("#C9D2DC"))
	for i = 1, e:N(26, 8) do -- cerdas com tinta
		local a = i * 2.4
		local rr = 0.13 * sqrt(i / 26)
		e:M("Fabric"):Cone(Malha.Por(b, cos(a) * rr, 1.3, sin(a) * rr), unit(b[3] + (b[2] * cos(a) + b[4] * sin(a)) * 0.08), 0.045, 0.72 - rr, cor("#F2DDAA"), if i % 3 == 0 then cor("#FFD23F") else cor("#FF5C8A"), 4)
	end
	-- paleta
	local p = Malha.Girado(vec(-2.15, 0.35, -1.8) * r, 26, 14, 0)
	local pts = {}
	for i = 0, 27 do
		local a = i / 28 * 2 * pi
		local k = 0.95 - 0.34 * math.exp(-((a - 5.3) ^ 2) * 5)
		pts[i + 1] = { cos(a) * k, sin(a) * k * 0.78 }
	end
	M:Recorte(p, pts, 0.13, cor("#C98B4E"), { Chanfro = 0.04 })
	for i, c in { "#FF4D6D", "#FFD23F", "#4DD8FF", "#7ED957", "#FFFFFF", "#B06BE8" } do
		local a = 0.4 + i / 6 * 4.4
		for _, s in { 1, -1 } do
			e:M("Glass0"):Bola({ Malha.Por(p, cos(a) * 0.62, sin(a) * 0.5, 0.07 * s), p[2], p[3], p[4] }, 0.16, 0.14, 0.09, cor(c), { U = e:N(12, 6), V = e:N(8, 4) })
		end
	end
end

-- jardim no lombo da baleia: canteiro, macieira, flores, cerca e casinha de passarinho
function A.jardim(e)
	local d = e.Dorso
	local rnd = e.rnd
	local G = e:M("Grass")
	local L, W = 3.3, 2.1
	local function chaoY(x, z)
		return d.y + 0.32 - (x / W) ^ 2 * 0.5 - (z / L) ^ 2 * 0.5
	end
	-- relevo em ladrilhos de grama, com barranco de terra em volta
	local nx, nz = e:N(10, 4), e:N(16, 6)
	local function P(i, j)
		local x, z = (i / nx * 2 - 1), (j / nz * 2 - 1)
		-- quadrado → oval
		local px, pz = x * sqrt(1 - z * z / 2) * W, z * sqrt(1 - x * x / 2) * L
		return vec(d.x + px, chaoY(px, pz), d.z + pz)
	end
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			G:Quad(P(i, j), P(i, j + 1), P(i + 1, j + 1), P(i + 1, j), Tinta.Varia(if (i + j) % 2 == 0 then cor("#6CC24A") else cor("#83D45E"), rnd(), rnd(), 0.08))
		end
	end
	local borda = {}
	for i = 0, nx - 1 do table.insert(borda, P(i, 0)) end
	for j = 0, nz - 1 do table.insert(borda, P(nx, j)) end
	for i = nx, 1, -1 do table.insert(borda, P(i, nz)) end
	for j = nz, 1, -1 do table.insert(borda, P(0, j)) end
	local T = e:M("Slate")
	for i, p in borda do
		local q = borda[i % #borda + 1]
		local b1, b2 = p - vec((p.x - d.x) * 0.1, 0.62, (p.z - d.z) * 0.06), q - vec((q.x - d.x) * 0.1, 0.62, (q.z - d.z) * 0.06)
		T:Quad(b1, b2, q, p, cor("#6E4526"), cor("#9C6A3E"))
		if e.Q >= 2 then
			T:Pedra({ (p + b1) / 2, X, Y, Z }, 0.17, 0.14, 0.17, if i % 3 == 0 then cor("#A89B8C") else cor("#8A5A33"), 0.2, rnd)
		end
	end
	if e.Q >= 1 then
		for i = 1, e:N(150) do -- tufos de grama
			local a, r = rnd() * 2 * pi, sqrt(rnd()) * 0.95
			local x, z = cos(a) * r * W, sin(a) * r * L
			local f = unit(vec(rnd(-0.4, 0.4), 1, rnd(-0.4, 0.4)))
			G:Cone(vec(d.x + x, chaoY(x, z) - 0.04, d.z + z), f, 0.05, rnd(0.2, 0.4), cor("#4E9E38"), cor("#A6E86E"), 3, vec(rnd(-0.1, 0.1), 0, rnd(-0.1, 0.1)))
		end
	end
	-- macieira
	local M = e:M("Wood")
	local b = vec(d.x, chaoY(0, 0.9) - 0.1, d.z + 0.9)
	M:Tubo(Malha.Suave({ b, b + vec(0.1, 0.6, 0), b + vec(-0.1, 1.15, 0.05), b + vec(0.05, 1.8, 0) }, 4), function(t)
		return 0.3 * (1 - t * 0.5)
	end, function(t, a, i)
		return tom(cor("#8A5A33"), ((i + floor(a * 8)) % 3) * 0.08 - 0.05)
	end, { Lados = 8 })
	local copas = { { 0, 2.35, 0, 0.95 }, { 0.65, 2.05, 0.25, 0.66 }, { -0.62, 2.12, -0.12, 0.7 }, { 0.1, 2.15, -0.62, 0.62 }, { -0.08, 2.12, 0.66, 0.62 }, { 0.08, 3.0, 0.02, 0.6 } }
	for _, c in copas do
		local cen = b + vec(c[1], c[2], c[3])
		G:Pedra({ cen, X, Y, Z }, c[4], c[4] * 0.86, c[4], function(_, y)
			return tom(cor("#3F9A36"), y * 0.12)
		end, 0.08, rnd, true)
		if e.Q >= 2 then
			for i = 1, e:N(34) do -- folhas
				local y = 1 - (i - 0.5) / e:N(34) * 1.7
				local rr = sqrt(max(0, 1 - y * y))
				local a = i * 2.39996
				local n = vec(cos(a) * rr, y, sin(a) * rr)
				local f = unit(vec(cos(a), -0.35, sin(a)) - n * dot(vec(cos(a), -0.35, sin(a)), n))
				G:Escama(cen + n * c[4] * 0.92, unit(f + n * 0.25), n, 0.42, 0.3, 0.05, Tinta.Varia(cor("#5CB848"), rnd(), rnd(), 0.18), cor("#9BE070"), true)
			end
		end
	end
	for i, q in { { 0.8, 1.75, 0.5 }, { -0.85, 1.75, -0.35 }, { 0.3, 1.62, -0.95 }, { -0.35, 1.7, 1.05 }, { 0.95, 2.2, -0.1 }, { -0.5, 2.8, -0.45 }, { 0.5, 2.85, 0.4 } } do
		local p = b + vec(q[1], q[2], q[3])
		e:M():Bola({ p, X, Y, Z }, 0.16, 0.15, 0.16, function(_, y)
			return tom(cor("#F0342C"), y * 0.16)
		end, { U = e:N(12, 6), V = e:N(8, 4) })
		M:Cone(p + Y * 0.12, vec(0.2, 1, 0), 0.02, 0.13, cor("#5A3A1E"), nil, 4)
	end
	-- flores
	if e.Q >= 1 then
		for i, q in { { 1.15, -1.3 }, { -1.1, -0.9 }, { -1.0, 1.8 }, { 1.2, 1.9 }, { 0.1, -2.1 }, { 0.5, -0.8 }, { -0.5, -1.6 }, { 1.4, 0.3 }, { -1.5, 0.4 }, { 0.7, 2.5 } } do
			local p = vec(d.x + q[1], chaoY(q[1], q[2]), d.z + q[2])
			local alt = 0.34 + (i % 3) * 0.1
			G:Tubo({ p - Y * 0.05, p + vec(0.03, alt * 0.5, 0), p + vec(0, alt, 0) }, 0.025, cor("#3D9A3A"), { Lados = 4 })
			local cf = cor(({ "#FFFFFF", "#FFD23F", "#FF8AC4", "#B06BE8" })[i % 4 + 1])
			for k = 0, 5 do
				local a = k / 6 * 2 * pi
				e:M("Fabric"):Pena(p + Y * alt, unit(vec(cos(a), 0.35, sin(a))), unit(vec(-cos(a) * 0.35, 1, -sin(a) * 0.35)), 0.2, 0.15, 0.02, cf, tom(cf, 0.2), 3)
			end
			e:M():Bola({ p + Y * (alt + 0.03), X, Y, Z }, 0.065, 0.05, 0.065, cor("#FFB52E"), { U = 8, V = 5 })
		end
	end
	-- cerca branca
	if e.Q >= 2 then
		local nC = #borda
		for i = 1, nC, 2 do
			local p = borda[i]
			local dirF = unit(vec(p.x - d.x, 0, (p.z - d.z) * 0.6))
			local q = Malha.Apoiar(p - vec(dirF.x, 0, dirF.z) * 0.14, Y, -dirF)
			M:Recorte({ q[1] + Y * 0.02, q[2], q[3], q[4] }, { { -0.09, -0.1 }, { 0.09, -0.1 }, { 0.09, 0.4 }, { 0, 0.52 }, { -0.09, 0.4 } }, 0.06, cor("#FFFFFF"))
			local p2 = borda[(i + 1) % nC + 1]
			local d2 = unit(vec(p2.x - d.x, 0, (p2.z - d.z) * 0.6))
			for _, h in { 0.12, 0.3 } do
				M:Tubo({ p - vec(dirF.x, -h, dirF.z) * 0.14 + Y * h * 0.86, p2 - vec(d2.x, -h, d2.z) * 0.14 + Y * h * 0.86 }, 0.032, cor("#F1EEE6"), { Lados = 4 })
			end
		end
	end
end

-- manta bordada que abraça o corpo, com barra de ouro e franja
function A.manta(e)
	local f = e.Corpo
	local M = e:M("Fabric")
	local a, b, c = cor("#8FD6F7"), cor("#FFFFFF"), cor("#3F8FD9")
	local s0, s1, f0 = 0.33, 0.69, 0.29
	local nS, nF = e:N(18, 6), e:N(30, 10)
	local alto = if e.D.longo then 0.42 else 0.16
	local function P(i, j, k)
		local s = s0 + (s1 - s0) * i / nS
		local w = -1 + 2 * j / nF
		local p, n = f:Pele(s, w * f0)
		return p + n * (alto + (k or 0))
	end
	local rnd = e.rnd
	for i = 0, nS - 1 do
		for j = 0, nF - 1 do
			local bordaS = i == 0 or i == nS - 1
			local bordaF = j == 0 or j == nF - 1
			local x, y = i - nS / 2 + 0.5, (j - nF / 2 + 0.5)
			local los = (abs(x) + abs(y)) % 6
			local cc = if bordaS or bordaF then OURO elseif los < 1.2 then c elseif los < 3.2 then b else a
			cc = Tinta.Varia(cc, rnd(), rnd(), 0.1)
			-- lado de fora = longe do corpo
			M:Ladrilho(P(i, j + 1), P(i, j), P(i + 1, j), P(i + 1, j + 1), if bordaS or bordaF then 0.07 else rnd(0.02, 0.055), 0.05, cc)
		end
	end
	-- franja nas pontas de baixo
	for _, j in { 0, nF } do
		for i = 0, nS do
			local p = P(i, j, 0.02)
			local _, n = f:Pele(s0 + (s1 - s0) * i / nS, (if j == 0 then -1 else 1) * f0)
			local fora = unit(vec(n.x, 0, 0)) * 0.12
			M:Tubo({ p + Y * 0.08, p + fora - Y * 0.14, p + fora - Y * 0.42 }, function(t)
				return 0.045 + 0.05 * t
			end, tom(OURO, (i % 2) * 0.14 - 0.06), { Lados = 5 })
			if e.Q >= 2 then
				M:Bola({ p + fora * 0.8 - Y * 0.12, X, Y, Z }, 0.085, 0.085, 0.085, if i % 2 == 0 then cor("#E8433A") else cor("#FFF1D0"), { U = 8, V = 5 })
			end
		end
	end
	e.Dorso = vec(0, f:Ponto(0.5, 0).y + alto + 0.05, f:Ponto(0.5, 0).z)
end

-- cabana de toras com telhado nevado, lampiões e chaminé
function A.cabana(e)
	local d = e.Dorso
	local M, rnd = e:M("Wood"), e.rnd
	local y0 = d.y - 0.1
	local function P(x, y, z)
		return vec(d.x + x, y0 + y, d.z + z)
	end
	local hx, hz = 1.02, 1.12
	-- assoalho de tábuas
	for i = -4, 4 do
		M:Caixa({ P(i * 0.3, 0.06, 0), X, Y, Z }, 0.28, 0.16, 2.9, Tinta.Varia(cor("#8A5630"), rnd(), rnd(), 0.14), 0.03)
	end
	local nT = if e.Q >= 1 then 5 else 0
	local lad = e:N(9, 5)
	local function tora(a: vector, b: vector, r: number)
		local c = Tinta.Varia(cor("#A66E3C"), rnd(), rnd(), 0.16)
		M:Tubo({ a, a + (b - a) * 0.33, a + (b - a) * 0.66, b }, function()
			return r * rnd(0.94, 1.06)
		end, function(_, an, i)
			return tom(c, ((floor(an * lad) * 3 + i) % 4) * 0.045 - 0.08)
		end, { Lados = lad, Fecha = false })
		for _, q in { { a, a - b }, { b, b - a } } do -- miolo da tora
			local dir = unit(q[2])
			local x = Malha.Reto(dir)
			local y = cross(dir, x)
			for k, rr in { 1, 0.62, 0.3 } do
				local pts = {}
				for j = 0, lad - 1 do
					local an = j / lad * 2 * pi
					pts[j + 1] = q[1] + dir * (0.004 * k) + (x * cos(an) + y * sin(an)) * (r * rr)
				end
				M:Leque(pts, if k == 2 then cor("#D9A66A") else cor("#F0CD98"))
			end
		end
	end
	for i = 0, nT - 1 do
		local y = 0.3 + i * 0.3
		for _, l in { 1, -1 } do
			tora(P(hx * l, y, -hz - 0.16), P(hx * l, y, hz + 0.16), 0.165)
			tora(P(-hx - 0.16, y + 0.15, hz * l), P(hx + 0.16, y + 0.15, hz * l), 0.165)
		end
	end
	if nT == 0 then
		M:Caixa({ P(0, 0.95, 0), X, Y, Z }, 2.1, 1.7, 2.3, cor("#A66E3C"), 0)
	end
	-- porta e janelas acesas
	if e.Q >= 1 then
		local function moldura(cx, cy, cz, w, h, giro)
			local q = Malha.Girado(P(cx, cy, cz), 0, giro, 0)
			e:M("Neon"):Caixa(q, w, h, 0.05, cor("#FFD27A"), 0)
			for _, l in { 1, -1 } do
				M:Caixa(Malha.Dentro(q, { vec(w / 2 * l, 0, -0.03), X, Y, Z }), 0.09, h + 0.16, 0.13, cor("#5E3A1E"), 0.02)
				M:Caixa(Malha.Dentro(q, { vec(0, h / 2 * l, -0.03), X, Y, Z }), w + 0.16, 0.09, 0.13, cor("#5E3A1E"), 0.02)
			end
			M:Caixa(Malha.Dentro(q, { vec(0, 0, -0.03), X, Y, Z }), 0.05, h, 0.09, cor("#5E3A1E"), 0)
			M:Caixa(Malha.Dentro(q, { vec(0, 0, -0.03), X, Y, Z }), w, 0.05, 0.09, cor("#5E3A1E"), 0)
		end
		moldura(0.45, 0.95, -hz - 0.17, 0.5, 0.5, 0)
		moldura(hx + 0.18, 0.95, 0, 0.7, 0.55, -90)
		moldura(-hx - 0.18, 0.95, 0, 0.7, 0.55, 90)
		-- porta de tábuas
		for i = -1, 1 do
			M:Caixa({ P(-0.42 + i * 0.2, 0.72, -hz - 0.19), X, Y, Z }, 0.19, 1.1, 0.08, Tinta.Varia(cor("#7A4A26"), rnd(), rnd(), 0.12), 0.02)
		end
		e:M("Metal"):Bola({ P(-0.2, 0.7, -hz - 0.26), X, Y, Z }, 0.05, 0.05, 0.05, OURO, { U = 8, V = 5 })
	end
	-- telhado: tábuas, neve ondulada e pingentes
	local topo, beira = 2.65, 1.62
	local larg = 1.62
	for _, l in { 1, -1 } do
		local incl = unit(vec(larg * l, beira - topo, 0))
		local fora = unit(vec((topo - beira) * l, larg, 0))
		local compr = sqrt(larg * larg + (topo - beira) ^ 2)
		for i = 0, 5 do
			M:Caixa({ P(0, topo, 0) + incl * (compr * (i + 0.5) / 6), incl * l, fora, cross(incl * l, fora) }, compr / 6 * 0.95, 0.1, 3.1, Tinta.Varia(cor("#6E4224"), rnd(), rnd(), 0.14), 0.02)
		end
		local nx, nz = e:N(9, 4), e:N(14, 5)
		local function N(i, j)
			local u, v = i / nx, j / nz * 2 - 1
			local beirada = if i == nx then 0.02 else 0.18 + 0.06 * sin(i * 1.7 + j * 1.3) + 0.04 * sin(j * 2.9)
			local extra = if i == nx then 0.1 + 0.07 * sin(j * 2.3) else 0
			return P(0, topo, 0) + incl * (compr * u * 1.03 + extra) + fora * (0.05 + beirada * (1 - abs(v) ^ 8 * 0.8)) + Z * (v * 1.6)
		end
		local S = e:M("Sand")
		for i = 0, nx - 1 do
			for j = 0, nz - 1 do
				local c = tom(cor("#FFFFFF"), if (i + j) % 2 == 0 then 0 else -0.05)
				if l > 0 then
					S:Quad(N(i, j), N(i, j + 1), N(i + 1, j + 1), N(i + 1, j), c)
				else
					S:Quad(N(i + 1, j), N(i + 1, j + 1), N(i, j + 1), N(i, j), c)
				end
			end
		end
		if e.Q >= 2 then
			for j = 0, 12 do
				local p = P(larg * l * 1.03, beira - 0.02, -1.45 + j * 0.24)
				e:M("Glass0.2"):Cone(p, -Y, 0.06, 0.24 + ((j * 7) % 5) * 0.07, cor("#D9F3FF"), cor("#FFFFFF"), 5)
			end
			-- lampiões
			for _, z in { 1, -1 } do
				local p = P(1.42 * l, 1.12, 1.4 * z)
				M:Tubo({ P(1.42 * l, 1.66, 1.4 * z), p + Y * 0.24 }, 0.02, cor("#3A2A20"), { Lados = 4 })
				e:M("Neon"):Bola({ p, X, Y, Z }, 0.13, 0.17, 0.13, cor("#FFC24A"), { U = 10, V = 7 })
				e:M("Metal"):Torno({ p, X, Y, Z }, { { 0.19, 0.16 }, { 0.17, 0.2 }, { 0.05, 0.3 }, { 0.001, 0.3 } }, 8, cor("#3A3440"))
				e:M("Metal"):Torno({ p, X, Y, Z }, { { 0.001, -0.24 }, { 0.16, -0.22 }, { 0.17, -0.15 }, { 0.1, -0.13 } }, 8, cor("#3A3440"))
				for k = 0, 3 do
					local a = k / 4 * 2 * pi + 0.78
					e:M("Metal"):Tubo({ p + vec(cos(a) * 0.15, -0.16, sin(a) * 0.15), p + vec(cos(a) * 0.15, 0.18, sin(a) * 0.15) }, 0.014, cor("#3A3440"), { Lados = 4 })
				end
			end
		end
	end
	-- empenas
	for _, z in { 1, -1 } do
		local q = if z > 0 then { P(0, 1.62, hz * 0.96), X, Y, Z } else { P(0, 1.62, -hz * 0.96), -X, Y, -Z }
		M:Recorte(q, { { -1.3, 0 }, { 1.3, 0 }, { 0, 0.92 } }, 0.14, cor("#94602F"), { Chanfro = 0.02 })
	end
	-- chaminé de pedra
	local S = e:M("Slate")
	for i = 0, 4 do
		for k = 0, 3 do
			local a = k / 4 * 2 * pi + (i % 2) * 0.4
			S:Pedra({ P(0.72 + cos(a) * 0.13, 1.95 + i * 0.24, 0.62 + sin(a) * 0.13), X, Y, Z }, 0.18, 0.14, 0.18, Tinta.Varia(cor("#9AA3AE"), rnd(), rnd(), 0.2), 0.16, rnd)
		end
	end
	e:M("Sand"):Bola({ P(0.72, 3.13, 0.62), X, Y, Z }, 0.3, 0.12, 0.3, cor("#FFFFFF"), { U = e:N(12, 6), V = e:N(6, 4) })
	table.insert(e.Fx, { "luz", e.Junta, P(0, 1, -1.3), cor("#FFC24A"), 8 })
end

-- os que vão na cabeça acompanham a junta dela
local NA_CABECA = { chapeu_palha = true, coroa = true, oculos = true, halo = true, chapeu_pirata = true, tapa_olho = true, gorro = true, boina = true, capacete = true, antena = true }

function A.vestir(e, lista)
	local raiz = e.Junta
	for _, nome in lista or {} do
		if string.sub(nome, 1, 3) == "fx_" then
			table.insert(e.Fx, { string.sub(nome, 4) })
		else
			local fn = A[nome]
			assert(fn, "acessório desconhecido: " .. nome)
			local t = e.Cabeca
			if NA_CABECA[nome] and t and t.Junta then
				e.Junta = t.Junta
			end
			fn(e, t)
			e.Junta = raiz
		end
	end
end

return A
