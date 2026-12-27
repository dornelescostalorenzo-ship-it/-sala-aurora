--!native
--!nonstrict
-- Chão em malha: estrada de terra com lajes, deck de madeira da orla e calçamento da praça. O topo fica perto de y = 0.2.
local Malha = require(script.Parent.Parent.Malha)
local Obra = require(script.Parent.Obra)
local Tinta = Malha.Tinta

local vec, unit = vector.create, vector.normalize
local sin, cos, pi, max, min, floor, abs = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs
local tom, varia, cor, mistura = Tinta.Tom, Tinta.Varia, Tinta.De, Tinta.Mistura
local Y = vec(0, 1, 0)
local No, Em = Obra.No, Obra.Em

local T = {}

-- laje chata de contorno irregular (n lados), com a borda chanfrada
local function laje(m, x, z, rx, rz, y, alto, c, n, giro, R)
	local fora, dentro = {}, {}
	for i = 0, n - 1 do
		local a = giro + i / n * 2 * pi
		local k = 0.86 + R() * 0.26
		fora[i] = vec(x + sin(a) * rx * k, y, z + cos(a) * rz * k)
		dentro[i] = vec(x + sin(a) * rx * k * 0.86, y + alto, z + cos(a) * rz * k * 0.86)
	end
	local meio = vec(x, y + alto * (1.05 + R() * 0.1), z)
	for i = 0, n - 1 do
		local j = (i + 1) % n
		m:Quad(fora[i], fora[j], dentro[j], dentro[i], tom(c, -0.2))
		m:Tri(meio, dentro[i], dentro[j], tom(c, (R() - 0.5) * 0.12))
	end
end

-- ESTRADA de terra: 18 em X (o caminho segue Z), 12 de comprimento. Beira ondulada, marcas de roda, lajes e pedrinhas -------------------
function T.trilha(o, v)
	local R = o.R
	local clara, escura = cor("#E8B878"), cor("#C48C52")
	local m = o:De("Ground")
	local nx, nz = o:N(14, 8), o:N(9, 5)
	local L, F = 18, 12
	local g = {}
	-- a beira ondula igual nas duas pontas, para os pedaços se emendarem
	local function beira(t, lado)
		return 9 + 0.55 * sin(t * 2 * pi + lado * 1.3) + 0.3 * sin(t * 4 * pi + lado * 2 + 0.6)
	end
	for j = 0, nz do
		g[j] = {}
		local t = j / nz
		for i = 0, nx do
			local u = i / nx * 2 - 1
			local x = u * beira(t, if u < 0 then -1 else 1)
			local z = (t - 0.5) * F
			if i > 0 and i < nx and j > 0 and j < nz then
				x += (R() - 0.5) * L / nx * 0.6
				z += (R() - 0.5) * F / nz * 0.6
			end
			-- trilhos das rodas em x = ±3.4 e lombo no meio
			local roda = math.exp(-((abs(x) - 3.4) / 0.8) ^ 2)
			local borda = max(0, 1 - abs(u)) ^ 0.35
			local y = -0.03 + borda * (0.24 + 0.04 * cos(x * 0.5)) - roda * 0.08 + (if i > 0 and i < nx and j > 0 and j < nz then R() * 0.03 else 0)
			g[j][i] = { vec(x, y, z), roda, borda }
		end
	end
	for j = 0, nz - 1 do
		for i = 0, nx - 1 do
			local a, b, c, d = g[j][i], g[j + 1][i], g[j + 1][i + 1], g[j][i + 1]
			local k = (a[2] + c[2]) / 2 * 0.55 + (1 - (a[3] + c[3]) / 2) * 0.35
			local c1 = varia(mistura(clara, escura, min(1, k + R() * 0.16)), R(), R(), 0.05)
			local c2 = varia(mistura(clara, escura, min(1, k + R() * 0.16)), R(), R(), 0.05)
			m:Tri(a[1], b[1], c[1], c1)
			m:Tri(a[1], c[1], d[1], c2)
		end
	end
	-- lajes enterradas
	local s = o:De("Slate")
	local lajes = { { -6.4, -3.6, 1.5 }, { 0.4, -4, 1.7 }, { 6, -2.2, 1.3 }, { -1.2, 0.4, 1.4 }, { 1.9, 1.7, 1.1 }, { -6.8, 2.9, 1.2 }, { 0.2, 4.5, 1.5 }, { 6.7, 3.8, 1.6 } }
	for i, p in lajes do
		if o.Q >= 2 or i % 2 == 0 then
			local r = p[3] * (0.8 + R() * 0.4)
			laje(s, p[1] * (if v == 2 then -1 else 1) + (R() - 0.5), p[2] + (R() - 0.5) * 0.8, r * 1.2, r, 0.14, 0.13, varia(cor(if i % 3 == 0 then "#B9AFA6" else "#CDC3B8"), R(), R(), 0.08), o:N(7, 5), R() * 6, R)
		end
	end
	-- pedrinhas soltas, mais na beira
	for i = 1, o:N(16, 4) do
		local lado = if i % 2 == 0 then 1 else -1
		local x = lado * (if i % 4 == 0 then R() * 6 else 7.6 + R() * 1.6)
		local r = 0.16 + R() * 0.24
		o:Rocha("Slate", vec(x, 0.16, (R() - 0.5) * 11), r * 1.3, r * 0.8, r, varia(cor("#B4A99E"), R(), R(), 0.16), nil, 0.2)
	end
	for i = 1, o:N(6, 2) do
		local lado = if i % 2 == 0 then 1 else -1
		o:Capim("Grass", vec(lado * (9 + R() * 0.7), 0, (R() - 0.5) * 11), 0.45, 0.8 + R() * 0.5, 0.2, o:N(7, 4), cor("#4DAA2C"), cor("#9BEA55"))
	end
end

-- DECK da orla: tábuas atravessadas. 14 em X, 10 em Z ----------------------------------------------------------------------------------
function T.deck(o, v)
	local R = o.R
	local c = cor("#D29A5E")
	local n = 11
	for i = 0, n - 1 do
		local x = -7 + (i + 0.5) * 14 / n
		local comp = 10.2 + R() * 0.7
		o:Tabua("WoodPlanks", Em(x, 0.04 + R() * 0.03, (R() - 0.5) * 0.4, -90, 0, 0), 14 / n - 0.1, comp, 0.26, varia(c, R(), R(), 0.12), { Veios = o:N(2, 1), Treme = 0.03, Pregos = 0.9, Cabeca = 0.07 })
	end
end

-- CALÇAMENTO da praça: pedras de rio em fiadas tortas. 19 x 20 -------------------------------------------------------------------------------
function T.calcada(o, v)
	local R = o.R
	local c0, c1 = cor("#D9D2E6"), cor("#AFA3C8")
	local m = o:De("Cobblestone")
	m:Quad(vec(9.5, 0.12, -10), vec(-9.5, 0.12, -10), vec(-9.5, 0.12, 10), vec(9.5, 0.12, 10), cor("#8F84A8"))
	local nz = o:N(11, 7)
	local nx = o:N(10, 6)
	for j = 0, nz - 1 do
		for i = 0, nx - 1 do
			local x = -9.5 + (i + 0.5 + (if j % 2 == 0 then 0.25 else -0.25)) * 19 / nx
			local z = -10 + (j + 0.5) * 20 / nz
			local k = (if (floor(i / 2) + floor(j / 2)) % 2 == 0 then 0.2 else 0.75) + (R() - 0.5) * 0.3
			laje(m, x, z, 19 / nx * 0.53, 20 / nz * 0.53, 0.12, 0.14 + R() * 0.05, varia(mistura(c0, c1, k), R(), R(), 0.05), o:N(7, 5), R() * 6, R)
		end
	end
	for i = 1, o:N(4, 1) do
		o:Capim("Grass", vec((R() - 0.5) * 17, 0.1, (R() - 0.5) * 18), 0.3, 0.6, 0.16, 6, cor("#4DAA2C"), cor("#9BEA55"))
	end
end

return T
