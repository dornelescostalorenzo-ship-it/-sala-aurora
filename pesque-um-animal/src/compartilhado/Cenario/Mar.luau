--!native
--!nonstrict
-- Enfeites das cinco primeiras águas: praia rasa, recife, mar aberto, naufrágio e mar congelado.
-- Tudo que boia tem a linha d'água em y = 0.
local Malha = require(script.Parent.Parent.Malha)
local Obra = require(script.Parent.Obra)
local Mare = require(script.Parent.Mare)
local Tinta = Malha.Tinta

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, max, min, floor, abs, rad = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs, math.rad
local tom, varia, cor, mistura = Tinta.Tom, Tinta.Varia, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local No, Em, por, Base = Obra.No, Obra.Em, Malha.Por, Obra.Base
local NEUTRO = cor("#F4F1EC")

local T = {}

-- BOIA DE FRONTEIRA: cônica, listrada, com luz e argolas. Tingida com a cor da área ----------------------------------------------
function T.boia(o)
	local n = o:N(18, 10)
	o:De("T_SmoothPlastic"):Torno(Base, { { 1.4, -1.6 }, { 2, -0.5 }, { 2.1, 0.5 }, { 1.7, 1.1 }, { 1.5, 1.2 } }, n, NEUTRO)
	o:De("SmoothPlastic"):Torno(Base, { { 1.5, 1.2 }, { 1.24, 2 }, { 1, 2.5 } }, n, cor("#FFFFFF"))
	o:De("T_SmoothPlastic"):Torno(Base, { { 1, 2.5 }, { 0.78, 3.2 }, { 0, 3.3 } }, n, NEUTRO)
	o:De("Metal"):Toro(Em(0, 0.6, 0), 2.06, 0.14, n, 5, cor("#3A4468"))
	o:De("T_Neon"):Bola(Em(0, 3.7, 0), 0.5, 0.56, 0.5, NEUTRO, { U = 8, V = 6 })
	for i = 0, 3 do
		local a = i / 4 * 2 * pi
		o:De("Metal"):Tubo({ vec(sin(a) * 0.74, 3.2, cos(a) * 0.74), vec(sin(a) * 0.5, 4.3, cos(a) * 0.5), vec(0, 4.6, 0) }, 0.08, cor("#3A4468"), { Lados = 4 })
	end
end

-- PLACA DA ÁREA: dois mastros treliçados sobre boias. A faixa escrita (42 x 9.6 em y = 15.6) é a peça original ------------------------
function T.placaarea(o)
	local ferro = cor("#4A567E")
	local m = o:De("Metal")
	for _, s in { -1, 1 } do
		local x = 22 * s
		o:De("T_SmoothPlastic"):Torno(Em(x, 0, 0), { { 3.4, -2 }, { 4.6, -0.8 }, { 4.7, 0.7 }, { 4, 1.6 }, { 0, 1.8 } }, o:N(18, 10), NEUTRO)
		m:Toro(Em(x, 0.6, 0), 4.7, 0.3, o:N(20, 12), 6, cor("#FFFFFF"))
		for _, q in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
			m:Tubo({ vec(x + q[1] * 1.3, 1.4, q[2] * 1.3), vec(x + q[1] * 0.8, 21, q[2] * 0.8) }, 0.24, ferro, { Lados = 5 })
		end
		local passos = o:N(7, 4)
		for i = 0, passos - 1 do
			local y0, y1 = 1.8 + i / passos * 18.6, 1.8 + (i + 1) / passos * 18.6
			local r0, r1 = 1.3 - (y0 / 21) * 0.5, 1.3 - (y1 / 21) * 0.5
			for f = 0, 3 do
				local a, b = rad(45 + f * 90), rad(135 + f * 90)
				local r2 = 1.414
				m:Tubo({ vec(x + sin(a) * r0 * r2, y0, cos(a) * r0 * r2), vec(x + sin(b) * r1 * r2, y1, cos(b) * r1 * r2) }, 0.12, tom(ferro, 0.12), { Lados = 4, Fecha = false })
			end
		end
		o:De("T_Neon"):Torno(Em(x, 21, 0), { { 1.1, 0 }, { 1.4, 0.6 }, { 1.4, 1.8 }, { 0.8, 2.6 }, { 0, 2.8 } }, 8, NEUTRO)
		m:Torno(Em(x, 20.6, 0), { { 1.7, 0 }, { 1.7, 0.4 }, { 1.2, 0.5 } }, 8, ferro)
	end
	for _, z in { 0, 180 } do
		o:Moldura("T_WoodPlanks", No(Em(0, 15.6, 0, 0, z, 0), 0, 0, 0.6), 41.8, 9.4, 1, 0.7, NEUTRO)
	end
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			o:De("Foil"):Recorte(Em(sx * 21.6, 15.6 + sy * 5.4, 0.9), Malha.Estrela(5, 1.4, 0.62), 0.4, cor("#FFD84A"), { Chanfro = 0.12 })
		end
	end
	-- cabos com flâmulas
	local cabo = Malha.Bezier(vec(-21, 22, 0), vec(-8, 21.2, 0), vec(8, 21.2, 0), vec(21, 22, 0), o:N(16, 8))
	m:Tubo(cabo, 0.1, ferro, { Lados = 4, Fecha = false })
	for i = 2, #cabo - 1 do
		local p = cabo[i]
		o:De(if i % 2 == 0 then "T_Fabric" else "Fabric"):Recorte(Em(p.x, p.y - 0.8, 0), { { -0.8, 0.8 }, { 0, -1.1 }, { 0.8, 0.8 } }, 0.1, NEUTRO)
	end
end

-- ILHOTA de areia com grama. Paleta: areia, capim escuro, capim claro
function T.ilhota(o, v)
	local R = o.R
	local areia = o:Cor(1, "#F4DA96")
	local g0, g1 = o:Cor(2, "#3C9A30"), o:Cor(3, "#8FE04A")
	local n = o:N(26, 14)
	local forma = {}
	for j = 0, n - 1 do
		forma[j] = 1 + 0.14 * sin(j / n * 2 * pi * 3 + v) + 0.07 * sin(j / n * 2 * pi * 5)
	end
	local op = {
		Treme = function(_, j)
			return forma[j % n]
		end,
		Achata = 1.2,
	}
	o:De("Sand"):Torno(Base, { { 13, -3 }, { 12.4, -0.4 }, { 11, 0.7 }, { 8.6, 1.4 }, { 0, 1.7 } }, n, function(t, a)
		return tom(areia, (if t < 0.4 then -0.16 else 0) + 0.05 * sin(a * 40) + t * 0.06)
	end, op)
	o:De("Grass"):Torno(Em(0, 1.1, 0), { { 7.7, 0 }, { 7.4, 0.8 }, { 6.6, 1.2 }, { 0, 1.8 } }, n, function(t, a)
		return mistura(g0, g1, 0.35 + t * 0.4 + 0.1 * sin(a * 50))
	end, op)
	for i = 1, o:N(16, 6) do
		local a = i * 2.4
		local r = if i % 2 == 0 then 6.6 else 3.6
		o:Capim("Grass", vec(sin(a) * r * 1.1, 2 + (6.6 - r) * 0.12, cos(a) * r), 0.8, 1.5, 0.28, o:N(8, 4), g0, g1)
	end
	for i = 1, 5 do
		local a = i * 1.3 + v
		local s = 0.6 + R() * 0.8
		o:Rocha("Slate", vec(sin(a) * 12, 0.3, cos(a) * 9.8), s * 1.3, s, s * 1.1, cor("#B7AFA6"), nil, 0.16)
	end
end

-- BOIA INFLÁVEL em anel, listrada
function T.anelboia(o)
	local n = o:N(32, 16)
	o:De("Glass0"):Toro(Em(0, 0.45, 0), 3.6, 1.15, n, o:N(12, 7), function(a)
		return if floor(a * 8) % 2 == 0 then cor(o.C[1] or "#FF7AB8") else cor("#FFFFFF")
	end)
	o:De("Fabric"):Toro(Em(0, 0.45, 0), 4.86, 0.12, n, 5, cor("#FFE9B0"), {})
	for i = 0, 3 do
		local a = i / 4 * 2 * pi + 0.4
		o:De("SmoothPlastic"):Torno(Malha.Apoiar(vec(sin(a) * 3.6, 1.6, cos(a) * 3.6), Y), { { 0.3, 0 }, { 0.22, 0.24 }, { 0, 0.26 } }, 7, cor("#3A4468"))
	end
end

-- PATO INFLÁVEL ----------------------------------------------------------------------------------------------------------------------------
function T.pato(o)
	local am, la = cor("#FFD633"), cor("#FF8A2B")
	local m = o:De("Glass0")
	local U, V = o:N(26, 14), o:N(16, 9)
	local function pele(k)
		return function(x, y)
			return tom(am, y * 0.16 - 0.03 + k)
		end
	end
	m:Bola(Em(0, 2.2, 0.6), 6, 3.7, 7.6, pele(0), { U = U, V = V })
	m:Bola(Em(0, 8.8, -4), 3.7, 3.7, 3.7, pele(0.06), { U = U, V = V })
	m:Tubo(Malha.Bezier(vec(0, 3.6, -2.4), vec(0, 5.4, -3.6), vec(0, 6.4, -3.9), vec(0, 8, -4), 6), { 3.4, 2.9, 2.6, 2.6, 2.8, 3, 3 }, tom(am, 0.03), { Lados = U, Liso = true, Fecha = false })
	-- rabo
	m:Tubo(Malha.Bezier(vec(0, 3.4, 6), vec(0, 4.6, 7.4), vec(0, 6, 8.2), vec(0, 7, 7.8), 5), function(t)
		return 2 * (1 - t) + 0.25
	end, am, { Lados = 12, Liso = true })
	for _, s in { -1, 1 } do
		-- asas em três gomos
		for k = 0, 2 do
			m:Bola(Em(5.4 * s, 3.4 - k * 0.5, 0.6 + k * 1.5, -14, 6 * s, 0), 1.1 - k * 0.2, 2 - k * 0.3, 3 - k * 0.5, tom(am, -0.08 - k * 0.04), { U = o:N(16, 9), V = o:N(10, 6) })
		end
		-- olhos
		o:De("Glass0"):Bola(Em(2.5 * s, 9.9, -6.2, 0, -30 * s, 0), 0.86, 1.15, 0.5, cor("#1E1A28"), { U = 14, V = 9 })
		o:De("SmoothPlastic"):Bola(Em(2.42 * s, 10.36, -6.66), 0.3, 0.36, 0.18, cor("#FFFFFF"), { U = 8, V = 6 })
		m:Bola(Em(2.9 * s, 8.4, -6.1), 0.7, 0.42, 0.4, cor("#FFB05A"), { U = 9, V = 6 })
	end
	-- bico
	m:Bola(Em(0, 8.5, -7.6, 8, 0, 0), 2.1, 0.8, 2.1, la, { U = o:N(18, 10), V = o:N(10, 6), De = -20 })
	m:Bola(Em(0, 8.1, -7.3, -6, 0, 0), 1.8, 0.7, 1.7, tom(la, -0.16), { U = o:N(18, 10), V = o:N(10, 6), Ate = 20 })
	-- anel de bordo e válvula
	m:Toro(Em(0, 0.5, 0.6), 6.6, 0.9, o:N(34, 18), o:N(10, 6), function(a)
		return if floor(a * 12) % 2 == 0 then cor("#FFFFFF") else cor("#FF5C7A")
	end)
	-- óculos escuros na testa: detalhe de verão
	local f = o:De("Glass0")
	for _, s in { -1, 1 } do
		f:Torno(Malha.Apoiar(vec(1.3 * s, 11.9, -5.7), unit(vec(0.16 * s, 0.75, -0.8))), { { 1.05, -0.16 }, { 1.1, 0.1 }, { 0.92, 0.2 }, { 0, 0.22 } }, 14, function(t)
			return if t < 0.5 then cor("#FF5C7A") else cor("#2A2140")
		end)
	end
	f:Tubo({ vec(-0.5, 12, -5.9), vec(0, 12.1, -5.95), vec(0.5, 12, -5.9) }, 0.16, cor("#FF5C7A"), { Lados = 5 })
end

-- casco de tábuas: seções ao longo de Z (proa em -Z). perfil(t) devolve meia-largura e altura da borda; t de 0 (proa) a 1 (popa)
local function casco(o, mat, comp, perfil, fundo, c0, c1, tabuas)
	local m = o:De(mat)
	local n = o:N(14, 8)
	local ant
	for i = 0, n do
		local t = i / n
		local w, h, prof = perfil(t)
		local z = -comp / 2 + t * comp
		local linha = {}
		for k = -tabuas, tabuas do
			local u = k / tabuas
			local a = abs(u) * pi / 2
			linha[k] = vec(sin(a) * w * (if u < 0 then -1 else 1), h - cos(a) * (h + prof) , z)
		end
		if ant then
			for k = -tabuas, tabuas - 1 do
				local c = varia(if k % 2 == 0 then c0 else c1, o.R(), o.R(), 0.06)
				-- tábua sobreposta: a de cima cobre a de baixo
				local fora = if k >= 0 then vec(0.14, 0, 0) else vec(-0.14, 0, 0)
				local a, b, d, e = ant[k], ant[k + 1], linha[k + 1], linha[k]
				if k >= 0 then
					a, e = a + fora, e + fora
				else
					b, d = b + fora, d + fora
				end
				m:Quad(a, e, d, b, c)
				m:Quad(b * vec(0.94, 1, 1) + Y * 0.02, d * vec(0.94, 1, 1) + Y * 0.02, e * vec(0.94, 1, 1) + Y * 0.02, a * vec(0.94, 1, 1) + Y * 0.02, tom(c, -0.24))
			end
		end
		ant = linha
	end
	return fundo
end

function T.barquinho(o)
	local verm = cor("#D0503E")
	local function perfil(t)
		local w = 3.4 * sin(min(1, 0.12 + t * 0.78) * pi) ^ 0.6
		return if t < 0.02 then 0.2 else w, 2.4 + (1 - t) ^ 3 * 1.5 + t ^ 4 * 0.4, 1
	end
	casco(o, "WoodPlanks", 14.4, perfil, 1, verm, tom(verm, -0.12), 4)
	-- borda branca, bancos e fundo
	for _, s in { -1, 1 } do
		local pts = {}
		for i = 0, o:N(14, 8) do
			local t = i / o:N(14, 8)
			local w, h = perfil(t)
			pts[i + 1] = vec(s * w, h, -7.2 + t * 14.4)
		end
		o:De("WoodPlanks"):Tubo(pts, 0.3, cor("#FFFFFF"), { Lados = 6 })
	end
	local pau = cor("#D9A766")
	for i = 0, 5 do
		o:Tabua("WoodPlanks", Em(-1.75 + i * 0.7, 0.6, 0.6, -90, 0, 0), 0.66, 11, 0.2, pau, { Veios = 2 })
	end
	for _, z in { -2.6, 1.4, 5 } do
		o:Tabua("WoodPlanks", Em(0, 2, z, -90, 90, 0), 1.4, if z > 4 then 4.6 else 6, 0.3, tom(pau, 0.08), { Veios = 2, Pregos = 0.4 })
	end
	for _, s in { -1, 1 } do
		-- remos
		local a, b = vec(1.2 * s, 3.6, 0.6), vec(8.6 * s, 0.1, 3.2)
		o:De("Wood"):Tubo({ a, b }, 0.17, tom(pau, 0.12), { Lados = 6 })
		o:De("Wood"):Lasca(b - unit(b - a) * 0.4, unit(b - a), Y, 2.6, 1.2, 0.12, 0, tom(pau, 0.12), cor("#FF6B5E"), false)
		o:De("Metal"):Toro(Em(3.1 * s, 2.7, 1.4, 0, 0, 70 * s), 0.34, 0.09, 10, 5, cor("#8A93A2"))
	end
	-- rede com peixes e boia de cortiça
	o:De("Fabric"):Bola(Em(0, 1.2, 3.4), 1.7, 1, 1.4, function(x, y, z)
		return tom(cor("#C9BE9A"), 0.2 * sin(x * 18) * sin(z * 18))
	end, { U = o:N(18, 9), V = 7, De = 0 })
	for i = 1, 3 do
		o:De("Glass0"):Bola(Em(-0.6 + i * 0.5, 2.1, 3 + i * 0.3, 20, i * 50, 0), 0.24, 0.34, 0.8, cor("#8FD0F0"), { U = 9, V = 6 })
	end
end

-- CORAIS --------------------------------------------------------------------------------------------------------------------------------------
-- galho: v 1 = arbóreo, 2 = leque, 3 = dedos. Paleta: cor
function T.coral(o, v)
	local R = o.R
	local c = o:Cor(1, "#FF5F86")
	local claro = tom(c, 0.5)
	local m = o:De("Sandstone")
	local function pinta(t, a)
		return mistura(tom(c, -0.12 + 0.08 * sin(a * 30)), claro, max(0, t * 1.3 - 0.4))
	end
	if v == 2 then
		-- leque: nervuras num plano, com malha entre elas
		local n = o:N(13, 8)
		for i = 0, n - 1 do
			local a = rad(-66 + i / (n - 1) * 132)
			local L = 9 - abs(i - (n - 1) / 2) * 0.34
			local pts = Malha.Bezier(vec(0, 0, 0), vec(sin(a) * L * 0.2, L * 0.36, 0.2), vec(sin(a) * L * 0.66, cos(a) * L * 0.7 + 1, -0.3), vec(sin(a) * L, cos(a) * L + 0.8, 0.3 * sin(i)), o:N(7, 4))
			m:Tubo(pts, function(t)
				return 0.36 - 0.24 * t
			end, pinta, { Lados = 5 })
			for k = 2, #pts do
				for _, s in { -1, 1 } do
					local d = unit(pts[k] - pts[k - 1])
					local l = unit(cross(d, Z)) * s
					m:Lasca(pts[k], unit(d + l * 1.1), Z, 1.3, 0.3, 0.1, 0, c, claro, false)
				end
			end
		end
	else
		local ramos = if v == 3 then 9 else 6
		m:Tubo({ vec(0, -0.6, 0), vec(0.2, 2.4, 0), vec(0, if v == 3 then 5 else 6.6, 0.2) }, function(t)
			return 1.4 - 0.62 * t
		end, pinta, { Lados = o:N(9, 6) })
		for i = 1, ramos do
			local a = i / ramos * 2 * pi + R() * 0.5
			local d = vec(sin(a), 0, cos(a))
			local y0 = if v == 3 then 0.6 + R() else 1.6 + (i % 3) * 1.4
			local alt = if v == 3 then 5 + R() * 4 else 5.4 + R() * 3.6
			local p = vec(0, y0, 0)
			local fim = p + d * (2.6 + R() * 1.6) + Y * alt * 0.72
			local pts = Malha.Bezier(p, p + d * 2 + Y * 0.5, fim - Y * alt * 0.4, fim, o:N(6, 4))
			m:Tubo(pts, function(t)
				return (if v == 3 then 0.78 else 0.7) - 0.26 * t
			end, pinta, { Lados = o:N(8, 5) })
			m:Bola({ fim, X, Y, Z }, 0.56, 0.5, 0.56, claro, { U = o:N(9, 6), V = o:N(6, 4) })
			if v == 1 then
				for k = 1, 2 do
					local b = pts[2 + k]
					local e = unit(d * 0.3 + vec(cos(a) * (if k == 1 then 1 else -1), 1.2, -sin(a) * (if k == 1 then 1 else -1)))
					local f2 = b + e * (1.8 + R())
					m:Tubo({ b, b + e * 0.9 + d * 0.2, f2 }, { 0.42, 0.36, 0.28 }, pinta, { Lados = o:N(7, 5) })
					m:Bola({ f2, X, Y, Z }, 0.36, 0.34, 0.36, claro, { U = o:N(8, 5), V = o:N(5, 4) })
				end
			end
			-- pólipos
			if o.Q >= 2 then
				for k = 2, #pts - 1 do
					local e = unit(vec(sin(k * 2.3 + i), 0.2, cos(k * 2.3 + i)))
					m:Cone(pts[k] + e * 0.42, e, 0.17, 0.26, claro, tom(claro, 0.4), 5)
				end
			end
		end
	end
	o:Rocha("Slate", vec(0, -0.3, 0), 2.4, 0.9, 2.2, mistura(c, cor("#8E8796"), 0.7), nil, 0.15)
end

function T.tubos(o, v)
	local R = o.R
	local c = o:Cor(1, "#FFD84A")
	local m = o:De("Sandstone")
	for i = 0, 5 do
		local a = i * 1.26 + v
		local r = if i == 5 then 0 else 2.2
		local h = 4.6 + (i * 3 % 5) * 1.7 + R()
		local d = vec(sin(a), 0, cos(a))
		local p = d * r
		local topo = p + Y * h + d * 1.1
		local pts = Malha.Bezier(p - Y * 0.5, p + Y * h * 0.4, topo - Y * h * 0.3, topo, o:N(6, 4))
		local s = if i % 2 == 0 then c else tom(c, 0.18)
		local n = o:N(14, 8)
		m:Tubo(pts, function(t)
			return 0.98 + 0.36 * t * t - 0.1 * sin(t * pi)
		end, function(t, x)
			return tom(s, -0.14 + t * 0.2 + (if floor(x * n + 0.5) % 2 == 0 then 0.06 else -0.08))
		end, { Lados = n, Fecha = false })
		-- boca com lábio e fundo escuro
		local dir = unit(topo - pts[#pts - 1])
		local q = Malha.Apoiar(topo, dir)
		m:Torno(q, { { 1.34, -0.06 }, { 1.5, 0.14 }, { 1.3, 0.3 }, { 1.02, 0.12 }, { 0.86, -0.9 }, { 0, -0.95 } }, n, function(t)
			return if t > 0.55 then tom(s, -0.62) else tom(s, 0.26)
		end)
	end
	o:Rocha("Slate", vec(0, -0.4, 0), 3.2, 0.8, 3, mistura(c, cor("#8E8796"), 0.72), nil, 0.15)
end

-- cérebro: bola com sulcos sinuosos, 12 x 9
function T.cerebro(o, v)
	local c = o:Cor(1, "#B066F0")
	local U, V = o:N(38, 18), o:N(18, 9)
	local m = o:De("Sandstone")
	local function P(i, j)
		local la, lo = j / V * pi / 2 * 1.02 - 0.14, i / U * 2 * pi
		local x, y, z = cos(la) * sin(lo), sin(la), cos(la) * cos(lo)
		local s = sin(lo * 9 + sin(la * 9 + v) * 2.4)
		local k = 1 + 0.05 * s
		return vec(x * 6 * k, y * 4.8 * k, z * 6 * k), s
	end
	for j = 0, V - 1 do
		for i = 0, U - 1 do
			local a, sa = P(i, j)
			local b, sb = P(i + 1, j)
			local d, sd = P(i + 1, j + 1)
			local e, se = P(i, j + 1)
			m:Tri(a, b, d, tom(c, sa * 0.26), tom(c, sb * 0.26), tom(c, sd * 0.26))
			m:Tri(a, d, e, tom(c, sa * 0.26), tom(c, sd * 0.26), tom(c, se * 0.26))
		end
	end
end

-- arco de coral: vão de 54, altura 25
function T.arcocoral(o)
	local R = o.R
	local cs = { cor("#FF8FA8"), cor("#FFB36B") }
	local n = 15
	for k = 0, n - 1 do
		local a0, a1 = k / n * pi, (k + 1) / n * pi
		local r0, r1 = 23, 31 + (k % 3) * 0.9
		local z = 4 + (k % 2) * 0.7
		local function P(a, r, zz)
			return vec(cos(a) * r, sin(a) * r, zz)
		end
		o:De("Limestone"):Talha(Malha.Cantos(Em(cos((a0 + a1) / 2) * 27, sin((a0 + a1) / 2) * 27, 0, 0, 0, math.deg((a0 + a1) / 2)), r1 - r0, 27 * pi / n * 1.06, z * 2, 0.7, R), 1.3, varia(cs[k % 2 + 1], R(), R(), 0.1))
		if k % 2 == 1 then
			local p = P((a0 + a1) / 2, r1, 0)
			local d = unit(p)
			local c = cor(({ "#45DCC8", "#B066F0", "#FFD84A" })[k // 2 % 3 + 1])
			for i = -2, 2 do
				local e = unit(d + vec(0, 0, i * 0.4) + vec(-d.y, d.x, 0) * (sin(i * 2) * 0.5))
				o:De("Sandstone"):Tubo({ p - d, p + e * 2, p + e * 3.6 }, { 0.6, 0.45, 0.24 }, c, { Lados = 6 })
				o:De("Sandstone"):Bola({ p + e * 3.6, X, Y, Z }, 0.4, 0.4, 0.4, tom(c, 0.4), { U = 7, V = 5 })
			end
		end
	end
	for i = 1, o:N(26, 10) do
		local a = R() * pi
		o:De("Grass"):Lasca(vec(cos(a) * 23, sin(a) * 23, (R() - 0.5) * 7), unit(vec((R() - 0.5) * 0.5, -1, 0)), Z, 3 + R() * 3, 1.1, 0.2, 0.2, cor("#2FB59A"), cor("#8AF0D8"), false)
	end
	for _, s in { -1, 1 } do
		o:Rocha("Limestone", vec(27 * s, -0.5, 0), 7.5, 4, 7, cs[1], nil, 0.16)
	end
end

-- MAR ABERTO ------------------------------------------------------------------------------------------------------------------------------------------
-- casinha caiada com cúpula azul; frente em -Z
function T.casinha(o)
	local R = o.R
	local cal, azul = cor("#FFFFFF"), cor("#3F8CFF")
	local m = o:De("Plaster")
	m:Talha(Malha.Cantos(Em(0, 4, 0), 11, 8, 9, 0.12, R), 0.5, cal)
	m:Talha(Malha.Cantos(Em(1.4, 10, 0.4), 7, 5, 7, 0.1, R), 0.45, tom(cal, -0.03))
	m:Caixa(Em(0, 8.3, 0), 11.6, 0.7, 9.6, tom(cal, -0.04), 0.2)
	m:Torno(Em(1.4, 12.4, 0.4), { { 3.3, 0 }, { 3.3, 0.7 }, { 2.9, 0.8 } }, 18, cal)
	o:De("Glass0"):Bola(Em(1.4, 13, 0.4), 2.95, 2.8, 2.95, function(x, y)
		return tom(azul, y * 0.24)
	end, { U = o:N(20, 12), V = o:N(9, 5), De = 0 })
	o:De("Foil"):Torno(Em(1.4, 15.7, 0.4), { { 0.3, 0 }, { 0.16, 0.6 }, { 0.36, 0.9 }, { 0, 1.7 } }, 8, cor("#FFCB3D"))
	-- porta em arco, janelas e escada
	local arco = { { -1.2, -2.3 }, { 1.2, -2.3 }, { 1.2, 0.9 }, { 0.8, 1.8 }, { 0, 2.2 }, { -0.8, 1.8 }, { -1.2, 0.9 } }
	o:De("WoodPlanks"):Recorte(Em(-2, 2.4, -4.56, 0, 180, 0), arco, 0.3, azul, { Chanfro = 0.08 })
	for _, w in { { 2.6, 4.6, -4.5, 0 }, { 1.4, 10.4, -3.1, 0 }, { 5.55, 4.4, 0, 90 } } do
		local q = Em(w[1], w[2], w[3], 0, if w[4] == 90 then 90 else 180, 0)
		o:De("Glass0"):Caixa(q, 1.8, 2, 0.2, cor("#8FE3FF"), 0.04)
		o:Moldura("WoodPlanks", q, 1.8, 2, 0.26, 0.4, azul, { Travessas = { 0 }, Longarinas = { 0 } })
	end
	for i = 0, 5 do
		m:Talha(Malha.Cantos(Em(-6.6 + 0.02 * i, 0.6 + i * 1.3, 3.6 - i * 1.3), 2.2, 1.3, 1.5, 0.06, R), 0.16, cal)
	end
	-- buganvília
	o:Copa("Grass", vec(-4, 7, -4.8), 2.4, 1.6, 1, o:N(50, 20), 1, 0.6, cor("#C2307A"), cor("#FF8AD0"))
	o:Copa("Grass", vec(-5, 1, -5), 1.4, 1.1, 1, o:N(26, 12), 0.9, 0.55, cor("#2E8A2C"), cor("#84D94A"))
end

-- FAROL listrado, 60 de altura
function T.farol(o)
	local R = o.R
	local n = o:N(24, 14)
	local br, vm = cor("#FFFFFF"), cor("#E8402F")
	for k = 0, 6 do
		local r0, r1 = 7.4 - k * 0.55, 7.4 - (k + 1) * 0.55
		o:De("Brick"):Torno(Em(0, k * 7, 0), { { r0, 0 }, { r1, 6.7 }, { r1 + 0.24, 6.7 }, { r1 + 0.24, 7 } }, n, function(t, a)
			return tom(if k % 2 == 0 then br else vm, 0.04 * sin(a * 60) + t * 0.05 - 0.03)
		end)
	end
	o:De("Metal"):Torno(Em(0, 49, 0), { { 3.4, -1.6 }, { 6.2, 0 }, { 6.2, 0.7 }, { 0, 0.8 } }, n, cor("#3A4468"))
	for i = 0, n - 1 do
		local a, b = i / n * 2 * pi, (i + 1) / n * 2 * pi
		o:De("Metal"):Tubo({ vec(sin(a) * 6, 49.6, cos(a) * 6), vec(sin(a) * 6, 52, cos(a) * 6) }, 0.12, cor("#3A4468"), { Lados = 4 })
		o:De("Metal"):Tubo({ vec(sin(a) * 6, 52, cos(a) * 6), vec(sin(b) * 6, 52, cos(b) * 6) }, 0.15, cor("#55618A"), { Lados = 4, Fecha = false })
	end
	o:De("Glass0.6"):Torno(Em(0, 49.8, 0), { { 3.4, 0 }, { 3.4, 6 } }, 10, cor("#FFF3C2"))
	for i = 0, 9 do
		local a = i / 10 * 2 * pi
		o:De("Metal"):Tubo({ vec(sin(a) * 3.5, 49.8, cos(a) * 3.5), vec(sin(a) * 3.5, 55.8, cos(a) * 3.5) }, 0.16, cor("#3A4468"), { Lados = 4 })
	end
	o:De("Metal"):Torno(Em(0, 55.6, 0), { { 4.6, 0 }, { 4.8, 0.5 }, { 3.6, 2 }, { 1.6, 3.6 }, { 0.6, 4.2 }, { 0.7, 5 }, { 0, 6.6 } }, n, function(t, a)
		return tom(vm, if floor(a * n + 0.5) % 2 == 0 then 0.1 else -0.1)
	end)
	-- porta, janelas e rochedo
	o:De("WoodPlanks"):Recorte(Em(0, 3.4, -7.3, 4, 180, 0), { { -1.7, -3.2 }, { 1.7, -3.2 }, { 1.7, 1.4 }, { 1, 2.6 }, { 0, 3 }, { -1, 2.6 }, { -1.7, 1.4 } }, 0.6, cor("#7A4A28"), { Chanfro = 0.14 })
	for i, y in { 17, 31, 43 } do
		local a = i * 1.3 + 2.6
		local r = 7.4 - y * 0.079
		o:De("Glass0"):Caixa(Malha.Apoiar(vec(sin(a) * r, y, cos(a) * r), Y, vec(sin(a), 0, cos(a))), 1.5, 2.6, 0.5, cor("#5A8FC0"), 0.2)
	end
	for i = 0, 12 do
		local a = i / 13 * 2 * pi
		local s = 2.2 + R() * 1.6
		o:Rocha("Slate", vec(sin(a) * 8.4, 0.6, cos(a) * 8.4), s * 1.2, s, s, cor("#A9A4AE"), if i % 3 == 0 then cor("#6FC44A") else nil, 0.16)
	end
end

-- VELEIRO: casco de tábuas e velas enfunadas. Paleta: cor
function T.veleiro(o)
	local c = o:Cor(1, "#FF6B5E")
	local br = cor("#FFFFFF")
	local function perfil(t)
		return if t < 0.02 then 0.2 else 4.4 * sin(min(1, 0.1 + t * 0.74) * pi) ^ 0.62, 3.4 + (1 - t) ^ 3 * 1.8 + t ^ 3 * 0.5, 1.6
	end
	casco(o, "WoodPlanks", 25, perfil, 1, br, c, 5)
	for _, s in { -1, 1 } do
		local pts = {}
		for i = 0, o:N(14, 8) do
			local t = i / o:N(14, 8)
			local w, h = perfil(t)
			pts[i + 1] = vec(s * w, h, -12.5 + t * 25)
		end
		o:De("Wood"):Tubo(pts, 0.34, cor("#8A5A33"), { Lados = 6 })
	end
	for i = 0, 7 do
		local x = -3.4 + i * 0.97
		o:Tabua("WoodPlanks", Em(x, 2.8, 1.4, -90, 0, 0), 0.92, 20 - abs(x) * 2.4, 0.24, cor("#D9A766"), { Veios = 2 })
	end
	o:De("WoodPlanks"):Talha(Malha.Cantos(Em(0, 4, 5), 4.4, 2.4, 5.4, 0.06, o.R), 0.4, tom(br, -0.02))
	for _, s in { -1, 1 } do
		o:De("Glass0"):Torno(Malha.Apoiar(vec(2.24 * s, 4.2, 5), X * s), { { 0.7, 0 }, { 0.7, 0.12 }, { 0.5, 0.12 }, { 0, 0.05 } }, 12, cor("#7FD0F5"))
	end
	o:De("Wood"):Tubo({ vec(0, 2.6, -1), vec(0, 33.6, -1) }, { 0.55, 0.32 }, cor("#8A5A33"), { Lados = 8 })
	o:De("Wood"):Tubo({ vec(0, 6, -1), vec(0, 6.4, 11.6) }, 0.32, cor("#8A5A33"), { Lados = 7 })
	-- velas: triângulos com barriga, costurados em faixas
	local function vela(a, b, d, barriga, cores)
		local m = o:De("Fabric")
		local n = o:N(10, 5)
		local function P(u, w)
			-- u ao longo da base (a-b), w subindo até d
			local k = 1 - w
			local p = a + (b - a) * (u * k) + (d - a) * w
			return p + X * (barriga * sin(u * pi) * sin(min(1, w * 1.2 + 0.1) * pi) * k)
		end
		for j = 0, n - 1 do
			local c0 = cores[(j * #cores // n) + 1]
			for i = 0, 4 do
				local p, q, r, s = P(i / 5, j / n), P((i + 1) / 5, j / n), P((i + 1) / 5, (j + 1) / n), P(i / 5, (j + 1) / n)
				local s0 = tom(c0, (i % 2) * -0.04)
				m:Quad(p, q, r, s, s0)
				m:Quad(q, p, s, r, tom(s0, -0.1))
			end
		end
	end
	vela(vec(0, 7, -0.6), vec(0, 7.2, 11.4), vec(0, 32.6, -0.6), 2.6, { c, br, c, br, c, br })
	vela(vec(0, 5.6, -13), vec(0, 6.6, -1.8), vec(0, 28.6, -1.6), 2, { br, tom(br, -0.06) })
	o:De("Fabric"):Recorte(Em(0, 34, 0.6, 0, 90, 0), { { -1.6, -0.6 }, { 1.4, 0 }, { -1.6, 0.6 } }, 0.1, c)
	for _, z in { -13.2, 12 } do
		o:De("Fabric"):Tubo({ vec(0, 5.6, z), vec(0, 32, -1) }, 0.07, cor("#E3C78E"), { Lados = 4, Fecha = false })
	end
end

-- CAUDA DE BALEIA saindo da água
function T.caudabaleia(o)
	local azul, claro = cor("#2F6FBE"), cor("#CFE6FF")
	local m = o:De("Leather")
	local pts = Malha.Bezier(vec(0, -3, 1), vec(0, 4, 0.6), vec(0, 9, 0), vec(0, 14, -1), o:N(12, 6))
	m:Tubo(pts, function(t)
		return 5 - 3.5 * t ^ 0.7
	end, function(t, a)
		return tom(if a > 0.36 and a < 0.64 then claro else azul, 0.05 * sin(a * 40 + t * 14))
	end, { Lados = o:N(18, 10), Achata = 1.1 })
	for _, s in { -1, 1 } do
		-- lóbulo em faixas que afinam
		local L = Malha.Bezier(vec(0, 13.6, -0.8), vec(5 * s, 16.6, -1), vec(11 * s, 18.4, -0.4), vec(17 * s, 23.6, 1.6), o:N(12, 6))
		for i = 1, #L - 1 do
			local t0, t1 = (i - 1) / (#L - 1), i / (#L - 1)
			local function largo(t)
				return 4.4 * (1 - t) ^ 0.7 * (0.72 + 0.5 * sin(min(1, t * 1.4) * pi)) + 0.1
			end
			local w0, w1 = largo(t0), largo(t1)
			local e0, e1 = 1.1 * (1 - t0) + 0.12, 1.1 * (1 - t1) + 0.12
			local a0, a1 = L[i], L[i + 1]
			local cima = vec(-0.3 * s, 1, 0)
			local F0, F1 = a0 + cima * w0 * 0.55, a1 + cima * w1 * 0.55
			local B0, B1 = a0 - cima * w0 * 0.55, a1 - cima * w1 * 0.55
			local c = tom(azul, (i % 2) * 0.05)
			for _, z in { -1, 1 } do
				local M0, M1 = a0 + Z * e0 * z, a1 + Z * e1 * z
				local k = if z < 0 then c else mistura(c, claro, 0.75)
				if (z * s) > 0 then
					m:Quad(M0, M1, F1, F0, k, tom(k, 0.1))
					m:Quad(B0, B1, M1, M0, tom(k, -0.1), k)
				else
					m:Quad(M1, M0, F0, F1, k, tom(k, 0.1))
					m:Quad(B1, B0, M0, M1, tom(k, -0.1), k)
				end
			end
		end
	end
	-- anel de espuma e gotas
	for i = 1, o:N(26, 12) do
		local a = i / o:N(26, 12) * 2 * pi
		local s = 0.8 + o.R() * 0.9
		o:De("SmoothPlastic"):Pedra(Em(sin(a) * 6.6, 0.2, cos(a) * 6.6 + 1, o.R() * 90, 0, 0), s, s * 0.7, s, cor("#FFFFFF"), 0.12, o.R, o.Q >= 2)
	end
end

-- NAUFRÁGIO ----------------------------------------------------------------------------------------------------------------------------------------------------
local function caveira(o, q, k)
	local osso, preto = cor("#F4F0E4"), cor("#1A1620")
	local m = o:De("SmoothPlastic")
	m:Bola(No(q, 0, 0.5 * k, 0), 1.5 * k, 1.35 * k, 0.55 * k, function(_, y)
		return tom(osso, y * 0.1)
	end, { U = o:N(16, 9), V = o:N(10, 6) })
	m:Caixa(No(q, 0, -0.8 * k, 0.05 * k), 1.7 * k, 0.8 * k, 0.8 * k, osso, 0.2 * k)
	for i = -1, 1 do
		m:Caixa(No(q, i * 0.42 * k, -1.02 * k, 0.4 * k), 0.08 * k, 0.6 * k, 0.16 * k, preto, 0)
	end
	for _, s in { -1, 1 } do
		m:Bola(No(q, 0.56 * k * s, 0.4 * k, 0.42 * k, 0, 0, -14 * s), 0.42 * k, 0.48 * k, 0.24 * k, preto, { U = 10, V = 6 })
		-- ossos cruzados
		local a, b = por(q, -2.5 * k * s, -2.6 * k, -0.1), por(q, 2.5 * k * s, -1 * k, -0.1)
		m:Tubo({ a, b }, 0.26 * k, osso, { Lados = 6 })
		for _, p in { a, b } do
			m:Bola({ p + q[3] * 0.24 * k, q[2], q[3], q[4] }, 0.36 * k, 0.32 * k, 0.32 * k, osso, { U = 7, V = 5 })
			m:Bola({ p - q[3] * 0.24 * k, q[2], q[3], q[4] }, 0.36 * k, 0.32 * k, 0.32 * k, osso, { U = 7, V = 5 })
		end
	end
	m:Cone(por(q, -0.12 * k, -0.24 * k, 0.5 * k), q[3], 0.12 * k, 0.3 * k, preto, nil, 4)
	m:Cone(por(q, 0.12 * k, -0.24 * k, 0.5 * k), q[3], 0.12 * k, 0.3 * k, preto, nil, 4)
end
-- pano ondulado e rasgado preso no eixo Y em x = 0; cresce para +X
local function trapo(o, q, larg, alt, c, dentes)
	local m = o:De("Fabric")
	local nx, ny = o:N(12, 6), o:N(8, 4)
	local rasgo = {}
	for j = 0, ny do
		rasgo[j] = if dentes then 1 - o.R() * 0.22 else 1
	end
	local function P(i, j)
		local u, w = i / nx, j / ny
		local x = u * larg * rasgo[j]
		return por(q, x, w * alt + sin(u * 5) * 0.2 - u * u * alt * 0.12, sin(u * 7 + w * 2) * larg * 0.07 * u)
	end
	for i = 0, nx - 1 do
		for j = 0, ny - 1 do
			if not (dentes and (i * 7 + j * 5) % 23 == 3 and i > 2) then
				local a, b, d, e = P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1)
				local s = tom(c, sin(i / nx * 7) * 0.14)
				m:Quad(a, b, d, e, s)
				m:Quad(b, a, e, d, tom(s, -0.12))
			end
		end
	end
end
function T.bandeirapirata(o)
	o:Tronco("Wood", { vec(0, -0.5, 0), vec(0.4, 10, 0), vec(0, 20.6, 0) }, function(t)
		return 0.62 - 0.2 * t
	end, cor("#6B4528"), { Lados = 8 })
	o:De("Foil"):Bola(Em(0, 20.8, 0), 0.6, 0.6, 0.6, cor("#E8B53A"), { U = 9, V = 6 })
	local q = Em(0.3, 11.6, 0, 0, -90, 0)
	trapo(o, q, 11, 8, cor("#2A2533"), true)
	caveira(o, No(q, 5, 4.2, 0.5), 1.05)
	caveira(o, No(q, 5, 4.2, -0.5, 0, 180, 0), 1.05)
	for i = 0, 5 do
		local a = i / 6 * 2 * pi
		local s = 0.8 + o.R() * 0.6
		o:Rocha("Slate", vec(sin(a) * 1.4, 0.3, cos(a) * 1.4), s, s * 0.8, s, cor("#8D7C6C"), nil, 0.16)
	end
end

-- NAVIO PIRATA afundado de lado: 84 de casco. Origem na linha d'água do casco (o mapa já inclina o conjunto)
function T.naviopirata(o)
	local R = o.R
	local M1, M2, M3, ouro = cor("#7A4C2E"), cor("#5E3A24"), cor("#9A6A3E"), cor("#E0A93A")
	local function perfil(t)
		local w = if t < 0.02 then 0.4 else 15 * sin(min(1, 0.1 + t * 0.66) * pi) ^ 0.55
		return w, 13.4 + (1 - t) ^ 3 * 7 + (if t > 0.7 then ((t - 0.7) / 0.3) ^ 1.4 * 8 else 0), 6
	end
	casco(o, "WoodPlanks", 100, perfil, 1, M1, M2, o:N(9, 6))
	-- cintas douradas e canhões
	for _, s in { -1, 1 } do
		for _, k in { 1, 0.86 } do
			local pts = {}
			for i = 0, o:N(20, 10) do
				local t = i / o:N(20, 10)
				local w, h = perfil(t)
				local a = k * pi / 2
				pts[i + 1] = vec(s * (sin(a) * w + 0.3), h - cos(a) * (h + 6), -50 + t * 100)
			end
			o:De("WoodPlanks"):Tubo(pts, if k == 1 then 0.9 else 0.5, if k == 1 then ouro else M3, { Lados = 6 })
		end
		for k = -3, 3 do
			local w = perfil(0.5 + k * 0.1)
			local p = vec(s * w * 0.985, 8, k * 10)
			local q = Malha.Apoiar(p, X * s)
			o:De("WoodPlanks"):Caixa(q, 4.4, 0.7, 4.4, ouro, 0.2)
			o:De("SmoothPlastic"):Caixa(No(q, 0, 0.2, 0), 3.3, 0.6, 3.3, cor("#140D10"), 0)
			o:De("Metal"):Torno(q, { { 0.7, 0 }, { 1.2, 0.2 }, { 1.05, 2.6 }, { 0.95, 3.6 }, { 1.3, 3.8 }, { 1.3, 4.4 }, { 0.8, 4.5 }, { 0.7, 3.4 }, { 0, 3.4 } }, o:N(12, 8), cor("#2E323E"))
			-- tampa levantada
			o:Tabua("WoodPlanks", No(q, 0, 1.4, if s > 0 then -2.6 else -2.6, 60, 0, 0), 3.8, 3.4, 0.4, M3, { Veios = 1 })
		end
	end
	-- rombo no casco com tábuas quebradas
	local hw = perfil(0.56)
	o:De("SmoothPlastic"):Pedra(Em(hw * 0.86, 1.4, 6), 2.6, 5.4, 8, cor("#120B0E"), 0.16, R, true)
	for i = 1, o:N(12, 6) do
		local a = i / o:N(12, 6) * 2 * pi
		o:Tabua("WoodPlanks", No(Em(hw * 0.98, 1.4 + cos(a) * 5, 6 + sin(a) * 7.4, 0, 90, 0), 0, 0, 0, R() * 30 - 15, 0, -math.deg(a)), 1.4, 4.4, 0.5, tom(M3, (R() - 0.5) * 0.2), { Veios = 1, Treme = 0.4 })
	end
	-- convés
	for i = 0, o:N(13, 7) - 1 do
		local n = o:N(13, 7)
		local x = -13 + (i + 0.5) * 26 / n
		o:Tabua("WoodPlanks", Em(x, 13, 1, -90, 0, 0), 26 / n - 0.12, 80 - abs(x) * 2.4, 0.8, varia(M3, R(), R(), 0.16), { Veios = 2 })
	end
	-- castelo de popa com janelas acesas
	o:De("WoodPlanks"):Talha({ vec(-12, 13, 28), vec(12, 13, 28), vec(-11.4, 25, 28.6), vec(11.4, 25, 28.6), vec(-10.4, 13, 47), vec(10.4, 13, 47), vec(-12, 28, 50), vec(12, 28, 50) }, 0.8, M1)
	for i = -1, 1 do
		local q = Em(i * 6.4, 20.6, 48.8, 8, 0, 0)
		o:De("Neon"):Recorte(q, { { -1.9, -2.4 }, { 1.9, -2.4 }, { 1.9, 1.2 }, { 1.2, 2.3 }, { 0, 2.7 }, { -1.2, 2.3 }, { -1.9, 1.2 } }, 0.6, cor("#FFD98A"))
		o:Moldura("WoodPlanks", No(q, 0, 0, 0.3), 3.6, 4.8, 0.6, 0.7, ouro, { Travessas = { 0 }, Longarinas = { -0.8, 0.8 } })
	end
	for _, z in { 28.4, 49.6 } do
		for i = -5, 5 do
			o:De("Wood"):Torno(Em(i * 2.2, (if z > 40 then 28 else 25), z), { { 0.3, 0 }, { 0.5, 0.7 }, { 0.26, 1.4 }, { 0.3, 2.2 } }, 6, ouro)
		end
		o:Viga("WoodPlanks", vec(-12, (if z > 40 then 30.4 else 27.4), z), vec(12, (if z > 40 then 30.4 else 27.4), z), 0.8, 0.6, M3)
	end
	-- lanterna de popa
	o:De("Neon"):Bola(Em(0, 32.6, 50), 1, 1.3, 1, cor("#FFE29A"), { U = 9, V = 6 })
	o:De("Metal"):Cone(vec(0, 33.8, 50), Y, 1.5, 1.4, ouro, nil, 8)
	-- gurupés e carranca
	o:Tronco("Wood", { vec(0, 18, -46), vec(0, 24, -60), vec(0, 28.6, -72) }, function(t)
		return 1.3 - 0.8 * t
	end, M1, { Lados = 8, Cima = Y })
	o:De("Foil"):Bola(Em(0, 14, -51), 1.7, 2.2, 1.7, ouro, { U = 12, V = 8 })
	for _, s in { -1, 1 } do
		o:De("Foil"):Pena(vec(s * 1.2, 14, -50), unit(vec(s * 0.7, 0.2, 1)), unit(vec(s, 0.2, -0.7)), 9, 3.4, -1, ouro, tom(ouro, 0.3), 6)
	end
	-- mastros, vergas, velas rasgadas e cordas
	for q, mt in { { -18, 50 }, { 12, 60 } } do
		local z, h = mt[1], mt[2]
		o:Tronco("Wood", { vec(0, 11, z), vec(0.4, 13 + h * 0.5, z), vec(0, 13 + h, z) }, function(t)
			return 1.7 - 0.9 * t
		end, cor("#7A4E2C"), { Lados = 9 })
		for v, f in { 0.8, 0.46 } do
			local y, w = 13 + h * f, if v == 1 then 16 else 19
			o:Tronco("Wood", { vec(-w, y - 0.6, z - 1.8), vec(0, y, z - 1.8), vec(w, y + 0.6, z - 1.8) }, function(t)
				return 0.9 - abs(t - 0.5) * 0.9
			end, cor("#7A4E2C"), { Lados = 7, Cima = Y })
			-- vela enfunada para -Z
			local m = o:De("Fabric")
			local nx, ny = o:N(14, 7), o:N(9, 5)
			local alt = h * 0.3
			local barra = {}
			for i = 0, nx do
				barra[i] = 1 - R() * 0.24
			end
			local c = if q == 1 and v == 1 then cor("#8E2F36") else cor("#2F2938")
			local function P(i, j)
				local u, t = i / nx * 2 - 1, j / ny * barra[i]
				return vec(u * w * (0.88 + t * 0.1), y - 0.8 - t * alt, z - 2.4 - sin(t * pi * 0.9) * 5.5 * (1 - u * u * 0.6))
			end
			for i = 0, nx - 1 do
				for j = 0, ny - 1 do
					if (i * 5 + j * 11 + q) % 29 ~= 4 then
						local a, b, d, e = P(i, j + 1), P(i + 1, j + 1), P(i + 1, j), P(i, j)
						local s = tom(c, (if i % 3 == 0 then 0.1 else 0) - j * 0.02)
						m:Quad(b, a, e, d, s)
						m:Quad(a, b, d, e, tom(s, 0.1))
					end
				end
			end
			if q == 2 and v == 2 then
				caveira(o, Em(0, y - alt * 0.45, z - 8.4, 0, 180, 0), 3.2)
			end
		end
		o:De("WoodPlanks"):Torno(Em(0, 13 + h * 0.92, z), { { 1.2, -1.4 }, { 2.6, 0 }, { 2.8, 2.4 }, { 2.5, 2.4 }, { 2.3, 0.2 }, { 0, 0.2 } }, o:N(12, 8), function(_, a)
			return tom(M3, if floor(a * 12) % 2 == 0 then 0.08 else -0.12)
		end)
		for _, s in { -1, 1 } do
			for k = 0, 2 do
				o:De("Fabric"):Tubo({ vec(s * 13.4, 14.4, z - 5 + k * 5), vec(0, 13 + h * 0.88, z) }, 0.14, cor("#B79A66"), { Lados = 4, Fecha = false })
			end
			for r = 1, o:N(9, 4) do
				local t = r / (o:N(9, 4) + 1)
				local ponta = vec(0, 13 + h * 0.88, z)
				local a, b = vec(s * 13.4, 14.4, z - 5), vec(s * 13.4, 14.4, z + 5)
				a, b = a + (ponta - a) * t, b + (ponta - b) * t
				o:De("Fabric"):Tubo({ a, b }, 0.1, cor("#B79A66"), { Lados = 3, Fecha = false })
			end
		end
	end
	-- cracas e algas no casco
	for i = 1, o:N(60, 20) do
		local t = 0.12 + R() * 0.8
		local w, h = perfil(t)
		local a = (0.3 + R() * 0.5) * pi / 2
		local s = if i % 2 == 0 then 1 else -1
		local p = vec(s * (sin(a) * w + 0.1), h - cos(a) * (h + 6), -50 + t * 100)
		if i % 3 == 0 then
			o:De("Grass"):Lasca(p, -Y, X * s, 3 + R() * 3, 1, 0.2, 0.2, cor("#3E6B48"), cor("#6FA06A"), true)
		else
			o:De("Slate"):Cone(p, unit(vec(s, -0.3, 0)), 0.5 + R() * 0.3, 0.7, cor("#C9C2B6"), cor("#6E6A66"), 6)
		end
	end
end

-- ILHA DO TESOURO: areia, baú aberto e ouro
function T.ilhatesouro(o)
	T.ilhota(o, 3)
	local pau, ouro = cor("#8A5630"), cor("#FFCB3D")
	local q = Em(0, 2.9, 0, 0, 28, 0)
	for i = 0, 2 do
		for _, s in { -1, 1 } do
			o:Tabua("WoodPlanks", No(q, 0, 0.6 + i * 1.1, 2.2 * s, 0, if s < 0 then 180 else 0, 90), 1.05, 7, 0.4, pau, { Veios = 1 })
			o:Tabua("WoodPlanks", No(q, 3.4 * s, 0.6 + i * 1.1, 0, 0, 90 * s, 90), 1.05, 4.4, 0.4, pau, { Veios = 1 })
		end
	end
	for i = 0, 5 do
		local a = i / 6 * pi
		o:Tabua("WoodPlanks", No(No(q, 0, 3.4, 2.2, 62, 0, 0), 0, 0.2 + sin(a + 0.26) * 2, -2.2 - cos(a + 0.26) * 2.2, 90 - math.deg(a + 0.26) + 90, 0, 90), 1.3, 7, 0.36, tom(pau, 0.12), { Veios = 1 })
	end
	for _, x in { -2.8, 2.8 } do
		for _, s in { -1, 1 } do
			o:De("Foil"):Caixa(No(q, x, 1.7, 2.42 * s), 0.8, 3.5, 0.2, ouro, 0.05)
		end
	end
	o:De("Neon"):Bola(No(q, 0, 2.6, 0), 3, 1, 1.9, cor("#FFE27A"), { U = 12, V = 5, De = 0 })
	for i = 1, o:N(40, 16) do
		local d = Obra.Espiral(i, o:N(80, 32), 1)
		local solta = i % 4 == 0
		local p = if solta then vec(sin(i) * 6, 3.1, cos(i) * 5) else por(q, d.x * 3, 2.8 + abs(d.y) * 1.2, d.z * 2)
		o:De("Foil"):Torno(Malha.Apoiar(p, unit(vec(o.R() - 0.5, 1, o.R() - 0.5))), { { 0.5, 0 }, { 0.54, 0.06 }, { 0.4, 0.14 }, { 0, 0.14 } }, o:N(9, 6), varia(ouro, o.R(), o.R(), 0.14))
	end
	-- pá e osso
	o:De("Wood"):Tubo({ vec(5.6, 2.4, 3), vec(6.6, 7.4, 3.6) }, 0.2, cor("#C9995E"), { Lados = 6 })
	o:De("Metal"):Recorte(Em(5.4, 2, 2.9, 10, 40, -10), { { -0.8, -1.2 }, { 0, -1.6 }, { 0.8, -1.2 }, { 0.8, 0.8 }, { -0.8, 0.8 } }, 0.2, cor("#8A93A2"))
end

-- MASTRO QUEBRADO com vela rasgada
function T.mastroquebrado(o)
	local topo = vec(8, 27, 3.6)
	o:Tronco("Wood", { vec(0, -8, 0), vec(3.6, 9, 1.6), topo }, function(t)
		return 1.5 - 0.5 * t
	end, cor("#7A4E2C"), { Lados = 9, Tampa = false })
	for i = 0, 6 do
		local a = i / 7 * 2 * pi
		o:De("Wood"):Cone(topo + vec(sin(a) * 0.7, -0.2, cos(a) * 0.7), unit(vec(0.3 + sin(a) * 0.2, 1, cos(a) * 0.2)), 0.42, 1.6 + o.R() * 2.4, cor("#B5804E"), cor("#E0B27C"), 4)
	end
	o:Tronco("Wood", { vec(-5, 17.4, 3.4), vec(5.6, 18, 2.6), vec(15, 17, 1.8) }, function(t)
		return 0.7 - abs(t - 0.5) * 0.6
	end, cor("#7A4E2C"), { Lados = 7, Cima = Y })
	trapo(o, Em(-3.6, 17, 3.4, 0, 6, -90), 11, 13, cor("#D8CDB4"), true)
	o:De("Fabric"):Tubo({ topo, vec(-8, 0, -6) }, 0.12, cor("#B79A66"), { Lados = 4 })
	o:De("Fabric"):Tubo({ topo, vec(12, 0, 12) }, 0.12, cor("#B79A66"), { Lados = 4 })
end

-- MAR CONGELADO --------------------------------------------------------------------------------------------------------------------------------------------------------
function T.bonecodeneve(o, v)
	local R = o.R
	local neve = cor("#FFFFFF")
	local m = o:De("Snow")
	local U, V = o:N(20, 11), o:N(13, 7)
	local function pele(_, y)
		return mistura(cor("#C3DDF2"), neve, 0.55 + y * 0.5)
	end
	m:Bola(Em(0, 2.8, 0), 3.7, 3.3, 3.6, pele, { U = U, V = V })
	m:Bola(Em(0, 7, 0), 2.7, 2.4, 2.6, pele, { U = U, V = V })
	m:Bola(Em(0, 10.4, 0), 2, 1.9, 1.95, pele, { U = U, V = V })
	local p = o:De("SmoothPlastic")
	local preto = cor("#1E2230")
	p:Torno(Em(0, 11.7, 0, -4, 0, 5), { { 1.7, 0.1 }, { 2.6, 0.2 }, { 2.6, 0.42 }, { 1.62, 0.5 }, { 1.76, 3 }, { 1.6, 3.2 }, { 0, 3.2 } }, o:N(18, 10), preto)
	p:Torno(Em(0, 12.3, 0, -4, 0, 5), { { 1.68, 0 }, { 1.74, 0.6 } }, o:N(18, 10), cor("#F0403A"))
	p:Cone(vec(0, 10.4, -1.8), unit(vec(0.1, -0.05, -1)), 0.34, 2.1, cor("#FF7A1F"), cor("#FFA24D"), 8)
	for _, s in { -1, 1 } do
		p:Bola(Em(0.72 * s, 11, -1.7), 0.24, 0.3, 0.2, preto, { U = 8, V = 6 })
		local a, b = vec(2.2 * s, 7.6, 0), vec(6 * s, 9.8, -0.6)
		o:De("Wood"):Tubo({ a, (a + b) / 2 + Y * 0.3, b }, { 0.24, 0.2, 0.12 }, cor("#6B4528"), { Lados = 5 })
		for k = -1, 1 do
			o:De("Wood"):Cone(b - unit(b - a) * 0.3, unit(vec(s, 0.5 + k * 0.8, k * 0.4)), 0.1, 1.1, cor("#6B4528"), nil, 4)
		end
	end
	for i = -2, 2 do
		p:Bola(Em(i * 0.34, 9.75 + abs(i) * 0.12, -1.82 + abs(i) * 0.06), 0.13, 0.13, 0.12, preto, { U = 6, V = 4 })
	end
	for i = 0, 2 do
		p:Bola(Em(0, 8.1 - i * 1, -2.42 + abs(i - 1) * 0.12), 0.26, 0.26, 0.18, preto, { U = 8, V = 5 })
	end
	-- cachecol de tricô com pontas
	local verm = if v == 2 then cor("#3FA9F5") else cor("#F0403A")
	o:De("Fabric"):Toro(Em(0, 9, 0, -5, 0, 0), 1.9, 0.52, o:N(24, 12), 7, function(a)
		return if floor(a * 12) % 2 == 0 then verm else cor("#FFFFFF")
	end)
	for k, x in { 1, 1.7 } do
		local pts = Malha.Bezier(vec(x, 9, -1.6), vec(x + 0.2, 8, -2.7), vec(x + 0.4, 7, -2.9), vec(x + 0.6, 5.6 + k * 0.5, -2.6), 7)
		o:De("Fabric"):Tubo(pts, 0.16, function(t)
			return if floor(t * 6) % 2 == 0 then verm else cor("#FFFFFF")
		end, { Lados = 4, Achata = 3.4 })
	end
	m:Torno(Em(0, -0.2, 0), { { 5.2, 0 }, { 4.4, 0.7 }, { 3, 1 } }, U, cor("#EAF5FF"))
end

-- ICEBERG: blocos de gelo lapidados com neve em cima e parte submersa. Vão de 26
function T.iceberg(o, v)
	local R = o.R
	local g0, g1 = cor("#8FCDF0"), cor("#E2F6FF")
	local function pele(_, y, z)
		return varia(mistura(g0, g1, 0.5 + y * 0.4 + z * 0.1), R(), R(), 0.05)
	end
	local picos = if v == 2 then { { 0, 0, 12, 20 }, { 7, 4, 7, 13 }, { -8, -3, 7, 10 } } else { { -2, 0, 11, 28 }, { 6, 2, 8, 18 }, { -9, 3, 6, 12 }, { 3, -7, 6, 9 } }
	for _, p in picos do
		local r, h = p[3], p[4]
		local n = o:N(9, 7)
		local perfil = { { r * 1.12, -5 }, { r * 1.06, 0.4 }, { r * 0.92, h * 0.24 }, { r * 0.74, h * 0.52 }, { r * 0.46, h * 0.78 }, { r * 0.2, h * 0.95 }, { 0, h } }
		local rug = {}
		for i = 1, #perfil do
			rug[i] = {}
			for j = 0, n - 1 do
				rug[i][j] = 0.82 + R() * 0.36
			end
		end
		local m = o:De("Ice")
		m:Torno(Em(p[1], 0, p[2], 0, R() * 90, 0), perfil, n, function(t, a, i, j)
			return varia(mistura(g0, g1, t * 0.7 + ((i * 3 + j * 5) % 4) * 0.12), R(), R(), 0.04)
		end, {
			Treme = function(i, j)
				return rug[i][j]
			end,
		})
		-- capa de neve
		o:De("Snow"):Torno(Em(p[1], h * 0.6, p[2], 0, R() * 90, 0), { { r * 0.62, -1.2 }, { r * 0.66, 0 }, { r * 0.44, h * 0.22 }, { r * 0.2, h * 0.37 }, { 0, h * 0.43 } }, n + 3, function(t)
			return tom(cor("#F4FBFF"), t * 0.1 - 0.04)
		end, {
			Treme = function(i, j)
				return if i == 1 then 0.8 + (j % 3) * 0.24 else 1
			end,
		})
	end
	for i = 1, o:N(9, 4) do
		local a = i * 2.4
		o:De("Ice"):Cristal(vec(sin(a) * 11, -0.6, cos(a) * 9), unit(vec(sin(a) * 0.5, 1, cos(a) * 0.5)), 1 + R(), 4 + R() * 5, g0, 6, R)
	end
	-- pinguim no alto
	local q = Em(picos[2][1] + 1, picos[2][4] + 0.2, picos[2][2] - 1)
	local s = o:De("SmoothPlastic")
	s:Bola(No(q, 0, 1.3, 0), 0.95, 1.35, 0.9, function(x, y, z)
		return if z < -0.35 and y < 0.6 then cor("#FFFFFF") else cor("#23283A")
	end, { U = 14, V = 9 })
	s:Bola(No(q, 0, 2.7, -0.05), 0.68, 0.64, 0.66, cor("#23283A"), { U = 11, V = 7 })
	s:Cone(por(q, 0, 2.6, -0.6), -Z, 0.2, 0.62, cor("#FFA02E"), nil, 5)
	for _, x in { -1, 1 } do
		s:Bola(No(q, 0.28 * x, 2.86, -0.56), 0.13, 0.16, 0.08, cor("#FFFFFF"), { U = 7, V = 5 })
		s:Bola(No(q, 0.36 * x, 0.06, -0.5), 0.36, 0.14, 0.5, cor("#FFA02E"), { U = 7, V = 4 })
		s:Bola(No(q, 0.95 * x, 1.4, 0, 0, 0, 18 * x), 0.16, 0.9, 0.42, cor("#23283A"), { U = 7, V = 6 })
	end
end

-- PLACA DE GELO boiando: polígono irregular com borda e rachaduras. Raio 10
function T.placagelo(o, v)
	local R = o.R
	local n = 8 + v
	local fora, dentro = {}, {}
	for i = 0, n - 1 do
		local a = i / n * 2 * pi + (R() - 0.5) * 0.4
		local r = 8 + R() * 3
		fora[i] = vec(sin(a) * r, 0, cos(a) * r)
		dentro[i] = fora[i] * 0.86
	end
	local m, s = o:De("Ice"), o:De("Snow")
	for i = 0, n - 1 do
		local k = (i + 1) % n
		local c = varia(cor("#A8DCF5"), R(), R(), 0.06)
		m:Quad(fora[i] * 0.94 - Y * 1.4, fora[k] * 0.94 - Y * 1.4, fora[k] + Y * 0.5, fora[i] + Y * 0.5, tom(c, -0.12), c)
		s:Quad(fora[i] + Y * 0.5, fora[k] + Y * 0.5, dentro[k] + Y * 0.9, dentro[i] + Y * 0.9, cor("#D8F0FC"), cor("#FFFFFF"))
		s:Tri(dentro[i] + Y * 0.9, dentro[k] + Y * 0.9, Y * 1.05, cor("#FFFFFF"), cor("#FFFFFF"), cor("#EAF7FF"))
		if i % 3 == 0 then
			local p = dentro[i] * 0.94 + Y * 0.98
			local q = dentro[i] * 0.3 + Y * 1.08 + vec(R() - 0.5, 0, R() - 0.5)
			local l = unit(cross(q - p, Y)) * 0.16
			m:Tri(p + l, p - l, q, cor("#5FB0DC"))
		end
	end
	for i = 1, 3 do
		local a = i * 2.2 + v
		m:Cristal(vec(sin(a) * 6, 0.6, cos(a) * 6), unit(vec(sin(a) * 0.4, 1, cos(a) * 0.4)), 0.5, 1.6 + R(), cor("#9FDCF8"), 5, R)
	end
end

-- IGLU de blocos com túnel, chaminé de fumaça e vara de pesca no gelo
function T.iglu(o)
	local R = o.R
	local g0, g1 = cor("#F4FBFF"), cor("#C6E6F8")
	local m = o:De("Snow")
	m:Torno(Em(0, 0, 0), { { 30, -1.6 }, { 29, 0.6 }, { 26, 1.5 }, { 0, 1.9 } }, o:N(30, 16), function(t, a)
		return tom(g0, -0.08 + t * 0.1 + 0.02 * sin(a * 50))
	end, {
		Treme = function(i, j)
			return 1 + 0.07 * sin(j * 1.7) + 0.04 * sin(j * 3.1)
		end,
	})
	local linhas = o:N(6, 4)
	for j = 0, linhas - 1 do
		local la0, la1 = j / linhas * pi / 2 * 0.94, (j + 1) / linhas * pi / 2 * 0.94
		local n = max(5, floor(o:N(18, 11) * cos(la0) + 0.5))
		for i = 0, n - 1 do
			local a0, a1 = (i + (j % 2) * 0.5) / n * 2 * pi, (i + 0.97 + (j % 2) * 0.5) / n * 2 * pi
			local function P(a, la, r)
				return vec(sin(a) * cos(la) * r, 1.6 + sin(la) * r * 1.06, cos(a) * cos(la) * r)
			end
			local r = 12 + R() * 0.3
			m:Talha({ P(a0, la0 + 0.012, 10.8), P(a1, la0 + 0.012, 10.8), P(a0, la1 - 0.012, 10.8), P(a1, la1 - 0.012, 10.8), P(a0, la0 + 0.012, r), P(a1, la0 + 0.012, r), P(a0, la1 - 0.012, r), P(a1, la1 - 0.012, r) }, 0.4, varia(mistura(g0, g1, R() * 0.6), R(), R(), 0.03), { Sem = { ["Z-"] = true } })
		end
	end
	m:Bola(Em(0, 13.4, 0), 2.6, 1.2, 2.6, g0, { U = 14, V = 5, De = 0 })
	-- túnel para +Z (o lado que o mapa mostra)
	for j = 0, 2 do
		for i = 0, 6 do
			local a0, a1 = pi * i / 7, pi * (i + 0.96) / 7
			local z0, z1 = 9.6 + j * 2.6, 9.6 + (j + 0.96) * 2.6
			local r = 4.8 + (j % 2) * 0.16
			local function P(a, rr, z)
				return vec(cos(a) * rr, 1.6 + sin(a) * rr * 1.1, z)
			end
			m:Talha({ P(a1, r - 1, z0), P(a0, r - 1, z0), P(a1, r, z0), P(a0, r, z0), P(a1, r - 1, z1), P(a0, r - 1, z1), P(a1, r, z1), P(a0, r, z1) }, 0.3, varia(mistura(g0, g1, R() * 0.6), R(), R(), 0.03))
		end
	end
	o:De("SmoothPlastic"):Bola(Em(0, 1.6, 12), 3.9, 4.2, 0.6, cor("#1B324C"), { U = 14, V = 6, De = 0 })
	o:De("Neon"):Bola(Em(0, 3.4, 12.6), 1.5, 1.7, 0.3, cor("#FFC46A"), { U = 9, V = 6 })
	-- buraco de pesca, banquinho e peixes pendurados
	o:De("Glass0"):Torno(Em(17, 1.86, 6), { { 2.6, 0.12 }, { 2.3, 0.2 }, { 2.1, 0.02 }, { 0, 0.02 } }, 14, function(t)
		return if t > 0.6 then cor("#1C5F8E") else cor("#BFE6FA")
	end)
	o:De("Wood"):Tubo(Malha.Bezier(vec(20.4, 2, 7), vec(20, 5, 7), vec(19, 7, 6.6), vec(17.2, 7.6, 6.2), 6), 0.14, cor("#8A5A33"), { Lados = 5 })
	o:De("Fabric"):Tubo({ vec(17.2, 7.6, 6.2), vec(17, 2, 6) }, 0.04, cor("#FFFFFF"), { Lados = 3 })
	o:De("Wood"):Tubo({ vec(-16, 1.4, 6), vec(-16, 8, 6) }, 0.24, cor("#6B4528"), { Lados = 6 })
	o:De("Wood"):Tubo({ vec(-22, 1.4, 8), vec(-22, 8, 8) }, 0.24, cor("#6B4528"), { Lados = 6 })
	o:De("Wood"):Tubo({ vec(-15.6, 7.8, 5.9), vec(-22.4, 7.8, 8.1) }, 0.17, cor("#6B4528"), { Lados = 5 })
	for i = 1, 4 do
		local p = vec(-16 - 6 * i / 5, 6.2, 6 + 2 * i / 5)
		o:De("Glass0"):Bola(Em(p.x, p.y, p.z), 0.24, 1.1, 0.46, cor(if i % 2 == 0 then "#8FB8D8" else "#E88A6A"), { U = 8, V = 7 })
		o:De("Glass0"):Cone(p - Y * 0.9, -Y, 0.1, 0.1, cor("#5A7A9A"), nil, 4)
	end
end

-- CASTELO DE GELO: 44 x 58, torres com telhado de cristal. Frente em +X
function T.castelogelo(o)
	local R = o.R
	local g0, g1, azul = cor("#F0FAFF"), cor("#BFE4F8"), cor("#5CB8F5")
	for _, f in { { 22, 29, 90, 58 }, { -22, -29, -90, 58 }, { 22, -29, 180, 44 }, { -22, 29, 0, 44 } } do
		o:Alvenaria("Ice", Em(f[1], 0, f[2], 0, f[3], 0), f[4], 18, g0, g1, { Fora = 0.7, Alt = { 2.8, 3.4 }, Larg = { 4, 7 }, Treme = 0.12, Chanfro = 0.34, Varia = 0.04 })
	end
	o:De("Ice"):Caixa(Em(0, 9, 0), 43, 17.6, 57, g1, 0.2)
	for k = -3, 3 do
		o:De("Snow"):Talha(Malha.Cantos(Em(21, 19.4, k * 8.2), 3.4, 3.4, 4.6, 0.16, R), 0.5, g0)
	end
	for q, t in { { 22, -28, 34, 6 }, { 22, 28, 34, 6 }, { -4, 0, 58, 8 }, { 4, -16, 44, 5.5 }, { 4, 17, 48, 5.5 } } do
		local n = o:N(12, 8)
		local r, h = t[4], t[3]
		o:De("Ice"):Torno(Em(t[1], 0, t[2]), { { r * 1.1, 0 }, { r * 1.06, 2 }, { r, 2.4 }, { r * 0.94, h - 4 }, { r * 1.18, h - 2.4 }, { r * 1.18, h }, { 0, h } }, n, function(tt, a, i, j)
			return tom(mistura(g0, g1, ((i + j) % 3) * 0.3), tt * 0.06)
		end)
		for i = 0, n - 1 do
			local a = i / n * 2 * pi
			if i % 2 == 0 then
				o:De("Snow"):Caixa(Em(t[1] + sin(a) * r * 1.1, h + 0.6, t[2] + cos(a) * r * 1.1, 0, math.deg(a), 0), r * 0.42, 1.8, 1, g0, 0.2)
			end
		end
		o:De("Glass0.1"):Torno(Em(t[1], h, t[2]), { { r * 1.02, 0 }, { r * 0.6, r * 1.3 }, { r * 0.24, r * 2.6 }, { 0, r * 3.6 } }, n, function(tt, a)
			return tom(azul, (if floor(a * n + 0.5) % 2 == 0 then 0.22 else -0.06) + tt * 0.24)
		end)
		o:De("Neon"):Recorte(Em(t[1], h + r * 3.6 + 1, t[2], 0, 90, 0), Malha.Estrela(6, 1.6, 0.6), 0.3, cor("#BFF4FF"))
		for _, y in { h * 0.4, h * 0.72 } do
			o:De("Neon"):Recorte(Em(t[1] + r * 0.98, y, t[2], 0, 90, 0), { { -1, -2.2 }, { 1, -2.2 }, { 1, 1 }, { 0, 2.6 }, { -1, 1 } }, 0.4, cor("#8FEFFF"))
		end
	end
	-- portão com pingentes
	o:De("Neon"):Recorte(Em(22.8, 5.5, 0, 0, 90, 0), { { -4.5, -5.5 }, { 4.5, -5.5 }, { 4.5, 2.6 }, { 2.8, 5 }, { 0, 6 }, { -2.8, 5 }, { -4.5, 2.6 } }, 0.4, cor("#6FE0FF"))
	for i = -4, 4 do
		o:De("Ice"):Cone(vec(23.4, 10.6 - abs(i) * 0.7, i), -Y, 0.4, 2 + (i % 3), g0, azul, 5)
	end
end

-- ROCHEDO do mar aberto: pedras em camadas, cracas e algas na linha d'água. Cabe em ±5 nos três eixos. Paleta: clara, escura ----------------
function T.rochedo(o, v)
	local R = o.R
	local c, e = o:Cor(1, "#D6DEEA"), o:Cor(2, "#A9B6C8")
	local giro = v * 2.1
	for i, q in { { 0, 0, 0, 3.9, 4.6, 3.7 }, { 1.9, -2.2, 1.3, 2.7, 2.6, 2.5 }, { -2, -1.8, -1.2, 2.5, 3, 2.4 }, { 0.8, -2.8, -2.4, 2.4, 1.9, 2.1 }, { -1.4, 1.4, 1.2, 1.9, 2.4, 1.8 } } do
		local x, z = q[1] * cos(giro) - q[3] * sin(giro), q[1] * sin(giro) + q[3] * cos(giro)
		o:Rocha("Slate", vec(x, q[2], z), q[4], q[5], q[6], if i % 2 == 1 then c else mistura(c, e, 0.6), nil, 0.17)
	end
	-- degraus de pedra lascada em volta
	local m = o:De("Slate")
	for i = 1, o:N(12, 5) do
		local a = i * 2.399963 + v
		local y = -2.6 + (i % 6) * 1.15
		local r = 3.7 - max(0, y) * 0.42
		m:Talha(Malha.Cantos(No(Em(0, y, 0, 0, math.deg(a), 0), 0, 0, r, R() * 14 - 7, R() * 20 - 10, R() * 16 - 8), 1.6 + R() * 1.4, 0.6 + R() * 0.6, 1.3 + R(), 0.2, R), 0.14, varia(if i % 3 == 0 then e else c, R(), R(), 0.12))
	end
	-- cracas e alga na altura da água
	for i = 1, o:N(16, 4) do
		local a = i * 2.399963
		local p = vec(sin(a) * 3.95, -0.5 + R() * 1.1, cos(a) * 3.75)
		m:Cone(p, unit(vec(sin(a), 0.3, cos(a))), 0.22 + R() * 0.14, 0.34, cor("#F4F1E6"), cor("#C9C2B4"), 6)
	end
	for i = 1, o:N(9, 3) do
		local a = i * 2.05 + 0.4
		local f = vec(sin(a), 0, cos(a))
		o:De("Grass"):Lasca(f * 3.7 + Y * (0.2 + R() * 0.4), unit(f * 0.35 - Y), f, 1.8 + R() * 1.4, 0.5, 0.12, 0.25, cor("#3F7F4A"), cor("#6FB45A"), true)
	end
end

-- LADRILHO DE MAR: ondas facetadas que se emendam com o ladrilho vizinho. 43 em X, 36 em Z (o cliente estica).
-- Variante 1 = água; 2 = película clara que corre por cima, no sentido contrário. Tingido com a cor da área -------------------
function T.mar(o, v)
	local R = o.R
	local nx, nz = o:N(13, 8), o:N(11, 7)
	local L, F = Mare.Largura, 36
	local m = o:De(if v == 2 then "T_Glass0.62" else "T_SmoothPlastic")
	local g = {}
	local torto = {}
	for i = 0, nx - 1 do
		torto[i] = {}
		for j = 0, nz - 1 do
			torto[i][j] = { (R() - 0.5) * 0.62 / nx, (R() - 0.5) * 0.62 / nz }
		end
	end
	for i = 0, nx do
		g[i] = {}
		for j = 0, nz do
			local t = torto[i % nx][j % nz]
			local u, w = i / nx + t[1], j / nz + t[2]
			g[i][j] = vec((u - 0.5) * L, Mare.Altura(u, w, v) * Mare.Alto, (w - 0.5) * F)
		end
	end
	local sol = unit(vec(0.5, 0.35, 0.8))
	local espuma = v ~= 2 and o.Q >= 2 and o:De("SmoothPlastic")
	local function face(a, b, c)
		local n = unit(cross(b - a, c - a))
		local h = (a.y + b.y + c.y) / 3 / Mare.Alto
		local k = 0.74 + 0.17 * h + 0.5 * max(0, dot(n, sol) - 0.35) + (R() - 0.5) * 0.12
		m:Tri(a, b, c, tom(cor("#FFFFFF"), max(-0.45, min(0, k - 1))))
		if espuma and h > 0.6 and R() < 0.75 then
			-- crista: caco de espuma um pouco menor que a face
			local meio = (a + b + c) / 3
			local sobe = n * 0.05
			for k = 1, 2 do -- riscos finos, um atrás do outro
				local s = (0.5 + R() * 0.3) / k
				local p = meio + (b - meio) * (0.35 - 0.4 * (k - 1)) + sobe
				espuma:Tri(p + (a - meio) * s, p + (b - meio) * 0.16, p + (c - meio) * s, cor("#FFFFFF"))
			end
		end
	end
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			local a, b, c, d = g[i][j], g[i][j + 1], g[i + 1][j + 1], g[i + 1][j]
			if (i + j) % 2 == 0 then
				face(a, b, c)
				face(a, c, d)
			else
				face(a, b, d)
				face(b, c, d)
			end
		end
	end
end

return T
