--!native
--!nonstrict
--[[
	CENA: adereços das nove cinemáticas e efeitos soltos.
	  cena_*  objetos coloridos (baú, meteoro, portão, asas...). No palco a câmera fica no +Z, então aqui a frente é +Z.
	  fx_*    uma malha só, quase branca: quem usa escolhe tamanho, cor e material (ver Peca.Formas)
]]
local Malha = require(script.Parent.Parent.Malha)
local Obra = require(script.Parent.Obra)
local Tinta = Malha.Tinta

local vec, cross, mag, unit = vector.create, vector.cross, vector.magnitude, vector.normalize
local sin, cos, pi, max, min, floor, abs, rad = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs, math.rad
local tom, varia, cor, mistura = Tinta.Tom, Tinta.Varia, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local No, Em, por, Base = Obra.No, Obra.Em, Malha.Por, Obra.Base
local OURO, OURO2 = cor("#FFC21F"), cor("#FFE27A")
local LISO = "T_SmoothPlastic"

local T = {}

local function cinza(k: number)
	return vec(k, k, k)
end
local function polar(r: number, a: number, y: number?)
	return vec(sin(a) * r, y or 0, cos(a) * r)
end

-- pano fino visto dos dois lados: pares de pontos (esquerda, direita)
local function pano(m, esq, dir, c)
	local fn = type(c) == "function"
	for i = 1, #esq - 1 do
		local a = if fn then c((i - 1) / (#esq - 1)) else c
		local b = if fn then c(i / (#esq - 1)) else c
		m:Quad(esq[i], dir[i], dir[i + 1], esq[i + 1], a, b)
		m:Quad(dir[i], esq[i], esq[i + 1], dir[i + 1], a, b)
	end
end
-- faixa chata em pé sobre o chão: anel de r0 a r1
local function banda(m, q, r0: number, r1: number, alto: number, lados: number, c, o)
	m:Torno(q, { { r1, 0 }, { r1, alto }, { r0, alto }, { r0, 0 } }, lados, c, o)
end
-- cinta de metal que acompanha uma curva: fora(i) aponta para fora, a largura vai em "lado"
local function cinta(m, pts, lado: vector, fora, larg: number, esp: number, c)
	local claro, escuro = tom(c, 0.12), tom(c, -0.24)
	for i = 1, #pts - 1 do
		local a, b = pts[i], pts[i + 1]
		local na, nb = fora(i) * esp, fora(i + 1) * esp
		local w = lado * (larg / 2)
		local tr = if i % 2 == 0 then c else claro
		m:Quad(a - w + na, a + w + na, b + w + nb, b - w + nb, tr, tr)
		m:Quad(a + w + na, a - w + na, b - w + nb, b + w + nb, tr, tr) -- aceita os dois sentidos da curva
		m:Quad(a + w, a + w + na, b + w + nb, b + w, escuro)
		m:Quad(a - w + na, a - w, b - w, b - w + nb, escuro)
		m:Quad(a + w + na, a + w, b + w, b + w + nb, escuro)
		m:Quad(a - w, a - w + na, b - w + nb, b - w, escuro)
	end
end
local function octaedro(m, p: vector, r: number, c: vector, alto: number?)
	local h = alto or r
	local claro, escuro = tom(c, 0.2), tom(c, -0.12)
	local e = { X * r, Z * r, -X * r, -Z * r }
	for i = 1, 4 do
		local a, b = e[i], e[i % 4 + 1]
		m:Tri(p + b, p + a, p + Y * h, claro)
		m:Tri(p + a, p + b, p - Y * h, escuro)
	end
end
local function moeda(m, q, r: number, c: vector, lados: number)
	m:Torno(q, { { r * 0.9, 0 }, { r, r * 0.09 }, { r, r * 0.24 }, { r * 0.9, r * 0.33 }, { r * 0.72, r * 0.33 }, { r * 0.68, r * 0.24 }, { 0, r * 0.24 } }, lados, function(t, a)
		return tom(c, (if t > 0.6 and t < 0.75 then 0.3 else 0) + 0.12 * sin(a * 12.6))
	end)
end
-- joia lapidada em pé
local function joia(m, q, r: number, c: vector, lados: number?)
	local n = lados or 8
	local function P(ra, y, j)
		local a = j / n * 2 * pi
		return por(q, sin(a) * ra, y, cos(a) * ra)
	end
	for j = 0, n - 1 do
		local k = ((j * 5) % n) / n
		local c0, c1 = tom(c, -0.25 + k * 0.3), tom(c, 0.05 + k * 0.4)
		m:Tri(P(0, -r * 0.95, 0), P(r, 0, j + 1), P(r, 0, j), c0)
		m:Quad(P(r, 0, j), P(r, 0, j + 1), P(r * 0.62, r * 0.4, j + 1), P(r * 0.62, r * 0.4, j), c1)
		m:Tri(P(r * 0.62, r * 0.4, j), P(r * 0.62, r * 0.4, j + 1), P(0, r * 0.4, 0), tom(c, 0.5))
	end
end

--------------------------------------------------------------------------------------------------- EFEITOS
-- onda em anel, raio 1. Variante = grossura
function T.fx_anel(o, v)
	local w = ({ 0.05, 0.11, 0.22 })[v] or 0.11
	o:De(LISO):Torno(Base, { { 1, -w * 0.2 }, { 1, w * 0.1 }, { 1 - w * 0.34, w * 0.6 }, { 1 - w * 0.62, w * 0.52 }, { 1 - w, -w * 0.2 }, { 1, -w * 0.2 } }, o:N(72, 40), function(t)
		return cinza(0.82 + 0.18 * sin(t * pi))
	end, { Treme = function(i, j)
		return if i == 3 then 1 + 0.018 * sin(j * 2.1) else 1
	end })
end
-- coroa de água: parede que abre em dedos, cada um com sua gota
function T.fx_coroa(o)
	local m, R = o:De(LISO), o.R
	local n = 13
	local lados = n * o:N(4, 2)
	local function onda(i, j)
		return if i >= 3 and i <= 5 then 1 + 0.07 * cos(j / lados * n * 2 * pi) else 1
	end
	m:Torno(Base, { { 0.62, 0 }, { 0.6, 0.12 }, { 0.68, 0.3 }, { 0.84, 0.46 }, { 0.8, 0.47 }, { 0.6, 0.32 }, { 0.5, 0.1 }, { 0.5, 0 } }, lados, function(t, _, i)
		return cinza(if i >= 4 and i <= 5 then 1 else 0.8 + 0.1 * t)
	end, { Treme = onda })
	for i = 0, n - 1 do
		local a = i / n * 2 * pi
		local s = 0.8 + R() * 0.5
		local d = polar(1, a)
		local p = d * 0.86 + Y * 0.42
		local fim = p + d * (0.22 * s) + Y * (0.34 * s)
		m:Tubo(Malha.Bezier(p - d * 0.06 - Y * 0.1, p + Y * 0.1, p + d * 0.08 + Y * (0.24 * s), fim, 5), function(t)
			return 0.075 * (1 - t) ^ 0.7 + 0.014
		end, cinza(0.96), { Lados = 6, Cima = d })
		m:Bola(Em(fim.x * 1.04, fim.y + 0.05 + R() * 0.1, fim.z * 1.04), 0.05, 0.06, 0.05, cinza(1), { U = 8, V = 5 })
		if i % 2 == 0 then
			m:Bola(Em(d.x * (1.2 + R() * 0.16), 0.62 + R() * 0.3, d.z * (1.2 + R() * 0.16)), 0.035, 0.045, 0.035, cinza(1), { U = 6, V = 4 })
		end
	end
end
-- jato do meio do respingo
function T.fx_jorro(o)
	local m, R = o:De(LISO), o.R
	m:Torno(Base, { { 0.5, 0 }, { 0.36, 0.06 }, { 0.24, 0.18 }, { 0.17, 0.36 }, { 0.2, 0.5 }, { 0.12, 0.62 }, { 0.1, 0.7 }, { 0.17, 0.78 }, { 0.19, 0.86 }, { 0.12, 0.95 }, { 0, 1 } }, o:N(16, 10), function(t, a)
		return cinza(0.8 + 0.2 * t + 0.05 * sin(a * 12.6))
	end, { Treme = function(i, j)
		return 1 + 0.12 * sin(j * 1.9 + i)
	end })
	for i = 1, 9 do
		local a = i * 2.4
		m:Bola(Em(sin(a) * (0.26 + R() * 0.2), 0.3 + R() * 0.55, cos(a) * (0.26 + R() * 0.2)), 0.05, 0.06, 0.05, cinza(1), { U = 7, V = 5 })
	end
end
function T.fx_gota(o)
	o:De(LISO):Torno(Base, { { 0, -0.5 }, { 0.22, -0.45 }, { 0.36, -0.3 }, { 0.38, -0.12 }, { 0.28, 0.1 }, { 0.12, 0.3 }, { 0, 0.5 } }, o:N(14, 9), function(t)
		return cinza(0.8 + t * 0.2)
	end)
end
-- caco facetado: três formatos
function T.fx_caco(o, v)
	o:De(LISO):Pedra(Em(0, 0, 0, v * 40, v * 25, 0), 0.5, if v == 2 then 0.36 else 0.5, if v == 3 then 0.3 else 0.46, function(nx, ny)
		return cinza(0.8 + ny * 0.14 + nx * 0.06)
	end, 0.2, o.R, false)
end
-- tufo de espuma ou nuvem
function T.fx_tufo(o)
	local m, R = o:De(LISO), o.R
	local u, v = o:N(12, 8), o:N(8, 5)
	for i, d in { { 0, 0, 0, 0.34 }, { 0.26, -0.08, 0.05, 0.24 }, { -0.27, -0.06, 0.02, 0.23 }, { 0.05, 0.02, 0.26, 0.23 }, { -0.04, -0.03, -0.26, 0.23 }, { 0.12, 0.22, -0.04, 0.22 }, { -0.14, 0.18, 0.1, 0.2 } } do
		m:Bola(Em(d[1], d[2], d[3], 0, R() * 90, 0), d[4], d[4], d[4], function(_, ny)
			return cinza(0.86 + ny * 0.14 - i % 2 * 0.02)
		end, { U = u, V = v })
	end
end
-- moeda com estrela nos dois lados (eixo em Y)
function T.fx_moeda(o)
	local m = o:De(LISO)
	local n = o:N(28, 16)
	m:Torno(Base, { { 0, -0.075 }, { 0.35, -0.075 }, { 0.37, -0.11 }, { 0.46, -0.11 }, { 0.5, -0.07 }, { 0.5, 0.07 }, { 0.46, 0.11 }, { 0.37, 0.11 }, { 0.35, 0.075 }, { 0, 0.075 } }, n, function(t, a, i, j)
		return if i == 5 or i == 6 then cinza(if j % 2 == 0 then 0.78 else 0.92) elseif i >= 3 and i <= 8 then cinza(1) else cinza(0.84)
	end)
	for _, s in { -1, 1 } do
		m:Recorte(Em(0, s * 0.085, 0, -90 * s, 0, 0), Malha.Estrela(5, 0.25, 0.11), 0.05, cinza(1), { Chanfro = 0.018, Lado = cinza(0.7), SemFundo = true })
	end
end
-- labareda, base em y = -0.5
function T.fx_chama(o)
	local m, R = o:De(LISO), o.R
	local n = o:N(11, 7)
	local function lingua(p: vector, alto: number, r: number, fase: number, fora: vector)
		local pts = {}
		for i = 0, n do
			local t = i / n
			pts[i + 1] = p + Y * (alto * t) + vec(sin(t * 5 + fase), 0, cos(t * 4.2 + fase)) * (0.09 * t * (1.2 - t)) + fora * (sin(t * pi * 0.5) * 0.18)
		end
		m:Tubo(pts, function(t)
			return r * max(0, (sin(min(1, t * 1.6 + 0.28) * pi * 0.5) * (1 - t) ^ 0.8)) + 0.002
		end, function(t)
			return cinza(1 - t * 0.2)
		end, { Lados = 9 })
	end
	lingua(-Y * 0.5, 1, 0.34, 0, vec(0, 0, 0))
	for i = 0, 4 do
		local a = i / 5 * 2 * pi + 0.4
		lingua(polar(0.17, a, -0.5), 0.45 + R() * 0.3, 0.17, i * 1.7, polar(1, a))
	end
end
-- pena deitada, 1 de comprimento em Z
function T.fx_pena(o)
	o:De(LISO):Pena(vec(0, 0, 0.5), -Z, Y, 1, 0.34, 0.12, cinza(0.86), cinza(1), o:N(12, 7), cinza(1), 0.03)
end
-- estrela de quatro pontas no plano XY
function T.fx_estrela(o)
	local m = o:De(LISO)
	m:Recorte(Base, Malha.Estrela(4, 0.5, 0.09), 0.1, cinza(1), { Chanfro = 0.035 })
	m:Recorte(Em(0, 0, 0, 0, 0, 45), Malha.Estrela(4, 0.26, 0.07), 0.12, cinza(0.95), { Chanfro = 0.03 })
end
-- degrau de luz: lâmina de cantos redondos com friso (10 x 0.6 x 2.7)
function T.fx_degrau(o)
	local m = o:De(LISO)
	local function contorno(w, d, r)
		local pts = {}
		for c = 0, 3 do
			local cx, cy = (if c == 0 or c == 3 then 1 else -1) * (w / 2 - r), (if c < 2 then 1 else -1) * (d / 2 - r)
			for k = 0, 5 do
				local a = (c + k / 5) * pi / 2
				table.insert(pts, { cx + cos(a) * r, cy + sin(a) * r })
			end
		end
		return pts
	end
	m:Recorte(Em(0, 0, 0, -90, 0, 0), contorno(10, 2.7, 0.9), 0.42, cinza(1), { Chanfro = 0.12, Lado = cinza(0.8) })
	m:Recorte(Em(0, 0.22, 0, -90, 0, 0), contorno(9, 1.8, 0.6), 0.16, cinza(0.94), { Chanfro = 0.06, SemFundo = true })
end
-- peixe visto de cima, para a sombra debaixo d'água (nariz em -Z)
function T.fx_peixe(o)
	local lado = { { 0, 5 }, { 0.75, 4.2 }, { 1.5, 2.9 }, { 1.75, 1.5 }, { 3, 0.4 }, { 3.2, -0.5 }, { 1.7, 0.1 }, { 1.45, -1.4 }, { 0.8, -3 }, { 0.42, -4 }, { 1.7, -5.8 }, { 0.5, -5.3 }, { 0, -4.9 } }
	local pts = {}
	for i = #lado, 1, -1 do
		table.insert(pts, { lado[i][1], lado[i][2] })
	end
	for i = 2, #lado - 1 do
		table.insert(pts, { -lado[i][1], lado[i][2] })
	end
	o:De(LISO):Recorte(Em(0, 0, 0, -90, 0, 0), pts, 0.1, cinza(1), { SemFundo = true })
end
-- maço de notas com cinta: já vem colorido
function T.fx_nota(o)
	local m = o:De("SmoothPlastic")
	local verde, claro = cor("#46C93C"), cor("#DFFFD2")
	for i = 0, 4 do
		m:Caixa(Em(0, -0.36 + i * 0.18, 0, 0, (i * 37 % 7) - 3, 0), 2.1, 0.15, 1.1, if i % 2 == 0 then verde else tom(verde, 0.18), 0.03)
	end
	m:Caixa(Base, 0.62, 1.02, 1.2, claro, 0.06)
	m:Torno(Em(0, 0.46, 0), { { 0.36, 0 }, { 0.36, 0.08 }, { 0.28, 0.12 }, { 0, 0.12 } }, 14, tom(verde, -0.1))
	m:Recorte(Em(0, 0.6, 0, -90, 0, 0), Malha.Estrela(5, 0.2, 0.09), 0.05, claro, { SemFundo = true })
end

--------------------------------------------------------------------------------------------------- COMUM: a jangada
function T.cena_jangada(o)
	local R = o.R
	local pau = cor("#A9713F")
	local n = 6
	for i = 0, n - 1 do
		local x = (i - (n - 1) / 2) * 2.02
		local l = 5.7 + R() * 0.7
		local pts = {}
		for k = 0, o:N(7, 4) do
			local t = k / o:N(7, 4)
			pts[k + 1] = vec(x + sin(t * 5 + i) * 0.08, -0.1 + sin(t * 4 + i * 2) * 0.07, -l + t * l * 2)
		end
		o:Tronco("Wood", pts, function(t)
			return 1.02 + 0.05 * sin(t * 9 + i)
		end, varia(tom(pau, (i % 2) * 0.1 - 0.04), R(), R(), 0.08), { Fundo = true, Miolo = cor("#EBCB98"), Lados = o:N(14, 9), Funda = 0.06, Torce = 0.1, Cima = Y })
	end
	-- travessas amarradas
	for _, z in { -3.9, 3.9 } do
		o:Tronco("Wood", { vec(-6.4, 1.06, z), vec(-2, 1.12, z), vec(2, 1.08, z), vec(6.4, 1.06, z) }, function()
			return 0.42
		end, tom(pau, -0.18), { Fundo = true, Miolo = cor("#EBCB98"), Lados = 9, Funda = 0.07, Torce = 0.1 })
		for i = 0, n - 1 do
			local x = (i - (n - 1) / 2) * 2.02
			for k = -1, 1 do
				o:De("Fabric"):Toro(Em(x + k * 0.26, 1.02, z, 0, 0, 90 + k * 24), 0.56, 0.1, o:N(16, 9), 5, varia(cor("#E9D9AE"), R(), R(), 0.1))
			end
		end
	end
	-- estrado no meio
	for i = 0, 5 do
		o:Tabua("WoodPlanks", Em(0, 1.12 + R() * 0.05, -2.95 + i * 1.18, -90, 0, 90), 1.1, 9.4 + R() * 0.8, 0.26, tom(cor("#D3A165"), (i % 2) * 0.08), { Veios = 3, Pregos = 0.5 })
	end
	-- mastro, corda e bandeirola
	local topo = vec(-4.6, 11.4, -4.4)
	o:Tronco("Wood", { vec(-4.6, 0.6, -4.4), vec(-4.7, 4, -4.4), vec(-4.55, 8, -4.4), topo }, function(t)
		return 0.36 - t * 0.12
	end, tom(pau, -0.1), { Lados = 9, Funda = 0.05 })
	o:De("Foil"):Bola(Em(topo.x, topo.y + 0.3, topo.z), 0.36, 0.36, 0.36, OURO, { U = 10, V = 7 })
	for _, p in { vec(5.6, 1.2, -4.4), vec(-5.4, 1.2, 4.6) } do
		o:Corda("Fabric", Malha.Bezier(topo - Y * 0.6, topo - Y * 2.4 + (p - topo) * 0.2, p + Y * 2, p, o:N(12, 6)), 0.07, cor("#E9D9AE"))
	end
	local pan = o:De("Fabric")
	local cols, linhas = o:N(12, 7), 4
	local function P(i, j)
		local t = i / cols
		local h = 1.5 * (1 - t) + 0.02
		return topo + vec(0.3 + t * 5.6, -1.9 + (j / linhas - 0.5) * 2 * h, sin(t * 7) * 0.42 * t)
	end
	for i = 0, cols - 1 do
		for j = 0, linhas - 1 do
			local c = if (i // 3) % 2 == 0 then cor("#F2503F") else cor("#FFFFFF")
			local a, b, d, e = P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1)
			c = tom(c, 0.14 * cos(i / cols * 7))
			pan:Quad(a, b, d, e, c)
			pan:Quad(b, a, e, d, tom(c, -0.12))
		end
	end
	-- carga: caixote de frutas, barril, lampião e rolo de corda
	o:Usar("caixote", Em(4.2, 1.05, -4.1, 0, 16, 0), 0.62)
	o:Usar("barril", Em(4.6, 1.05, -0.9, 0, 40, 0), 0.6)
	for i = 0, 7 do
		local a = i * 2.4
		local p = vec(4.2 + sin(a) * 0.55 * (i % 3), 3.5 + (i % 3 == 0 and 0.35 or 0), -4.1 + cos(a) * 0.55 * (i % 3))
		local c = cor(({ "#F2503F", "#FFC928", "#7BD63A", "#FF8A2B" })[i % 4 + 1])
		o:De("SmoothPlastic"):Bola(Em(p.x, p.y, p.z), 0.44, 0.42, 0.44, function(_, y)
			return tom(c, y * 0.2)
		end, { U = 10, V = 7 })
		o:De("SmoothPlastic"):Lasca(p + Y * 0.36, unit(vec(sin(a), 0.6, cos(a))), Y, 0.5, 0.26, 0.04, 0.05, cor("#3FA83A"), cor("#8BE06A"))
	end
	for k = 0, 3 do
		o:De("Fabric"):Toro(Em(-4.5, 1.3 + k * 0.24, 3.6), 1 - k * 0.05, 0.17, o:N(20, 12), 6, tom(cor("#E9D9AE"), (k % 2) * -0.14))
	end
end

--------------------------------------------------------------------------------------------------- INCOMUM: vitória-régia de raio 8.5. Variante 2 = botão fechado
function T.cena_vitoria(o, v)
	local R = o.R
	local n = o:N(56, 30)
	local fenda = 0.24
	local perfis = { { 0, 0.34 }, { 1.6, 0.24 }, { 3.6, 0.26 }, { 5.6, 0.24 }, { 7.3, 0.36 }, { 8.1, 0.74 }, { 8.5, 1.4 } }
	local m = o:De("SmoothPlastic")
	local base, luz = cor("#3FAE4E"), cor("#8BE573")
	local function P(k, i, baixo)
		local a = fenda + (2 * pi - 2 * fenda) * i / n
		local r = perfis[k][1] * (1 + 0.012 * sin(i * 1.7))
		return polar(r, a, perfis[k][2] - (baixo or 0) + 0.05 * sin(i * 1.3 + k))
	end
	for k = 1, #perfis - 1 do
		for i = 0, n - 1 do
			local t = (k - 1) / (#perfis - 2)
			local c0 = mistura(luz, base, min(1, t * 1.3 + (i % 2) * 0.12))
			local c1 = if k == #perfis - 1 then mistura(base, cor("#E86AA6"), 0.55) else mistura(luz, base, min(1, t * 1.3 + 0.2 + (i % 2) * 0.12))
			if k == 1 then
				m:Tri(P(1, i), P(2, i), P(2, i + 1), c0, c1, c1)
			else
				m:Quad(P(k, i), P(k + 1, i), P(k + 1, i + 1), P(k, i + 1), c0, c1)
			end
			if k >= #perfis - 2 then
				m:Quad(P(k + 1, i, 0.16), P(k, i, 0.16), P(k, i + 1, 0.16), P(k + 1, i + 1, 0.16), cor("#C23F6E"), cor("#F07FB0"))
			end
		end
	end
	-- nervuras em leque que se dividem
	local veias = o:N(15, 9)
	for i = 1, veias do
		local a = fenda + (2 * pi - 2 * fenda) * i / (veias + 1)
		local p0, p1, p2 = polar(0.5, a, 0.36), polar(4.6, a, 0.34), polar(7.4, a, 0.5)
		m:Tubo({ p0, p1, p2 }, function(t)
			return 0.13 - t * 0.07
		end, cor("#B7F5A0"), { Lados = 5, Fecha = false })
		for _, s in { -1, 1 } do
			m:Tubo({ polar(4.2, a, 0.34), polar(7.3, a + s * 0.12, 0.48) }, 0.055, cor("#A4EE8E"), { Lados = 4, Fecha = false })
		end
	end
	-- gotas de orvalho
	for i = 1, o:N(16, 7) do
		local a, r = i * 2.4, 2.4 + (i * 7 % 9) * 0.55
		if abs(((a + pi) % (2 * pi)) - pi) > fenda + 0.1 then
			o:De("Glass0"):Bola(Em(sin(a) * r, 0.34, cos(a) * r), 0.16 + R() * 0.14, 0.14, 0.16 + R() * 0.14, cor("#DDFBFF"), { U = 9, V = 5, De = -10 })
		end
	end
	-- lótus na beirada
	local c = vec(5.1, 0.6, 3.4)
	local aberto = v ~= 2
	local camadas = if aberto then { { 12, 2.9, 10, "#FF6FB5", "#FFC6E4" }, { 11, 2.6, 28, "#FF8CC6", "#FFE0F0" }, { 9, 2, 46, "#FFB3DA", "#FFFFFF" }, { 8, 1.3, 58, "#FFD9EC", "#FFFFFF" } } else { { 8, 2.2, 52, "#FF6FB5", "#FFC6E4" }, { 7, 2.3, 72, "#FF8CC6", "#FFE0F0" }, { 5, 2.2, 82, "#FFB3DA", "#FFFFFF" } }
	for k, d in camadas do
		for i = 0, d[1] - 1 do
			local a = (i + (k % 2) * 0.5) / d[1] * 2 * pi
			local e = rad(d[3])
			local f = unit(polar(cos(e), a, sin(e)))
			local nrm = unit(polar(-sin(e), a, cos(e)))
			m:Pena(c + polar(0.35 + (if aberto then k * 0.14 else 0), a, 0.1 + k * 0.05), f, nrm, d[2], d[2] * 0.42, d[2] * 0.22, cor(d[4]), cor(d[5]), o:N(6, 4), tom(cor(d[4]), -0.1), 0.05)
			-- as costas da pétala também são claras: é o lado que a câmera vê
			m:Pena(c + polar(0.35 + (if aberto then k * 0.14 else 0) + 0.05, a, 0.06 + k * 0.05), f, -nrm, d[2] * 0.99, d[2] * 0.4, d[2] * -0.2, tom(cor(d[4]), 0.1), cor(d[5]), o:N(6, 4), tom(cor(d[4]), 0.1), 0.05)
		end
	end
	if aberto then
		o:De("SmoothPlastic"):Torno(Em(c.x, c.y + 0.4, c.z), { { 0.36, 0 }, { 0.66, 0.6 }, { 0.6, 0.76 }, { 0, 0.76 } }, 14, cor("#FFD84A"))
		for i = 0, 19 do
			local a = i / 20 * 2 * pi
			local p = c + polar(0.68, a, 0.8)
			m:Tubo({ p, p + polar(0.3, a, 0.5) }, 0.04, cor("#FFE88A"), { Lados = 4 })
			m:Bola(Em(p.x + sin(a) * 0.3, p.y + 0.55, p.z + cos(a) * 0.3), 0.09, 0.12, 0.09, cor("#FF9A2B"), { U = 6, V = 4 })
		end
	end
	-- uma joaninha para quem olhar de perto
	if o.Q >= 2 and aberto then
		local q = Em(-3.4, 0.42, 4.4, 0, 200, 0)
		m:Bola(q, 0.42, 0.34, 0.5, cor("#F03A32"), { U = 12, V = 6, De = 0 })
		m:Bola(No(q, 0, 0.05, -0.46), 0.22, 0.2, 0.18, cor("#1C1A22"), { U = 8, V = 5 })
		for i = 0, 5 do
			m:Bola(No(q, (i % 2 * 2 - 1) * 0.2, 0.25, -0.22 + (i // 2) * 0.24), 0.08, 0.06, 0.08, cor("#1C1A22"), { U = 6, V = 4 })
		end
	end
end

--------------------------------------------------------------------------------------------------- RARO: círculo de runas (raio 10) e coluna do gêiser
local RUNAS = {
	{ { { -0.5, -1 }, { -0.5, 1 }, { 0.5, 0.4 }, { -0.5, 0 } } }, { { { -0.6, 1 }, { 0, 0 }, { 0.6, 1 } }, { { 0, 0 }, { 0, -1 } } },
	{ { { 0, -1 }, { 0.6, 0 }, { 0, 1 }, { -0.6, 0 }, { 0, -1 } } }, { { { -0.5, -1 }, { -0.5, 1 } }, { { 0.5, -1 }, { 0.5, 1 } }, { { -0.5, 0.4 }, { 0.5, -0.4 } } },
	{ { { 0, -1 }, { 0, 1 } }, { { -0.6, 0.5 }, { 0, 1 }, { 0.6, 0.5 } } }, { { { 0.5, 1 }, { -0.5, 0.3 }, { 0.5, -0.3 }, { -0.5, -1 } } },
}
function T.cena_circulo(o)
	local m = o:De("Neon")
	local c1, c2 = o:Cor(1, "#3F8CFF"), o:Cor(2, "#9FE4FF")
	local n = o:N(84, 48)
	banda(m, Base, 9.7, 10.06, 0.14, n, c2)
	banda(m, Base, 9.24, 9.4, 0.12, n, c1)
	banda(m, Base, 6.5, 6.76, 0.14, n, c2)
	banda(m, Base, 2.9, 3.14, 0.14, o:N(48, 28), c1)
	banda(m, Base, 2.3, 2.42, 0.12, o:N(48, 28), c2)
	for i = 0, 71 do
		if i % 6 ~= 0 then
			local a = i / 72 * 2 * pi
			m:Tubo({ polar(9.4, a, 0.06), polar(if i % 3 == 0 then 8.95 else 9.2, a, 0.06) }, 0.05, c1, { Lados = 4 })
		end
	end
	for q = 0, 1 do
		for i = 0, 3 do
			local a = (i + q * 0.5) * pi / 2
			m:Tubo({ polar(6.56, a, 0.08), polar(6.56, a + pi / 2, 0.08) }, 0.1, if q == 0 then c2 else c1, { Lados = 4 })
			-- argola em cada ponta, com um losango dentro
			local p = polar(6.6, a, 0)
			banda(m, Em(p.x, 0, p.z), 0.62, 0.78, 0.2, 18, c2)
			octaedro(m, p + Y * 0.24, 0.34, c1, 0.2)
		end
	end
	for i = 0, 11 do
		local a = (i + 0.5) / 12 * 2 * pi
		local q = Em(sin(a) * 8.05, 0.08, cos(a) * 8.05, -90, 0, 0)
		q = { q[1], cross(Y, polar(1, a)), polar(1, a), Y }
		for _, traco in RUNAS[i % #RUNAS + 1] do
			local pts = {}
			for k, t in traco do
				pts[k] = por(q, t[1] * 0.62, t[2] * 0.66, 0)
			end
			m:Tubo(pts, 0.1, c2, { Lados = 4, Cima = Y })
		end
	end
	for i = 0, 15 do -- pontas do sol central
		local a = i / 16 * 2 * pi
		m:Cone(polar(1.4, a, 0.06), polar(1, a), 0.2, if i % 2 == 0 then 0.8 else 0.45, c2, nil, 4)
	end
end
-- a coluna sobe pronta de dentro d'água: topo em y = 0, 22 de altura
function T.cena_jato(o)
	local R = o.R
	local c1, c2 = o:Cor(1, "#3F8CFF"), o:Cor(2, "#9FE4FF")
	for k, d in { { "Neon0.72", 5.5, c1, 36, 5 }, { "Neon0.45", 4, c2, 30, 6 }, { "Neon0.05", 2.3, cor("#FFFFFF"), 20, 5 } } do
		local lados = if o.Q >= 2 then d[4] else d[4] // 2
		local linhas = o:N(18, 9)
		local perfil = {}
		for i = 0, linhas do
			local t = i / linhas
			perfil[i + 1] = { d[2] * (1.12 - 0.16 * sin(t * pi) + 0.1 * t ^ 6), -22 + 21.8 * t }
		end
		o:De(d[1]):Torno(Em(0, 0, 0), perfil, lados, d[3], { Treme = function(i, j)
			return 1 + 0.07 * sin(j / lados * 2 * pi * d[5] + i * 0.55 * (if k == 2 then -1 else 1))
		end })
	end
	-- fios de água em espiral por fora
	for i = 0, 5 do
		local pts = {}
		for k = 0, o:N(22, 11) do
			local t = k / o:N(22, 11)
			pts[k + 1] = polar(5.6 + 0.3 * sin(t * 9 + i), i / 6 * 2 * pi + t * 3.4, -21 + t * 20.6)
		end
		o:De("Neon"):Tubo(pts, function(t)
			return 0.12 + 0.12 * t
		end, if i % 2 == 0 then cor("#FFFFFF") else c2, { Lados = 5, Fecha = false })
	end
	-- boca de espuma que se derrama
	local m = o:De("SmoothPlastic")
	local gelo = cor("#CDEEFF")
	o:De("Neon0.2"):Torno(Em(0, 0.06, 0), { { 5.2, 0 }, { 3, 0.24 }, { 0, 0.32 } }, o:N(32, 18), cor("#D9F5FF"))
	m:Torno(Base, { { 4.6, -1.5 }, { 6, -0.9 }, { 6.3, -0.3 }, { 5.4, 0.05 }, { 3, 0.24 }, { 0, 0.3 } }, o:N(32, 18), function(t, a)
		return mistura(gelo, vec(1, 1, 1), min(1, t * 1.5 + 0.1 * sin(a * 40)))
	end, { Treme = function(i, j)
		return if i >= 2 and i <= 3 then 1 + 0.06 * sin(j * 1.9) else 1
	end })
	for i = 1, o:N(34, 16) do
		local a = i * 2.4
		local r = 5 + (i % 4) * 0.55
		local s = 0.5 + R() * 0.65
		m:Bola(Em(sin(a) * r, -0.5 + (i * 5 % 7) * 0.12 - (r - 5) * 0.4, cos(a) * r), s, s * 0.86, s, function(_, y)
			return mistura(gelo, vec(1, 1, 1), max(0, min(1, y * 0.6 + 0.55)))
		end, { U = 9, V = 6 })
	end
	for i = 1, o:N(18, 8) do -- gotas atiradas
		local a = i * 1.7
		local p = polar(6.6 + R() * 1.4, a, 0.2 + R() * 1.5)
		m:Colar(o.Gota or (function()
			local g = Malha.Nova()
			g:Torno(Base, { { 0, -0.5 }, { 0.3, -0.36 }, { 0.36, -0.1 }, { 0.14, 0.26 }, { 0, 0.5 } }, 8, vec(1, 1, 1))
			o.Gota = g
			return g
		end)(), Malha.Apoiar(p, unit(polar(1, a, -0.8)) * -1), 0.5 + R() * 0.5)
	end
end

--------------------------------------------------------------------------------------------------- ÉPICO: redemoinho (raio 17) e cristais
function T.cena_olho(o)
	local R = o.R
	local c1, c2 = o:Cor(1, "#A855FF"), o:Cor(2, "#E3B0FF")
	local n = o:N(72, 40)
	local perfil = { { 17.8, -0.1 }, { 17.2, 0.55 }, { 16.2, 1.25 }, { 15, 1.3 }, { 13.6, 1.05 }, { 12, 0.86 }, { 10.4, 0.7 }, { 8.8, 0.56 }, { 7.2, 0.44 }, { 5.8, 0.34 }, { 4.4, 0.26 }, { 3, 0.2 }, { 0, 0.16 } }
	local fundo, meio, alto = cor("#0A0218"), cor("#3B1580"), cor("#8A4BE0")
	local m = o:De("Glass0")
	m:Torno(Base, perfil, n, function(_, a, i)
		local r = perfil[i][1]
		if r <= 3 then
			return fundo
		end
		local e = sin((a * 2 * pi + (17 - r) * 0.42) * 5)
		local t = (r - 3) / 14
		return if i == 3 or i == 4 then mistura(alto, cor("#FFFFFF"), 0.35 + 0.3 * e) else mistura(mistura(fundo, meio, min(1, t * 1.7)), mistura(meio, alto, t), 0.5 + 0.5 * e)
	end, { Treme = function(i, j)
		return if i >= 2 and i <= 4 then 1 + 0.022 * sin(j * 1.3 + i) else 1
	end })
	local function altura(r)
		for i = 1, #perfil - 1 do
			if r <= perfil[i][1] and r >= perfil[i + 1][1] then
				local k = (r - perfil[i + 1][1]) / (perfil[i][1] - perfil[i + 1][1])
				return perfil[i + 1][2] + (perfil[i][2] - perfil[i + 1][2]) * k
			end
		end
		return 0
	end
	-- braços de luz sugados para o meio
	for b = 0, 9 do
		local pts = {}
		local grosso = b % 2 == 0
		local passos = o:N(26, 14)
		for k = 0, passos do
			local t = k / passos
			local r = (if grosso then 16 else 14.6) * (1 - t) ^ 1.25 + 1.6
			pts[k + 1] = polar(r, -(b / 10 * 2 * pi + (17 - r) * 0.42), altura(r) + 0.12)
		end
		o:De("Neon"):Tubo(pts, function(t)
			return (if grosso then 0.42 else 0.16) * (1 - t) ^ 0.6 * min(1, t * 5) + 0.03
		end, if grosso then (if b % 4 == 0 then c2 else c1) else cor("#FFFFFF"), { Lados = 5, Achata = 2.2, Cima = Y })
	end
	-- espuma na crista
	for i = 1, o:N(70, 30) do
		local a = i / o:N(70, 30) * 2 * pi + R() * 0.06
		local r = 15.6 + R() * 1.6
		local s = 0.22 + R() * 0.4
		o:De("SmoothPlastic"):Bola(Em(sin(a) * r, altura(r) + 0.1, cos(a) * r), s, s * 0.7, s, function(_, y)
			return mistura(cor("#D9BEFF"), vec(1, 1, 1), max(0, y * 0.5 + 0.5))
		end, { U = 7, V = 5 })
	end
end
-- V 1: maço com um cristal grande (centro na origem, 4.8 de altura). V 2: lasca de duas pontas
function T.cena_cristal(o, v)
	local R = o.R
	local c1, c2 = o:Cor(1, "#A855FF"), o:Cor(2, "#E3B0FF")
	local casca, brasa = o:De("Glass0.12"), o:De("Neon")
	local function um(p, d, r, h, lados)
		casca:Cristal(p, d, r, h, mistura(c1, c2, 0.15 + R() * 0.4), lados or 6, R)
		brasa:Cristal(p + d * (h * 0.06), d, r * 0.42, h * 0.8, if R() > 0.5 then c2 else vec(1, 1, 1), 5, R)
	end
	if v == 2 then
		um(vec(0, 0, 0), Y, 0.62, 2.3)
		um(vec(0, 0, 0), -Y, 0.62, 1.7)
		return
	end
	um(vec(0, -2.4, 0), unit(vec(0.02, 1, 0)), 0.72, 4.9, 7)
	for i = 0, o:N(8, 5) do
		local a = i / o:N(9, 6) * 2 * pi + R() * 0.4
		local s = 0.5 + R() * 0.55
		um(polar(0.5, a, -2.5), unit(polar(0.38 + R() * 0.32, a, 1)), 0.34 * s + 0.06, 2.9 * s, 5 + i % 2)
	end
end

--------------------------------------------------------------------------------------------------- LENDÁRIO: baú (15.5 x 6.4 x 10, aberto em cima) e tampa (dobradiça na origem, abre para +Z)
local BW, BH, BD = 15.5, 6.4, 10
local function rebites(o, pts, n, r)
	for _, p in pts do
		o:De("Foil"):Bola(Malha.Apoiar(p, n), r, r * 0.6, r, tom(OURO, 0.35), { U = 8, V = 4, De = 0 })
	end
end
function T.cena_bau(o)
	local R = o.R
	local pau = cor("#9A5426")
	local ouro = o:De("SmoothPlastic")
	for _, s in { -1, 1 } do
		for i = 0, 3 do
			local y = 0.82 + i * 1.54
			o:Tabua("WoodPlanks", Em(0, y, s * (BD / 2 - 0.36), 0, if s < 0 then 180 else 0, 90), 1.48, BW - 0.5, 0.7, tom(pau, (i % 2) * 0.12), { Veios = 4, Treme = 0.06, Chanfro = 0.16 })
			o:Tabua("WoodPlanks", Em(s * (BW / 2 - 0.36), y, 0, 0, 90 * s, 90), 1.48, BD - 0.6, 0.7, tom(pau, (i % 2) * 0.12 - 0.05), { Veios = 3, Treme = 0.06, Chanfro = 0.16 })
		end
	end
	o:De("WoodPlanks"):Caixa(Em(0, 2.6, 0), BW - 1.2, 4.9, BD - 1.2, tom(pau, -0.5), 0)
	-- quinas de metal com pé de bola
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			local c = vec(x * (BW / 2 - 0.55), 0, z * (BD / 2 - 0.55))
			ouro:Caixa(Em(c.x, BH / 2, c.z), 1.9, BH + 0.1, 1.9, tom(OURO, -0.06), 0.3)
			for _, y in { 0.7, BH - 0.7 } do
				ouro:Caixa(Em(c.x, y, c.z), 2.3, 1.3, 2.3, OURO, 0.34)
				joia(o:De("Glass0"), Em(c.x, y, c.z + z * 1.16, 90 * z, 0, 0), 0.34, cor(if y < 2 then "#4DE8FF" else "#FF4B6E"))
			end
			ouro:Bola(Em(c.x, -0.3, c.z), 1, 0.8, 1, tom(OURO, -0.15), { U = 14, V = 8 })
			rebites(o, { vec(c.x, 2.2, c.z + z * 0.95), vec(c.x, 3.2, c.z + z * 0.95), vec(c.x, 4.2, c.z + z * 0.95) }, Z * z, 0.22)
		end
	end
	-- cintas com rebites e medalhões na frente
	for _, x in { -3.9, 3.9 } do
		for _, s in { -1, 1 } do
			ouro:Caixa(Em(x, BH / 2, s * (BD / 2 + 0.04)), 1.2, BH, 0.36, OURO, 0.1)
			rebites(o, { vec(x, 0.8, s * (BD / 2 + 0.22)), vec(x, 2, s * (BD / 2 + 0.22)), vec(x, 4.4, s * (BD / 2 + 0.22)), vec(x, 5.6, s * (BD / 2 + 0.22)) }, Z * s, 0.24)
		end
		ouro:Torno(Em(x, 3.2, BD / 2 + 0.2, 90, 0, 0), { { 1.15, 0 }, { 1.2, 0.16 }, { 1, 0.3 }, { 0.86, 0.18 }, { 0, 0.18 } }, o:N(24, 14), OURO2)
		ouro:Recorte(Em(x, 3.2, BD / 2 + 0.44), Malha.Estrela(5, 0.76, 0.34), 0.2, tom(OURO, 0.3), { Chanfro = 0.07 })
	end
	-- beirada grossa e cordão de bolinhas
	for _, s in { -1, 1 } do
		ouro:Caixa(Em(0, BH, s * (BD / 2 - 0.3)), BW + 0.5, 0.9, 1.2, OURO, 0.26)
		ouro:Caixa(Em(s * (BW / 2 - 0.3), BH, 0), 1.2, 0.9, BD, OURO, 0.26)
		for i = 0, o:N(24, 12) do
			local t = i / o:N(24, 12) - 0.5
			ouro:Bola(Em(t * BW, BH, s * (BD / 2 + 0.34)), 0.2, 0.2, 0.2, OURO2, { U = 7, V = 5 })
		end
		-- argola de carregar
		ouro:Torno(Em(s * (BW / 2 + 0.1), 3.9, 0, 0, 0, -90 * s), { { 1, 0 }, { 0.9, 0.3 }, { 0, 0.4 } }, 14, tom(OURO, -0.1))
		ouro:Toro(Em(s * (BW / 2 + 0.55), 2.9, 0, 0, 0, 90), 1.2, 0.24, o:N(24, 14), 8, OURO2)
	end
	-- fechadura em escudo
	ouro:Recorte(Em(0, BH - 1.5, BD / 2 + 0.2), { { -1.5, 1.5 }, { -1.6, -0.6 }, { 0, -2.2 }, { 1.6, -0.6 }, { 1.5, 1.5 } }, 0.7, tom(OURO, 0.14), { Chanfro = 0.18 })
	o:De("SmoothPlastic"):Recorte(Em(0, BH - 1.7, BD / 2 + 0.56), { { -0.26, -1 }, { 0.26, -1 }, { 0.17, 0 }, { 0.44, 0.34 }, { 0.3, 0.8 }, { -0.3, 0.8 }, { -0.44, 0.34 }, { -0.17, 0 } }, 0.1, cor("#22120A"))
	-- TESOURO: monte de moedas, joias, coroa, taça e colar de pérolas
	local topo = BH - 0.5
	local hx, hy, hz = BW * 0.45, 2.1, BD * 0.42
	ouro:Bola(Em(0, topo, 0), hx, hy, hz, tom(OURO, -0.1), { U = o:N(24, 14), V = 7, De = 0 })
	local n = o:N(150, 60)
	for i = 1, n do
		local d = Obra.Espiral(i, n * 2, 1)
		local p = vec(d.x * hx, topo + d.y * hy + 0.04, d.z * hz)
		local q = Malha.Apoiar(p, unit(vec(d.x / hx * 3 + (R() - 0.5) * 0.9, d.y / hy * 2 + 0.3, d.z / hz * 3 + (R() - 0.5) * 0.9)))
		moeda(ouro, q, 0.86, varia(mistura(OURO, OURO2, R() * 0.6), R(), R(), 0.1), o:N(12, 8))
	end
	for i, c in { "#FF3E5C", "#3FE07A", "#4DA8FF", "#E05CFF", "#FF9A3D", "#4DE8FF", "#FF3E5C", "#B6FF5C" } do
		local a = i * 2.4
		local r = 0.35 + (i % 3) * 0.26
		local y = topo + hy * math.sqrt(max(0, 1 - r * r)) + 0.35
		joia(o:De("Glass0"), Malha.Girado(vec(sin(a) * r * hx, y, cos(a) * r * hz), R() * 50 - 25, R() * 90, R() * 50 - 25), 0.62, cor(c))
	end
	local coroa = Em(-4.4, topo + 1.7, 1.7, 14, 20, 16)
	banda(ouro, coroa, 1.12, 1.3, 0.8, o:N(24, 14), OURO2)
	for i = 0, 6 do
		local a = i / 7 * 2 * pi
		local p = por(coroa, sin(a) * 1.22, 0.75, cos(a) * 1.22)
		ouro:Cone(p, coroa[3], 0.34, 1, OURO2, nil, 5)
		o:De("Glass0"):Bola({ p + coroa[3] * 1.02, X, Y, Z }, 0.18, 0.18, 0.18, cor(if i % 2 == 0 then "#FF3E5C" else "#4DA8FF"), { U = 8, V = 5 })
	end
	ouro:Torno(Em(4.6, topo + 1, 1.6, 10, 0, -20), { { 0.8, 0 }, { 0.7, 0.16 }, { 0.2, 0.36 }, { 0.17, 1.1 }, { 0.36, 1.26 }, { 0.84, 1.7 }, { 1, 2.5 }, { 0.9, 2.5 }, { 0.7, 1.8 }, { 0, 1.6 } }, o:N(20, 12), function(t, a)
		return tom(OURO2, 0.12 * sin(a * 25) - 0.05)
	end)
	local colar = Malha.Suave({ vec(-1.4, topo + 1.9, 2.6), vec(0.2, topo + 1.5, 3.6), vec(1.6, BH + 0.6, 4.6), vec(1.9, BH - 0.6, BD / 2 + 0.75), vec(1.4, BH - 1.9, BD / 2 + 0.7) }, o:N(6, 3))
	for i, p in colar do
		o:De("SmoothPlastic"):Bola(Em(p.x, p.y, p.z), 0.23, 0.23, 0.23, cor("#FFF6EC"), { U = 9, V = 6 })
	end
end
function T.cena_tampa(o)
	local pau = cor("#9A5426")
	local ouro = o:De("SmoothPlastic")
	local n = o:N(10, 6)
	local ALTO = 3.7
	local function P(a, k, x)
		return vec(x, 0.5 + sin(a) * ALTO * k, BD / 2 - cos(a) * (BD / 2 - 0.1) * k)
	end
	local x0, x1 = -BW / 2 + 0.3, BW / 2 - 0.3
	for i = 0, n - 1 do
		local a0, a1 = i / n * pi, (i + 1) / n * pi
		o:De("WoodPlanks"):Talha({ P(a1, 0.86, x0), P(a1, 0.86, x1), P(a1, 1, x0), P(a1, 1, x1), P(a0, 0.86, x0), P(a0, 0.86, x1), P(a0, 1, x0), P(a0, 1, x1) }, 0.13, varia(tom(pau, (i % 2) * 0.12), o.R(), o.R(), 0.06))
	end
	for _, s in { -1, 1 } do
		local pts = {}
		for i = 0, n * 2 do
			local a = i / (n * 2) * pi
			pts[i + 1] = { cos(a) * (BD / 2 - 0.3), sin(a) * (ALTO - 0.15) }
		end
		o:De("WoodPlanks"):Recorte(Em(s * (BW / 2 - 0.5), 0.5, BD / 2, 0, 90, 0), pts, 0.5, tom(pau, -0.04))
		-- leque de metal na lateral
		for i = 1, 4 do
			local a = i / 5 * pi
			ouro:Tubo({ vec(s * (BW / 2 - 0.18), 0.6, BD / 2), P(a, 0.9, s * (BW / 2 - 0.18)) }, 0.14, OURO, { Lados = 5 })
		end
		ouro:Bola(Em(s * (BW / 2 - 0.16), 0.7, BD / 2), 0.3, 0.7, 0.7, OURO2, { U = 12, V = 7 })
	end
	-- cintas curvas
	for _, x in { -BW / 2 + 0.7, -3.9, 3.9, BW / 2 - 0.7 } do
		local larga = abs(x) > 5
		local pts, fora = {}, {}
		for i = 0, n * 2 do
			local a = i / (n * 2) * pi
			pts[i + 1] = P(a, 1, x)
			fora[i + 1] = unit(vec(0, sin(a) / ALTO, -cos(a) / (BD / 2)))
		end
		cinta(ouro, pts, X, function(i)
			return fora[i]
		end, if larga then 1.7 else 1.2, 0.22, OURO)
		for i = 2, #pts - 1, 2 do
			ouro:Bola(Malha.Apoiar(pts[i] + fora[i] * 0.2, fora[i]), 0.24, 0.16, 0.24, tom(OURO, 0.35), { U = 8, V = 4, De = 0 })
		end
	end
	-- beirada, forro aceso e fecho
	for _, s in { 0, 1 } do
		ouro:Caixa(Em(0, 0.5, 0.35 + s * (BD - 0.7)), BW + 0.5, 0.9, 1.1, OURO, 0.24)
	end
	for _, s in { -1, 1 } do
		ouro:Caixa(Em(s * (BW / 2 - 0.25), 0.5, BD / 2), 1.1, 0.9, BD, OURO, 0.24)
	end
	o:De("Neon"):Caixa(Em(0, 0.2, BD / 2), BW - 1.8, 0.2, BD - 1.8, cor("#FFF0B0"), 0)
	ouro:Recorte(Em(0, 0.2, BD + 0.2), { { -1.3, 1.7 }, { -1.4, -0.4 }, { -0.7, -1.4 }, { 0.7, -1.4 }, { 1.4, -0.4 }, { 1.3, 1.7 }, { 0, 2.3 } }, 0.7, OURO2, { Chanfro = 0.18 })
	joia(o:De("Glass0"), Em(0, 0.9, BD + 0.5, 90, 0, 0), 0.62, cor("#FF3E5C"))
	ouro:Toro(Em(0, -0.5, BD + 0.62, 90, 0, 0), 0.5, 0.14, 16, 6, tom(OURO, 0.3))
end

--------------------------------------------------------------------------------------------------- MÍTICO: meteoro, cratera, ovo de rocha e pétala
local AMARELO, LARANJA, VERMELHO = cor("#FFE27A"), cor("#FF8A2B"), cor("#E8321C")
function T.cena_meteoro(o)
	local R = o.R
	local rocha = cor("#4A2C30")
	o:De("Basalt"):Pedra(Base, 6, 5.7, 6, function(nx, ny, nz)
		return varia(tom(rocha, ny * 0.14 - max(0, -nz) * 0.1), R(), R(), 0.1)
	end, 0.09, R, true)
	for i = 1, o:N(26, 13) do
		local d = Obra.Espiral(i, o:N(26, 13), 2)
		local s = 1 + R() * 1.1
		o:De("Basalt"):Pedra(Malha.Apoiar(d * 5.4, d), s * 1.3, s * 0.8, s * 1.1, function(_, y)
			return varia(tom(rocha, y * 0.16 - 0.06), R(), R(), 0.1)
		end, 0.2, R, o.Q >= 2)
	end
	-- veios acesos
	for i = 1, o:N(16, 9) do
		local d = Obra.Espiral(i, o:N(16, 9), 0.7)
		local pts = {}
		local rumo = unit(cross(d, vec(R() - 0.5, R() - 0.5, R() - 0.5)))
		for k = 0, 5 do
			d = unit(d + rumo * 0.13 + vec(R() - 0.5, R() - 0.5, R() - 0.5) * 0.12)
			pts[k + 1] = d * (6.15 + sin(k) * 0.1)
		end
		o:De("Neon"):Tubo(pts, function(t)
			return 0.34 * sin(t * pi) + 0.08
		end, if i % 2 == 0 then AMARELO else LARANJA, { Lados = 5 })
	end
	-- capa de calor na proa e cauda de labaredas (a rocha voa para -Z)
	o:De("Neon0.7"):Bola(Em(0, 0, 0.3), 8.4, 8.4, 8.8, LARANJA, { U = o:N(22, 14), V = o:N(14, 9) })
	for i = 1, o:N(34, 18) do
		local a = i * 2.4
		local anel = i % 3
		local r = ({ 2.4, 4.6, 6.2 })[anel + 1]
		local comp = ({ 74, 52, 32 })[anel + 1] * (0.8 + R() * 0.4)
		local p = vec(sin(a) * r, cos(a) * r, 1 + R() * 2)
		local pts = {}
		local passos = o:N(10, 6)
		for k = 0, passos do
			local t = k / passos
			pts[k + 1] = p * (1 - t * 0.55) + vec(sin(t * 9 + i) * 0.9 * t, cos(t * 8 + i * 2) * 0.9 * t, comp * t)
		end
		local d = ({ { "Neon0.55", VERMELHO }, { "Neon0.35", LARANJA }, { "Neon0.12", AMARELO } })[anel + 1]
		local w = ({ 3.1, 2.4, 1.5 })[anel + 1]
		o:De(d[1]):Tubo(pts, function(t)
			return w * (1 - t) ^ 0.75 * (1 + 0.16 * sin(t * 20 + i)) + 0.02
		end, d[2], { Lados = 7, Fecha = false })
	end
end
function T.cena_cratera(o)
	local R = o.R
	local rocha = cor("#4A2C30")
	local n = o:N(40, 24)
	local irreg = {}
	for j = 0, n do
		irreg[j] = 1 + 0.05 * sin(j * 1.7) + 0.04 * sin(j * 3.1)
	end
	o:De("Basalt"):Torno(Base, { { 16.4, -0.4 }, { 15.2, 0.4 }, { 13.8, 1.15 }, { 12.5, 1.5 }, { 11.5, 1 }, { 11, 0.3 } }, n, function(t, a, i, j)
		return varia(tom(rocha, 0.12 - abs(t - 0.6) * 0.3), (i * 7 + j * 3) % 5 / 5, j % 3 / 3, 0.12)
	end, { Treme = function(i, j)
		return irreg[j] * (1 + (if i % 2 == 0 then 0.02 else -0.02) * sin(j * 2.3 + i))
	end })
	-- magma em três tons, com ondas
	local mg = o:De("Neon")
	for k, d in { { 11.6, 8, 0.4, VERMELHO }, { 8, 4.4, 0.46, LARANJA }, { 4.4, 0, 0.54, AMARELO } } do
		mg:Torno(Base, { { d[1], d[3] - 0.06 }, { d[2], d[3] } }, n, d[4], { Treme = function(i, j)
			return 1 + 0.07 * sin(j * (2 + k) / n * 2 * pi * 1.5 + k) * (if (i == 1 and k == 1) or d[2] == 0 and i == 2 then 0 else 1)
		end })
	end
	for i = 1, o:N(15, 8) do -- crosta boiando
		local a, r = i * 2.4, 4.4 + (i * 5 % 7) * 0.95
		local lados = 5 + i % 3
		local pts = {}
		local s = 0.9 + R() * 0.9
		for k = 0, lados - 1 do
			local b = k / lados * 2 * pi
			pts[k + 1] = { cos(b) * s * (0.75 + R() * 0.45), sin(b) * s * (0.75 + R() * 0.45) }
		end
		o:De("Basalt"):Recorte(Em(sin(a) * r, 0.56, cos(a) * r, -90, 0, 0), pts, 0.36, varia(tom(rocha, -0.1), R(), R(), 0.1), { Chanfro = 0.1, Lado = cor("#A8401C") })
	end
	for i = 1, o:N(12, 6) do -- bolhas
		local a, r = i * 1.9 + 0.5, 2 + (i * 3 % 7) * 1.1
		local s = 0.3 + R() * 0.5
		mg:Bola(Em(sin(a) * r, 0.46, cos(a) * r), s, s * 0.8, s, if i % 2 == 0 then AMARELO else LARANJA, { U = 9, V = 4, De = 0 })
	end
	for i = 1, o:N(44, 22) do -- pedregulhos na borda
		local a = i / o:N(44, 22) * 2 * pi + R() * 0.1
		local r = 12 + R() * 3.4
		local s = 0.6 + R() * 1.1
		-- na frente da câmera as pedras são baixinhas
		if cos(a) > 0.55 then
			s *= 0.6
		end
		o:Rocha("Basalt", polar(r, a, 1.3 - (r - 12) * 0.3 + s * 0.2), s * 1.2, s, s, rocha, nil, 0.22)
	end
end
-- ovo de 12.8 de altura com a base em y = 0: placas de rocha com luz nas frestas
function T.cena_ovo(o)
	local R = o.R
	local rocha = cor("#4A2C30")
	local ry, rx = 6.4, 5.1
	local function pele(d, k)
		local afina = 1 - 0.16 * d.y
		return vec(d.x * rx * afina * k, 6.4 + d.y * ry * k, d.z * rx * afina * k)
	end
	local m = o:De("Neon")
	local u, v = o:N(26, 16), o:N(16, 10)
	for i = 0, v - 1 do
		for j = 0, u - 1 do
			local function P(a, b)
				local la, lo = -pi / 2 + a / v * pi, b / u * 2 * pi
				return pele(vec(sin(lo) * cos(la), sin(la), cos(lo) * cos(la)), 0.94)
			end
			local c = if (i + j * 2) % 5 < 2 then AMARELO else LARANJA
			if i == 0 then
				m:Tri(P(0, 0), P(1, j + 1), P(1, j), c)
			elseif i == v - 1 then
				m:Tri(P(i, j), P(i, j + 1), P(v, 0), c)
			else
				m:Quad(P(i, j), P(i, j + 1), P(i + 1, j + 1), P(i + 1, j), c)
			end
		end
	end
	local n = o:N(104, 52)
	local tam = 7.4 / math.sqrt(n) * 1.9
	for i = 1, n do
		local d = Obra.Espiral(i, n, 0)
		local p = pele(d, 0.985)
		local nrm = unit(vec(d.x / rx, d.y / ry + 0.05, d.z / rx))
		local s = tam * (0.86 + R() * 0.2) * (1 - 0.14 * abs(d.y))
		o:De("Basalt"):Pedra(Malha.Apoiar(p, nrm, polar(1, R() * 6)), s, 0.5, s * 0.92, function(_, y)
			return varia(tom(rocha, 0.02 + y * 0.12 + d.y * 0.08), R(), R(), 0.12)
		end, 0.13, R, false)
	end
	for i = 1, o:N(16, 9) do
		local a = i / o:N(16, 9) * 2 * pi
		local s = 0.8 + R() * 0.8
		o:Rocha("Basalt", polar(4.4 + R() * 1.6, a, 0.2), s * 1.2, s, s, tom(rocha, -0.1), nil, 0.2)
	end
end
-- lâmina de 4.4 x 10 x 1.5, pé em y = 0, veios na frente (+Z)
function T.cena_petala(o, v)
	local R = o.R
	local rocha = o:Cor(1, "#4A2C30")
	local s = if v % 2 == 0 then -1 else 1
	local function fig(k, dy)
		local base = { { -1.9, 0 }, { 1.9, 0 }, { 2.25, 2.6 }, { 1.9, 5.4 }, { 1.2, 7.6 }, { 0.15 * s, 10 }, { -1.1, 7.8 }, { -2, 5.2 }, { -2.2, 2.4 } }
		for i, p in base do
			p[1] = p[1] * k * (if s < 0 and i ~= 6 then 1 + 0.05 * sin(i * 2) else 1)
			p[2] = p[2] * k + dy
		end
		return base
	end
	o:De("Basalt"):Recorte(Em(0, 0, 0), fig(1, 0), 1.1, varia(rocha, R(), R(), 0.08), { Chanfro = 0.34 })
	o:De("Basalt"):Recorte(Em(0.1 * s, 0, 0.42), fig(0.72, 0.4), 0.7, tom(rocha, 0.12), { Chanfro = 0.24 })
	o:De("Basalt"):Recorte(Em(-0.1 * s, 0, -0.42), fig(0.74, 0.3), 0.7, tom(rocha, -0.08), { Chanfro = 0.24 })
	local z = 0.82
	local tronco = {}
	for k = 0, 7 do
		local t = k / 7
		tronco[k + 1] = vec(s * (0.28 * sin(t * 7) + 0.1), 0.6 + t * 6.6, z - t * 0.05)
	end
	local neon = o:De("Neon")
	neon:Tubo(tronco, function(t)
		return 0.26 * (1 - t) + 0.05
	end, o:Cor(2, "#FF8A2B"), { Lados = 5, Achata = 1.5, Cima = Z })
	for k = 2, 6 do
		local lado = if k % 2 == 0 then 1 else -1
		local p = tronco[k]
		neon:Tubo({ p, p + vec(lado * 0.5, 0.6, 0), p + vec(lado * 0.75, 1.3, -0.08), p + vec(lado * 1.1, 1.8, -0.3) }, function(t)
			return 0.15 * (1 - t) + 0.03
		end, if k % 2 == 0 then AMARELO else o:Cor(2, "#FF8A2B"), { Lados = 4, Cima = Z })
	end
	for i = 1, 6 do
		local a = i / 6 * 2 * pi
		o:Rocha("Basalt", vec(sin(a) * 1.8, 0.2, cos(a) * 0.9), 0.7 + R() * 0.4, 0.6, 0.6, tom(rocha, -0.08), nil, 0.2)
	end
end

--------------------------------------------------------------------------------------------------- DIVINO: portão, folha do portão, asas e auréola
local MARMORE, MARMORE2 = cor("#FFFDF5"), cor("#DED4C0")
local function voluta(m, p, x, y, r, voltas, c, raio, passos)
	local pts = {}
	for k = 0, passos do
		local t = k / passos
		local a = t * voltas * 2 * pi
		pts[k + 1] = p + x * (cos(a) * r * (1 - t * 0.86)) + y * (sin(a) * r * (1 - t * 0.86))
	end
	m:Tubo(pts, function(t)
		return raio * (1 - t * 0.5)
	end, c, { Lados = 6, Cima = cross(x, y) })
	m:Bola({ pts[#pts], X, Y, Z }, raio * 1.4, raio * 1.4, raio * 1.4, tom(c, 0.2), { U = 8, V = 6 })
end
function T.cena_arco(o)
	local R = o.R
	local c1, c2 = o:Cor(1, "#4DE8FF"), o:Cor(2, "#D2F7FF")
	local ouro, marm = o:De("SmoothPlastic"), o:De("Marble")
	local lados = o:N(40, 24)
	for _, l in { -1, 1 } do
		local x = l * 11.4
		-- pedestal
		marm:Caixa(Em(x, 0.7, 0), 6.8, 1.6, 6.8, MARMORE2, 0.22)
		ouro:Caixa(Em(x, 1.7, 0), 6.2, 0.6, 6.2, OURO, 0.18)
		marm:Caixa(Em(x, 2.5, 0), 5.6, 1.2, 5.6, MARMORE, 0.2)
		ouro:Toro(Em(x, 3.3, 0), 2.3, 0.4, o:N(30, 18), 8, OURO2)
		-- fuste canelado, com a barriga leve das colunas gregas
		marm:Torno(Em(x, 3.4, 0), { { 2.2, 0 }, { 2.05, 0.8 }, { 2.14, 5 }, { 2.1, 11 }, { 1.9, 17 }, { 1.76, 20 } }, lados, function(t, _, _, j)
			return if j % 2 == 0 then MARMORE else tom(MARMORE2, 0.05 - t * 0.05)
		end, { Treme = function(_, j)
			return if j % 2 == 0 then 1 else 0.9
		end })
		-- hera de ouro subindo em espiral
		local hera = {}
		for k = 0, o:N(40, 18) do
			local t = k / o:N(40, 18)
			hera[k + 1] = vec(x, 3.8 + t * 18.6, 0) + polar(2.24 - t * 0.36, t * 4 * pi * l + l)
		end
		ouro:Tubo(hera, 0.13, OURO, { Lados = 5 })
		for k = 2, #hera - 1, 2 do
			local fora = unit(vec(hera[k].x - x, 0, hera[k].z))
			ouro:Lasca(hera[k], unit(cross(Y, fora) * (if k % 4 == 0 then 1 else -1) + Y * 0.5 + fora * 0.4), fora, 0.95, 0.5, 0.08, 0.14, OURO, OURO2, true)
		end
		-- capitel de folhas
		ouro:Toro(Em(x, 23.4, 0), 1.9, 0.32, o:N(28, 18), 7, OURO2)
		for c = 0, 1 do
			for i = 0, 9 do
				local a = (i + c * 0.5) / 10 * 2 * pi
				local d = polar(1, a)
				ouro:Pena(vec(x, 23.5 + c * 0.5, 0) + d * 1.7, unit(Y + d * 0.35), d, 2.5 - c * 0.3, 1.2, -0.9, tom(OURO, -0.14), OURO2, 5, OURO2, 0.08)
			end
		end
		for _, z in { -1, 1 } do
			for _, s in { -1, 1 } do
				voluta(ouro, vec(x + s * 2.1, 25.6, z * 2.1), X * s, Y, 0.72, 1.5, OURO2, 0.2, o:N(16, 9))
			end
		end
		marm:Caixa(Em(x, 26.7, 0), 6.4, 0.8, 6.4, MARMORE, 0.16)
		ouro:Caixa(Em(x, 27.3, 0), 6, 0.5, 6, OURO, 0.14)
		-- joia em cima da coluna, num cálice
		ouro:Torno(Em(x, 27.5, 0), { { 1.5, 0 }, { 0.6, 0.5 }, { 0.5, 1 }, { 1.3, 1.8 }, { 1.5, 2.6 }, { 1.2, 2.2 }, { 0, 1.8 } }, o:N(16, 10), OURO2)
		o:De("Glass0.12"):Cristal(vec(x, 29, 0), Y, 1.05, 5.2, mistura(c1, c2, 0.5), 7, R)
		o:De("Neon"):Cristal(vec(x, 29.3, 0), Y, 0.44, 4.2, vec(1, 1, 1), 5, R)
		for i = 0, 5 do
			local a = i / 6 * 2 * pi
			o:De("Glass0.12"):Cristal(vec(x, 29.2, 0) + polar(0.7, a), unit(polar(0.5, a, 1)), 0.34, 1.9, c1, 5, R)
		end
		-- voluta grande do lado de fora, segurando o arco
		voluta(ouro, vec(x + l * 4.4, 30, 0), X * -l, Y, 2.4, 1.7, OURO, 0.36, o:N(30, 16))
		voluta(ouro, vec(x + l * 4.2, 24.4, 0), X * -l, -Y, 1.4, 1.5, OURO, 0.26, o:N(22, 12))
	end
	-- arco de aduelas
	local n = o:N(17, 13)
	local cy = 26.8
	local function A(a, r, z)
		return vec(cos(a) * r, cy + sin(a) * r * 0.76, z)
	end
	for i = 0, n - 1 do
		local a0, a1 = i / n * pi + 0.008, (i + 1) / n * pi - 0.008
		local fora = if i % 2 == 0 then 13.3 else 12.9
		local z = if i % 2 == 0 then 1.75 else 1.5
		local mat, c = if i % 2 == 0 then ouro else marm, if i % 2 == 0 then OURO else MARMORE
		mat:Talha({ A(a1, 10, -z), A(a0, 10, -z), A(a1, fora, -z), A(a0, fora, -z), A(a1, 10, z), A(a0, 10, z), A(a1, fora, z), A(a0, fora, z) }, 0.18, c)
	end
	for _, d in { { 9.9, 0.26, 1.5 }, { 13.4, 0.34, 1.3 } } do
		for _, s in { -1, 1 } do
			local pts = {}
			for i = 0, o:N(40, 22) do
				pts[i + 1] = A(i / o:N(40, 22) * pi, d[1], s * d[3])
			end
			ouro:Tubo(pts, d[2], OURO2, { Lados = 6 })
		end
	end
	-- fecho: sol de oito pontas com a joia
	for _, s in { 1, -1 } do
		local q = Em(0, 36.6, s * 1.9, 0, if s > 0 then 0 else 180, 0)
		ouro:Recorte(q, Malha.Estrela(16, 3.9, 2.3), 0.6, OURO, { Chanfro = 0.16 })
		ouro:Recorte(No(q, 0, 0, 0.4), Malha.Estrela(8, 2.9, 1.5), 0.6, OURO2, { Chanfro = 0.18 })
		ouro:Toro(No(q, 0, 0, 0.7, 90, 0, 0), 1.36, 0.22, 24, 6, tom(OURO, 0.3))
		joia(o:De("Glass0"), No(q, 0, 0, 0.7, 90, 0, 0), 1.2, c1, 10)
	end
	-- guirlanda de flores no arco
	for i = 0, o:N(20, 11) do
		local a = (0.08 + 0.84 * i / o:N(20, 11)) * pi
		if abs(a - pi / 2) > 0.24 then
			local p = A(a, 11.6 + sin(i * 2) * 0.7, 1.9)
			o:Flor(p, unit(vec(sin(i) * 0.3, cos(i * 2) * 0.3, 1)), 0.86 + (i % 3) * 0.16, 6, cor(({ "#FFFFFF", "#FFD3EC", "#CFF6FF" })[i % 3 + 1]), OURO, 2)
			for k = -1, 1, 2 do
				o:De("Grass"):Lasca(p - Z * 0.1, unit(vec(cos(a + k) * 0.9, sin(a + k * 0.7), 0.3)), Z, 1.5, 0.7, 0.1, 0.2, cor("#4FAE58"), cor("#A9EE93"), true)
			end
		end
	end
end
-- folha: dobradiça em x = 0; V 1 abre para +X, V 2 para -X. 9.4 de largura
function T.cena_folha(o, v)
	local s = if v == 2 then -1 else 1
	local ouro = o:De("SmoothPlastic")
	local c2 = o:Cor(1, "#4DE8FF")
	local pontas = {}
	for i = 0, 6 do
		local x = s * (0.4 + i * 1.44)
		local alto = 20.6 + 6 * sin(i / 6 * pi / 2)
		pontas[i + 1] = vec(x, alto, 0)
		ouro:Torno(Em(x, 0.3, 0), { { 0.32, 0 }, { 0.32, 0.5 }, { 0.22, 0.8 }, { 0.22, alto * 0.5 - 0.5 }, { 0.42, alto * 0.5 - 0.2 }, { 0.42, alto * 0.5 + 0.2 }, { 0.22, alto * 0.5 + 0.5 }, { 0.22, alto - 0.3 } }, o:N(12, 8), if i % 2 == 0 then OURO else tom(OURO, -0.06))
		-- ponta de lança com duas folhinhas
		ouro:Torno(Em(x, alto, 0), { { 0.46, 0 }, { 0.46, 0.3 }, { 0.2, 0.5 }, { 0.5, 1.2 }, { 0, 2.6 } }, 8, OURO2, { Achata = 1 })
		for _, k in { -1, 1 } do
			ouro:Tubo(Malha.Bezier(vec(x, alto + 0.4, 0), vec(x + k * 0.6, alto + 0.6, 0), vec(x + k * 0.8, alto + 1.2, 0), vec(x + k * 0.5, alto + 1.5, 0), 5), 0.1, OURO2, { Lados = 5 })
		end
	end
	ouro:Tubo(Malha.Suave(pontas, o:N(5, 3)), 0.34, OURO2, { Lados = 7 })
	for _, y in { 1.2, 8.8, 15 } do
		ouro:Caixa(Em(s * 4.7, y, 0), 9.4, 0.62, 0.8, OURO2, 0.16)
		for i = 0, 11 do
			ouro:Bola(Em(s * (0.3 + i * 0.8), y, 0.44), 0.16, 0.16, 0.12, tom(OURO, 0.3), { U = 7, V = 4 })
		end
	end
	-- arabescos entre as travessas
	for k, y in { 5, 18 } do
		for i = 0, 2 do
			local x = s * (1.9 + i * 2.8)
			for _, d in { -1, 1 } do
				voluta(ouro, vec(x + d * 0.62, y + d * 1.3, 0.1), X * -d, Y * -d, 1.15, 1.5, OURO, 0.17, o:N(20, 11))
			end
			octaedro(o:De("Glass0"), vec(x, y, 0.3), 0.36, c2, 0.5)
		end
	end
	-- medalhão com asa e joia
	for _, z in { 1, -1 } do
		local q = Em(s * 4.7, 11.9, z * 0.36, 0, if z > 0 then 0 else 180, 0)
		ouro:Torno(No(q, 0, 0, 0, 90, 0, 0), { { 2.6, 0 }, { 2.7, 0.24 }, { 2.4, 0.5 }, { 2.1, 0.3 }, { 0, 0.3 } }, o:N(32, 18), OURO2)
		o:De("Marble"):Torno(No(q, 0, 0, 0.3, 90, 0, 0), { { 2, 0 }, { 1.9, 0.12 }, { 0, 0.14 } }, o:N(28, 16), MARMORE)
		ouro:Recorte(No(q, 0, 0, 0.5), Malha.Estrela(8, 1.7, 0.8), 0.3, OURO, { Chanfro = 0.1 })
		joia(o:De("Glass0"), No(q, 0, 0, 0.75, 90, 0, 0), 0.74, c2, 8)
	end
end
-- asas abertas dos dois lados, vistas de frente (+Z). Envergadura ~34
function T.cena_asas(o)
	local R = o.R
	local c2 = o:Cor(1, "#A9F1FF")
	local m = o:De("SmoothPlastic")
	local branco, azul = cor("#FFFFFF"), cor("#BFEBFF")
	for _, l in { -1, 1 } do
		local braco = Malha.Bezier(vec(l * 1.2, 0.4, 0), vec(l * 3.2, 4.6, 0.1), vec(l * 6, 8.2, 0.1), vec(l * 9.4, 7.8, 0), 24)
		-- três camadas: rêmiges longas atrás, coberteiras na frente
		for k, d in { { o:N(19, 12), 9.6, 5.6, 1.9, 0 }, { o:N(20, 11), 5.4, 3.6, 1.5, 0.34 }, { o:N(22, 11), 3, 2.3, 1.15, 0.62 }, { o:N(20, 0), 1.7, 1.5, 0.9, 0.84 } } do
			local n = d[1]
			for i = 0, n - 1 do
				local t = i / (n - 1) -- 0 = ponta da asa, 1 = perto do corpo
				local p = braco[floor((1 - t ^ 0.9) * 24) + 1]
				local a = rad(66 - 150 * t ^ 0.82)
				local f = unit(vec(cos(a) * l, sin(a), -0.05))
				local comp = (d[2] + (d[3] - d[2]) * t) * (if t < 0.12 then 0.86 + t * 1.2 else 1) * (0.96 + R() * 0.08)
				local c0 = mistura(azul, branco, 0.2 + (i % 2) * 0.3 + k * 0.1)
				local base = p + vec(0, 0, d[5] - i * 0.012)
				m:Pena(base, f, Z, comp, d[4] * (0.86 + 0.2 * t), comp * 0.08, c0, branco, o:N(9, 5), if k == 1 then cor("#FFE79A") else branco, 0.06)
				if k == 1 and i % 2 == 0 then
					o:De("Neon"):Tubo({ base + Z * 0.16 + f * (comp * 0.12), base + Z * (0.16 + comp * 0.02) + f * (comp * 0.55), base + Z * 0.1 + f * (comp * 0.9) }, function(u)
						return 0.09 * (1 - u) + 0.02
					end, c2, { Lados = 4 })
				end
			end
		end
		-- osso da asa coberto de penugem
		m:Tubo(braco, function(t)
			return 0.86 - t * 0.44
		end, branco, { Lados = 9 })
		for i = 1, o:N(46, 18) do
			local t = i / o:N(46, 18)
			local p = braco[min(25, floor(t * 23) + 1)]
			local a = R() * 2 * pi
			local d = vec(cos(a) * 0.7, sin(a) * 0.7, 0.75)
			m:Lasca(p + d * (0.7 - t * 0.3), unit(vec(l * 0.5, -0.8, 0) + d * 0.2), unit(d), 1.1, 0.6, 0.12, 0.2, mistura(azul, branco, 0.6), branco, true)
		end
	end
end
-- auréola de raio 9.4 no plano XY
function T.cena_aureola(o)
	local m = o:De("Neon")
	local c, claro, branco = cor("#FFD84A"), cor("#FFF0A8"), cor("#FFFFFF")
	local q = Em(0, 0, 0, 90, 0, 0)
	m:Toro(q, 9.4, 0.34, o:N(72, 40), 8, c)
	m:Toro(q, 8.5, 0.12, o:N(64, 36), 5, branco)
	m:Toro(q, 10.3, 0.14, o:N(64, 36), 5, claro)
	for i = 0, 31 do
		local a = i / 32 * 360
		local longo = i % 4 == 0
		local comp = if longo then 3.6 elseif i % 2 == 0 then 2.1 else 1.2
		m:Recorte(No(Base, 0, 0, 0, 0, 0, a), { { -0.02, 10.6 + comp }, { -0.28, 10.9 + comp * 0.3 }, { 0, 10.6 }, { 0.28, 10.9 + comp * 0.3 }, { 0.02, 10.6 + comp } }, 0.18, if longo then branco else claro)
		if longo then
			local b = rad(a)
			o:De("Foil"):Recorte(Em(-sin(b) * 9.4, cos(b) * 9.4, 0.4, 0, 0, a), Malha.Estrela(5, 0.8, 0.36), 0.24, OURO2, { Chanfro = 0.08 })
		end
	end
end

--------------------------------------------------------------------------------------------------- SECRETO: o rasgo no mundo (21.6 de altura)
function T.cena_rasgo(o)
	local R = o.R
	local passos = 12
	local esq, dir = {}, {}
	for i = 0, passos do
		local t = i / passos
		local w = 5.2 * sin(t * pi) ^ 0.75
		local x = (if i % 2 == 0 then 1 else -1) * (if i == 0 or i == passos then 0 else 1.1)
		esq[i] = { x - w * (0.8 + R() * 0.4) - 0.05, 21 - t * 21.6 }
		dir[i] = { x + w * (0.8 + R() * 0.4) + 0.05, 21 - t * 21.6 + (if i > 0 and i < passos then R() - 0.5 else 0) }
	end
	local function forma(k: number, dx: number)
		local pts = {}
		for i = 0, passos do -- desce pela esquerda, sobe pela direita: anti-horário
			local meio = (esq[i][1] + dir[i][1]) / 2
			table.insert(pts, { meio + (esq[i][1] - meio) * k + dx, esq[i][2] })
		end
		for i = passos, 0, -1 do
			local meio = (esq[i][1] + dir[i][1]) / 2
			table.insert(pts, { meio + (dir[i][1] - meio) * k + dx, dir[i][2] + 0.01 })
		end
		return pts
	end
	local verm, ciano = cor("#FF1848"), cor("#00FFE6")
	o:De("Neon"):Recorte(Em(0, 0, -0.9), forma(1.05, -1.1), 0.2, ciano)
	o:De("Neon"):Recorte(Em(0, 0, 0), forma(1, 0), 0.4, verm)
	o:De("Neon"):Recorte(Em(0, 0, 0.3), forma(0.85, 0.06), 0.2, cor("#FFFFFF"))
	o:De("SmoothPlastic"):Recorte(Em(0, 0, 0.5), forma(0.77, 0), 0.2, cor("#07040B"))
	o:De("Neon0.01"):Recorte(Em(0, 0, 0.7), forma(0.46, 0), 0.1, cor("#3A0014"))
	o:De("Neon0.01"):Recorte(Em(0, 0, 0.86), forma(0.2, 0), 0.1, cor("#96002C"))
	-- estilhaços do mundo pendurados na borda
	for i = 1, passos - 1 do
		for _, s in { esq, dir } do
			for _ = 1, 3 do
				local lado = if s == esq then -1 else 1
				local p = vec(s[i][1] + lado * (0.5 + R() * 2.6), s[i][2] + (R() - 0.5) * 2, 0.2 + R() * 1.4)
				local r = 0.25 + R() * 0.6
				o:De("Glass0"):Pedra(Malha.Girado(p, R() * 90, R() * 90, 0), r, r * 1.5, r * 0.4, varia(cor(if R() > 0.6 then "#2A1420" else "#120A16"), R(), R(), 0.2), 0.3, R, false)
				if R() > 0.55 then
					o:De("Neon"):Caixa(Em(p.x + lado * 0.8, p.y + 0.4, p.z), 0.3, 0.3, 0.3, if R() > 0.4 then verm else ciano, 0)
				end
			end
		end
	end
end

--------------------------------------------------------------------------------------------------- PRIMORDIAL: galáxia (raio ~37), anel de joias e estrelas
function T.cena_galaxia(o)
	local R = o.R
	o:De("Neon"):Bola(Base, 3.6, 2, 3.6, cor("#FFFFFF"), { U = 18, V = 10 })
	o:De("Neon0.4"):Bola(Base, 6, 2.4, 6, cor("#FFE9FA"), { U = 20, V = 10 })
	o:De("Neon0.68"):Bola(Base, 10, 1.7, 10, cor("#FF9BE8"), { U = 24, V = 8 })
	local TONS = { cor("#FFFFFF"), cor("#FFC2F2"), cor("#FF8AE0"), cor("#D59BFF"), cor("#A9A0FF"), cor("#7FC4FF"), cor("#6FE9FF"), cor("#FFE6A8"), cor("#FFFFFF") }
	local CHAVES = { "Neon", "Neon0.1", "Neon0.2" }
	for braco = 0, 3 do
		local forte = braco % 2 == 0
		-- poeira: dois véus largos e transparentes
		for v = 0, 1 do
			local e, d = {}, {}
			local passos = o:N(30, 16)
			for k = 0, passos do
				local t = k / passos
				local r = 4 + t * (if forte then 32 else 24)
				local a = rad(braco * 90 + t * 330)
				local w = (1.2 + 3 * sin(t * pi) ^ 0.8 * (if forte then 1 else 0.6)) * (if v == 0 then 1 else 0.55)
				e[k + 1] = polar(r - w, a, -0.3 + v * 0.35 + sin(t * 12) * 0.2)
				d[k + 1] = polar(r + w, a, -0.3 + v * 0.35 + sin(t * 12 + 1) * 0.2)
			end
			o:De(if v == 0 then "Neon0.8" else "Neon0.62"):Colar((function()
				local m = Malha.Nova()
				pano(m, e, d, function(t)
					return if t < 0.4 then cor("#FF9BE8") elseif t < 0.72 then cor("#B08CFF") else cor("#6FC8FF")
				end)
				return m
			end)(), Base, 1)
		end
		local n = o:N(if forte then 120 else 70, if forte then 50 else 26)
		for i = 1, n do
			local t = (i / n) ^ 0.9
			local r = 4 + t * (if forte then 33 else 25)
			local a = rad(braco * 90 + t * 330)
			local solto = (R() + R() - 1) * (1.4 + t * 2.6)
			local s = (0.3 + R() ^ 3 * 0.75) * (1.2 - t * 0.5)
			local p = polar(r + solto, a + (R() - 0.5) * 0.09, (R() - 0.5) * (1.8 - t))
			local tom9 = TONS[max(1, min(9, floor(t * 7 + R() * 3)))]
			octaedro(o:De(CHAVES[i % 3 + 1]), p, s, tom9, s * (0.8 + R() * 0.6))
		end
	end
end
-- anel de joias de raio 10.6 com as cores do arco-íris
function T.cena_iris(o)
	local n = o:N(96, 54)
	local function iris(h, s)
		return Tinta.DeHSV(h % 1, s or 0.62, 1)
	end
	o:De("Glass0"):Toro(Base, 10.6, 0.3, n, 7, function(a)
		return iris(a)
	end, { Alto = 0.8 })
	o:De("Glass0"):Toro(Em(0, 0, 0), 11.5, 0.1, n, 5, function(a)
		return iris(a + 0.5, 0.4)
	end)
	for i = 0, 17 do
		local a = i / 18 * 2 * pi
		local d = polar(1, a)
		joia(o:De("Glass0"), Malha.Apoiar(d * 10.6, d), if i % 3 == 0 then 0.95 else 0.56, iris(i / 18, 0.7), 8)
		if i % 3 == 0 then
			o:De("Foil"):Toro(Malha.Apoiar(d * 10.6, d), 1.02, 0.12, 18, 5, OURO2)
		end
	end
end

--------------------------------------------------------------------------------------------------- COMPARTILHADOS
-- raios de sol no plano XY, raio 10. P = { quantos }; cores alternadas C[1] e C[2]
function T.cena_raios(o)
	local n = tonumber(o.P[1]) or 18
	local c1, c2 = o:Cor(1, "#FFC21F"), o:Cor(2, "#FFE27A")
	for i = 0, n - 1 do
		local a = i / n * 2 * pi
		local meia = pi / n * 0.56
		local longo = if i % 2 == 0 then 10 else 8.4
		local function P(r, d, z)
			return vec(sin(a + d) * r, cos(a + d) * r, z or 0)
		end
		local c = if i % 2 == 0 then c1 else c2
		-- cada raio abre em leque e termina em curva; o miolo é mais claro
		local e, d, e2, d2 = {}, {}, {}, {}
		for k = 0, 5 do
			local t = k / 5
			local r = 1 + (longo - 1) * t
			local w = meia * (0.35 + 0.65 * t) * (if k == 5 then 0.78 else 1)
			e[k + 1], d[k + 1] = P(r, -w), P(r, w)
			e2[k + 1], d2[k + 1] = P(r * 0.86, -w * 0.42, 0.12), P(r * 0.86, w * 0.42, 0.12)
		end
		pano(o:De("Neon0.45"), d, e, c)
		pano(o:De("Neon0.15"), d2, e2, tom(c, 0.35))
	end
end
-- fitas de luz em espiral. P = { quantas, voltas, altura, raio, largura }; C = cores
function T.cena_fitas(o)
	local n, voltas = tonumber(o.P[1]) or 3, tonumber(o.P[2]) or 0.8
	local alt, r, larg = tonumber(o.P[3]) or 12, tonumber(o.P[4]) or 8, tonumber(o.P[5]) or 0.42
	local passos = o:N(34, 20)
	for f = 0, n - 1 do
		local e, d, e2, d2 = {}, {}, {}, {}
		for k = 0, passos do
			local s = k / passos
			local a = f / n * 2 * pi + s * 2 * pi * voltas
			local raio = r * (0.78 + 0.34 * sin(s * pi))
			local w = larg * sin(max(0.03, min(0.97, s)) * pi) ^ 0.7
			local y = (s - 0.5) * alt
			e[k + 1], d[k + 1] = polar(raio, a, y - w), polar(raio, a, y + w)
			e2[k + 1], d2[k + 1] = polar(raio * 1.05, a, y + w * 1.5), polar(raio * 1.05, a, y + w * 1.8)
		end
		local c = o:Cor(f % max(1, #o.C) + 1, "#FFFFFF")
		pano(o:De("Neon0.12"), e, d, c)
		pano(o:De("Neon0.12"), e2, d2, c)
	end
end
-- a boia da linha: 2.2 de largura, com antena acesa
function T.cena_isca(o)
	local m = o:De("Glass0")
	local n = o:N(26, 14)
	local verm = o:Cor(1, "#F2373B")
	m:Torno(Base, { { 0, -1.35 }, { 0.5, -1.25 }, { 0.86, -0.92 }, { 1.06, -0.46 }, { 1.1, -0.08 } }, n, function(t)
		return tom(vec(1, 1, 1), -0.14 + t * 0.14)
	end)
	m:Torno(Base, { { 1.1, -0.08 }, { 1.17, -0.06 }, { 1.17, 0.12 }, { 1.1, 0.14 } }, n, cor("#22202E"))
	m:Torno(Base, { { 1.1, 0.14 }, { 1.05, 0.52 }, { 0.84, 0.96 }, { 0.5, 1.26 }, { 0.3, 1.34 } }, n, function(t)
		return tom(verm, t * 0.22)
	end)
	o:De("SmoothPlastic"):Torno(Base, { { 0.3, 1.3 }, { 0.36, 1.42 }, { 0.2, 1.56 }, { 0.12, 1.7 }, { 0.1, 2.2 }, { 0, 2.2 } }, 10, OURO)
	o:De("Neon"):Bola(Em(0, 2.42, 0), 0.3, 0.34, 0.3, cor("#FF5A4A"), { U = 12, V = 8 })
	o:De("Metal"):Toro(Em(0, -1.5, 0, 90, 0, 0), 0.17, 0.05, 12, 5, cor("#E6ECF5"))
end

return T
