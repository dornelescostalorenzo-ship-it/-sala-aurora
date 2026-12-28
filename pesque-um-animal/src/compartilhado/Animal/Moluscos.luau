--!native
--!nonstrict
-- Bichos moles: polvo, lula, água-viva e estrela-do-mar.
local Escultor = require(script.Parent.Escultor)
local Malha, Forma, Tinta = Escultor.Malha, Escultor.Forma, Escultor.Malha.Tinta

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, abs, max, min, floor, rad, sqrt = math.sin, math.cos, math.pi, math.abs, math.max, math.min, math.floor, math.rad, math.sqrt
local tom, cor, mist = Tinta.Tom, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local ruido = math.noise
local PRETO = cor("#17121F")

local function suave(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- TENTÁCULO em gomos com ventosas na face de baixo. pts = curva; baixo = para onde ficam as ventosas -----------------------------------
local function tentaculo(e, pts, r0: number, r1: number, corFn, ventosa, cima: vector, o)
	o = o or {}
	local n = #pts
	local lados = e:N(11, 5)
	e:M(o.Mat):Tubo(pts, function(t)
		return r0 + (r1 - r0) * t ^ 0.8
	end, corFn, { Gomos = true, Lados = lados, Abre = o.Abre or 1.07, Cima = cima, Bico = r1 * 1.2 })
	if e.Q >= 2 and ventosa then
		local _, U, L = Malha.Trilho(pts, cima)
		local M = e:M()
		for i = 2, n - 1, if e.Q >= 3 then 2 else 3 do
			local t = (i - 1) / (n - 1)
			local r = r0 + (r1 - r0) * t ^ 0.8
			for _, l in { 1, -1 } do
				local dir = unit(U[i] * -0.86 + L[i] * (0.5 * l))
				local q = Malha.Apoiar(pts[i] + dir * r * 0.96, dir)
				local s = r * 0.5
				M:Torno(q, { { s, 0 }, { s * 0.8, s * 0.46 }, { 0.001, s * 0.16 } }, if e.Q >= 3 then 7 else 5, function(tt)
					return if tt > 0.6 then tom(ventosa, -0.32) else ventosa
				end)
			end
		end
	end
end

local T = {}

-- POLVO -----------------------------------------------------------------------------------------------------------------------------------
function T.polvo(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local pin = d.pintas and cor(d.pintas)
	local seed = string.byte(d.c1, 4) * 0.3
	local function pele(p, n, s, f)
		local g = ruido(p.x * 1.3 + seed, p.y * 1.3, p.z * 1.3)
		local c = mist(c1, tom(c1, -0.28), suave(0.05, 0.45, g))
		if n.y < -0.15 then
			c = mist(c, c2, suave(-0.15, -0.6, n.y) * 0.7)
		end
		if pin and ruido(p.x * 1.05 + 3, p.y * 1.05 + seed, p.z * 1.05) > 0.24 then
			c = pin
		elseif n.y > 0.4 and g < -0.1 then
			c = mist(c, c3, 0.35)
		end
		return c
	end
	-- cabeção inclinado para trás
	local corpo = Forma.Nova({
		{ 0, -0.72, -0.12, 0.74, 0.7, 0.8 },
		{ 0, -0.28, -0.12, 1.0, 0.92, 1.06 },
		{ 0, 0.32, 0.0, 1.16, 1.12, 1.2 },
		{ 0, 1.05, 0.2, 1.24, 1.26, 1.22 },
		{ 0, 1.75, 0.46, 1.04, 1.12, 1.02 },
		{ 0, 2.2, 0.68, 0.6, 0.66, 0.6 },
	}, { Cima = Z, Capa0 = 0.3, Capa1 = 0.7 })
	e.Corpo = corpo
	e:Cobrir(corpo, "mosaico", 0.24, pele, { Var = 0.09, Longo = 1.25 })
	-- verrugas
	if e.Q >= 2 then
		for i = 1, e:N(30) do
			local s, f = 0.48 + (i * 0.618 % 1) * 0.5, (i * 0.381966) % 1
			local p, n = corpo:Pele(s, f)
			if n.z > -0.5 then
				local q = Malha.Apoiar(p, n)
				local r = 0.07 + (i % 4) * 0.025
				e:M():Bola(q, r, r * 0.6, r, if pin and i % 3 == 0 then pin else tom(c3, if i % 2 == 0 then 0.05 else -0.1), { U = 9, V = 5, De = 0 })
			end
		end
	end
	-- olhos sobre morros
	for _, l in { 1, -1 } do
		local m = Forma.Nova({ { 0.42 * l, 0.35, -0.72, 0.4, 0.4, 0.4 }, { 0.52 * l, 0.62, -0.98, 0.36, 0.36, 0.36 } }, { Capa0 = 0.3, Capa1 = 0.6 })
		e:Cobrir(m, "mosaico", 0.17, pele, { Var = 0.08 })
	end
	e:Olhos(0.53, 0.62, -1.02, 0.36, { Gira = 20, Olha = 4, Pele = tom(c1, -0.16), Tam = 48, Pupila = if d.olhar == "brilho" then nil else "barra" })
	e.Rosto = {
		Junta = e.Junta, X = 0.53, Y = 0.62, Z = -1.02, R = 0.36, D = unit(vec(sin(rad(20)), 0.07, -cos(rad(20)))),
		Forma = corpo, Tiras = { { { 0.56, 0.55 }, { 0.66, 0.42 }, { 0.72, 0.25 }, { 0.7, 0.05 } }, { { 0.5, 0.6 }, { 0.55, 0.75 }, { 0.66, 0.95 } } },
	}
	-- boca e bochechas
	e:M():Tubo(Malha.Suave({ vec(-0.34, 0.02, -1.2), vec(-0.16, -0.1, -1.27), vec(0, -0.14, -1.29), vec(0.16, -0.1, -1.27), vec(0.34, 0.02, -1.2) }, 4), function(t)
		return 0.035 + 0.02 * sin(t * pi)
	end, tom(c1, -0.62), { Lados = 7 })
	for _, l in { 1, -1 } do
		e:M():Bola(Malha.Apoiar(vec(0.62 * l, 0.08, -1.08), unit(vec(0.45 * l, 0, -1))), 0.15, 0.03, 0.11, c3, { U = 12, V = 5 })
		-- sifão
		e:M():Torno(Malha.Apoiar(vec(0.98 * l, -0.12, -0.32), unit(vec(l, 0.1, -0.35)), Y), { { 0.24, -0.1 }, { 0.2, 0.2 }, { 0.26, 0.34 }, { 0.2, 0.36 }, { 0.12, 0.12 }, { 0.001, 0.08 } }, e:N(12, 6), function(t)
			return if t > 0.55 then tom(c1, -0.5) else tom(c1, -0.06)
		end)
	end
	-- TENTÁCULOS
	local n = d.tentaculos or 8
	for i = 1, n do
		local a = (i - 0.5) / n * 2 * pi
		local dx, dz = sin(a), -cos(a)
		e:Abrir("Tent" .. i, vec(dx * 0.72, -0.62, dz * 0.72 - 0.08), function()
			local f = vec(dx, 0, dz)
			local lado = vec(-dz, 0, dx) * (if i % 2 == 0 then 1 else -1)
			local ergue = if i % 3 == 0 then 1 else 0
			local L = 1.55 + 0.25 * sin(i * 2.1)
			local pts = Malha.Suave({
				vec(0, 0.1, 0) - f * 0.15,
				f * 0.5 * L + vec(0, -0.28, 0),
				f * 0.98 * L + lado * 0.2 + vec(0, -0.42 + ergue * 0.1, 0),
				f * 1.36 * L + lado * 0.55 + vec(0, -0.22 + ergue * 0.35, 0),
				f * 1.38 * L + lado * 0.95 + vec(0, 0.18 + ergue * 0.55, 0),
				f * 1.12 * L + lado * 1.05 + vec(0, 0.42 + ergue * 0.55, 0),
				f * 0.98 * L + lado * 0.84 + vec(0, 0.32 + ergue * 0.55, 0),
			}, e:N(5, 2))
			tentaculo(e, pts, 0.42, 0.055, function(t, _, k)
				local c = if pin and (k * 3 + i) % 11 < 2 then pin else c1
				return tom(mist(c, c3, suave(0.55, 1, t) * 0.7), if k % 2 == 0 then 0.05 else -0.08)
			end, c2, Y)
		end)
	end
	e.Cabeca = { Topo = vec(0, 2.42, 0.42), R = 0.8, Centro = vec(0, 0.8, -0.1), Raio = 1.5 }
	e.Dorso = vec(0, 2.0, 0.7)
end

-- LULA-VAMPIRA --------------------------------------------------------------------------------------------------------------------------------
function T.lula(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local capa = cor(d.capa or d.c3)
	local function pele(p, n, s)
		local g = ruido(p.x * 1.6, p.y * 1.6, p.z * 1.6)
		return if g > 0.28 then c2 elseif g < -0.22 then c3 else mist(c1, c3, suave(0.4, 1, s) * 0.4)
	end
	local manto = Forma.Nova({ { 0, 0.1, 0, 0.62, 0.6, 0.6 }, { 0, 0.55, 0.02, 0.8, 0.76, 0.78 }, { 0, 1.3, 0.05, 0.78, 0.74, 0.74 }, { 0, 2.15, 0.1, 0.5, 0.48, 0.48 }, { 0, 2.85, 0.14, 0.12, 0.12, 0.12 } }, { Cima = Z, Capa0 = 0.3, Capa1 = 0.6 })
	e.Corpo = manto
	e:Cobrir(manto, "mosaico", 0.21, pele, { Var = 0.1 })
	-- aletas em coração
	for _, l in { 1, -1 } do
		e:Abrir(if l == 1 then "AsaD" else "AsaE", vec(0.4 * l, 2.15, 0.1), function()
			e:Barbatana(function(t)
				return vec(0, 0.5 - t * 1.15, 0)
			end, function(t)
				return vec(l * (0.35 + 0.95 * sin((t * 0.85 + 0.1) * pi)), 0.72 - t * 1.25, 0.12)
			end, tom(c1, -0.08), tom(c2, 0.05), { Raios = 8, Grosso = 0.06, Curva = function(t, w)
				return sin(t * 7) * w * 0.08
			end })
		end)
	end
	e:Olhos(0.44, 0.5, -0.6, 0.31, { Gira = 32, Pele = tom(c1, -0.2), Tam = 46 })
	e.Rosto = { Junta = e.Junta, X = 0.44, Y = 0.5, Z = -0.6, R = 0.31, D = unit(vec(0.53, 0.03, -0.85)) }
	-- capa: membrana entre os braços, forro claro com espinhos
	local n = 8
	local nv, nu = e:N(9, 4), n * e:N(5, 2)
	local function S(a: number, v: number): vector
		local onda = 0.5 + 0.5 * cos(a * n)
		local r = 0.55 + 1.15 * v ^ 0.85 + 0.12 * onda * v
		return vec(sin(a) * r, 0.18 - v * (1.35 + 0.42 * onda), -cos(a) * r)
	end
	local C = e:M("Fabric")
	for i = 0, nu - 1 do
		for j = 0, nv - 1 do
			local a0, a1 = i / nu * 2 * pi, (i + 1) / nu * 2 * pi
			local v0, v1 = j / nv, (j + 1) / nv
			local c = tom(mist(c1, capa, v0), ((i + j) % 2) * 0.06 - 0.02)
			local p1, p2, p3, p4 = S(a0, v0), S(a1, v0), S(a1, v1), S(a0, v1)
			C:Quad(p1, p2, p3, p4, c, tom(mist(c1, capa, v1), ((i + j) % 2) * 0.06 - 0.02))
			C:Quad(p4 * 0.97, p3 * 0.97, p2 * 0.97, p1 * 0.97, tom(c2, -0.1 - v1 * 0.3))
		end
	end
	for i = 1, n do
		local a = i / n * 2 * pi
		e:Abrir("Tent" .. i, vec(sin(a) * 0.5, 0.1, -cos(a) * 0.5), function()
			local o = vec(sin(a) * 0.5, 0.1, -cos(a) * 0.5)
			local pts = {}
			local m = e:N(14, 5)
			for k = 0, m do
				local v = k / m * 1.32
				local p = S(a, min(v, 1))
				if v > 1 then
					local f = vec(sin(a), 0, -cos(a))
					p += f * (v - 1) * 1.2 + Y * ((v - 1) * 0.2 + (v - 1) ^ 2 * 5)
				end
				pts[k + 1] = p - o
			end
			tentaculo(e, pts, 0.19, 0.045, function(t, _, k)
				return tom(mist(c1, c2, suave(0.7, 1, t)), if k % 2 == 0 then 0.06 else -0.06)
			end, nil, Y)
			-- ponta acesa
			e:M("Neon"):Bola({ pts[#pts], X, Y, Z }, 0.09, 0.09, 0.09, cor(d.iris or "#7DE8FF"), { U = 12, V = 8 })
			if e.Q >= 2 then
				for k = 3, m - 1, 2 do
					local f = unit(vec(-sin(a), -0.35, cos(a)))
					e:M():Cone(pts[k] + f * 0.12, f, 0.04, 0.22, tom(c2, 0.1), cor("#FFFFFF"), 5)
				end
			end
		end)
	end
	e.Cabeca = { Topo = vec(0, 2.6, 0.1), R = 0.4, Centro = vec(0, 0.7, 0), Raio = 1.05 }
	e.Dorso = vec(0, 1.4, 0.6)
end

-- ÁGUA-VIVA ---------------------------------------------------------------------------------------------------------------------------------------
function T.medusa(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local rainha = d.c3 == "#B388FF"
	local lob = 12
	local nU, nV = lob * e:N(4, 2), e:N(13, 6)
	local R, H = 1.55, 1.45
	-- sino com gomos: vidro por fora, miolo aceso por dentro
	local function S(a: number, v: number, k: number): vector
		-- v: 0 topo, 1 barra
		local la = v * 1.72
		local r = sin(min(la, pi / 2)) * R * k
		if la > pi / 2 then
			r = R * k * (1 - (la - pi / 2) * 0.32)
		end
		local gomo = 1 + 0.045 * cos(a * lob) * suave(0.25, 1, v)
		local y = cos(la) * H * k
		if v > 0.82 then
			y -= (0.5 + 0.5 * cos(a * lob)) * (v - 0.82) * 1.1
		end
		return vec(sin(a) * r * gomo, y, -cos(a) * r * gomo)
	end
	local V = e:M("Glass0.18")
	for j = 0, nV - 1 do
		for i = 0, nU - 1 do
			local a0, a1 = i / nU * 2 * pi, (i + 1) / nU * 2 * pi
			local v0, v1 = j / nV, (j + 1) / nV
			local faixa = 0.5 + 0.5 * cos((i + 0.5) / nU * 2 * pi * lob)
			local c = mist(mist(c2, c1, suave(0.1, 0.75, v0)), c3, suave(0.72, 1, v0) * 0.75)
			c = tom(c, faixa * 0.16 - 0.08)
			if j == 0 then
				V:Tri(S(0, 0, 1), S(a1, v1, 1), S(a0, v1, 1), c)
			else
				V:Quad(S(a1, v0, 1), S(a0, v0, 1), S(a0, v1, 1), S(a1, v1, 1), c)
			end
		end
	end
	-- costelas e barra
	local M = e:M()
	for i = 0, lob - 1 do
		local a = (i + 0.5) / lob * 2 * pi
		local pts = {}
		for j = 1, e:N(10, 5) do
			pts[j] = S(a, 0.12 + 0.86 * j / e:N(10, 5), 1.012)
		end
		M:Tubo(pts, function(t)
			return 0.022 + 0.022 * t
		end, tom(c3, 0.1), { Lados = 5 })
	end
	local barra = {}
	for i = 0, nU do
		barra[i + 1] = S(i / nU * 2 * pi, 1, 1)
	end
	M:Tubo(barra, 0.055, function(_, _, i)
		return if i % 2 == 0 then c3 else tom(c3, 0.3)
	end, { Lados = 6, Fecha = false })
	-- forro
	for i = 0, nU - 1 do
		local a0, a1 = i / nU * 2 * pi, (i + 1) / nU * 2 * pi
		for j = 0, 2 do
			local k0, k1 = 1 - j * 0.32, 1 - (j + 1) * 0.32
			local p, q = S(a0, 1, 1), S(a1, 1, 1)
			local function I(w, k)
				return vec(w.x * k, w.y + (1 - k) * 0.75, w.z * k)
			end
			M:Quad(I(q, k0), I(p, k0), I(p, k1), I(q, k1), tom(mist(c3, c1, j * 0.4), -0.18 + (i % 2) * 0.06))
		end
	end
	-- miolo aceso em quatro lóbulos
	for i = 0, 3 do
		local a = i / 4 * 2 * pi + 0.4
		e:M("Neon"):Toro(Malha.Girado(vec(sin(a) * 0.42, 0.62, cos(a) * 0.42), 12, 0, 0), 0.26, 0.085, e:N(18, 8), 7, if i % 2 == 0 then c3 else tom(c3, 0.35))
	end
	-- rosto
	e:Olhos(0.5, 0.12, -1.36, 0.3, { Gira = 20, Olha = -4, Pele = tom(c1, -0.08), Tam = 54, Iris = d.iris or "#1D2A6B" })
	e.Rosto = { Junta = e.Junta, X = 0.5, Y = 0.12, Z = -1.36, R = 0.3, D = unit(vec(0.34, -0.07, -0.94)) }
	M:Tubo(Malha.Suave({ vec(-0.15, -0.14, -1.56), vec(0, -0.22, -1.59), vec(0.15, -0.14, -1.56) }, 5), 0.028, PRETO, { Lados = 6 })
	for _, l in { 1, -1 } do
		M:Bola(Malha.Apoiar(vec(0.82 * l, -0.12, -1.3), unit(vec(0.6 * l, 0, -1))), 0.12, 0.03, 0.08, tom(c3, 0.1), { U = 12, V = 5 })
	end
	-- braços de babado
	for i = 1, 4 do
		local a = (i - 0.5) / 4 * 2 * pi
		e:Abrir("Tent" .. i, vec(sin(a) * 0.32, -0.05, -cos(a) * 0.32), function()
			local F = e:M("Glass0.1")
			local n = e:N(26, 9)
			local L = if rainha then 3.4 else 2.8
			local function P(t, w)
				local gira = a + t * 2.4
				local larg = 0.34 * (1 - t * 0.72) * w
				local on = sin(t * 26 + w * 2) * 0.1 * (1 - t * 0.5) * abs(w)
				local cx = sin(t * 3.1 + i) * 0.22 * t
				return vec(cx + cos(gira) * larg + sin(gira) * on, -t * L, sin(gira) * larg + cos(gira) * on + sin(a) * t * 0.2)
			end
			for k = 0, n - 1 do
				local t0, t1 = k / n, (k + 1) / n
				for w = -2, 1 do
					local c = tom(mist(c2, c3, abs(w + 0.5) / 2), (k % 2) * -0.08)
					F:Quad(P(t0, w / 2), P(t0, (w + 1) / 2), P(t1, (w + 1) / 2), P(t1, w / 2), c)
					F:Quad(P(t1, w / 2), P(t1, (w + 1) / 2), P(t0, (w + 1) / 2), P(t0, w / 2), tom(c, -0.1))
				end
			end
		end)
	end
	-- fios longos com contas de luz
	local nf = if e.Q >= 2 then 12 else 6
	for i = 1, nf do
		local a = i / nf * 2 * pi
		e:Abrir("Tent" .. (4 + i), vec(sin(a) * 1.32, -0.22, -cos(a) * 1.32), function()
			local L = 2.6 + 0.8 * sin(i * 2.7)
			local pts = {}
			local m = e:N(16, 6)
			for k = 0, m do
				local t = k / m
				pts[k + 1] = vec(sin(a) * (0.12 + t * 0.22) + sin(t * 7 + i) * 0.12 * t, -t * L, -cos(a) * (0.12 + t * 0.22) + cos(t * 6 + i * 2) * 0.12 * t)
			end
			e:M():Tubo(pts, function(t)
				return 0.05 * (1 - t * 0.72)
			end, function(t, _, k)
				return tom(mist(c3, c1, t), (k % 2) * 0.12)
			end, { Lados = if e.Q >= 3 then 6 else 4 })
			if e.Q >= 2 then
				for k = 4, m, 4 do
					e:M("Neon"):Bola({ pts[k + 1], X, Y, Z }, 0.07, 0.07, 0.07, if k % 8 == 0 then tom(c3, 0.4) else tom(c1, 0.3), { U = 8, V = 6 })
				end
			end
		end)
	end
	if rainha then
		-- gola de cristais
		for i = 0, e:N(18, 8) - 1 do
			local a = i / e:N(18, 8) * 2 * pi
			local p = S(a, 0.72, 1.0)
			e:M("Glass0"):Cristal(p, unit(vec(sin(a), 0.35, -cos(a))), 0.085, if i % 2 == 0 then 0.52 else 0.34, if i % 2 == 0 then c3 else cor("#FFE27A"), 6)
		end
	end
	table.insert(e.Fx, { "luz", e.Junta, vec(0, 0.4, 0), c3, 10 })
	e.Cabeca = { Topo = vec(0, 1.4, 0), R = 0.7, Centro = vec(0, 0.4, 0), Raio = 1.6 }
	e.Dorso = vec(0, 1.3, 0)
end

-- ESTRELA-DO-MAR -------------------------------------------------------------------------------------------------------------------------------------
function T.estrela(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	-- de pé, de frente para -Z. cinco braços gordinhos em mosaico
	local function braco(i: number)
		local a = i / 5 * 2 * pi
		local dir = vec(sin(a), cos(a), 0)
		return dir
	end
	local miolo = Forma.Nova({ { 0, 0, -0.52, 0.42, 0.42, 0.42 }, { 0, 0, -0.42, 0.78, 0.78, 0.78 }, { 0, 0, 0, 0.98, 0.98, 0.98 }, { 0, 0, 0.42, 0.7, 0.7, 0.7 } }, { Capa0 = 0.12, Capa1 = 0.2 })
	e.Corpo = miolo
	local function pele(p, n, s, f)
		local g = ruido(p.x * 2, p.y * 2, p.z * 2 + 4)
		return if n.z > 0.35 then c2 elseif g > 0.26 then tom(c1, -0.14) elseif g < -0.28 then c2 else c1
	end
	e:Cobrir(miolo, "mosaico", 0.19, pele, { Var = 0.08 })
	for i = 0, 4 do
		e:Abrir("Braco" .. (i + 1), vec(0, 0, 0), function()
			local dir = braco(i)
			local L = 2.05
			local curva = (if i == 0 then 0.0 else 0.12) * (if i <= 2 then 1 else -1)
			local lado = vec(dir.y, -dir.x, 0)
			local function C(t)
				local p = dir * (0.45 + (L - 0.45) * t) + lado * (curva * sin(t * pi)) + vec(0, 0, 0.1 * t * t)
				return p
			end
			local est = {}
			for k, q in { { 0, 0.72, 0.46 }, { 0.3, 0.6, 0.42 }, { 0.62, 0.44, 0.35 }, { 0.88, 0.3, 0.26 }, { 1, 0.2, 0.18 } } do
				local p = C(q[1])
				est[k] = { p.x, p.y, p.z, q[2], q[3], q[3] * 0.85 }
			end
			local f = Forma.Nova(est, { Cima = -Z, Capa0 = 0.1, Capa1 = 0.9 })
			e:Cobrir(f, "mosaico", 0.17, function(p, n, s)
				return if s > 0.86 then c3 else pele(p, n, s, 0)
			end, { Var = 0.08 })
			-- botões em fila, como pérolas
			for k = 0, e:N(7, 3) do
				local s = 0.12 + k / e:N(7, 3) * 0.8
				local p, n = f:Pele(s, 0)
				local r = 0.13 * (1 - s * 0.55)
				e:M():Bola(Malha.Apoiar(p, n), r, r * 0.75, r, if k % 2 == 0 then c3 else tom(c3, 0.35), { U = e:N(12, 6), V = e:N(6, 4), De = -10 })
				if e.Q >= 3 then
					for _, l in { 1, -1 } do
						local p2, n2 = f:Pele(min(0.97, s + 0.05), 0.115 * l)
						e:M():Cone(p2, n2, r * 0.42, r * 0.95, tom(c1, 0.1), c3, 6)
					end
				end
			end
		end)
	end
	-- carinha
	e:Olhos(0.36, 0.16, -0.6, 0.29, { Gira = 10, Olha = 3, Pele = tom(c1, -0.1), Tam = 56, Iris = d.iris or "#3A2030" })
	e.Rosto = { Junta = e.Junta, X = 0.36, Y = 0.16, Z = -0.6, R = 0.29, D = unit(vec(0.17, 0.05, -1)) }
	local M = e:M()
	-- sorriso aberto com língua
	local n = e:N(14, 6)
	local cima, baixo = {}, {}
	for i = 0, n do
		local t = i / n * 2 - 1
		cima[i + 1] = vec(t * 0.3, -0.2 + 0.05 * t * t, -0.8 + 0.07 * t * t)
		baixo[i + 1] = vec(t * 0.3, -0.2 + 0.05 * t * t - 0.27 * sqrt(max(0, 1 - t * t)), -0.79 + 0.07 * t * t)
	end
	for i = 1, n do
		-- o rosto olha para -Z: a face aponta para lá
		M:Quad(cima[i], cima[i + 1], baixo[i + 1], baixo[i], cor("#6B1230"), cor("#8E1A3C"))
	end
	M:Bola({ vec(0, -0.4, -0.8), X, Y, Z }, 0.15, 0.08, 0.04, cor("#FF7A8E"), { U = 12, V = 6 })
	M:Tubo(cima, 0.03, tom(c1, -0.35), { Lados = 6 })
	M:Tubo(baixo, 0.03, tom(c1, -0.35), { Lados = 6 })
	for _, l in { 1, -1 } do
		M:Bola(Malha.Apoiar(vec(0.68 * l, -0.12, -0.6), unit(vec(0.4 * l, 0, -1))), 0.13, 0.03, 0.09, tom(cor("#FF7A9C"), 0.05), { U = 12, V = 5 })
	end
	if d.Extra then
		-- rastro de estrela cadente
		local cores = { c3, cor("#FFE27A"), cor("#7AE8FF") }
		for i = 0, e:N(8, 4) do
			local a = (i / e:N(8, 4) - 0.5) * 1.5
			local f = unit(vec(sin(a) * 0.62, 0.5 + cos(a) * 0.4, 1.25))
			e:M("Neon"):Pena(vec(sin(a) * 0.62, cos(a) * 0.4, 0.42), f, unit(Y - f * f.y), 2.2 + 0.8 * cos(a * 3), 0.24, 0.12, cores[i % 3 + 1], cores[i % 3 + 1], if e.Q >= 3 then 5 else 3)
		end
	end
	e.Cabeca = { Topo = vec(0, 1.9, 0), R = 0.45, Centro = vec(0, 0, 0), Raio = 1.2 }
	e.Dorso = vec(0, 0.4, 0.45)
end

return T
