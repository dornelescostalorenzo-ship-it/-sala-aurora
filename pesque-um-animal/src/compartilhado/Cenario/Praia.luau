--!native
--!nonstrict
-- Beira do mar e lojas: cais, guarda-sol, prancha, castelo de areia, barracas, baú, livro do bestiário, altar e placas.
-- Materiais que começam com "T_" são tingidos com a cor do dono da peça (um molde só serve para todas as cores).
local Malha = require(script.Parent.Parent.Malha)
local Obra = require(script.Parent.Obra)
local Tinta = Malha.Tinta

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, max, min, floor, abs, rad = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs, math.rad
local tom, varia, cor, mistura = Tinta.Tom, Tinta.Varia, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local No, Em, por, Base = Obra.No, Obra.Em, Malha.Por, Obra.Base
local NEUTRO = cor("#F4F1EC") -- base clara das partes tingidas

local T = {}

-- CAIS: trecho de 10.2 de comprimento (X), 6 de fundo (Z), topo em y = 0 -----------------------------------------------------
function T.cais(o, v)
	local R = o.R
	local c0, c1 = o:Cor(1, "#DDE2EC"), o:Cor(2, "#B7BFCF")
	for i = 0, o:N(4, 2) - 1 do
		local n = o:N(4, 2)
		for j = 0, 1 do
			local w = 10.2 / n
			local c = varia(mistura(c0, c1, R() * 0.7), R(), R(), 0.06)
			o:De("Slate"):Talha(Malha.Cantos(Em(-5.1 + (i + 0.5) * w, -0.42 + R() * 0.12, -1.5 + j * 3), w - 0.12, 0.9, 2.88, 0.07, R), 0.2, c)
		end
	end
	o:Alvenaria("Slate", Em(5.1, -10.6, -2.9, 0, 180, 0), 10.2, 10, c0, c1, { Fora = 0.5, Alt = { 1.6, 2.2 }, Larg = { 2.2, 4 }, Treme = 0.12, Chanfro = 0.24 })
	-- limo na linha d'água
	for i = 1, o:N(12, 4) do
		o:De("Grass"):Lasca(vec((R() - 0.5) * 9.8, -1.5 - R() * 0.4, -3.5), -Y, -Z, 0.9 + R(), 0.9, 0.16, 0.1, cor("#3E8F5A"), cor("#6FC98A"), true)
	end
end
-- cabeço de amarração com corda
function T.cabeco(o)
	local m = o:De("Metal")
	m:Torno(Base, { { 1.15, 0 }, { 1.15, 0.3 }, { 0.75, 0.55 }, { 0.66, 2 }, { 1.05, 2.35 }, { 1.1, 2.8 }, { 0.7, 3.2 }, { 0, 3.3 } }, o:N(16, 9), function(t)
		return if t > 0.55 then tom(cor("#F0402F"), t * 0.2 - 0.1) else tom(cor("#E8ECF4"), t * 0.1)
	end)
	for i = 0, 2 do
		o:De("Fabric"):Toro(Em(0, 0.85 + i * 0.32, 0, 3 * i, 0, 4), 0.86, 0.17, o:N(18, 10), 6, function(a)
			return tom(cor("#E3C78E"), if floor(a * 18) % 2 == 0 then 0.1 else -0.2)
		end)
	end
	o:Corda("Fabric", Malha.Bezier(vec(0.8, 0.9, -0.3), vec(1.7, 0.2, -0.7), vec(1.6, 0.14, -1.8), vec(0.6, 0.14, -2.3), 9), 0.15, cor("#E3C78E"), nil, 4)
end

-- GUARDA-SOL listrado com franja, cadeira e toalha. A cor do dono tinge os gomos -----------------------------------------------------
function T.guardasol(o)
	o:De("Wood"):Tubo({ vec(0, -0.4, 0), vec(0.1, 6, 0), vec(0.25, 11.6, 0) }, 0.24, cor("#F2E3C8"), { Lados = 8 })
	local gomos = 8
	local sub = o:N(3, 2)
	local n = gomos * sub
	local anel = {}
	local perfil = { { 0.05, 12.9 }, { 2.2, 12.5 }, { 4.2, 11.5 }, { 6, 9.9 } }
	for i, p in perfil do
		anel[i] = {}
		for j = 0, n do
			local a = j / n * 2 * pi
			local barriga = 1 - 0.045 * (1 - abs(sin(a * gomos / 2))) * i / 3
			anel[i][j] = vec(0.25 + sin(a) * p[1] * barriga, p[2] - (1 - abs(sin(a * gomos / 2))) * 0.05 * i, cos(a) * p[1] * barriga)
		end
	end
	for j = 0, n - 1 do
		local par = (j // sub) % 2 == 0
		local m = o:De(if par then "T_Fabric" else "Fabric")
		for i = 1, 3 do
			local a, b, c, d = anel[i + 1][j], anel[i + 1][j + 1], anel[i][j + 1], anel[i][j]
			m:Quad(a, b, c, d, tom(NEUTRO, -0.05), NEUTRO)
			m:Quad(b - Y * 0.08, a - Y * 0.08, d - Y * 0.08, c - Y * 0.08, tom(NEUTRO, -0.3))
		end
		-- babado
		local a, b = anel[4][j], anel[4][j + 1]
		local q0, q1 = 0.5 + 0.6 * abs(sin(j / sub * pi)), 0.5 + 0.6 * abs(sin((j + 1) / sub * pi))
		local fa, fb = a * 1.01 - Y * q0, b * 1.01 - Y * q1
		m:Quad(fa, fb, b, a, tom(NEUTRO, -0.12), NEUTRO)
		m:Quad(fb, fa, a, b, tom(NEUTRO, -0.3))
	end
	o:De("Wood"):Bola(Em(0.25, 13.1, 0), 0.34, 0.4, 0.34, cor("#F2C94C"), { U = 9, V = 6 })
	for k = 0, 7 do
		local a = k / 8 * 2 * pi
		o:De("Wood"):Tubo({ vec(0.2, 9.4, 0), vec(0.25 + sin(a) * 3.6, 11.4, cos(a) * 3.6) }, 0.07, cor("#E3C78E"), { Lados = 4, Fecha = false })
	end
	-- montinho de areia
	o:De("Sand"):Pedra(Em(0, 0, 0), 1.5, 0.6, 1.4, cor("#EBC977"), 0.1, o.R, true)
	-- espreguiçadeira
	local q = Em(-6.6, 0, 1.4, 0, 14, 0)
	local pau = cor("#C98A4B")
	for _, s in { -1, 1 } do
		o:Viga("WoodPlanks", por(q, s * 1.3, 0.2, -3.4), por(q, s * 1.3, 1.5, 3), 0.3, 0.42, pau)
		o:Viga("WoodPlanks", por(q, s * 1.45, 0.1, 2.6), por(q, s * 1.45, 1.9, -0.6), 0.28, 0.36, pau)
		o:Viga("WoodPlanks", por(q, s * 1.3, 1.3, 1.6), por(q, s * 1.3, 4.6, 3.6), 0.28, 0.36, pau)
	end
	local pano = o:De("T_Fabric")
	local arco = Malha.Bezier(vec(0, 0.9, -3.2), vec(0, 0.4, -0.4), vec(0, 0.5, 1.6), vec(0, 4.6, 3.6), o:N(12, 6))
	for i = 1, #arco - 1 do
		local a, b = arco[i], arco[i + 1]
		local s = if i % 2 == 0 then NEUTRO else tom(NEUTRO, -0.22)
		pano:Quad(por(q, 1.15, a.y, a.z), por(q, -1.15, a.y, a.z), por(q, -1.15, b.y, b.z), por(q, 1.15, b.y, b.z), s)
		pano:Quad(por(q, -1.15, a.y - 0.05, a.z), por(q, 1.15, a.y - 0.05, a.z), por(q, 1.15, b.y - 0.05, b.z), por(q, -1.15, b.y - 0.05, b.z), tom(s, -0.25))
	end
	-- toalha com dobras e franjas
	local t = Em(8.6, 0.12, 1, 0, 10, 0)
	local nx, nz = 6, o:N(14, 8)
	for i = 0, nz - 1 do
		local listra = i // 2 % 2 == 0
		local m = o:De(if listra then "T_Fabric" else "Fabric")
		for k = 0, nx - 1 do
			local function P(u, w)
				return por(t, -2.8 + u / nx * 5.6, 0.08 + 0.1 * sin(u * 1.4 + w * 0.8) + 0.1, -5 + w / nz * 10)
			end
			m:Quad(P(k, i + 1), P(k + 1, i + 1), P(k + 1, i), P(k, i), NEUTRO, tom(NEUTRO, -0.06))
		end
	end
	for k = 0, o:N(16, 6) do
		for _, z in { -5, 5 } do
			o:De("Fabric"):Lasca(por(t, -2.7 + k / o:N(16, 6) * 5.4, 0.14, z), t[4] * (z / 5), Y, 0.55, 0.16, 0.04, 0, NEUTRO, tom(NEUTRO, -0.1), true)
		end
	end
	-- baldinho com pá
	local b = Em(5, 0, -3.6, 0, 0, 6)
	o:De("T_SmoothPlastic"):Torno(b, { { 0.6, 0 }, { 0.9, 1.4 }, { 1, 1.45 }, { 1, 1.6 }, { 0.8, 1.6 }, { 0.6, 0.5 }, { 0, 0.5 } }, 14, NEUTRO)
	o:De("Metal"):Toro(No(b, 0, 1.6, 0, 90, 0, 0), 0.9, 0.05, 14, 4, cor("#D8DEE8"), { Ate = 0.5 })
	o:De("SmoothPlastic"):Recorte(Em(6.6, 0.2, -4, -80, 30, 0), { { -0.12, -1 }, { 0.12, -1 }, { 0.12, 0.1 }, { 0.42, 0.2 }, { 0.42, 0.9 }, { 0, 1.2 }, { -0.42, 0.9 }, { -0.42, 0.2 }, { -0.12, 0.1 } }, 0.12, cor("#FFD23F"))
end

-- PRANCHA fincada na areia, com faixa e quilhas -----------------------------------------------------------------------------------------------
function T.prancha(o, v)
	local q = Em(0, 5.4, 0, 8, 0, 0)
	local n = o:N(18, 10)
	local lado = o:N(10, 6)
	local ant
	local m, b = o:De("T_SmoothPlastic"), o:De("SmoothPlastic")
	for i = 0, n do
		local t = i / n
		local y = -5.6 + t * 11.2
		local w = 1.5 * sin(min(1, 0.1 + t * 0.92) * pi) ^ 0.52 + 0.05
		local curva = 0.5 * (t * 2 - 1) ^ 2 * (if t > 0.5 then -1 else -0.4)
		local anel = {}
		for k = 0, lado - 1 do
			local a = k / lado * 2 * pi
			anel[k] = por(q, sin(a) * w, y, cos(a) * 0.26 * min(1, w) + curva)
		end
		if ant then
			for k = 0, lado - 1 do
				local meio = abs(sin((k + 0.5) / lado * 2 * pi)) < 0.45
				local alvo = if meio then b else m
				local s = if meio then cor("#FFFFFF") else (if (i // 3) % 2 == 0 then NEUTRO else tom(NEUTRO, -0.14))
				alvo:Quad(ant[k], ant[(k + 1) % lado], anel[(k + 1) % lado], anel[k], s)
			end
		end
		ant = anel
	end
	for _, s in { -0.5, 0, 0.5 } do
		b:Recorte(No(q, s, -4.4, 0.42, 0, 90, 0), { { -0.3, -0.5 }, { 0.4, -0.7 }, { 0.5, 0.1 }, { -0.3, 0.5 } }, 0.08, cor("#2B2D33"))
	end
	o:De("SmoothPlastic"):Recorte(No(q, 0, 2.2, -0.42, 0, 180, 0), Malha.Estrela(if v == 2 then 5 else 6, 0.9, 0.44), 0.06, cor("#FFD84A"))
	o:De("Sand"):Pedra(Em(0, 0, 0.3), 1.7, 0.55, 1.3, cor("#EBC977"), 0.1, o.R, true)
end

function T.bola(o)
	local cores = { "#FF4B5C", "#FFFFFF", "#3FA9F5", "#FFFFFF", "#FFD23F", "#FFFFFF" }
	local u, vv = o:N(24, 12), o:N(14, 8)
	local m = o:De("Glass0")
	local q = Em(0, 1.8, 0, 24, 30, 10)
	for j = 0, vv - 1 do
		for i = 0, u - 1 do
			local function P(a, b)
				local la, lo = -pi / 2 + b / vv * pi, a / u * 2 * pi
				return por(q, cos(la) * sin(lo) * 1.8, sin(la) * 1.8, cos(la) * cos(lo) * 1.8)
			end
			local c = cor(if j == 0 or j == vv - 1 then "#FFFFFF" else cores[i * 6 // u + 1])
			m:Quad(P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1), tom(c, (j / vv - 0.5) * 0.2))
			if j == 0 then
				m:Tri(P(i, 0), P(i + 1, 1), P(i, 1), c)
			elseif j == vv - 1 then
				m:Tri(P(i, j), P(i + 1, j), P(i, vv), c)
			end
		end
	end
end

-- CASTELO DE AREIA ---------------------------------------------------------------------------------------------------------------------------------
function T.castelo(o)
	local R = o.R
	local c = cor("#EBC977")
	local m = o:De("Sand")
	m:Torno(Em(0, -0.3, 0), { { 7.4, 0 }, { 6.6, 0.8 }, { 5.6, 1.2 }, { 0, 1.3 } }, o:N(20, 10), function(t, a)
		return tom(c, -0.12 + t * 0.12 + 0.05 * sin(a * 40))
	end, {
		Treme = function(i, j)
			return 1 + 0.08 * sin(j * 2.3 + i)
		end,
	})
	for f = 0, 3 do
		o:Alvenaria("Sand", No(Em(0, 0.7, 0, 0, f * 90, 0), -3.9, 0, 3.9), 7.8, 2.6, c, tom(c, 0.12), { Fora = 0.22, Alt = { 0.8, 0.9 }, Larg = { 1, 1.6 }, Treme = 0.05, Chanfro = 0.12 })
		for i = 0, 4 do
			m:Talha(Malha.Cantos(No(Em(0, 3.6, 0, 0, f * 90, 0), -3 + i * 1.5, 0, 3.8), 0.86, 0.9, 0.7, 0.06, R), 0.14, tom(c, 0.06))
		end
	end
	m:Caixa(Em(0, 1.9, 0), 7.6, 2.6, 7.6, tom(c, -0.05), 0.1)
	local function torre(x, z, r, h, bandeira)
		m:Torno(Em(x, 0.6, z), { { r * 1.12, 0 }, { r, 0.5 }, { r * 0.94, h - 0.9 }, { r * 1.16, h - 0.5 }, { r * 1.16, h }, { r * 0.9, h }, { r * 0.9, h - 0.3 }, { 0, h - 0.3 } }, o:N(16, 9), function(t, a)
			return tom(c, 0.06 * sin(a * 50 + t * 9) + t * 0.08)
		end)
		for i = 0, 6 do
			local a = i / 7 * 2 * pi
			m:Caixa(Em(x + sin(a) * r * 1.02, 0.6 + h + 0.24, z + cos(a) * r * 1.02, 0, math.deg(a), 0), r * 0.5, 0.56, r * 0.26, tom(c, 0.1), 0.06)
		end
		m:Cone(vec(x, 0.6 + h - 0.3, z), Y, r * 0.8, r * 1.7, tom(c, -0.04), tom(c, 0.14), o:N(12, 7))
		if bandeira then
			o:De("Wood"):Tubo({ vec(x, h + 1.4, z), vec(x, h + 4.4, z) }, 0.07, cor("#FFF7EA"), { Lados = 5 })
			o:De("Fabric"):Recorte(Em(x + 0.9, h + 3.8, z), { { -0.86, -0.5 }, { 0.2, -0.36 }, { 0.9, -0.5 }, { 0.5, 0 }, { 0.9, 0.5 }, { -0.86, 0.5 } }, 0.08, cor(bandeira))
		end
	end
	for _, a in { { -4, -4, "#FF4B3E" }, { 4, -4, "#3FA9F5" }, { -4, 4 }, { 4, 4 } } do
		torre(a[1], a[2], 1.5, 4.6, a[3])
	end
	torre(0, 0, 2, 7, "#FFD23F")
	-- porta em arco, conchas e fosso
	m:Recorte(Em(0, 1.7, -4.05, 0, 180, 0), { { -0.9, -1 }, { 0.9, -1 }, { 0.9, 0.3 }, { 0.6, 0.9 }, { 0, 1.2 }, { -0.6, 0.9 }, { -0.9, 0.3 } }, 0.3, tom(c, -0.5))
	for i = 1, 5 do
		o:De("SmoothPlastic"):Escama(vec(-2 + i * 0.66, 3, -4.16), -Y, -Z, 0.5, 0.5, 0.14, cor("#FFB8CB"), cor("#FFE6EE"))
	end
end

-- CONCHA (v par = búzio) e ESTRELA-DO-MAR. Paleta: cor -------------------------------------------------------------------------------------------------
function T.concha(o, v)
	local c = o:Cor(1, "#FFB8CB")
	local m = o:De("Glass0")
	if v % 2 == 0 then
		local pts = {}
		for i = 0, o:N(26, 14) do
			local t = i / o:N(26, 14)
			local a = t * 5.2 * pi
			local r = 0.62 * (1 - t) + 0.03
			pts[i + 1] = vec(sin(a) * r, 0.42 + cos(a) * r * 0.9, -0.5 + t * 1.6)
		end
		m:Tubo(pts, function(t)
			return 0.44 * (1 - t) + 0.05
		end, function(t, a)
			return tom(c, 0.24 * sin(t * 60) * 0.5 + a * 0.1)
		end, { Lados = o:N(9, 6) })
		return
	end
	-- vieira em leque, com nervuras
	local n = o:N(11, 7)
	local p0 = vec(0, 0.1, 0.62)
	for i = 0, n - 1 do
		local a0, a1 = rad(-78 + i / n * 156), rad(-78 + (i + 1) / n * 156)
		local am = (a0 + a1) / 2
		local function P(a, r, y)
			return p0 + vec(sin(a) * r, y, -cos(a) * r)
		end
		local s = if i % 2 == 0 then c else tom(c, 0.4)
		m:Tri(p0 + Y * 0.12, P(a1, 0.7, 0.42), P(am, 0.72, 0.56), tom(s, -0.15), s, s)
		m:Tri(p0 + Y * 0.12, P(am, 0.72, 0.56), P(a0, 0.7, 0.42), tom(s, -0.15), s, s)
		m:Quad(P(am, 0.72, 0.56), P(a1, 0.7, 0.42), P(a1, 1.28, 0.02), P(am, 1.42, 0.1), s, tom(s, 0.2))
		m:Quad(P(a0, 0.7, 0.42), P(am, 0.72, 0.56), P(am, 1.42, 0.1), P(a0, 1.28, 0.02), s, tom(s, 0.2))
	end
	m:Caixa(Em(0, 0.16, 0.6), 0.6, 0.2, 0.3, tom(c, -0.1), 0.06)
end
function T.estrela(o, v)
	local c = o:Cor(1, "#FF8A5C")
	local m = o:De("Fabric")
	for i = 0, 4 do
		local a = i / 5 * 2 * pi
		local d = vec(sin(a), 0, cos(a))
		local l = vec(cos(a), 0, -sin(a))
		local ponta = d * 1.4 + l * (0.12 * (if i % 2 == 0 then 1 else -1)) + Y * 0.08
		local b0, b1 = d * 0.24 + l * 0.44, d * 0.24 - l * 0.44
		local meio = d * 0.76
		m:Quad(meio + l * 0.27, b0, d * 0.02 + Y * 0.5, meio + Y * 0.34, tom(c, -0.12), tom(c, 0.12))
		m:Quad(b1, meio - l * 0.27, meio + Y * 0.34, d * 0.02 + Y * 0.5, tom(c, -0.04), tom(c, 0.16))
		m:Tri(ponta, meio + l * 0.27, meio + Y * 0.34, tom(c, 0.2), c, tom(c, 0.1))
		m:Tri(meio - l * 0.27, ponta, meio + Y * 0.34, c, tom(c, 0.2), tom(c, 0.1))
		for k = 1, o:N(4, 2) do
			local t = 0.16 + k * 0.24
			m:Cone(d * t + Y * (0.5 - t * 0.24), Y, 0.09 - k * 0.012, 0.12, tom(c, 0.3), tom(c, 0.6), 5)
		end
	end
end

-- BARRACA: P = { "varas" | "vender" }. Origem no chão, no meio do estrado; frente em -Z ------------------------------------------------------------------------
local function maca(o, p, r, c, folha)
	o:De("Glass0"):Torno(Em(p.x, p.y - r, p.z, o.R() * 24 - 12, o.R() * 90, 0), { { r * 0.3, 0.06 * r }, { r * 0.86, r * 0.36 }, { r, r * 0.98 }, { r * 0.84, r * 1.62 }, { r * 0.36, r * 1.86 }, { 0.02, r * 1.6 } }, o:N(10, 6), function(t, a)
		return tom(c, -0.16 + t * 0.34 + 0.05 * sin(a * 20))
	end)
	o:De("Wood"):Tubo({ p + Y * r * 0.6, p + Y * r * 1.24 + X * r * 0.12 }, r * 0.08, cor("#5A3A1E"), { Lados = 4 })
	if folha then
		o:De("Grass"):Lasca(p + Y * r * 0.95, unit(X + Y * 0.4), unit(Y - X * 0.4), r * 0.9, r * 0.5, r * 0.1, 0, cor("#3F9A2E"), cor("#8FE052"), false)
	end
end
local function moedas(o, p, n, raio)
	local ouro = cor("#FFC92E")
	for i = 0, n - 1 do
		local q = Em(p.x + (o.R() - 0.5) * 0.16, p.y + i * raio * 0.26, p.z + (o.R() - 0.5) * 0.16, 0, o.R() * 90, 0)
		o:De("Foil"):Torno(q, { { raio * 0.94, 0 }, { raio, raio * 0.05 }, { raio, raio * 0.19 }, { raio * 0.92, raio * 0.24 }, { raio * 0.74, raio * 0.24 }, { raio * 0.7, raio * 0.19 }, { 0, raio * 0.19 } }, o:N(16, 9), tom(ouro, if i % 2 == 0 then 0 else -0.12))
	end
end
T.moedas = function(o, v)
	-- pilha de moedas solta (montes, prêmios). P = { quantas }
	local n = tonumber(o.P[1] or "8") :: number
	moedas(o, vec(0, 0, 0), n, 0.9)
end
function T.barraca(o)
	local R = o.R
	local tipo = o.P[1] or "varas"
	local pau, pau2, claro = cor("#8A5530"), cor("#6E4226"), cor("#E0A565")
	for i = 0, o:N(12, 7) - 1 do
		local n = o:N(12, 7)
		o:Tabua("WoodPlanks", Em(0, 0.42, -6.5 + (i + 0.5) * 13 / n, -90, 90, 0), 13 / n - 0.07, 25.2, 0.84, cor("#C08047"), { Veios = 3, Pregos = 0.6, Treme = 0.05 })
	end
	-- degrau
	o:Tabua("WoodPlanks", Em(0, 0.2, -7.2, -90, 90, 0), 1.3, 9, 0.4, pau, { Veios = 2 })
	for _, sx in { -11, 11 } do
		for _, sz in { -5, 5 } do
			o:Tronco("Wood", { vec(sx, 0.7, sz), vec(sx, 5, sz), vec(sx, 10.6, sz) }, function(t)
				return 0.72 - t * 0.08
			end, pau, { Lados = o:N(9, 6), Funda = 0.06, Torce = 0.1 })
			o:De("Slate"):Torno(Em(sx, 0.8, sz), { { 1.25, 0 }, { 1.2, 0.5 }, { 0.8, 0.8 } }, 8, cor("#A9A4AE"))
			-- mão-francesa
			o:Viga("WoodPlanks", vec(sx, 7.6, sz), vec(sx - math.sign(sx) * 2.6, 10.2, sz), 0.44, 0.5, pau2)
			o:Viga("WoodPlanks", vec(sx, 7.6, sz), vec(sx, 10.2, sz - math.sign(sz) * 2.4), 0.44, 0.5, pau2)
		end
		o:Viga("WoodPlanks", vec(sx, 10.4, -7.4), vec(sx, 10.4, 7.4), 0.8, 0.9, pau2)
	end
	for _, z in { -5, 5 } do
		o:Viga("WoodPlanks", vec(-13, 10.7, z), vec(13, 10.7, z), 0.8, 0.9, pau2)
	end
	-- fundo e prateleiras
	for i = 0, o:N(13, 7) - 1 do
		local n = o:N(13, 7)
		o:Tabua("WoodPlanks", Em(-10.4 + (i + 0.5) * 20.8 / n, 4.6 + R() * 0.2, 5, 0, 180, 0), 20.8 / n - 0.06, 7.8 + R() * 0.4, 0.5, claro, { Veios = 2, Sem = { ["Z-"] = true } })
	end
	-- balcão com painéis
	for _, s in { 0, 1 } do
		for i = 0, 4 do
			local q = No(Em(0, 2.5, -3.6, 0, s * 180, 0), -7.2 + i * 3.6, 0, 1.2)
			if s == 1 or o.Q >= 2 then
				o:De("WoodPlanks"):Caixa(q, 3.4, 3.2, 0.5, tom(claro, -0.14), 0.12)
				o:De("T_WoodPlanks"):Caixa(No(q, 0, 0, 0.28), 2.4, 2.1, 0.24, NEUTRO, 0.1)
			end
		end
	end
	o:De("WoodPlanks"):Caixa(Em(0, 2.4, -3.6), 17.8, 3.2, 2.2, pau, 0.1)
	for i = 0, 2 do
		o:Tabua("WoodPlanks", Em(0, 4.4, -4.75 + i * 1.16, -90, 90, 0), 1.12, 19.6, 0.5, cor("#F3D29A"), { Veios = 3, Treme = 0.04 })
	end
	-- cobertura de pano
	for _, s in { 0, 180 } do
		local q = No(Em(0, 0, 0, 0, s, 0), 0, 15.5, 0)
		local par, impar = o:De("T_Fabric"), o:De("Fabric")
		-- Toldo desenha numa malha só; aqui cada cor vai para a sua
		local listras, larg, prof, cai = 9, 28, 8.6, 5.4
		local w = larg / listras
		local passos = o:N(6, 3)
		for i = 0, listras - 1 do
			local m = if i % 2 == 0 then par else impar
			local sub = o:N(3, 2)
			for k = 0, sub - 1 do
				local xa, xb = -larg / 2 + (i + k / sub) * w, -larg / 2 + (i + (k + 1) / sub) * w
				local ba, bb = sin(k / sub * pi), sin((k + 1) / sub * pi)
				local antA, antB
				for j = 0, passos do
					local t = j / passos
					local y, z = -cai * (t + 0.14 * sin(t * pi)), prof * t
					local A, B = por(q, xa, y + ba * 0.26 * t, z), por(q, xb, y + bb * 0.26 * t, z)
					if antA then
						local c = tom(NEUTRO, -0.02 - t * 0.08)
						m:Quad(A, B, antB, antA, c, tom(NEUTRO, 0.1 * (k % 2)))
						m:Quad(antA - Y * 0.14, antB - Y * 0.14, B - Y * 0.14, A - Y * 0.14, tom(NEUTRO, -0.4))
					end
					antA, antB = A, B
				end
			end
			local n = o:N(7, 4)
			local x0 = -larg / 2 + i * w
			for k = 0, n - 1 do
				local u0, u1 = k / n, (k + 1) / n
				local d0, d1 = 0.7 + 1.1 * sin(u0 * pi), 0.7 + 1.1 * sin(u1 * pi)
				local a, b = por(q, x0 + u0 * w, -cai + 0.12, prof), por(q, x0 + u1 * w, -cai + 0.12, prof)
				local e, f = por(q, x0 + u0 * w, -cai - d0, prof + 0.2), por(q, x0 + u1 * w, -cai - d1, prof + 0.2)
				m:Quad(e, f, b, a, tom(NEUTRO, -0.16), NEUTRO)
				m:Quad(f - q[4] * 0.12, e - q[4] * 0.12, a - q[4] * 0.12, b - q[4] * 0.12, tom(NEUTRO, -0.36))
			end
		end
	end
	o:Tronco("Wood", { vec(-14.8, 15.6, 0), vec(0, 15.6, 0), vec(14.8, 15.6, 0) }, function()
		return 0.62
	end, pau, { Lados = 9, Cima = Y, Funda = 0.06 })
	for _, s in { -1, 1 } do
		o:De("Metal"):Torno(Malha.Apoiar(vec(s * 14.8, 15.6, 0), X * s), { { 0.8, 0 }, { 0.8, 0.3 }, { 0.4, 0.5 }, { 0.6, 0.9 }, { 0, 1.6 } }, 10, cor("#E8B53A"))
		o:Viga("WoodPlanks", vec(s * 13.7, 10, -7.9), vec(s * 13.7, 15.7, -0.2), 0.5, 0.6, pau)
		o:Viga("WoodPlanks", vec(s * 13.7, 10, 7.9), vec(s * 13.7, 15.7, 0.2), 0.5, 0.6, pau)
		-- lanternas penduradas
		o:Corda("Fabric", { vec(s * 8, 10.2, -5.2), vec(s * 8, 9, -5.2) }, 0.08, cor("#D9B878"), nil, 1)
		o:De("Metal"):Torno(Em(s * 8, 7.7, -5.2), { { 0.5, 0 }, { 0.62, 0.1 }, { 0.62, 0.2 }, { 0.2, 0.24 } }, 8, cor("#3B3F48"))
		o:De("Neon"):Bola(Em(s * 8, 8.3, -5.2), 0.42, 0.48, 0.42, cor("#FFE9A6"), { U = 8, V = 6 })
		o:De("Metal"):Cone(vec(s * 8, 8.7, -5.2), Y, 0.66, 0.5, cor("#3B3F48"), nil, 8)
	end
	-- bandeirinhas
	local cordao = Malha.Bezier(vec(-11, 9.6, -5.7), vec(-4, 7.6, -5.7), vec(4, 7.6, -5.7), vec(11, 9.6, -5.7), o:N(16, 8))
	o:De("Fabric"):Tubo(cordao, 0.05, cor("#FFF7EA"), { Lados = 4, Fecha = false })
	for i = 2, #cordao - 1 do
		local c = cor(({ "#FF5C5C", "#FFD23F", "#4DD0FF", "#7DE05A", "#FF8AD0" })[i % 5 + 1])
		o:De("Fabric"):Recorte(Em(cordao[i].x, cordao[i].y - 0.5, cordao[i].z, 0, 180, 0), { { -0.42, 0.5 }, { 0, -0.6 }, { 0.42, 0.5 } }, 0.06, c)
	end
	if tipo == "varas" then
		-- expositor de varas
		for i = 0, 6 do
			local px = -9 + i * 3
			local c = cor(({ "#8A5A33", "#A8BE3E", "#3FA9F5", "#FF608C", "#8FE0FF", "#FF681E", "#B05CFF" })[i + 1])
			local a, b = vec(px, 1.2, 3.9), vec(px + 1.3, 9.2, 4.4)
			local pts = Malha.Bezier(a, a + (b - a) * 0.35, a + (b - a) * 0.7 - Z * 0.2, b, 5)
			o:De("SmoothPlastic"):Tubo(pts, function(t)
				return 0.2 - 0.14 * t
			end, function(t)
				return if t < 0.2 then cor("#D9A86A") else (if floor(t * 12) % 4 == 0 then cor("#FFFFFF") else c)
			end, { Lados = 6 })
			o:De("Metal"):Torno(Malha.Apoiar(a + (b - a) * 0.24 - Z * 0.36, X), { { 0.42, -0.26 }, { 0.42, -0.18 }, { 0.26, -0.16 }, { 0.26, 0.16 }, { 0.42, 0.18 }, { 0.42, 0.26 }, { 0, 0.28 } }, 10, cor("#4A4E57"))
		end
		o:Tabua("WoodPlanks", Em(0, 6.6, 4.1, -90, 90, 0), 0.8, 20, 0.4, pau, { Veios = 2 })
		-- aquário
		o:De("WoodPlanks"):Caixa(Em(6.2, 4.85, -3.6), 4, 0.4, 2.6, pau, 0.1)
		o:De("Glass0.6"):Caixa(Em(6.2, 6.3, -3.6), 3.7, 2.6, 2.3, cor("#BDF0FF"), 0.1)
		o:De("Glass0.4"):Caixa(Em(6.2, 6, -3.6), 3.5, 1.9, 2.1, cor("#4DC8F0"), 0.06)
		o:De("Glass0"):Bola(Em(6, 6.1, -3.6, 0, 100, 0), 0.3, 0.42, 0.66, cor("#FF8A2B"), { U = 9, V = 6 })
		o:De("Glass0"):Recorte(Em(5.3, 6.1, -3.5, 0, 10, 0), { { 0.1, 0 }, { -0.5, -0.42 }, { -0.36, 0 }, { -0.5, 0.42 } }, 0.08, cor("#FFB05A"))
		for i = 1, 3 do
			o:De("Grass"):Lasca(vec(5.2 + i * 0.7, 5.1, -3.2), unit(vec(0.1, 1, 0)), -Z, 1.5, 0.3, 0.08, 0.1, cor("#2E8A2C"), cor("#84D94A"), true)
		end
		-- boias e caixa de iscas
		for i, c in { "#FF4B3E", "#FFD23F", "#3FA9F5" } do
			o:De("Glass0"):Bola(Em(-8.2 + i * 1.5, 5.3, -3.8), 0.62, 0.62, 0.62, function(_, y)
				return if y > 0.05 then cor(c) else cor("#FFFFFF")
			end, { U = 12, V = 8 })
			o:De("SmoothPlastic"):Tubo({ vec(-8.2 + i * 1.5, 5.8, -3.8), vec(-8.2 + i * 1.5, 6.6, -3.8) }, 0.09, cor("#2B2D33"), { Lados = 5 })
		end
		o:De("Metal"):Caixa(Em(0, 5.2, -3.4), 2.6, 1, 1.6, cor("#2F7FD8"), 0.12)
		o:De("Metal"):Toro(Em(0, 5.7, -3.4, 90, 0, 0), 0.5, 0.08, 12, 5, cor("#D8DEE8"), { Ate = 1 })
		-- anzol gigante com isca no telhado
		local anz = {}
		for i = 0, o:N(18, 10) do
			local t = i / o:N(18, 10)
			anz[i + 1] = if t < 0.5 then vec(0, 22.6 - t * 8, 0) else vec(1.9 - cos((t - 0.5) * 2 * pi * 1.1) * 1.9, 18.6 - sin((t - 0.5) * 2 * pi * 1.1) * 2, 0)
		end
		o:De("Metal"):Tubo(anz, function(t)
			return if t > 0.92 then 0.26 else 0.42
		end, cor("#DCE4EE"), { Lados = o:N(10, 6), Liso = true })
		o:De("Metal"):Cone(anz[#anz], unit(vec(0.3, 1, 0)), 0.42, 1.4, cor("#DCE4EE"), cor("#FFFFFF"), 6)
		o:De("Metal"):Toro(Em(0, 23.1, 0, 90, 0, 0), 0.6, 0.2, 14, 7, cor("#DCE4EE"))
	else
		-- caixas de fruta
		for i, c in { "#F0403A", "#FFB52E", "#6CC644", "#B05CFF" } do
			local x = -7.4 + (i - 1) * 3.7
			for _, s in { -1, 1 } do
				o:Tabua("WoodPlanks", Em(x, 5.3, -3.6 + s * 1.2, 0, 180, 90), 1, 3.3, 0.2, claro, { Veios = 1 })
				o:Tabua("WoodPlanks", Em(x + s * 1.6, 5.3, -3.6, 0, 90, 90), 1, 2.5, 0.2, claro, { Veios = 1 })
			end
			for k = 0, o:N(8, 4) do
				maca(o, vec(x - 1.1 + (k % 4) * 0.74 + (k // 4) * 0.3, 5.7 + (k // 4) * 0.42, -4.1 + (k // 4) * 0.62), 0.46, cor(c), k % 3 == 0)
			end
			-- plaquinha de preço
			o:De("Cardboard"):Caixa(Em(x, 4.5, -5.3, 10, 0, 0), 1.6, 0.9, 0.1, cor("#FFF3D0"), 0.03)
		end
		-- balança
		o:De("Metal"):Torno(Em(7.8, 4.7, -3.6), { { 0.9, 0 }, { 0.8, 0.3 }, { 0.16, 0.5 }, { 0.16, 2.6 }, { 0, 2.9 } }, 12, cor("#E8B53A"))
		o:De("Metal"):Tubo({ vec(6.2, 7.2, -3.6), vec(9.4, 7, -3.6) }, 0.12, cor("#E8B53A"), { Lados = 6 })
		for _, q in { { 6.2, 6 }, { 9.4, 5.8 } } do
			o:De("Metal"):Torno(Em(q[1], q[2], -3.6), { { 0, 0 }, { 0.6, 0.06 }, { 0.8, 0.28 }, { 0.72, 0.28 }, { 0, 0.12 } }, 12, cor("#F2C94C"))
			for k = 0, 2 do
				local a = k / 3 * 2 * pi
				o:De("Metal"):Tubo({ vec(q[1] + sin(a) * 0.72, q[2] + 0.28, -3.6 + cos(a) * 0.72), vec(q[1], q[2] + 1.2, -3.6) }, 0.03, cor("#8A6A20"), { Lados = 3, Fecha = false })
			end
		end
		-- sacos de dinheiro e pilhas de moedas
		for i, s in { { 14.4, -4.6, 1.8 }, { 12.9, -7.4, 1.3 } } do
			local c = cor("#DDB46A")
			o:De("Fabric"):Torno(Em(s[1], 0, s[2], 0, i * 40, 0), { { s[3] * 0.7, 0 }, { s[3] * 1.05, s[3] * 0.4 }, { s[3], s[3] * 1.1 }, { s[3] * 0.56, s[3] * 1.6 }, { s[3] * 0.34, s[3] * 1.8 }, { s[3] * 0.62, s[3] * 2.16 }, { s[3] * 0.3, s[3] * 2.05 }, { 0, s[3] * 1.95 } }, o:N(16, 9), function(t, a)
				return tom(c, -0.1 + t * 0.2 + 0.09 * sin(a * 50))
			end, {
				Treme = function(k, j)
					return 1 + (if j % 2 == 0 then 0.05 else -0.05)
				end,
			})
			o:De("Fabric"):Toro(Em(s[1], s[3] * 1.8, s[2]), s[3] * 0.38, s[3] * 0.09, 12, 5, cor("#C8402F"))
			-- cifrão bordado
			local q = Em(s[1], s[3] * 0.85, s[2] - s[3] * 1.06, 0, 180, 0)
			local g = o:De("SmoothPlastic")
			local verde = cor("#2F9E3A")
			local k = s[3] * 0.34
			g:Tubo(Malha.Suave({ por(q, k * 0.8, k * 0.8, 0), por(q, 0, k * 1.1, 0.05), por(q, -k * 0.8, k * 0.6, 0), por(q, 0, 0, 0.05), por(q, k * 0.8, -k * 0.6, 0), por(q, 0, -k * 1.1, 0.05), por(q, -k * 0.8, -k * 0.8, 0) }, 3), k * 0.2, verde, { Lados = 5 })
			g:Tubo({ por(q, 0, k * 1.6, 0.04), por(q, 0, -k * 1.6, 0.04) }, k * 0.16, verde, { Lados = 5 })
		end
		moedas(o, vec(-14.4, 0, -5), 7, 0.95)
		moedas(o, vec(-12.6, 0, -6.6), 4, 0.95)
		moedas(o, vec(-14.8, 0, -7.2), 10, 0.95)
		-- moeda gigante no telhado
		local q = Em(0, 19.4, 0, 90, 0, 0)
		local ouro = cor("#FFC92E")
		o:De("Foil"):Torno(q, { { 0, -0.5 }, { 2.3, -0.5 }, { 2.5, -0.62 }, { 3.1, -0.62 }, { 3.25, -0.4 }, { 3.25, 0.4 }, { 3.1, 0.62 }, { 2.5, 0.62 }, { 2.3, 0.5 }, { 0, 0.5 } }, o:N(32, 16), function(t, a)
			return tom(ouro, 0.08 * sin(a * 25) - (if t > 0.3 and t < 0.7 then 0.1 else 0))
		end)
		for _, s in { 0, 180 } do
			local f = No(Em(0, 19.4, 0, 0, s, 0), 0, 0, 0.62)
			local g = o:De("Foil")
			g:Tubo(Malha.Suave({ por(f, 0.95, 0.85, 0), por(f, 0, 1.3, 0.1), por(f, -0.95, 0.72, 0), por(f, 0, 0, 0.1), por(f, 0.95, -0.72, 0), por(f, 0, -1.3, 0.1), por(f, -0.95, -0.85, 0) }, o:N(5, 3)), 0.26, tom(ouro, 0.35), { Lados = 6 })
			g:Tubo({ por(f, 0, 1.95, 0.05), por(f, 0, -1.95, 0.05) }, 0.2, tom(ouro, 0.35), { Lados = 6 })
		end
		o:De("Wood"):Tubo({ vec(0, 15.6, 0), vec(0, 16.6, 0) }, 0.4, pau2, { Lados = 7 })
	end
end

-- plataforma de pedra em dois degraus (baú e bestiário). raios em X e Z
local function palco(o, w0, d0, w1, d1, c)
	for k, q in { { w0, d0, 0, 1 }, { w1, d1, 1, 0.9 } } do
		o:De("Marble"):Caixa(Em(0, q[3] + q[4] / 2, 0), q[1] - 0.9, q[4], q[2] - 0.9, tom(c, -0.1), 0.1)
		for f = 0, 3 do
			local l = if f % 2 == 0 then q[1] else q[2]
			local p = if f % 2 == 0 then q[2] else q[1]
			o:Alvenaria("Marble", No(Em(0, q[3], 0, 0, f * 90, 0), -l / 2 + 0.3, 0, p / 2 - 0.5), l - 0.6, q[4], c, tom(c, -0.14), { Fora = 0.32, Alt = { 1, 1 }, Larg = { 1.6, 3 }, Treme = 0.05, Chanfro = 0.16 })
		end
	end
end

-- BAÚ do prêmio, meio aberto, transbordando ouro e joias ------------------------------------------------------------------------------------------------------------
function T.bau(o)
	local R = o.R
	local pau, ouro = cor("#A8642F"), cor("#FFCB3D")
	palco(o, 15, 12, 12, 9, cor("#EDE8F7"))
	local w, d, h, y = 8.4, 5.6, 3.6, 1.9
	-- caixa de tábuas
	for _, s in { -1, 1 } do
		for i = 0, 2 do
			o:Tabua("WoodPlanks", Em(0, y + 0.62 + i * 1.18, s * d / 2, 0, if s < 0 then 180 else 0, 90), 1.12, w, 0.4, pau, { Veios = 2, Treme = 0.05 })
			o:Tabua("WoodPlanks", Em(s * w / 2, y + 0.62 + i * 1.18, 0, 0, 90 * s, 90), 1.12, d, 0.4, tom(pau, -0.06), { Veios = 1, Treme = 0.05 })
		end
	end
	o:De("WoodPlanks"):Caixa(Em(0, y + 1.2, 0), w - 0.4, 2.2, d - 0.4, tom(pau, -0.4), 0)
	-- tampa curva aberta para trás
	local aba = No(Em(0, y + h, d / 2), 0, 0, 0, 52, 0, 0)
	local n = o:N(9, 5)
	for i = 0, n - 1 do
		local a0, a1 = i / n * pi, (i + 1) / n * pi
		local function P(a, r)
			return -d / 2 - cos(a) * r, sin(a) * r * 0.82
		end
		for _, x in { { -w / 2, w / 2 } } do
			local z0, y0 = P(a0, d / 2)
			local z1, y1 = P(a1, d / 2)
			local zi0, yi0 = P(a0, d / 2 - 0.42)
			local zi1, yi1 = P(a1, d / 2 - 0.42)
			o:De("WoodPlanks"):Talha({ por(aba, x[1], yi1, zi1), por(aba, x[2], yi1, zi1), por(aba, x[1], y1, z1), por(aba, x[2], y1, z1), por(aba, x[1], yi0, zi0), por(aba, x[2], yi0, zi0), por(aba, x[1], y0, z0), por(aba, x[2], y0, z0) }, 0.1, varia(tom(pau, 0.1), R(), R(), 0.12))
		end
	end
	for _, s in { -1, 1 } do
		local pts = {}
		for i = 0, n do
			local a = i / n * pi
			pts[i + 1] = { -(-d / 2 - cos(a) * (d / 2 - 0.1)) * s, sin(a) * d / 2 * 0.8 }
		end
		if s > 0 then
			local inv = {}
			for i = #pts, 1, -1 do
				table.insert(inv, pts[i])
			end
			pts = inv
		end
		local ok = #pts
		if ok > 2 then
			o:De("WoodPlanks"):Recorte(No(aba, s * (w / 2 - 0.2), 0, 0, 0, 90 * s, 0), pts, 0.4, tom(pau, -0.05))
		end
	end
	-- cintas de ouro com rebites
	local m = o:De("Foil")
	for _, x in { -3.5, 0, 3.5 } do
		for _, s in { -1, 1 } do
			m:Caixa(Em(x, y + h / 2, s * (d / 2 + 0.22)), 1.05, h + 0.1, 0.2, ouro, 0.06)
			for i = 0, 3 do
				m:Cone(vec(x, y + 0.4 + i * 0.94, s * (d / 2 + 0.3)), Z * s, 0.17, 0.16, tom(ouro, 0.3), nil, 7)
			end
		end
		local cinta = {}
		for i = 0, n do
			local a = i / n * pi
			cinta[i + 1] = por(aba, x, sin(a) * (d / 2 + 0.12) * 0.83, -d / 2 - cos(a) * (d / 2 + 0.12))
		end
		m:Tubo(cinta, 0.16, ouro, { Lados = 4, Achata = 3.4, Cima = X })
	end
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			for _, yy in { y + 0.3, y + h - 0.3 } do
				m:Caixa(Em(x * (w / 2 + 0.02), yy, z * (d / 2 + 0.02)), 0.9, 0.9, 0.9, ouro, 0.12)
			end
		end
	end
	-- fechadura
	m:Recorte(Em(0, y + h - 0.6, -d / 2 - 0.42, 0, 180, 0), { { -0.9, 0.9 }, { -0.9, -0.5 }, { 0, -1.3 }, { 0.9, -0.5 }, { 0.9, 0.9 } }, 0.3, tom(ouro, 0.2), { Chanfro = 0.1 })
	o:De("SmoothPlastic"):Recorte(Em(0, y + h - 0.6, -d / 2 - 0.62, 0, 180, 0), { { -0.12, -0.6 }, { 0.12, -0.6 }, { 0.1, 0 }, { 0.26, 0.24 }, { 0, 0.5 }, { -0.26, 0.24 }, { -0.1, 0 } }, 0.1, cor("#2A1A10"))
	-- tesouro
	o:De("Neon"):Bola(Em(0, y + h - 1.1, 0), w * 0.44, 1.3, d * 0.42, cor("#FFE27A"), { U = 14, V = 6, De = 0 })
	for i = 1, o:N(64, 26) do
		local dd = Obra.Espiral(i, o:N(128, 52), 1)
		local p = vec(dd.x * w * 0.46, y + h - 1 + abs(dd.y) * 1.7, dd.z * d * 0.44)
		local q = Malha.Apoiar(p, unit(vec(dd.x * 0.8 + (R() - 0.5), 1, dd.z * 0.8 + (R() - 0.5) - 0.2)))
		m:Torno(q, { { 0.52, 0 }, { 0.56, 0.05 }, { 0.5, 0.14 }, { 0.34, 0.11 }, { 0, 0.11 } }, o:N(10, 7), varia(ouro, R(), R(), 0.16))
	end
	for i, c in { "#FF3E5C", "#3FE07A", "#4DA8FF", "#E05CFF", "#FF3E5C" } do
		local p = vec(-3 + i * 1.1, y + h + 0.5 + (i % 2) * 0.4, -1.4 + (i % 3) * 0.7)
		o:De("Glass0"):Cristal(p - Y * 0.5, unit(vec((i - 3) * 0.2, 1, -0.3)), 0.42, 1.1, cor(c), 6, R)
	end
	moedas(o, vec(-6.3, 1, -4.6), 5, 0.7)
	moedas(o, vec(5.8, 1, -4.9), 3, 0.7)
end

-- LIVRO DO BESTIÁRIO aberto num púlpito entalhado. As páginas escritas são as peças originais -------------------------------------------------------------------------
function T.livro(o)
	local R = o.R
	local roxo, ouro, papel = cor("#7A3FE0"), cor("#FFCB3D"), cor("#F1E4C2")
	palco(o, 14, 9, 11, 6.6, cor("#EDE8F7"))
	-- púlpito
	local pau = cor("#8A5530")
	o:De("Wood"):Torno(Em(0, 1.9, 2.5), { { 1.7, 0 }, { 1.7, 0.5 }, { 1.1, 0.9 }, { 0.8, 1.6 }, { 1.15, 2.4 }, { 0.7, 3.2 }, { 0.62, 6.4 }, { 1, 6.8 }, { 0, 7.4 } }, o:N(16, 9), function(t, a)
		return tom(pau, 0.1 * sin(a * 50) + t * 0.08)
	end)
	o:Viga("Wood", vec(0, 7.6, 2.5), vec(0, 8.8, 0.3), 1, 1, tom(pau, -0.12))
	for _, s in { -1, 1 } do
		o:Viga("Wood", vec(0, 3.4, 2.4), vec(s * 5.4, 4.4, 1.9), 0.7, 0.7, tom(pau, -0.06))
		o:Viga("Wood", vec(s * 5.4, 4.4, 2), vec(s * 5.6, 3.4, 0.7), 0.7, 0.8, pau)
	end
	local q = No(Em(0, 8.4, 0), 0, 0, 0, -20, 0, 0)
	-- capa em dois lados com cantoneiras
	for _, s in { -1, 1 } do
		o:De("Leather"):Caixa(No(q, s * 4.2, 0, 0.14, 0, s * -3, 0), 8.3, 10.9, 0.5, roxo, 0.16)
		for _, yy in { -1, 1 } do
			o:De("Foil"):Recorte(No(q, s * 7.5, yy * 4.7, -0.16, 0, 180, if s * yy > 0 then (if s > 0 then 0 else 180) else (if s > 0 then -90 else 90)), { { -0.8, -0.9 }, { -0.8, 0.9 }, { 0.9, 0.9 } }, 0.24, ouro)
		end
		-- miolo de folhas empilhadas
		for k = 0, o:N(6, 3) do
			local t = k / o:N(6, 3)
			o:De("Cardboard"):Caixa(No(q, s * (3.9 - t * 0.1), 0, -0.14 - t * 0.42, 0, s * -1.5, 0), 7.5 - t * 0.3, 9.9 - t * 0.2, 0.09, tom(papel, (k % 2) * -0.1), 0)
		end
	end
	o:De("Leather"):Tubo({ por(q, 0, -5.5, 0.34), por(q, 0, 5.5, 0.34) }, 0.86, tom(roxo, -0.16), { Lados = 9 })
	for i = -2, 2 do
		o:De("Foil"):Toro(No(q, 0, i * 2.1, 0.34), 0.9, 0.12, 14, 5, ouro)
	end
	-- fitas marcadoras
	for i, c in { "#FF4B5C", "#FFD23F" } do
		local x = 4.6 + i * 1
		local pts = Malha.Bezier(por(q, x, -4.8, -0.7), por(q, x, -6.4, -0.9), por(q, x + 0.4, -7.4, -0.2), por(q, x, -8.6 - i, -0.5), 6)
		o:De("Fabric"):Tubo(pts, 0.05, cor(c), { Lados = 4, Achata = 9, Cima = Z })
	end
	-- joia do alto e cristais flutuando dos lados
	o:De("Foil"):Torno(No(q, 0, 5.9, 0, 90, 0, 0), { { 0.9, -0.3 }, { 1, 0 }, { 0.7, 0.3 }, { 0, 0.3 } }, 12, ouro)
	o:De("Glass0"):Pedra(No(q, 0, 5.9, -0.3), 0.6, 0.6, 0.5, function(_, y)
		return tom(cor("#4DE8FF"), y * 0.3)
	end, 0, R, true)
	for _, s in { -1, 1 } do
		for i = 1, 3 do
			local p = vec(s * (6.2 + i * 0.5), 1 + i * 0.1, -2.2 + i * 1.3)
			o:De("Glass0.1"):Cristal(p, unit(vec(s * 0.24, 1, 0.1 * i)), 0.36 + i * 0.08, 1.4 + i * 0.9, cor(if s > 0 then "#B05CFF" else "#4DE8FF"), 6, R)
		end
		-- pena de escrever
		if s > 0 then
			o:De("Fabric"):Pena(por(q, 3.4, -5.1, -1.2), unit(por(q, 1, 1.4, -0.9) - q[1]), unit(-q[4]), 4.4, 1.1, 0.5, cor("#FFFFFF"), cor("#BFE8FF"), o:N(9, 5), cor("#4DA8FF"))
		end
	end
end

-- ALTAR DO RENASCER: escadaria, anel de pedras com runas e cristais. O vórtice é a peça original ------------------------------------------------------------------------
function T.altar(o)
	local R = o.R
	local c = { cor("#BDB2D6"), cor("#D3CBEA"), cor("#EFEAFB") }
	for k, w in { 30, 25, 20 } do
		local d = w * 0.62
		o:De("Marble"):Caixa(Em(0, k - 0.5, 0), w - 1, 1, d - 1, tom(c[k], -0.04), 0.1)
		for f = 0, 3 do
			local l, p = if f % 2 == 0 then w else d, if f % 2 == 0 then d else w
			o:Alvenaria("Marble", No(Em(0, k - 1, 0, 0, f * 90, 0), -l / 2 + 0.3, 0, p / 2 - 0.55), l - 0.6, 1, c[k], tom(c[k], -0.14), { Fora = 0.4, Alt = { 1, 1 }, Larg = { 2, 3.6 }, Treme = 0.05, Chanfro = 0.17 })
		end
	end
	-- aduelas do anel
	local n = 18
	local pedra = cor("#7A6AA6")
	local ARCO = { "#FF5C5C", "#FF9A3D", "#FFD84A", "#6CFF6A", "#4DE8FF", "#5C8BFF", "#B05CFF", "#FF6AD0", "#FFFFFF" }
	for i = 0, n - 1 do
		local a0, a1 = i / n * 2 * pi + 0.02, (i + 1) / n * 2 * pi - 0.02
		local fora = 11.6 + (if i % 2 == 0 then 0.5 else 0)
		local function P(a, r, z)
			return vec(sin(a) * r, 13.4 + cos(a) * r, z)
		end
		local z = 1.6 + (i % 2) * 0.16
		o:De("Slate"):Talha({ P(a1, 8.9, -z), P(a0, 8.9, -z), P(a1, fora, -z), P(a0, fora, -z), P(a1, 8.9, z), P(a0, 8.9, z), P(a1, fora, z), P(a0, fora, z) }, 0.3, varia(tom(pedra, (i % 2) * 0.1), R(), R(), 0.08))
		if i % 2 == 0 then
			local am = (a0 + a1) / 2
			for _, s in { -1, 1 } do
				local q = { P(am, 10.3, s * (z + 0.06)), vec(cos(am), -sin(am), 0) * -s, vec(sin(am), cos(am), 0), Z * s }
				local cc = cor(ARCO[i // 2 % #ARCO + 1])
				-- cada runa é um traçado diferente
				local tr = ({ { { -0.4, -0.8 }, { -0.4, 0.8 }, { 0.5, 0.2 }, { -0.4, -0.1 } }, { { -0.5, 0.8 }, { 0, 0 }, { 0.5, 0.8 }, { 0, 0 }, { 0, -0.9 } }, { { 0, -0.9 }, { 0.6, 0 }, { 0, 0.9 }, { -0.6, 0 }, { 0, -0.9 } } })[i // 2 % 3 + 1]
				local pts = {}
				for k, t in tr do
					pts[k] = por(q, t[1], t[2], 0.05)
				end
				o:De("Neon"):Tubo(pts, 0.14, cc, { Lados = 4 })
			end
		end
	end
	-- frisos dourados
	for _, z in { -1.9, 1.9 } do
		o:De("Foil"):Toro(Em(0, 13.4, z, 90, 0, 0), 8.8, 0.2, o:N(48, 24), 5, cor("#FFCB3D"))
	end
	o:De("Foil"):Recorte(Em(0, 25.8, 0), Malha.Estrela(8, 2.2, 1), 0.7, cor("#FFCB3D"), { Chanfro = 0.2 })
	-- cristais dos lados em base de rocha
	for _, s in { -1, 1 } do
		o:Rocha("Slate", vec(13.6 * s, 2.6, -0.6), 3.6, 1.6, 3, pedra, nil, 0.14)
		for i, k in { { 0, 7.6, 1.3, "#8FE8FF" }, { 1.9, 5, 0.95, "#FF9DE8" }, { -1.7, 4.4, 0.85, "#B89CFF" }, { 0.8, 3.4, 0.6, "#FFFFFF" } } do
			o:De("Glass0.1"):Cristal(vec((13.6 + k[1]) * s, 2.6, -0.8 + (i % 2) * 1.2), unit(vec(s * (0.1 + k[1] * 0.16), 1, (i % 2) * -0.3 + 0.1)), k[3], k[2], cor(k[4]), 6, R)
		end
	end
end

-- MOLDURA de quadro com postes torneados. P = { largura, altura, altura do pé }. O quadro escrito fica em z = 0 --------------------------------------------------------------------
function T.moldura(o)
	local w, h, pe = tonumber(o.P[1]) :: number, tonumber(o.P[2]) :: number, tonumber(o.P[3] or "4") :: number
	local ferro, ouro = cor("#3A4468"), cor("#FFD84A")
	local cy = pe + h / 2
	o:De("T_WoodPlanks"):Caixa(Em(0, cy, 0.32), w + 0.9, h + 0.9, 0.36, tom(NEUTRO, -0.3), 0.1)
	for _, s in { -1, 1 } do
		o:Tabua("T_WoodPlanks", Em(s * (w / 2 + 0.35), cy, -0.1, 0, 180, 0), 0.8, h + 1.4, 0.9, NEUTRO, { Veios = 2 })
		o:Tabua("T_WoodPlanks", Em(0, cy + s * (h / 2 + 0.35), -0.16, 0, 180, 90), 0.8, w + 1.6, 0.9, NEUTRO, { Veios = 3 })
		for _, y in { -1, 1 } do
			o:De("Foil"):Torno(Malha.Apoiar(vec(s * (w / 2 + 0.35), cy + y * (h / 2 + 0.35), -0.6), -Z), { { 0.5, 0 }, { 0.44, 0.22 }, { 0, 0.34 } }, 6, ouro)
		end
		o:De("Metal"):Torno(Em(s * (w / 2 - 0.4), 0, 0.5), { { 0.8, 0 }, { 0.74, 0.4 }, { 0.36, 0.7 }, { 0.3, max(1, pe - 0.4) }, { 0.5, pe - 0.2 }, { 0.3, pe }, { 0.3, pe + h + 1 }, { 0.56, pe + h + 1.2 }, { 0.44, pe + h + 1.7 }, { 0, pe + h + 2 } }, o:N(10, 7), function(t, a)
			return tom(ferro, 0.1 * sin(a * 31) + t * 0.12)
		end)
	end
end

-- PORTAL da base: dois troncos, travessa e lampiões. A placa escrita é a peça original (17.4 x 5.2 em y = 10.6) --------------------------------------------------------------------------
function T.portal(o)
	local R = o.R
	local pau, pau2 = cor("#8A5530"), cor("#6E4226")
	for _, s in { -1, 1 } do
		local x = 8.6 * s
		o:Tronco("Wood", { vec(x, 0, 0), vec(x + 0.1 * s, 5, 0), vec(x, 10, 0.05), vec(x, 14.6, 0) }, function(t)
			return 1.25 - 0.16 * t
		end, pau, { Lados = o:N(12, 8), Funda = 0.08, Raiz = 0.25, Torce = 0.3 })
		for i = 0, 6 do
			local a = i / 7 * 2 * pi + 0.3
			local k = 0.8 + R() * 0.35
			o:Rocha("Slate", vec(x + sin(a) * 1.75, 0.3 + R() * 0.3, cos(a) * 1.75), k, k * 0.8, k, cor("#A9A4AE"), if i % 3 == 0 then cor("#6FC44A") else nil, 0.15)
		end
		-- braçadeira na cor da base com rebites, e bandeirola
		o:De("T_Metal"):Torno(Em(x, 3.4, 0), { { 1.2, 0 }, { 1.42, 0.08 }, { 1.42, 1.1 }, { 1.2, 1.2 } }, o:N(16, 9), NEUTRO)
		for i = 0, 5 do
			local a = i / 6 * 2 * pi
			o:Prego(vec(x + sin(a) * 1.42, 4, cos(a) * 1.42), vec(sin(a), 0, cos(a)), 0.15)
		end
		o:De("T_Metal"):Torno(Em(x, 14.4, 0), { { 1.5, 0 }, { 1.62, 0.3 }, { 1.3, 1 }, { 0.5, 1.5 }, { 0.5, 1.7 }, { 0, 1.7 } }, o:N(16, 9), NEUTRO)
		o:De("Foil"):Bola(Em(x, 16.5, 0), 0.62, 0.62, 0.62, cor("#FFD84A"), { U = o:N(12, 8), V = o:N(8, 5) })
		do -- bandeirola de pano com dobras
			local pano = o:De("T_Fabric")
			local n = o:N(7, 4)
			local function dobra(sx, t)
				local y = 11.6 - t * (4.6 - (1 - abs(sx)) * 0.9)
				return vec(x + sx * 0.95, y, -1.42 - 0.22 * sin(t * 7 + sx * 1.6) * t - 0.1)
			end
			for i = 0, n - 1 do
				local t0, t1 = i / n, (i + 1) / n
				for k = -1, 0 do
					local a, b, c, d = dobra(k + 1, t1), dobra(k, t1), dobra(k, t0), dobra(k + 1, t0)
					local cc = tom(NEUTRO, -0.05 - 0.09 * ((i + k) % 2))
					pano:Quad(a, b, c, d, cc)
					pano:Quad(d + Z * 0.05, c + Z * 0.05, b + Z * 0.05, a + Z * 0.05, tom(cc, -0.12))
				end
			end
			o:De("Wood"):Tubo({ vec(x - 1.3, 11.65, -1.5), vec(x + 1.3, 11.65, -1.5) }, 0.12, cor("#7A4E2E"), { Lados = 6 })
		end
		o:De("Foil"):Recorte(Em(x, 10, -1.6, 0, 180, 0), Malha.Estrela(5, 0.5, 0.22), 0.1, cor("#FFD84A"))
		-- lampião
		o:De("Metal"):Tubo(Malha.Suave({ vec(x + s * 0.9, 7.4, 0), vec(x + s * 2, 8.2, 0), vec(x + s * 2.4, 7.4, 0) }, 3), 0.12, cor("#3B3F48"), { Lados = 5 })
		o:De("Metal"):Cone(vec(x + s * 2.4, 6.9, 0), Y, 0.66, 0.6, cor("#3B3F48"), nil, 7)
		o:De("Neon"):Bola(Em(x + s * 2.4, 6.5, 0), 0.4, 0.5, 0.4, cor("#FFE9A6"), { U = 8, V = 6 })
		o:De("Metal"):Torno(Em(x + s * 2.4, 5.8, 0), { { 0, 0 }, { 0.5, 0.1 }, { 0.5, 0.24 }, { 0, 0.26 } }, 7, cor("#3B3F48"))
	end
	-- travessas em volta da placa e correntes
	for _, y in { 13.9, 7.3 } do
		o:Tronco("Wood", { vec(-10.6, y, 0), vec(0, y + 0.1, 0.05), vec(10.6, y, 0) }, function(t)
			return 0.62 + 0.1 * abs(t - 0.5)
		end, pau2, { Lados = 9, Cima = Y, Funda = 0.07 })
	end
	for _, z in { 0, 180 } do
		o:Moldura("T_WoodPlanks", No(Em(0, 10.6, 0, 0, z, 0), 0, 0, 0.5), 17.2, 5, 0.6, 0.5, NEUTRO)
	end
	for _, x in { -6, 6 } do
		for i = 0, 2 do
			o:De("Metal"):Toro(Em(x, 13.7 - i * 0.42, 0, 90, i * 90, 0), 0.28, 0.08, 10, 5, cor("#5A606E"))
		end
	end
	-- trepadeira florida num dos lados
	local g = o:De("Grass")
	local pts = {}
	for i = 0, o:N(26, 12) do
		local t = i / o:N(26, 12)
		pts[i + 1] = vec(-8.6 + sin(t * 15) * 1.36, t * 13.4, cos(t * 15) * 1.36)
	end
	g:Tubo(pts, 0.12, cor("#3E8A34"), { Lados = 4, Fecha = false })
	for i = 2, #pts do
		local fora = unit(vec(pts[i].x + 8.6, 0.2, pts[i].z))
		for _, s in { -1, 1 } do
			g:Lasca(pts[i], unit(cross(fora, Y) * s - Y * 0.3), fora, 0.95, 0.7, 0.14, 0.2, cor("#2E8A2C"), cor("#84D94A"), true)
		end
		if i % 3 == 0 then
			o:Flor(pts[i] + fora * 0.24, fora, 0.46, 5, cor(if i % 2 == 0 then "#FF8AC2" else "#FFFFFF"), cor("#FFD23F"))
		end
	end
end

-- PISO DO TREINO: placas de borracha com moldura e tapete. 18.4 x 41, centro na origem, topo em y = 0.4 -----------------------------------------------------------------------------------------
function T.pisotreino(o)
	local R = o.R
	o:De("Rubber"):Caixa(Em(0, 0, 0), 18.2, 0.7, 40.8, cor("#4A5270"), 0.12)
	local nx, nz = 3, 7
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			local c = if (i + j) % 2 == 0 then cor("#C9CFDC") else cor("#AEB7C9")
			local q = Em(-5.6 + i * 5.6, 0.3, -16.9 + j * 5.63)
			o:De("Rubber"):Caixa(q, 5.5, 0.36, 5.53, c, 0.14)
			if o.Q >= 2 then
				-- ressaltos antiderrapantes
				for a = 0, 3 do
					for b = 0, 3 do
						o:De("Rubber"):Torno(No(q, -1.95 + a * 1.3, 0.17, -1.95 + b * 1.3), { { 0.34, 0 }, { 0.28, 0.07 }, { 0, 0.08 } }, 6, tom(c, 0.14))
					end
				end
			end
		end
	end
	for _, s in { -1, 1 } do
		o:De("Metal"):Caixa(Em(s * 8.9, 0.24, 0), 0.6, 0.6, 41, cor("#FFD34D"), 0.12)
		o:De("Metal"):Caixa(Em(0, 0.24, s * 20.2), 18.4, 0.6, 0.6, cor("#FFD34D"), 0.12)
	end
	-- tapete tingido com franja (12 x 17, afastado para +Z do quadro, z = 5.8)
	local q = Em(0, 0.5, 5.8)
	o:De("T_Fabric"):Caixa(q, 12, 0.22, 17, tom(NEUTRO, -0.1), 0.06)
	o:De("Fabric"):Caixa(No(q, 0, 0.06, 0), 10.4, 0.22, 15.4, cor("#FFF6E0"), 0.05)
	for k = 0, 3 do
		local a = No(q, (if k % 2 == 0 then -1 else 1) * 3.9, 0.17, (if k < 2 then -1 else 1) * 6.4, -90, 0, 0)
		o:De("T_Fabric"):Recorte(a, Malha.Estrela(4, 0.9, 0.34), 0.06, NEUTRO, { SemFundo = true })
	end
	o:De("T_Fabric"):Torno(No(q, 0, 0.17, 0), { { 4.4, 0 }, { 4.3, 0.05 }, { 3.9, 0.05 }, { 3.8, 0 } }, o:N(36, 18), NEUTRO)
	for i = 0, o:N(30, 12) do
		for _, s in { -1, 1 } do
			o:De("Fabric"):Lasca(por(q, -5.8 + i / o:N(30, 12) * 11.6, 0.02, s * 8.4), Z * s, Y, 0.9, 0.24, 0.05, 0, cor("#FFF6E0"), cor("#E6D8B8"), true)
		end
	end
	return R
end

-- TRANCA: pedestal com engrenagem e cadeado. O botão aceso é a peça original (y = 4)
function T.tranca(o)
	local aco = cor("#4A526A")
	local m = o:De("Metal")
	m:Torno(Base, { { 1.9, 0 }, { 1.9, 0.4 }, { 1.5, 0.7 }, { 1.3, 1 }, { 1.2, 2.6 }, { 1.5, 2.9 }, { 1.6, 3.5 }, { 1.4, 3.7 }, { 0, 3.7 } }, o:N(16, 9), function(t, a)
		return tom(aco, 0.08 * sin(a * 25) + t * 0.1)
	end)
	m:Torno(Em(0, 3.1, 0), { { 1.62, -0.2 }, { 1.72, -0.1 }, { 1.72, 0.2 }, { 1.62, 0.3 } }, o:N(16, 9), function(_, a)
		return if floor(a * 16 + 0.01) % 2 == 0 then cor("#FFD34D") else cor("#2B2D33")
	end)
	for _, s in { 0, 180 } do
		local q = No(Em(0, 1.8, 0, 0, s, 0), 0, 0, 1.36)
		o:De("Foil"):Recorte(No(q, 0, -0.2, 0), { { -0.7, -0.6 }, { 0.7, -0.6 }, { 0.7, 0.4 }, { -0.7, 0.4 } }, 0.4, cor("#FFCB3D"), { Chanfro = 0.1 })
		m:Tubo(Malha.Suave({ por(q, -0.42, 0.2, 0), por(q, -0.4, 0.8, 0), por(q, 0, 1.05, 0), por(q, 0.4, 0.8, 0), por(q, 0.42, 0.2, 0) }, 3), 0.12, cor("#D8DEE8"), { Lados = 6 })
		m:Torno(No(q, 0, -0.1, 0.2, 90, 0, 0), { { 0.17, 0 }, { 0, 0.02 } }, 8, cor("#2B2D33"))
	end
	for i = 0, 5 do
		local a = i / 6 * 2 * pi
		o:Prego(vec(sin(a) * 1.65, 0.42, cos(a) * 1.65), Y, 0.18)
	end
end

-- VAGA: caminha de palha com moldura de madeira. 7.2 x 7.2, topo da moldura em y = 0.4 ----------------------------------------------------------------------------------------------------------------
function T.vaga(o, v)
	local R = o.R
	local pau, palha = cor("#B87A40"), cor("#EFC95C")
	for f = 0, 3 do
		o:Tabua("WoodPlanks", No(Em(0, 0.2, 0, 0, f * 90, 0), 0, 0, 3.35, -90, 0, 90), 0.55, 7.3, 0.46, pau, { Veios = 1, Pregos = 0.3, Cabeca = 0.12 })
	end
	local m = o:De("Fabric")
	m:Torno(Em(0, 0, 0, 0, 45, 0), { { 4.5, 0.02 }, { 4.1, 0.26 }, { 0, 0.34 } }, 4, tom(palha, -0.14))
	for i = 1, o:N(34, 10) do
		local x, z = (R() - 0.5) * 6.2, (R() - 0.5) * 6.2
		local a = R() * 2 * pi
		local d = unit(vec(sin(a), 0.12 + R() * 0.24, cos(a)))
		m:Lasca(vec(x, 0.26 + R() * 0.12, z), d, unit(Y - d * d.y), 1.2 + R() * 1, 0.24, 0.07, 0.02, varia(tom(palha, -0.06), R(), R(), 0.14), varia(tom(palha, 0.26), R(), R(), 0.12), true)
	end
end

-- ESPUMA: cordão de bolhas que lambe a pedra. 8 ao longo de X, linha d'água em y = 0. Paleta: cor, "neon" para acender -------------------------------------------
function T.espuma(o, v)
	local R = o.R
	local c = o:Cor(1, "#FFFFFF")
	local m = o:De(if o.C[2] == "neon" then "Neon" else "SmoothPlastic")
	local n = o:N(9, 5)
	for i = 0, n - 1 do
		local t = (i + 0.5) / n
		local x = (t - 0.5) * 8.4
		local gordo = 0.55 + sin(t * pi) * 0.5 + R() * 0.35
		local z = sin(t * 5 + v * 2) * 0.35 + (R() - 0.5) * 0.4
		m:Bola(Em(x, -0.06, z, 0, R() * 360, 0), gordo, 0.34 + R() * 0.22, gordo * (0.7 + R() * 0.3), varia(c, R(), R(), 0.06), { U = o:N(7, 6), V = o:N(3, 2), De = -8 })
	end
	for i = 1, o:N(5, 1) do
		local x, z = (R() - 0.5) * 8.6, -0.9 - R() * 1.1
		local r = 0.16 + R() * 0.22
		m:Bola(Em(x, -0.02, z), r, r * 0.7, r, c, { U = 5, V = 2, De = 0 })
	end
end

-- DUNA: montinho de areia riscado pelo vento. ~11 x 6. Variante 2 tem capim; 3, conchinhas ----------------------------------------------------------------------------
function T.duna(o, v)
	local R = o.R
	local areia, sombra = cor("#F8E2A4"), cor("#DDBB70")
	local m = o:De("Sand")
	local nx, nz = o:N(16, 8), o:N(10, 5)
	local L, F = 5.6, 3.1
	local fase = v * 1.7
	local function alt(u, w)
		local r = (u / 1) ^ 2 + (w / 1) ^ 2
		if r >= 1 then
			return -0.02
		end
		local k = (1 - r) ^ 1.4
		return k * (0.95 + 0.3 * sin(u * 2 + fase)) + k * 0.09 * sin(u * 15 + w * 5 + fase)
	end
	local function ponto(i, j)
		-- grade redonda: aperta as pontas para a borda sair oval
		local u, w = i / nx * 2 - 1, j / nz * 2 - 1
		local uu, ww = u * math.sqrt(1 - w * w / 2), w * math.sqrt(1 - u * u / 2)
		local h = alt(uu, ww)
		return vec(uu * L, h, ww * F), h
	end
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			local a, ha = ponto(i, j)
			local b = ponto(i, j + 1)
			local c, hc = ponto(i + 1, j + 1)
			local d = ponto(i + 1, j)
			local risco = sin((i + 0.5) / nx * 26 + (j + 0.5) / nz * 6 + fase)
			local k = mistura(sombra, areia, 0.45 + 0.35 * (ha + hc) * 0.5 + risco * 0.2)
			m:Quad(a, b, c, d, varia(k, R(), R(), 0.05))
		end
	end
	if v == 2 then
		for i = 1, o:N(4, 2) do
			o:Capim("Grass", vec((R() - 0.5) * 5, 0.4, (R() - 0.5) * 2), 0.5, 1.7, 0.17, o:N(8, 4), cor("#7FA04A"), cor("#DDE08A"))
		end
	elseif v == 3 then
		for i = 1, o:N(5, 2) do
			local a = R() * 2 * pi
			o:Rocha("Slate", vec(sin(a) * (3 + R() * 2.4), 0.1, cos(a) * (1.8 + R())), 0.3 + R() * 0.3, 0.2, 0.28 + R() * 0.2, varia(cor("#CDBFAE"), R(), R(), 0.2), nil, 0.2)
		end
	end
end

return T
