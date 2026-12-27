--!native
--!nonstrict
-- Enfeites das águas profundas: vulcão, fossa abissal, Atlântida e mar cósmico.
local Malha = require(script.Parent.Parent.Malha)
local Obra = require(script.Parent.Obra)
local Tinta = Malha.Tinta

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, max, min, floor, abs, rad, deg = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs, math.rad, math.deg
local tom, varia, cor, mistura = Tinta.Tom, Tinta.Varia, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local No, Em, por, Base = Obra.No, Obra.Em, Malha.Por, Obra.Base
local OURO = cor("#FFCB3D")

local T = {}

-- fita acesa que escorre por uma lista de pontos, com crosta dos lados
local function lava(o, pts, normal, largo, semCrosta)
	local n = o:De("Neon")
	local U, L = {}, {}
	for i = 1, #pts do
		local d = unit(pts[min(i + 1, #pts)] - pts[max(i - 1, 1)])
		U[i] = unit(normal(i))
		L[i] = unit(cross(d, U[i]))
	end
	for i = 1, #pts - 1 do
		local w0, w1 = largo((i - 1) / (#pts - 1)), largo(i / (#pts - 1))
		local h0, h1 = 0.5 + 0.2 * sin(i * 1.7), 0.5 + 0.2 * sin((i + 1) * 1.7)
		local a, b = pts[i] + U[i] * h0, pts[i + 1] + U[i + 1] * h1
		local c0, c1 = cor("#FF6A14"), cor("#FFD25A")
		local q = { pts[i] - L[i] * w0, pts[i] + L[i] * w0, pts[i + 1] - L[i + 1] * w1, pts[i + 1] + L[i + 1] * w1 }
		-- dois panos: borda laranja, miolo amarelo
		n:Quad(q[1], a, b, q[3], c0, c0)
		n:Quad(a, q[2], q[4], b, c0, c0)
		local m0, m1 = w0 * 0.42, w1 * 0.42
		n:Quad(a - L[i] * m0 + U[i] * 0.07, a + L[i] * m0 + U[i] * 0.07, b + L[i + 1] * m1 + U[i + 1] * 0.07, b - L[i + 1] * m1 + U[i + 1] * 0.07, c1)
		if not semCrosta and i % 2 == 1 then
			for _, s in { -1, 1 } do
				local k = 0.8 + o.R() * 0.9
				o:Rocha("Basalt", pts[i] + L[i] * (w0 + 0.4) * s, k * 1.3, k, k * 1.5, cor("#2C1D22"), nil, 0.2)
			end
		end
	end
end

-- VULCÃO: 96 de base, cratera em y = 72, sulcos de lava ---------------------------------------------------------------------------------------
function T.vulcao(o)
	local R = o.R
	local n, m = o:N(42, 22), o:N(15, 9)
	local c0, c1 = cor("#2E1F25"), cor("#7A4C46")
	local function raio(t)
		return 48 * (1 - t) ^ 1.35 + 11.5
	end
	local canais = {}
	for i = 0, 5 do
		canais[i + 1] = i / 6 * 2 * pi + 0.3
	end
	local function P(i, j)
		local t = i / m
		local a = j / n * 2 * pi
		local s = 1 + 0.085 * sin(a * 9 + t * 3) * (1 - t * 0.5) + 0.05 * sin(a * 17 + i * 2.1) + 0.04 * sin(i * 3.7 + a * 4)
		-- sulco onde passa a lava
		for _, k in canais do
			local d = abs((a - k - t * 0.24 + pi) % (2 * pi) - pi)
			if d < 0.16 then
				s -= 0.075 * (1 - d / 0.16)
			end
		end
		local r = raio(t) * s
		return vec(sin(a) * r, -8 + t * 80 + 1.4 * sin(a * 5 + i), cos(a) * r)
	end
	local g = o:De("Basalt")
	for i = 0, m - 1 do
		for j = 0, n - 1 do
			local c = varia(mistura(c1, c0, min(1, 0.25 + i / m * 0.7 + 0.25 * sin(j * 2.4 + i))), R(), R(), 0.09)
			g:Quad(P(i, j), P(i, j + 1), P(i + 1, j + 1), P(i + 1, j), c, tom(c, 0.06))
		end
	end
	-- lábio da cratera e lago de lava
	for j = 0, n - 1 do
		local a, b = P(m, j), P(m, j + 1)
		local a2, b2 = vec(a.x * 0.8, a.y - 1.2, a.z * 0.8), vec(b.x * 0.8, b.y - 1.2, b.z * 0.8)
		local a3, b3 = vec(a.x * 0.74, 68, a.z * 0.74), vec(b.x * 0.74, 68, b.z * 0.74)
		g:Quad(a, b, b2, a2, cor("#5A3A38"), cor("#8A4A34"))
		g:Quad(a2, b2, b3, a3, cor("#8A4A34"), cor("#FF7A24"))
		o:De("Neon"):Tri(a3 + Y * 0.6, b3 + Y * 0.6, vec(0, 69, 0), cor("#FF7A1A"), cor("#FF7A1A"), cor("#FFE27A"))
		if j % 3 == 0 then
			local k = 1.4 + R() * 1.8
			o:Rocha("Basalt", a + Y * 0.4, k * 1.3, k * 1.2, k, c0, nil, 0.2)
		end
	end
	for q, k in canais do
		local pts = {}
		local fim = if q % 3 == 0 then 2 else 0
		for i = m, fim, -1 do
			local t = i / m
			local a = k + t * 0.24
			local r = raio(t) * 0.975
			pts[#pts + 1] = vec(sin(a) * r, -7.2 + t * 80, cos(a) * r)
		end
		lava(o, pts, function(i)
			return vec(pts[i].x, 22, pts[i].z)
		end, function(t)
			return 1.8 + t * 1.6 + 0.5 * sin(t * 20 + q)
		end, o.Q < 2)
	end
	-- pedregulhos e fendas acesas na base
	for i = 1, o:N(22, 9) do
		local a = i * 2.4
		local r = 46 + R() * 7
		local k = 2.4 + R() * 3.4
		o:Rocha("Basalt", vec(sin(a) * r, 0, cos(a) * r), k * 1.2, k, k, mistura(c0, c1, R()), nil, 0.2)
	end
	for i = 1, o:N(14, 5) do
		local a, t = R() * 2 * pi, 0.1 + R() * 0.6
		local r = raio(t) * 1.03
		local p = vec(sin(a) * r, -8 + t * 80, cos(a) * r)
		o:De("Basalt"):Cristal(p, unit(vec(sin(a), 0.9, cos(a))), 1.6 + R() * 1.6, 5 + R() * 6, c0, 5, R)
	end
end

-- LAVA escorrendo do paredão: cai de y = 30 em x = 0 para -X, com poça na água --------------------------------------------------------------------
function T.lavafall(o)
	for k = -1, 1 do
		local pts = {}
		local n = o:N(12, 6)
		for i = 0, n do
			local t = i / n
			pts[i + 1] = vec(-0.6 - 2.2 * t * t - 0.5 * abs(sin(t * 7 + k)), 30 - t * 32 + (if k == 0 then 1.4 else 0), k * 4.2 + 0.8 * sin(t * 6 + k * 2))
		end
		lava(o, pts, function()
			return vec(-1, 0.15, 0)
		end, function(t)
			return 2 + 0.6 * sin(t * 9 + k) + t * 0.8
		end)
	end
	local n = o:N(22, 12)
	local forma = {}
	for j = 0, n - 1 do
		forma[j] = 0.86 + o.R() * 0.3
	end
	o:De("Neon"):Torno(Em(-7, -2, 0), { { 11, 0 }, { 10, 0.5 }, { 5, 0.75 }, { 0, 0.8 } }, n, function(t)
		return mistura(cor("#FF5A10"), cor("#FFD25A"), t)
	end, {
		Treme = function(_, j)
			return forma[j % n]
		end,
	})
	for j = 0, n - 1 do
		local a = j / n * 2 * pi
		local k = 0.9 + o.R() * 1.2
		o:Rocha("Basalt", vec(-7 + sin(a) * 11 * forma[j], -1.7, cos(a) * 11 * forma[j]), k * 1.5, k, k * 1.3, cor("#2C1D22"), nil, 0.2)
	end
	for i = 1, o:N(9, 4) do
		local a = i * 2.4
		o:De("Basalt"):Pedra(Em(-7 + sin(a) * 5, -1.2, cos(a) * 5, 0, i * 40, 0), 1.4, 0.4, 1.1, cor("#3A262B"), 0.18, o.R, true)
	end
end

-- PEDRA RACHADA com brasa por dentro. Raio 5
function T.brasa(o, v)
	local R = o.R
	local c = cor("#3C292E")
	o:De("Neon"):Pedra(Em(0, 1.2, 0), 3.5, 3.1, 3.5, function(_, y)
		return mistura(cor("#FF5210"), cor("#FFC24A"), 0.5 + y * 0.5)
	end, 0.1, R, o.Q >= 2)
	for i = 1, o:N(13, 8) do
		local d = Obra.Espiral(i, o:N(13, 8), 0.4)
		if d.y > -0.6 then
			local k = 1.7 + R() * 0.9
			o:De("Basalt"):Pedra({ vec(0, 1.2, 0) + d * vec(3.2, 2.9, 3.2), unit(cross(d, vec(0.3, 1, 0.2))), unit(cross(unit(cross(d, vec(0.3, 1, 0.2))), d)), d }, k * 1.12, k * 1.05, 0.95, varia(tom(c, d.y * 0.16), R(), R(), 0.08), 0.18, R, true)
		end
	end
	for i = 1, 5 do
		local a = i * 1.26 + v
		o:Rocha("Basalt", vec(sin(a) * 5, -0.2, cos(a) * 4.8), 1.3, 0.9, 1.2, c, nil, 0.2)
	end
end

-- POÇA DE LAVA viva na água: crosta quebrada em placas com lava por baixo. Raio 9
function T.pocalava(o, v)
	local R = o.R
	local n = o:N(18, 10)
	local forma = {}
	for j = 0, n - 1 do
		forma[j] = 0.82 + R() * 0.34
	end
	o:De("Neon"):Torno(Base, { { 9, 0 }, { 8.4, 0.34 }, { 4, 0.5 }, { 0, 0.55 } }, n, function(t)
		return mistura(cor("#FF5A10"), cor("#FFCE55"), t * 0.9)
	end, {
		Treme = function(_, j)
			return forma[j % n]
		end,
	})
	for i = 1, 6 + v do
		local a = i * 2.4
		local r = 2 + (i % 3) * 2.2
		o:De("Basalt"):Pedra(Em(sin(a) * r, 0.5, cos(a) * r, 0, i * 57, 0), 1.7 + R(), 0.42, 1.3 + R() * 0.6, cor("#33232A"), 0.2, R, true)
	end
	for j = 0, n - 1 do
		if j % 2 == 0 then
			local a = j / n * 2 * pi
			o:Rocha("Basalt", vec(sin(a) * 8.8 * forma[j], 0, cos(a) * 8.8 * forma[j]), 1.7, 0.8, 1.3, cor("#2C1D22"), nil, 0.2)
		end
	end
end

-- FOSSA ABISSAL -----------------------------------------------------------------------------------------------------------------------------------------
-- tentáculo saindo da água com ventosas. Altura ~26; v muda a curva
function T.tentaculo(o, v)
	local c0, c1 = o:Cor(1, "#5A2E96"), o:Cor(2, "#FF8AD6")
	local claro = mistura(c0, c1, 0.4)
	local n = o:N(26, 13)
	local pts = {}
	for i = 0, n do
		local t = i / n
		local a = v * 1.3 + t * 3.6
		local enrola = max(0, t - 0.62) * 4.4
		pts[i + 1] = vec(sin(a) * (2 + 5 * sin(t * pi)) + sin(enrola * 2) * 2, -6 + 32 * sin(min(1, t * 1.12) * pi / 2) - max(0, t - 0.86) * 30, cos(a) * (2 + 5 * sin(t * pi)))
	end
	local T0, U, L = Malha.Trilho(pts, vec(sin(v), 0.2, cos(v)))
	local lados = o:N(14, 8)
	local function raio(t)
		return 4.1 * (1 - t) ^ 0.8 + 0.28
	end
	o:De("Leather"):Tubo(pts, raio, function(t, a)
		local ventre = a > 0.36 and a < 0.64
		return if ventre then tom(claro, 0.14) else tom(c0, 0.1 * sin(t * 60) + (if floor(a * 20) % 3 == 0 then 0.12 else 0))
	end, { Lados = lados, Cima = vec(sin(v), 0.2, cos(v)), Liso = true })
	-- ventosas em duas fileiras, no ventre
	for i = 2, #pts - 2 do
		local t = (i - 1) / n
		local r = raio(t)
		for _, s in { -1, 1 } do
			local fora = unit(-U[i] + L[i] * 0.5 * s)
			local q = Malha.Apoiar(pts[i] + fora * r * 0.93, fora)
			o:De("Glass0"):Torno(q, { { r * 0.34, -0.05 }, { r * 0.36, r * 0.12 }, { r * 0.26, r * 0.18 }, { r * 0.14, r * 0.02 }, { 0, 0 } }, o:N(9, 6), function(tt)
				return if tt > 0.6 then tom(c1, -0.4) else tom(c1, 0.1)
			end)
		end
		-- verrugas luminosas no dorso
		if i % 3 == 0 then
			local d = unit(U[i] + L[i] * (if i % 2 == 0 then 0.6 else -0.6))
			o:De("Neon"):Bola({ pts[i] + d * r * 0.97, X, Y, Z }, r * 0.1 + 0.08, r * 0.1 + 0.08, r * 0.1 + 0.08, cor("#B388FF"), { U = 6, V = 4 })
		end
	end
	-- espuma na base
	for i = 1, o:N(18, 9) do
		local a = i / o:N(18, 9) * 2 * pi
		local k = 0.7 + o.R() * 0.8
		o:De("SmoothPlastic"):Pedra(Em(pts[4].x + sin(a) * 5, 0.1, pts[4].z + cos(a) * 5, 0, i * 40, 0), k, k * 0.6, k, cor("#C9BEFF"), 0.12, o.R, true)
	end
end

-- TOCA com dois olhos acesos, na parede (face em -Z; 14 de largura, 9 de altura). Paleta: cor dos olhos
function T.toca(o)
	local c = o:Cor(1, "#FFE95C")
	local n = o:N(18, 10)
	local anel, fundo = {}, {}
	for i = 0, n - 1 do
		local a = i / n * 2 * pi
		local k = 0.88 + o.R() * 0.24
		anel[i] = vec(cos(a) * 7 * k, sin(a) * 4.4 * k, -0.5)
		fundo[i] = vec(cos(a) * 5.4 * k, sin(a) * 3.3 * k, -0.2)
	end
	local m = o:De("Slate")
	for i = 0, n - 1 do
		local k = (i + 1) % n
		m:Quad(fundo[i] - Z * 0.3, fundo[k] - Z * 0.3, anel[k], anel[i], cor("#0B0720"), cor("#1D1446"))
		m:Tri(fundo[k] - Z * 0.3, fundo[i] - Z * 0.3, vec(0, 0, -0.35), cor("#0B0720"), cor("#0B0720"), cor("#050310"))
		local r = 1 + o.R() * 0.8
		o:Rocha("Basalt", anel[i] * 1.06, r * 1.4, r * 1.1, r, cor("#3A2A7A"), nil, 0.2)
	end
	for _, s in { -1, 1 } do
		local q = Em(2.5 * s, 0.4, -0.7, 0, 180, 0)
		o:De("Neon"):Recorte(No(q, 0, 0, 0, 0, 0, 16 * s), { { -1.5, 0 }, { -0.8, -0.8 }, { 0.4, -1 }, { 1.4, -0.4 }, { 1.6, 0.4 }, { 0.6, 0.6 }, { -0.6, 0.5 } }, 0.3, c)
		o:De("SmoothPlastic"):Recorte(No(q, 0, -0.1, 0.2), { { -0.2, -0.8 }, { 0.2, -0.8 }, { 0.26, 0 }, { 0.16, 0.5 }, { -0.16, 0.5 }, { -0.26, 0 } }, 0.2, cor("#0B0720"))
	end
	-- dentes
	for i = -3, 3 do
		o:De("SmoothPlastic"):Cone(vec(i * 0.9, -1.5 - abs(i) * -0.1, -0.8), unit(vec(0, -1, -0.1)), 0.34, 1.1, cor("#E9E2FF"), cor("#FFFFFF"), 5)
	end
end

-- VORAGEM: funil em espiral. Raio 37; o miolo (braços) gira sozinho na peça "voragembraco"
function T.voragem(o)
	local n, m = o:N(48, 24), o:N(9, 5)
	local a0, a1 = cor("#0D0830"), cor("#5A48D8")
	local g = o:De("Glass0")
	local function P(i, j)
		local t = i / m
		local r = 38 * (1 - t) ^ 0.9 + 4
		local a = j / n * 2 * pi + t * 2.4
		return vec(sin(a) * r, 0.9 * (1 - t) ^ 2 + 0.25 * sin(a * 7) * (1 - t), cos(a) * r), t
	end
	for i = 0, m - 1 do
		for j = 0, n - 1 do
			local c = mistura(a1, a0, i / m)
			if (j // 4 + i // 3) % 2 == 0 then
				c = tom(c, 0.16)
			end
			g:Quad((P(i, j)), (P(i, j + 1)), (P(i + 1, j + 1)), (P(i + 1, j)), c)
		end
	end
	o:De("SmoothPlastic"):Torno(Em(0, 0.02, 0), { { 5, 0 }, { 0, 0.02 } }, n // 2, cor("#05030E"))
end
function T.voragembraco(o)
	local m = o:De("SmoothPlastic")
	for b = 0, 3 do
		for faixa = 0, 1 do
			local n = o:N(22, 11)
			local ant
			for k = 0, n do
				local t = k / n
				local a = b / 4 * 2 * pi + t * 2.6 + faixa * 0.26
				local r = 5 + t * (30 - faixa * 5)
				local w = (0.5 + 1.9 * sin(t * pi)) * (1 - faixa * 0.45)
				local d, l = vec(sin(a), 0, cos(a)), vec(cos(a), 0, -sin(a))
				local s = unit(d + l * -0.5)
				local c = vec(sin(a) * r, 0.7 + 0.5 * sin(k * 1.4), cos(a) * r)
				local linha = { c - s * w, c + Y * 0.6, c + s * w }
				if ant then
					local cc = mistura(cor("#7A68F5"), cor("#E6DEFF"), 0.4 + 0.4 * sin(k * 1.9 + faixa))
					m:Quad(ant[2], linha[2], linha[1], ant[1], cc)
					m:Quad(ant[3], linha[3], linha[2], ant[2], tom(cc, 0.12))
				end
				ant = linha
			end
			for k = 1, o:N(8, 3) do
				local t = k / 9
				local a = b / 4 * 2 * pi + t * 2.6 + 0.1
				local r = 7 + t * 30
				local kk = 0.5 + o.R() * 0.8
				m:Pedra(Em(sin(a) * r, 1.2, cos(a) * r, 0, k * 50, 0), kk, kk * 0.7, kk, cor("#F2EEFF"), 0.1, o.R, true)
			end
		end
	end
end

-- cogumelo gigante bioluminescente (13 de chapéu, 15 de altura). Paleta: cor
function T.cogumelao(o, v)
	local c = o:Cor(1, "#5CF0FF")
	local pe = cor("#B9A8FF")
	local n = o:N(26, 14)
	local topo = vec(0.6 * sin(v), 11, 0.6 * cos(v))
	o:De("SmoothPlastic"):Tubo(Malha.Bezier(vec(0, -0.6, 0), vec(-0.5, 4, 0.2), topo - Y * 4, topo, 8), function(t)
		return 1.7 - 0.9 * t + 0.6 * (1 - t) ^ 6
	end, function(t, a)
		return tom(pe, -0.2 + t * 0.2 + 0.08 * sin(a * 40))
	end, { Lados = o:N(12, 8) })
	local q = Em(topo.x, topo.y - 1, topo.z, 6, 0, -4)
	o:De("Neon"):Torno(q, { { 6.6, 0 }, { 6.8, 0.6 }, { 5.8, 2.4 }, { 3.8, 3.9 }, { 1.6, 4.7 }, { 0, 4.9 } }, n, function(t, a)
		return tom(c, 0.36 * t - 0.06 + (if floor(a * n + 0.5) % 4 == 0 then 0.12 else 0))
	end, {
		Treme = function(i, j)
			return if i <= 2 then 1 + 0.035 * sin(j * 1.9) else 1
		end,
	})
	-- lamelas por baixo
	for i = 0, n - 1 do
		local a = i / n * 2 * pi
		local d, l = vec(sin(a), 0, cos(a)), vec(cos(a), 0, -sin(a)) * 0.12
		local a0, a1, b0, b1 = por(q, d.x * 6.5, 0.05, d.z * 6.5), por(q, d.x * 0.9, 0.05, d.z * 0.9), por(q, d.x * 5.4, -0.7, d.z * 5.4), por(q, d.x * 0.9, -1.1, d.z * 0.9)
		o:De("SmoothPlastic"):Quad(a0 + l, a1 + l, b1 + l, b0 + l, tom(c, 0.55), tom(c, 0.2))
		o:De("SmoothPlastic"):Quad(a1 - l, a0 - l, b0 - l, b1 - l, tom(c, 0.55), tom(c, 0.2))
	end
	o:De("SmoothPlastic"):Torno(q, { { 0.5, 0.1 }, { 6.6, 0 } }, n, tom(c, 0.3))
	-- pintas e gotas acesas
	for i = 1, o:N(11, 6) do
		local d = Obra.Espiral(i, o:N(22, 12), 1)
		if d.y > 0.12 then
			local p = por(q, d.x * 6.1, 0.5 + d.y * 4.2, d.z * 6.1)
			o:De("SmoothPlastic"):Bola(Malha.Apoiar(p, unit(vec(d.x, d.y * 1.4, d.z))), 0.8, 0.26, 0.8, cor("#FFFFFF"), { U = 9, V = 5 })
		end
	end
	for i = 1, o:N(7, 3) do
		local a = i * 0.9
		local p = por(q, sin(a) * 6.3, 0, cos(a) * 6.3)
		local h = 1 + o.R() * 2
		o:De("Neon"):Tubo({ p, p - Y * h }, 0.06, tom(c, 0.3), { Lados = 3 })
		o:De("Neon"):Bola({ p - Y * (h + 0.2), X, Y, Z }, 0.24, 0.32, 0.24, tom(c, 0.5), { U = 7, V = 5 })
	end
	-- filhotes no pé
	for i = 1, 3 do
		local a = i * 2.1 + v
		local p = vec(sin(a) * 2.8, 0, cos(a) * 2.6)
		o:De("SmoothPlastic"):Tubo({ p - Y * 0.4, p + Y * (1.4 + i * 0.4) }, { 0.36, 0.22 }, pe, { Lados = 7 })
		o:De("Neon"):Torno(Em(p.x, 1.2 + i * 0.4, p.z), { { 1.1, 0 }, { 0.9, 0.5 }, { 0, 1 } }, 10, tom(c, 0.12))
	end
end

-- ATLÂNTIDA ----------------------------------------------------------------------------------------------------------------------------------------------------
-- uma coluna canelada em q, com altura alt
local function coluna(o, q, alt, quebrada)
	local n = o:N(20, 10)
	local marm = cor("#FFFFFF")
	local m = o:De("Marble")
	m:Caixa(No(q, 0, 0.6, 0), 8.4, 1.2, 8.4, cor("#F1E8D4"), 0.18)
	m:Torno(No(q, 0, 1.2, 0), { { 3.9, 0 }, { 4, 0.36 }, { 3.6, 0.7 }, { 3.2, 0.8 }, { 3.3, 1.1 }, { 2.9, 1.4 } }, n, tom(marm, -0.04))
	-- fuste com caneluras: raio alterna
	local seg = o:N(5, 3)
	local perfil = {}
	for i = 0, seg do
		local t = i / seg
		perfil[i + 1] = { 2.75 * (1 - 0.14 * t * t), 2.6 + t * (alt - 0.6) }
	end
	local rasgo = {}
	for j = 0, n - 1 do
		rasgo[j] = o.R()
	end
	m:Torno(q, perfil, n, function(t, a)
		local s = floor(a * n + 0.5) % 2
		return tom(marm, -0.02 - s * 0.12 + 0.02 * sin(t * 9))
	end, {
		Treme = function(i, j)
			return if j % 2 == 0 then 1 else 0.88
		end,
	})
	if quebrada then
		-- topo lascado
		for j = 0, n - 1 do
			local a0, a1 = j / n * 2 * pi, (j + 1) / n * 2 * pi
			local r = 2.3
			local y = 2 + alt
			local h0, h1 = rasgo[j] * 2.4, rasgo[(j + 1) % n] * 2.4
			m:Quad(por(q, sin(a0) * r, y, cos(a0) * r), por(q, sin(a1) * r, y, cos(a1) * r), por(q, sin(a1) * r, y + h1, cos(a1) * r), por(q, sin(a0) * r, y + h0, cos(a0) * r), tom(marm, -0.08))
			m:Tri(por(q, sin(a0) * r, y + h0, cos(a0) * r), por(q, sin(a1) * r, y + h1, cos(a1) * r), por(q, 0, y + 0.8, 0), tom(marm, -0.02))
		end
		return
	end
	-- capitel com volutas e folhas
	local y = alt + 2
	o:De("Foil"):Torno(No(q, 0, y - 0.5, 0), { { 2.5, 0 }, { 2.8, 0.2 }, { 2.5, 0.5 } }, n, OURO)
	m:Torno(No(q, 0, y, 0), { { 2.4, 0 }, { 2.7, 0.5 }, { 3.6, 1.2 }, { 3.6, 1.4 } }, n, tom(marm, -0.04))
	for i = 0, 7 do
		local a = i / 8 * 2 * pi
		local d = q[2] * sin(a) + q[4] * cos(a)
		o:De("Foil"):Lasca(por(q, sin(a) * 2.4, y + 0.1, cos(a) * 2.4), unit(q[3] + d * 0.42), d, 1.7, 1.1, 0.24, -0.3, OURO, tom(OURO, 0.3), o.Q < 2)
	end
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			m:Toro({ por(q, 3.1 * sx, y + 0.9, 3.1 * sz), unit(q[2] * sx + q[4] * sz), q[3], unit(q[2] * -sx * 1 + q[4] * sz) }, 0.62, 0.3, o:N(12, 8), 5, marm)
		end
	end
	m:Caixa(No(q, 0, y + 1.8, 0), 8.2, 0.9, 8.2, marm, 0.18)
end
-- P = { altura, "quebrada" }
function T.coluna(o)
	coluna(o, Base, tonumber(o.P[1] or "20") :: number, o.P[2] == "quebrada")
	-- algas e conchas no pé
	for i = 1, o:N(12, 5) do
		local a = i * 2.4
		o:De("Grass"):Lasca(vec(sin(a) * 4, 1.1, cos(a) * 4), unit(vec(sin(a) * 0.3, 1, cos(a) * 0.3)), vec(sin(a), 0, cos(a)), 2 + o.R() * 2, 0.6, 0.14, 0.3, cor("#1E9A7C"), cor("#7AF0CE"), true)
	end
	if o.P[2] == "quebrada" then
		o:De("Marble"):Talha(Malha.Cantos(Em(6, 1, 3, 20, 30, 10), 4, 3, 3.4, 0.5, o.R), 0.5, cor("#F1E8D4"))
		o:De("Marble"):Talha(Malha.Cantos(Em(-5.6, 0.6, -3, 10, 70, -14), 2.4, 2, 2.6, 0.4, o.R), 0.4, cor("#FFFFFF"))
	end
end

-- DOMO turquesa sobre tambor com arcos. 16 de lado, 21 de altura
function T.domo(o)
	local n = o:N(24, 14)
	local marm = cor("#FBF6EA")
	o:De("Marble"):Caixa(Em(0, 0.5, 0), 16, 1.2, 16, tom(marm, -0.06), 0.24)
	o:De("Marble"):Torno(Em(0, 1, 0), { { 6.4, 0 }, { 6.4, 5.4 }, { 7.4, 5.8 }, { 7.6, 6.6 }, { 6.8, 7 } }, n, function(t, a)
		return tom(marm, 0.03 * sin(a * 60) - 0.02)
	end)
	for i = 0, 7 do
		local a = i / 8 * 2 * pi
		local d = vec(sin(a), 0, cos(a))
		local q = Malha.Apoiar(d * 6.4 + Y * 3.6, Y, d)
		o:De("Neon"):Recorte(No(q, 0, 0, -0.05, 0, 180, 0), { { -1.2, -2 }, { 1.2, -2 }, { 1.2, 0.8 }, { 0.8, 1.6 }, { 0, 1.95 }, { -0.8, 1.6 }, { -1.2, 0.8 } }, 0.2, cor("#8FF5E0"))
		o:De("Marble"):Torno(Em(d.x * 6.9 * cos(pi / 8) + cos(a) * 6.9 * sin(pi / 8), 1, d.z * 6.9 * cos(pi / 8) - sin(a) * 6.9 * sin(pi / 8)), { { 0.7, 0 }, { 0.5, 0.4 }, { 0.44, 4.8 }, { 0.8, 5.5 } }, o:N(9, 6), marm)
	end
	-- cúpula com gomos
	o:De("Glass0"):Torno(Em(0, 7.8, 0), { { 6.7, 0 }, { 7, 1.6 }, { 6.5, 4 }, { 5, 6.6 }, { 2.8, 8.6 }, { 0.6, 9.8 } }, n, function(t, a)
		return tom(cor("#2FC9A8"), (if floor(a * n + 0.5) % 2 == 0 then 0.18 else -0.08) + t * 0.1)
	end, {
		Treme = function(i, j)
			return if j % 2 == 0 then 1 else 0.955
		end,
	})
	o:De("Foil"):Toro(Em(0, 7.9, 0), 6.9, 0.34, n, 6, OURO)
	o:De("Foil"):Torno(Em(0, 17.3, 0), { { 1, 0 }, { 0.6, 0.5 }, { 1, 1.1 }, { 0.3, 1.9 }, { 0.5, 2.5 }, { 0, 4.4 } }, 10, OURO)
end

-- TEMPLO com oito colunas, frontão esculpido e tridente. 84 x 60 de base; frente em +Z (lado da fazenda)
function T.templo(o)
	local R = o.R
	local marm, areia = cor("#FFFFFF"), cor("#EDE2C8")
	for k, s in { { 84, 60, -3, 4 }, { 76, 53, 1, 3 }, { 69, 47, 4, 2.6 } } do
		local c = mistura(areia, marm, (k - 1) / 2)
		o:De("Marble"):Caixa(Em(0, s[3] + s[4] / 2, 0), s[1] - 1.4, s[4], s[2] - 1.4, c, 0.1)
		for f = 0, 3 do
			local l, p = if f % 2 == 0 then s[1] else s[2], if f % 2 == 0 then s[2] else s[1]
			o:Alvenaria("Marble", No(Em(0, s[3], 0, 0, f * 90, 0), -l / 2 + 0.4, 0, p / 2 - 0.8), l - 0.8, s[4], c, tom(c, -0.12), { Fora = 0.6, Alt = { s[4], s[4] }, Larg = { 5, 9 }, Treme = 0.08, Chanfro = 0.3 })
		end
	end
	for k = 0, 4 do
		for _, z in { -18, 18 } do
			if not (k == 4 and z < 0) then
				coluna(o, Em(-28 + k * 14, 6.6, z), 22)
			end
		end
	end
	coluna(o, Em(28, 6.6, -18), 13, true)
	-- entablamento com friso de ondas, frontão e telhas
	o:De("Marble"):Caixa(Em(0, 36.6, 0), 72, 4, 49, areia, 0.3)
	o:De("Marble"):Caixa(Em(0, 39.4, 0), 75, 1.6, 52, marm, 0.3)
	for _, s in { 0, 180 } do
		local q = No(Em(0, 36.6, 0, 0, s, 0), 0, 0, 24.6)
		for i = -8, 8 do
			o:De("Foil"):Toro(No(q, i * 4.1, 0, 0.1, 90, 0, 0), 1.1, 0.24, o:N(12, 7), 4, OURO, { Ate = 0.78 })
		end
		-- tímpano
		local f = No(Em(0, 40.2, 0, 0, s, 0), 0, 0, 24)
		o:De("Marble"):Recorte(f, { { -35, 0 }, { 35, 0 }, { 0, 13.4 } }, 1.4, areia)
		o:De("Foil"):Toro(No(f, 0, 5, 0.9, 90, 0, 0), 3.6, 0.5, o:N(24, 12), 6, OURO)
		o:De("Foil"):Recorte(No(f, 0, 5, 0.8), Malha.Estrela(8, 2.7, 1.2), 0.6, OURO, { Chanfro = 0.16 })
		for _, x in { -1, 1 } do
			-- peixes esculpidos dos dois lados do sol
			o:De("Marble"):Bola(No(f, 12.6 * x, 3.4, 0.8, 0, 0, 12 * -x), 4.4, 1.7, 0.9, marm, { U = o:N(14, 9), V = 7 })
			o:De("Marble"):Recorte(No(f, 17.6 * x, 2.3, 0.8), if x > 0 then { { -0.6, 0 }, { 2, -1.4 }, { 1.2, 0 }, { 2, 1.6 } } else { { 0.6, 0 }, { -2, 1.6 }, { -1.2, 0 }, { -2, -1.4 } }, 0.7, marm)
			o:De("SmoothPlastic"):Bola(No(f, 10 * x, 4.2, 1.5), 0.3, 0.3, 0.2, cor("#1F8A78"), { U = 7, V = 5 })
		end
		o:Viga("Marble", por(f, -37, -0.4, 0.4), por(f, 0, 14.6, 0.4), 2.6, 1.4, marm)
		o:Viga("Marble", por(f, 37, -0.4, 0.4), por(f, 0, 14.6, 0.4), 2.6, 1.4, marm)
	end
	for _, s in { -1, 1 } do
		local ang = deg(math.atan2(13.4, 36))
		local comp = math.sqrt(36 * 36 + 13.4 * 13.4)
		-- plano das telhas: X = comprimento (Z do mundo), Y = subida, Z = para fora
		local sobe = unit(vec(-36 * s, 13.4, 0))
		local fora = unit(vec(13.4 * s, 36, 0))
		local lado = cross(sobe, fora)
		local origem = vec(36.5 * s, 40.6, 0) - lado * 24
		o:Telhas("ClayRoofTiles", { origem, lado, sobe, fora }, 48, comp, o:N(16, 9), o:N(9, 5), cor("#2FC9A8"), cor("#23A88C"), { Redonda = true })
		if ang > 90 then
			return
		end
	end
	o:Tronco("Marble", { vec(0, 54.8, -26), vec(0, 54.8, 26) }, function()
		return 1.1
	end, marm, { Lados = 8, Cima = Y, Funda = 0.02 })
	-- estátua do tridente na frente
	local g = o:De("Foil")
	local tz = 27
	o:De("Marble"):Torno(Em(0, 6.6, tz - 4), { { 3.8, 0 }, { 3.8, 1 }, { 2.8, 1.6 }, { 2.4, 3.4 }, { 3, 4 }, { 0, 4.2 } }, o:N(16, 9), marm)
	g:Tubo({ vec(0, 10, tz - 4), vec(0, 40, tz - 4) }, 0.95, OURO, { Lados = o:N(12, 7) })
	for i = 0, 5 do
		g:Toro(Em(0, 14 + i * 4, tz - 4), 1, 0.24, 14, 5, tom(OURO, 0.2))
	end
	g:Tubo(Malha.Suave({ vec(-5.8, 44, tz - 4), vec(-5.4, 38.6, tz - 4), vec(0, 36.6, tz - 4), vec(5.4, 38.6, tz - 4), vec(5.8, 44, tz - 4) }, o:N(5, 3)), 0.86, OURO, { Lados = o:N(10, 6) })
	for q = -1, 1 do
		local x, y = q * 5.8, if q == 0 then 40 else 44
		g:Cone(vec(x, y, tz - 4), Y, 0.95, 6.4, OURO, tom(OURO, 0.5), 6)
		for _, s in { -1, 1 } do
			g:Cone(vec(x + s * 0.4, y + 3, tz - 4), unit(vec(s, -0.9, 0)), 0.6, 1.8, tom(OURO, 0.2), nil, 4)
		end
	end
	-- fogo azul e degraus com estrelas-do-mar
	for _, x in { -17, 17 } do
		o:De("Foil"):Torno(Em(x, 6.6, 21), { { 1.2, 0 }, { 0.5, 0.6 }, { 0.5, 3 }, { 1.8, 4.4 }, { 1.7, 4.4 }, { 0.6, 3.6 }, { 0, 3.6 } }, 12, OURO)
		for i = 0, 4 do
			local a = i * 1.26
			o:De("Neon"):Lasca(vec(x + sin(a) * 0.7, 10.6, 21 + cos(a) * 0.7), unit(vec(sin(a) * 0.2, 1, cos(a) * 0.2)), vec(sin(a), 0, cos(a)), 3 + R() * 1.4, 1.1, 0.4, 0.2, cor("#3FE8D0"), cor("#D6FFF6"), false)
		end
	end
end

-- RUÍNA: bloco esculpido caído
function T.ruina(o, v)
	local R = o.R
	local c = if v == 2 then cor("#9FE3D2") else cor("#EFE6D0")
	local q = Em(0, 1.6, 0, R() * 14 - 7, 0, R() * 20 - 10)
	o:De("Marble"):Talha(Malha.Cantos(q, 9, 5, 7, 0.9, R), 0.7, c)
	for i = 0, 3 do
		o:De("Marble"):Talha(Malha.Cantos(No(q, -3 + i * 2, 0, -3.7), 1.5, 3, 0.7, 0.14, R), 0.18, tom(c, 0.12))
	end
	o:De("Marble"):Talha(Malha.Cantos(Em(6.6, 0.4, 2, 12, 40, 20), 3, 2.6, 3, 0.6, R), 0.5, tom(c, -0.06))
	o:De("Marble"):Torno(Em(-6, 0.8, 3, 80, 30, 0), { { 0, -2 }, { 1.9, -2 }, { 1.9, 2 }, { 0, 2 } }, o:N(14, 8), function(_, a)
		return tom(c, if floor(a * 14) % 2 == 0 then 0.1 else -0.08)
	end)
	for i = 1, o:N(14, 5) do
		local a = i * 2.4
		o:De("Grass"):Lasca(vec(sin(a) * 5, -0.4, cos(a) * 4), unit(vec(sin(a) * 0.3, 1, cos(a) * 0.3)), vec(sin(a), 0, cos(a)), 2.4 + R() * 2.4, 0.6, 0.14, 0.3, cor("#1E9A7C"), cor("#7AF0CE"), true)
	end
end

-- MAR CÓSMICO --------------------------------------------------------------------------------------------------------------------------------------------------
-- pilar estelar (a estrela que gira por cima é a peça "estrelinha")
function T.pilarestelar(o)
	local n = o:N(10, 6)
	local c = cor("#4A1F92")
	local m = o:De("Slate")
	m:Torno(Base, { { 4.6, 0 }, { 4.4, 1 }, { 3.2, 1.8 }, { 2.6, 3 }, { 2.5, 8.6 }, { 3.4, 9.4 } }, n, function(t, a)
		return tom(c, 0.1 * sin(a * 31) + t * 0.1)
	end)
	o:De("Neon"):Torno(Em(0, 9.4, 0), { { 3.2, 0 }, { 3.6, 0.4 }, { 3.6, 1 }, { 3.2, 1.4 } }, n, cor("#7AF0FF"))
	m:Torno(Em(0, 10.8, 0), { { 3.4, 0 }, { 4, 1 }, { 4.2, 1.8 }, { 3, 2.4 }, { 2, 2.4 }, { 1.4, 1.6 }, { 0, 1.6 } }, n, tom(c, 0.12))
	for i = 0, 4 do
		local a = i / 5 * 2 * pi
		local d = vec(sin(a), 0, cos(a))
		o:De("Neon"):Recorte(Malha.Apoiar(d * 2.62 + Y * 5.6, Y, d), Malha.Estrela(4, 0.9, 0.24), 0.2, cor("#D8C2FF"))
		o:De("Glass0.1"):Cristal(d * 3.2 + Y * 12.6, unit(d * 0.5 + Y), 0.5, 2.4, cor("#B88CFF"), 5, o.R)
		o:Rocha("Slate", d * 5 + Y * 0.2, 1.2, 0.9, 1.1, tom(c, -0.1), nil, 0.18)
	end
end
-- estrela facetada de 8 pontas. Paleta: cor
function T.estrelinha(o)
	local c = o:Cor(1, "#FFE66D")
	local m = o:De("Neon")
	for i = 0, 5 do
		local d = ({ X, -X, Y, -Y, Z, -Z })[i + 1]
		m:Cone(d * 0.7, d, 1.1, 3, c, cor("#FFFFFF"), 4)
	end
	for i = 0, 7 do
		local d = unit(vec(if i % 2 == 0 then 1 else -1, if i // 2 % 2 == 0 then 1 else -1, if i // 4 == 0 then 1 else -1))
		m:Cone(d * 0.6, d, 0.7, 1.5, tom(c, 0.2), cor("#FFFFFF"), 4)
	end
	m:Bola(Base, 1.25, 1.25, 1.25, cor("#FFFFFF"), { U = 8, V = 6 })
end

-- PLANETA de raio 0.5 (escala = diâmetro): crateras, continentes, faixas e anel. v: 1 rochoso, 2 gasoso, 3 com mares, 4 doce. Paleta: cor, anel
function T.planeta(o, v)
	local c, an = o:Cor(1, "#FF7A4A"), o:Cor(2, "#FFD98A")
	local U, V = o:N(44, 22), o:N(26, 14)
	local m = o:De(if v == 1 then "Slate" elseif v == 3 then "Glass0" else "SmoothPlastic")
	local crat = {}
	for i = 1, 11 do
		crat[i] = { Obra.Espiral(i, 11, 0.7 * v), 0.24 + 0.2 * ((i * 7) % 5) / 5 }
	end
	local function P(i, j)
		local la, lo = -pi / 2 + j / V * pi, i / U * 2 * pi
		local d = vec(cos(la) * sin(lo), sin(la), cos(la) * cos(lo))
		local r, k = 0.5, 0
		if v == 1 then
			for _, q in crat do
				local e = mag(d - q[1]) / q[2]
				if e < 1 then
					r -= 0.026 * (1 - e * e)
					k = -0.22 * (1 - e)
				elseif e < 1.24 then
					r += 0.01
					k = max(k, 0.16)
				end
			end
		elseif v == 3 then
			local f = sin(d.x * 5 + 1) + sin(d.y * 6 + 2) + sin(d.z * 5.4 + d.x * 3)
			if f > 0.5 then
				r += 0.014
				k = 2
			end
		elseif v == 4 then
			r += 0.012 * sin(la * 9 + sin(lo * 3) * 1.2)
		end
		return d * r, k, d
	end
	for j = 0, V - 1 do
		for i = 0, U - 1 do
			local a, ka, d = P(i, j)
			local b, kb = P(i + 1, j)
			local e, ke = P(i + 1, j + 1)
			local f, kf = P(i, j + 1)
			local cc
			if v == 2 then
				local faixa = floor((d.y + 0.04 * sin(i / U * 2 * pi * 3)) * 6.5 + 20)
				cc = ({ c, tom(c, 0.3), mistura(c, an, 0.6), tom(c, -0.14) })[faixa % 4 + 1]
			elseif v == 3 then
				cc = if ka == 2 or ke == 2 then mistura(cor("#7DE05A"), c, 0.1 + 0.2 * o.R()) else c
			elseif v == 4 then
				cc = if floor(d.y * 5 + 0.4 * sin(i / U * 2 * pi * 3) + 10) % 2 == 0 then c else tom(c, 0.5)
			else
				cc = tom(c, (ka + kb + ke + kf) / 4 + 0.05 * sin(i * 1.3 + j))
			end
			if j > 0 then
				m:Tri(a, b, e, tom(cc, -0.04))
			end
			if j < V - 1 then
				m:Tri(a, e, f, cc)
			end
		end
	end
	-- anel com poeira de gelo
	local q = Em(0, 0, 0, 20, 0, 17)
	local n = o:N(64, 30)
	for faixa, l in { { 0.68, 0.8 }, { 0.83, 0.97 } } do
		local g = o:De("Glass0.2")
		for i = 0, n - 1 do
			local a0, a1 = i / n * 2 * pi, (i + 1) / n * 2 * pi
			local cc = tom(an, (if i % 2 == 0 then 0.12 else -0.06) + (faixa - 1) * 0.2)
			local p0, p1, p2, p3 = por(q, sin(a0) * l[1], 0, cos(a0) * l[1]), por(q, sin(a0) * l[2], 0, cos(a0) * l[2]), por(q, sin(a1) * l[2], 0, cos(a1) * l[2]), por(q, sin(a1) * l[1], 0, cos(a1) * l[1])
			g:Quad(p0 + Y * 0.005, p1 + Y * 0.005, p2 + Y * 0.005, p3 + Y * 0.005, cc)
			g:Quad(p3 - Y * 0.005, p2 - Y * 0.005, p1 - Y * 0.005, p0 - Y * 0.005, tom(cc, -0.1))
		end
	end
	for i = 1, o:N(46, 14) do
		local a = o.R() * 2 * pi
		local r = 0.66 + o.R() * 0.34
		local k = 0.007 + o.R() * 0.014
		o:De("Neon"):Pedra({ por(q, sin(a) * r, (o.R() - 0.5) * 0.03, cos(a) * r), X, Y, Z }, k * 1.3, k, k, tom(an, 0.4), 0.2, o.R, true)
	end
end

-- ASTEROIDE de raio 0.5 com crateras e cristais. Paleta: cor
function T.asteroide(o, v)
	local R = o.R
	local c = o:Cor(1, "#6A55A8")
	o:De("Slate"):Pedra(Em(0, 0, 0, v * 40, v * 70, 0), 0.62, 0.48, 0.52, function(x, y, z)
		return tom(c, 0.14 * y + 0.09 * sin(x * 9 + z * 7))
	end, 0.13, R, true)
	for i = 1, 4 do
		local d = Obra.Espiral(i, 4, v)
		local q = Malha.Apoiar(d * vec(0.54, 0.42, 0.46), d)
		o:De("Slate"):Torno(q, { { 0.15, -0.02 }, { 0.13, 0.035 }, { 0.085, 0.03 }, { 0.05, -0.01 }, { 0, -0.015 } }, 9, function(t)
			return if t > 0.6 then tom(c, -0.4) else tom(c, 0.12)
		end)
	end
	if v % 2 == 0 then
		for i = 1, 4 do
			local d = unit(vec(sin(i) * 0.5, 1, cos(i * 2) * 0.5))
			o:De("Neon"):Cristal(d * 0.36, d, 0.06, 0.34 + R() * 0.12, cor("#7AF0FF"), 5, R)
		end
	end
end

-- PORTAL do fim do mundo: anel de pedra estelar. Raio 54, eixo Z. O disco aceso é a peça original
function T.portalfinal(o)
	local R = o.R
	local n = 24
	local c0, c1 = cor("#3A1C86"), cor("#6A3AD0")
	for i = 0, n - 1 do
		local a0, a1 = i / n * 2 * pi + 0.012, (i + 1) / n * 2 * pi - 0.012
		local f = 57 + (if i % 3 == 0 then 4 else 0)
		local function P(a, r, z)
			return vec(sin(a) * r, cos(a) * r, z)
		end
		local z = if i % 3 == 0 then 6 else 4.6
		local c = varia(mistura(c0, c1, (i % 3) / 2), R(), R(), 0.07)
		o:De("Slate"):Talha({ P(a1, 47, -z), P(a0, 47, -z), P(a1, f, -z), P(a0, f, -z), P(a1, 47, z), P(a0, 47, z), P(a1, f, z), P(a0, f, z) }, 1.2, c)
		local am = (a0 + a1) / 2
		if i % 3 == 0 then
			o:De("Glass0.1"):Cristal(P(am, f - 1, 0), P(am, 1, 0), 2.6, 13, cor(({ "#7AF0FF", "#FF9DE8", "#FFE66D", "#B88CFF" })[i // 3 % 4 + 1]), 6, R)
			for _, s in { -1, 1 } do
				o:De("Neon"):Recorte({ P(am, 53, s * (z + 0.1)), vec(cos(am), -sin(am), 0) * s, vec(sin(am), cos(am), 0), Z * s }, Malha.Estrela(8, 3, 1), 0.5, cor("#FFFFFF"))
			end
		else
			for _, s in { -1, 1 } do
				local q = { P(am, 52, s * (z + 0.1)), vec(cos(am), -sin(am), 0) * s, vec(sin(am), cos(am), 0), Z * s }
				o:De("Neon"):Tubo({ por(q, -2.4, -2, 0), por(q, 0, 2.4, 0), por(q, 2.4, -2, 0) }, 0.34, cor("#C9A6FF"), { Lados = 4 })
			end
		end
	end
	for _, z in { -5.2, 5.2 } do
		o:De("Foil"):Toro(Em(0, 0, z, 90, 0, 0), 46.6, 0.9, o:N(72, 36), 6, OURO)
	end
end

return T
