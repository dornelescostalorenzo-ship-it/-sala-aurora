--!native
--!nonstrict
-- Construções e tralhas da fazenda: cerca, feno, barril, caixote, poste, espantalho, celeiro, casa, silo, moinho, trator, nuvem.
local Malha = require(script.Parent.Parent.Malha)
local Obra = require(script.Parent.Obra)
local Tinta = Malha.Tinta

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, max, min, floor, abs, rad = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs, math.rad
local tom, varia, cor, mistura = Tinta.Tom, Tinta.Varia, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local No, Em, por, Base = Obra.No, Obra.Em, Malha.Por, Obra.Base

local T = {}

-- CERCA: um painel de mourão a mourão, comprimento em X. P = { comprimento, altura }. A cor vem da peça original -------------
-- (o mourão é outro tipo, para cada um receber a cor do nível do cercado)
function T.cerca(o, v)
	local L, h = tonumber(o.P[1] or "13") :: number, tonumber(o.P[2] or "4.6") :: number
	local c = o:Cor(1, "#D07A30")
	local mat = o.C[2] or "WoodPlanks"
	for _, y in { h - 0.35, h * 0.55, 1 } do
		o:Tabua(mat, Em(0, y + (o.R() - 0.5) * 0.12, -0.12, 0, 180, 90 + (o.R() - 0.5) * 1.6), 0.86, L + 0.5, 0.42, c, { Veios = 3, Treme = 0.07, Pregos = 0.75, Cabeca = 0.11 })
	end
	-- travas em X por trás
	local a = math.deg(math.atan2(h - 1.7, L - 1))
	local comp = math.sqrt((L - 1) ^ 2 + (h - 1.7) ^ 2)
	o:Tabua(mat, Em(0, h * 0.5, 0.3, 0, 180, 90 + a), 0.62, comp, 0.3, tom(c, -0.1), { Veios = 2, Treme = 0.05 })
	o:Tabua(mat, Em(0, h * 0.5, 0.52, 0, 180, 90 - a), 0.62, comp, 0.3, tom(c, -0.14), { Veios = 2, Treme = 0.05 })
	if o.Q >= 2 and o.C[3] ~= "limpa" then
		o:Capim("Grass", vec(-L * 0.28, 0, -0.3), 0.8, 1.2, 0.22, 8, cor("#3C9A30"), cor("#8FE04A"))
		o:Capim("Grass", vec(L * 0.22, 0, 0.2), 0.7, 1, 0.22, 7, cor("#3C9A30"), cor("#8FE04A"))
	end
end
function T.mourao(o, v)
	local h = tonumber(o.P[1] or "5.3") :: number
	local c = o:Cor(1, "#6B4332")
	local mat = o.C[2] or "Wood"
	o:Tronco(mat, { vec(0, -0.3, 0), vec(0.03, h * 0.3, 0), vec(-0.03, h * 0.7, 0.02), vec(0, h, 0) }, function(t)
		return 0.78 - 0.08 * t
	end, c, { Lados = o:N(10, 6), Funda = 0.07, Torce = 0.2, Raiz = 0.12 })
	-- amarras de corda
	for _, y in { h * 0.62, h * 0.7 } do
		o:De("Fabric"):Toro(Em(0, y, 0), 0.76, 0.13, o:N(14, 8), 5, function(a)
			return tom(cor("#D9B878"), if floor(a * 14) % 2 == 0 then 0.1 else -0.18)
		end)
	end
end

-- FENO: fardo com palha espetada e duas cordas ----------------------------------------------------------------------------------
function T.feno(o, v)
	local R = o.R
	local c = o:Cor(1, "#EDBE45")
	local m = o:De("Fabric")
	m:Talha(Malha.Cantos(Em(0, 1.5, 0), 4.7, 2.75, 3.1, 0.16, R), 0.42, tom(c, -0.12))
	local n = o:N(230, 80)
	for i = 1, n do
		-- sorteia um ponto numa das cinco faces à vista
		local f = i % 5
		local a, b = R() - 0.5, R() - 0.5
		local p, nn
		if f == 0 then
			p, nn = vec(a * 4.6, 2.88, b * 3), Y
		elseif f == 1 or f == 2 then
			local s = if f == 1 then 1 else -1
			p, nn = vec(a * 4.6, 1.5 + b * 2.6, 1.55 * s), Z * s
		else
			local s = if f == 3 then 1 else -1
			p, nn = vec(2.35 * s, 1.5 + b * 2.6, a * 3), X * s
		end
		local lado = if f < 3 then X else Z
		local d = unit(lado * (if R() < 0.5 then 1 else -1) + nn * (0.16 + R() * 0.3) + Y * ((R() - 0.5) * 0.7))
		local perp = unit(nn - d * dot(nn, d))
		m:Lasca(p, d, perp, 0.8 + R() * 0.9, 0.13 + R() * 0.08, 0.08, 0.12, varia(tom(c, -0.1), R(), R(), 0.16), varia(tom(c, 0.24), R(), R(), 0.14), true)
	end
	for _, x in { -1.25, 1.25 } do
		local pts = {}
		for i = 0, 20 do
			local a = i / 20 * 2 * pi
			local k = 1 / max(abs(cos(a)), abs(sin(a))) ^ 0.82
			pts[i + 1] = vec(x, 1.5 + sin(a) * 1.44 * k * 0.98, cos(a) * 1.62 * k * 0.98)
		end
		o:Corda("Fabric", pts, 0.13, cor("#C8503F"), cor("#8E2F26"), 6)
	end
	for i = 1, o:N(9, 3) do
		local a = R() * 6.28
		m:Lasca(vec(sin(a) * 3, 0.05, cos(a) * 2.3), unit(vec(R() - 0.5, 0, R() - 0.5)), Y, 1.2, 0.14, 0.06, 0, c, tom(c, 0.3), true)
	end
end

-- BARRIL: aduelas curvas, aros com rebites e tampa. Paleta: madeira, aro ---------------------------------------------------------
function T.barril(o, v)
	local R = o.R
	local c, ferro = o:Cor(1, "#B0703A"), o:Cor(2, "#4A4E57")
	local m = o:De("Wood")
	local n = o:N(14, 10)
	local function raio(t)
		return 1.28 + 0.3 * sin(t * pi)
	end
	local passos = o:N(6, 3)
	for i = 0, n - 1 do
		local a0, a1 = i / n * 2 * pi + 0.02, (i + 1) / n * 2 * pi - 0.02
		local s = varia(tom(c, if i % 2 == 0 then 0.04 else -0.08), R(), R(), 0.12)
		for k = 0, passos - 1 do
			local t0, t1 = k / passos, (k + 1) / passos
			local r0, r1 = raio(t0), raio(t1)
			local function P(a, t, r)
				return vec(sin(a) * r, t * 4, cos(a) * r)
			end
			m:Quad(P(a0, t0, r0), P(a1, t0, r0), P(a1, t1, r1), P(a0, t1, r1), s, tom(s, 0.05))
			-- fresta
			m:Quad(P(a1, t0, r0), P(a1 + 0.04, t0, r0 * 0.97), P(a1 + 0.04, t1, r1 * 0.97), P(a1, t1, r1), tom(c, -0.45))
		end
		-- beirada
		local function E(a, r, y)
			return vec(sin(a) * r, y, cos(a) * r)
		end
		m:Quad(E(a0, 1.28, 4), E(a1, 1.28, 4), E(a1, 1.1, 4), E(a0, 1.1, 4), tom(s, 0.2))
		m:Quad(E(a0, 1.1, 4), E(a1, 1.1, 4), E(a1, 1.1, 3.76), E(a0, 1.1, 3.76), tom(s, -0.2))
	end
	-- tampa de tábuas
	for i = -2, 2 do
		local x = i * 0.44
		local w = math.sqrt(max(0.01, 1.12 ^ 2 - x * x)) * 2
		o:Tabua("Wood", Em(x, 3.72, 0, -90, 0, 0), 0.42, w, 0.14, tom(c, 0.12), { Veios = 1, Treme = 0.02 })
	end
	local f = o:De("Metal")
	for _, t in { 0.1, 0.32, 0.68, 0.9 } do
		local r = raio(t)
		f:Torno(Em(0, t * 4, 0), { { r - 0.02, -0.2 }, { r + 0.09, -0.17 }, { r + 0.09, 0.17 }, { r - 0.02, 0.2 } }, n * 2, function(_, a)
			return tom(ferro, 0.1 * sin(a * 12.6))
		end)
		for i = 0, 3 do
			local a = i / 4 * 2 * pi + t * 3
			o:Prego(vec(sin(a) * (r + 0.09), t * 4, cos(a) * (r + 0.09)), vec(sin(a), 0, cos(a)), 0.1)
		end
	end
end

-- CAIXOTE: ripas com moldura, trava e cantoneiras. Paleta: madeira ----------------------------------------------------------------
function T.caixote(o, v)
	local R = o.R
	local c = o:Cor(1, "#C98A4B")
	o:De("WoodPlanks"):Caixa(Em(0, 2, 0), 3.5, 3.6, 3.5, tom(c, -0.35), 0.05)
	for f = 0, 3 do
		local q = Em(0, 2, 0, 0, f * 90, 0)
		for i = 0, o:N(4, 3) - 1 do
			local n = o:N(4, 3)
			o:Tabua("WoodPlanks", No(q, -1.55 + (i + 0.5) * 3.1 / n, 0, 1.8), 3.1 / n - 0.06, 3.3, 0.14, c, { Veios = 1, Sem = { ["Z-"] = true } })
		end
		o:Tabua("WoodPlanks", No(q, 0, 0, 1.92, 0, 0, if (f + v) % 2 == 0 then 43 else -43), 0.62, 4.2, 0.16, tom(c, -0.06), { Veios = 1, Sem = { ["Z-"] = true } })
		for _, s in { -1, 1 } do
			o:Tabua("WoodPlanks", No(q, 0, s * 1.72, 1.98, 0, 0, 90), 0.62, 4.06, 0.24, tom(c, -0.16), { Veios = 1, Pregos = 0.3, Sem = { ["Z-"] = true } })
		end
		o:Tabua("WoodPlanks", No(q, 1.8, 0, 1.98), 0.5, 2.9, 0.22, tom(c, -0.12), { Veios = 1, Sem = { ["Z-"] = true } })
	end
	for i = 0, 4 do
		o:Tabua("WoodPlanks", Em(-1.52 + i * 0.76, 3.98, 0, -90, 0, 0), 0.72, 4, 0.18, tom(c, 0.05), { Veios = 2 })
	end
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			o:De("Metal"):Caixa(Em(x * 1.92, 3.86, z * 1.92), 0.52, 0.5, 0.52, cor("#5A606E"), 0.08)
		end
	end
end

-- POSTE de ferro com dois lampiões (a luz fica nas peças originais). -------------------------------------------------------------------
function T.poste(o, v)
	local ferro = o:Cor(1, "#424A60")
	local m = o:De("Metal")
	m:Torno(Base, { { 1.15, 0 }, { 1.15, 0.35 }, { 0.8, 0.55 }, { 0.86, 1 }, { 0.5, 1.4 }, { 0.42, 2.2 }, { 0.56, 2.4 }, { 0.36, 2.65 }, { 0.3, 6 }, { 0.42, 6.15 }, { 0.42, 6.4 }, { 0.28, 6.55 }, { 0.24, 10.6 }, { 0.4, 10.8 }, { 0.4, 11.05 }, { 0.16, 11.3 }, { 0.24, 11.6 }, { 0, 12.1 } }, o:N(12, 8), function(t, a)
		return tom(ferro, 0.12 * sin(a * 25) + t * 0.08)
	end)
	for _, s in { -1, 1 } do
		-- braço em voluta
		m:Tubo(Malha.Suave({ vec(0, 9.6, 0), vec(s * 0.8, 10.7, 0), vec(s * 1.6, 11, 0), vec(s * 1.9, 10.6, 0), vec(s * 1.4, 10.45, 0) }, o:N(5, 2)), 0.12, tom(ferro, 0.08), { Lados = 6 })
		m:Tubo(Malha.Suave({ vec(0, 10.9, 0), vec(s * 0.5, 11.3, 0), vec(s * 0.8, 11, 0), vec(s * 0.55, 10.8, 0) }, 3), 0.08, ferro, { Lados = 5 })
		-- gaiola do lampião em volta da peça acesa
		local q = Em(s * 1.4, 9.6, 0)
		m:Torno(No(q, 0, 0.78, 0), { { 0.92, 0 }, { 0.98, 0.1 }, { 0.5, 0.52 }, { 0.16, 0.66 }, { 0.12, 0.95 } }, 6, ferro)
		m:Torno(No(q, 0, -1.02, 0), { { 0, 0 }, { 0.5, 0 }, { 0.82, 0.16 }, { 0.82, 0.26 }, { 0, 0.27 } }, 6, tom(ferro, -0.1))
		for k = 0, 5 do
			local a = k / 6 * 2 * pi
			m:Tubo({ por(q, sin(a) * 0.76, -0.8, cos(a) * 0.76), por(q, sin(a) * 0.86, 0.82, cos(a) * 0.86) }, 0.06, tom(ferro, 0.14), { Lados = 4, Fecha = false })
		end
	end
	o:De("Slate"):Torno(Em(0, -0.2, 0), { { 1.6, 0 }, { 1.55, 0.35 }, { 1.2, 0.42 } }, 8, cor("#8C93A6"))
end

-- ESPANTALHO ------------------------------------------------------------------------------------------------------------------------------
function T.espantalho(o, v)
	local R = o.R
	local pau, camisa, palha = cor("#8A5A33"), o:Cor(1, "#3F7FD8"), cor("#EBC04E")
	o:Tronco("Wood", { vec(0, -0.4, 0), vec(0, 4, 0), vec(0, 8.6, 0) }, function()
		return 0.36
	end, pau, { Lados = 7 })
	o:Tronco("Wood", { vec(-4.3, 6.7, 0), vec(0, 6.6, 0), vec(4.3, 6.8, 0) }, function()
		return 0.27
	end, pau, { Lados = 7, Cima = Y })
	local p = o:De("Fabric")
	-- camisa com barra rasgada
	local lados = o:N(16, 10)
	p:Torno(Em(0, 0, 0), { { 1.45, 3.3 }, { 1.2, 4 }, { 1.15, 5.4 }, { 1.36, 6.5 }, { 1.1, 7.2 }, { 0.5, 7.6 } }, lados, function(t, a)
		return tom(camisa, 0.12 * sin(a * 38) - 0.08 + t * 0.1)
	end, {
		Achata = 1.12,
		Treme = function(i, j)
			return if i == 1 then 1 + (j % 2) * 0.22 else 1
		end,
	})
	for _, s in { -1, 1 } do
		p:Tubo({ vec(s * 0.8, 6.8, 0), vec(s * 2, 6.7, 0), vec(s * 3.3, 6.65, 0) }, { 0.78, 0.66, 0.84 }, function(t, a)
			return tom(camisa, 0.12 * sin(a * 25) - 0.04)
		end, { Lados = o:N(10, 7) })
		for i = 1, o:N(16, 8) do
			local a = i * 2.4
			p:Lasca(vec(s * 3.2, 6.65 + cos(a) * 0.45, sin(a) * 0.45), unit(vec(s, cos(a) * 0.5 - 0.1, sin(a) * 0.5)), unit(vec(0, cos(a), sin(a)) - vec(s, 0, 0) * 0.3), 1.2 + R() * 0.6, 0.2, 0.08, 0.1, tom(palha, -0.1), tom(palha, 0.25), true)
		end
		-- suspensório e botões
		p:Tubo({ vec(s * 0.7, 7.3, -0.75), vec(s * 0.62, 6, -1.3), vec(s * 0.6, 3.8, -1.32) }, 0.14, cor("#8A4A2A"), { Lados = 4, Achata = 1.8 })
	end
	for _, r in { { -0.5, 4.6, "#FFD34D" }, { 0.42, 5.7, "#E2503F" } } do
		o:Tabua("Fabric", Em(r[1], r[2], -1.36, 0, 180, 12), 0.8, 0.7, 0.1, cor(r[3]), { Veios = 0 })
	end
	for i = 1, o:N(20, 9) do
		local a = i * 2.4
		p:Lasca(vec(sin(a) * 1.1, 3.5, cos(a) * 1), unit(vec(sin(a) * 0.3, -1, cos(a) * 0.3)), unit(vec(sin(a), 0.3, cos(a))), 1.1 + R() * 0.7, 0.22, 0.08, 0.1, tom(palha, -0.12), tom(palha, 0.2), true)
	end
	-- cabeça de saco costurado
	local saco = cor("#E8C78E")
	p:Bola(Em(0, 8.85, 0), 1.32, 1.36, 1.24, function(x, y)
		return tom(saco, 0.08 * sin(x * 14 + y * 9) + y * 0.08)
	end, { U = o:N(18, 10), V = o:N(12, 7) })
	local traco = cor("#3A2618")
	for _, s in { -1, 1 } do
		-- olhos de botão
		p:Torno(Malha.Apoiar(vec(s * 0.46, 9.1, -1.16), unit(vec(s * 0.3, 0.1, -1))), { { 0.26, -0.05 }, { 0.26, 0.09 }, { 0.17, 0.09 }, { 0.15, 0.05 }, { 0, 0.05 } }, 9, cor("#2A2530"))
		p:Bola(Em(s * 0.86, 8.5, -0.92), 0.26, 0.2, 0.1, cor("#F08A6A"), { U = 7, V = 4 })
	end
	local boca = {}
	for i = 0, 8 do
		local t = i / 8 * 2 - 1
		boca[i + 1] = vec(t * 0.66, 8.4 + t * t * 0.26, -1.18 + t * t * 0.24)
	end
	p:Tubo(boca, 0.05, traco, { Lados = 4 })
	for i = 2, 8 do
		p:Caixa(Em(boca[i].x, boca[i].y, boca[i].z - 0.02), 0.06, 0.26, 0.06, traco, 0)
	end
	p:Cone(vec(0, 8.82, -1.2), -Z, 0.17, 0.7, cor("#FF8A2B"), cor("#FFB05A"), 6)
	-- chapéu de palha
	p:Torno(Em(0, 9.75, 0, 4, 0, -5), { { 1.2, -0.1 }, { 2.5, -0.26 }, { 2.62, -0.08 }, { 1.32, 0.12 }, { 1.24, 1.1 }, { 0.92, 1.5 }, { 0, 1.56 } }, o:N(22, 12), function(t, a, i)
		return tom(cor("#E3B44C"), (if i % 2 == 0 then 0.1 else -0.1) + 0.08 * sin(a * 69))
	end, {
		Treme = function(i, j)
			return if i == 2 or i == 3 then 1 + 0.06 * sin(j * 1.9) else 1
		end,
	})
	p:Torno(Em(0, 9.95, 0, 4, 0, -5), { { 1.33, 0 }, { 1.38, 0.2 }, { 1.3, 0.44 } }, 16, cor("#C8402F"))
	-- corvo no braço
	local k = No(Base, 3.4, 7.5, 0, 0, -30, 0)
	local preto = cor("#2B2833")
	p:Bola(No(k, 0, 0.3, 0, 24, 0, 0), 0.42, 0.42, 0.72, tom(preto, 0.06), { U = 10, V = 7 })
	p:Bola(No(k, 0, 0.86, -0.5), 0.34, 0.33, 0.36, preto, { U = 9, V = 6 })
	p:Cone(por(k, 0, 0.84, -0.78), -k[4], 0.13, 0.5, cor("#F0A52E"), cor("#FFC95A"), 5)
	for _, s in { -1, 1 } do
		p:Bola(No(k, s * 0.25, 0.96, -0.68), 0.09, 0.09, 0.06, cor("#FFFFFF"), { U = 6, V = 4 })
		p:Pena(por(k, s * 0.36, 0.42, -0.2), unit(k[4] - Y * 0.24), k[2] * s, 1.2, 0.5, 0, preto, tom(preto, 0.16), 4)
	end
end

-- PORTA de tábuas com travas em Z; q no centro, frente +Z
local function porta(o, q, larg, alt, c, moldura, espelha)
	local n = max(3, floor(larg / 1.3))
	for i = 0, n - 1 do
		o:Tabua("WoodPlanks", No(q, -larg / 2 + (i + 0.5) * larg / n, 0, 0), larg / n - 0.05, alt, 0.36, c, { Veios = 2, Sem = { ["Z-"] = true } })
	end
	local e = min(0.9, larg * 0.14)
	for _, y in { -alt / 2 + e * 0.6, 0, alt / 2 - e * 0.6 } do
		o:Tabua("WoodPlanks", No(q, 0, y, 0.24, 0, 0, 90), e, larg, 0.26, moldura, { Veios = 1, Pregos = 0.4, Sem = { ["Z-"] = true } })
	end
	for _, s in { -1, 1 } do
		o:Tabua("WoodPlanks", No(q, s * (larg / 2 - e / 2), 0, 0.22), e, alt, 0.24, moldura, { Veios = 1, Sem = { ["Z-"] = true } })
		local a = math.deg(math.atan2(larg - e, alt / 2 - e))
		o:Tabua("WoodPlanks", No(q, 0, s * alt / 4, 0.2, 0, 0, (if espelha then -a else a) * s), e * 0.86, math.sqrt((larg - e) ^ 2 + (alt / 2 - e) ^ 2), 0.22, moldura, { Veios = 1, Sem = { ["Z-"] = true } })
	end
	-- dobradiças e puxador
	local f = o:De("Metal")
	local lado = if espelha then 1 else -1
	for _, y in { -alt * 0.34, alt * 0.34 } do
		f:Recorte(No(q, lado * larg * 0.28, y, 0.42), { { -larg * 0.22, -0.2 }, { larg * 0.14, -0.14 }, { larg * 0.2, 0 }, { larg * 0.14, 0.14 }, { -larg * 0.22, 0.2 } }, 0.12, cor("#3B3F48"), { SemFundo = true })
	end
	f:Toro(No(q, -lado * (larg / 2 - e * 1.1), -alt * 0.04, 0.52, 90, 0, 0), 0.3, 0.07, 10, 5, cor("#E0B040"))
end

-- JANELA com vidro, moldura, peitoril e jardineira. q no centro, frente +Z
local function janela(o, q, larg, alt, moldura, vidro, jardineira)
	o:De("Glass0"):Caixa(No(q, 0, 0, 0.02), larg, alt, 0.12, vidro, 0.02)
	o:De("Glass0"):Quad(por(q, -larg * 0.4, -alt * 0.1, 0.1), por(q, -larg * 0.2, -alt * 0.3, 0.1), por(q, larg * 0.36, alt * 0.36, 0.1), por(q, larg * 0.12, alt * 0.42, 0.1), tom(vidro, 0.55))
	o:Moldura("WoodPlanks", No(q, 0, 0, 0.14), larg, alt, larg * 0.12, 0.34, moldura, { Travessas = { 0 }, Longarinas = { 0 } })
	o:Tabua("WoodPlanks", No(q, 0, -alt / 2 - larg * 0.14, 0.36, 0, 0, 90), larg * 0.12, larg * 1.42, 0.8, moldura, { Veios = 0 })
	if jardineira then
		o:Tabua("WoodPlanks", No(q, 0, -alt / 2 - larg * 0.32, 0.6, 0, 0, 90), larg * 0.26, larg * 1.2, 0.7, cor("#A8683A"), { Veios = 1 })
		for i = 1, 5 do
			local p = por(q, (i - 3) * larg * 0.24, -alt / 2 - larg * 0.12, 0.66)
			o:Copa("Grass", p, larg * 0.16, larg * 0.14, larg * 0.15, o:N(14, 8), larg * 0.13, larg * 0.1, cor("#2E8A2C"), cor("#84D94A"))
			o:Flor(p + Y * larg * 0.16 + q[4] * 0.12, unit(Y + q[4] * 0.7), larg * 0.1, 5, cor(({ "#FF6B8A", "#FFD23F", "#FFFFFF" })[i % 3 + 1]), cor("#FFB82E"))
		end
	end
end

-- parede de tábuas em pé com mata-juntas. q: canto de baixo à esquerda, X direita, Z fora
local function lambri(o, q, larg, alt, c, buraco, topo)
	local n = floor(larg / o:N(1.9, 3.4) + 0.5)
	local w = larg / n
	for i = 0, n - 1 do
		local x = (i + 0.5) * w
		local h = if topo then topo(x) else alt
		if not (buraco and buraco(x)) then
			o:Tabua("WoodPlanks", No(q, x, h / 2, 0), w * 0.97, h, 0.5, c, { Veios = o:N(2, 0), Varia = 0.09, Treme = 0.03, Sem = { ["Z-"] = true, ["Y-"] = true } })
			if i % 2 == 0 and o.Q >= 2 then
				o:Tabua("WoodPlanks", No(q, x + w / 2, h / 2, 0.3), 0.34, h, 0.24, tom(c, -0.12), { Veios = 0, Sem = { ["Z-"] = true, ["Y-"] = true } })
			end
		end
	end
end

-- CELEIRO: 54 x 24 x 40, frente em z = -20, telhado de mansarda ---------------------------------------------------------------------
function T.celeiro(o)
	local R = o.R
	local verm, br, telha = cor("#D93F2B"), cor("#FFF7EA"), cor("#5C3A38")
	-- alicerce de pedra
	for _, l in { { 27, -20, 180, 54 }, { -27, -20, -90, 40 }, { 27, 20, 90, 40 } } do
		o:Alvenaria("Slate", Em(l[1], 0, l[2], 0, l[3], 0), l[4], 2.2, cor("#A9A4AE"), cor("#8B8794"), { Fora = 0.7, Alt = { 1, 1.2 }, Larg = { 1.6, 3.2 }, Treme = 0.12, Chanfro = 0.2 })
	end
	-- perfil do frontão
	local perfil = { { -27.6, 23.6 }, { -21.4, 32 }, { 0, 42.6 }, { 21.4, 32 }, { 27.6, 23.6 } }
	local function topo(x)
		x -= 27
		for i = 1, 4 do
			local a, b = perfil[i], perfil[i + 1]
			if x >= a[1] and x <= b[1] then
				return a[2] + (b[2] - a[2]) * (x - a[1]) / (b[1] - a[1]) - 1
			end
		end
		return 22
	end
	lambri(o, Em(27, 0, -20.05, 0, 180, 0), 54, 24, verm, nil, topo)
	lambri(o, Em(-27, 0, -20, 0, -90, 0), 40, 23.4, tom(verm, -0.05))
	lambri(o, Em(27, 0, 20, 0, 90, 0), 40, 23.4, tom(verm, -0.05))
	-- telhado: quatro águas de telha de madeira
	for _, s in { -1, 1 } do
		for k = 1, 2 do
			local a, b = perfil[k], perfil[k + 1]
			local p0, p1 = vec(a[1] * -s, a[2] + 0.5, 0), vec(b[1] * -s, b[2] + 0.5, 0)
			local sobe = p1 - p0
			local comp = mag(sobe)
			local uy = sobe / comp
			local ux = if s > 0 then -Z else Z
			local uz = cross(ux, uy)
			if uz.y < 0 then
				ux, uz = -ux, -uz
			end
			local q = { p0 - ux * 23 - uy * (if k == 1 then 1.6 else 0.4), ux, uy, uz }
			o:Telhas("RoofShingles", q, 46, comp + (if k == 1 then 2 else 0.8), o:N(22, 11), o:N(if k == 1 then 5 else 11, if k == 1 then 3 else 5), telha, cor("#8A5A50"))
			-- forro e beiral
			o:De("WoodPlanks"):Quad(por(q, 0, 0, -0.1), por(q, 0, comp + 1, -0.1), por(q, 46, comp + 1, -0.1), por(q, 46, 0, -0.1), tom(telha, -0.3))
			for _, z in { 0.2, 45.8 } do
				o:Tabua("WoodPlanks", No(q, z, comp / 2 + 0.4, 0, 0, 90, 0), 1.5, comp + 2, 0.7, br, { Veios = 1 })
			end
		end
	end
	o:Viga("WoodPlanks", vec(0, 43.5, -23.4), vec(0, 43.5, 23.4), 1.6, 1.1, br)
	-- portas, moldura e janelas
	local f = Em(0, 0, -20.6, 0, 180, 0)
	for _, s in { -1, 1 } do
		porta(o, No(f, s * 4.75, 8.2, 0.1), 9.3, 15.4, cor("#B53424"), br, s > 0)
		janela(o, No(f, s * 18.4, 9.6, 0.05), 5.4, 5.6, br, cor("#8FE3FF"), true)
		o:Tabua("WoodPlanks", No(f, s * 10.1, 8, 0.4), 1.3, 16.6, 0.6, br, { Pregos = 0.6 })
		o:Tabua("WoodPlanks", No(f, s * 26.4, 12, 0.2), 1.7, 23.6, 0.8, br, { Veios = 1 })
	end
	o:Tabua("WoodPlanks", No(f, 0, 16.6, 0.42, 0, 0, 90), 1.4, 23, 0.7, br, { Pregos = 0.6 })
	o:De("Metal"):Tubo({ por(f, -14, 17.8, 0.7), por(f, 14, 17.8, 0.7) }, 0.2, cor("#3B3F48"), { Lados = 6 })
	-- sótão com feno transbordando
	o:De("WoodPlanks"):Caixa(No(f, 0, 30, -0.2), 8.4, 7.6, 0.8, cor("#3A2220"), 0)
	o:Moldura("WoodPlanks", No(f, 0, 30, 0.2), 8.4, 7.6, 1.1, 0.7, br)
	local palha = cor("#EDBE45")
	o:Copa("Fabric", por(f, 0, 27.6, 0.4), 4, 1.7, 1.5, o:N(120, 40), 1.6, 0.24, tom(palha, -0.12), tom(palha, 0.28), { Aberta = 0.4 })
	-- roldana
	o:Viga("WoodPlanks", vec(0, 37.4, -19), vec(0, 37.4, -25.6), 1, 1, cor("#6B4332"))
	o:De("Metal"):Toro(Em(0, 36.2, -24.8, 0, 0, 90), 0.6, 0.18, 14, 6, cor("#4A4E57"))
	o:Corda("Fabric", { vec(0, 35.9, -25.3), vec(0, 32, -25.3), vec(0.2, 28.4, -25.3) }, 0.12, cor("#D9B878"))
	-- cata-vento com galo
	local g = o:De("Metal")
	local ouro = cor("#E8B53A")
	g:Tubo({ vec(0, 43.6, -14), vec(0, 50, -14) }, 0.18, cor("#3B3F48"), { Lados = 6 })
	g:Bola(Em(0, 46, -14), 0.5, 0.5, 0.5, ouro, { U = 8, V = 6 })
	g:Recorte(Em(0, 50.8, -14, 0, 90, 0), { { -2.4, 0 }, { -1.4, -0.7 }, { 0.4, -0.8 }, { 1.4, 0 }, { 1.7, 1.2 }, { 2.5, 1.4 }, { 1.9, 1.8 }, { 1.7, 2.5 }, { 1.2, 2.1 }, { 0.9, 1.5 }, { 0.2, 0.9 }, { -0.8, 0.9 }, { -1.5, 1.9 }, { -2.6, 2.3 }, { -2.9, 1.2 } }, 0.24, ouro)
	for _, s in { -1, 1 } do
		-- lampiões da porta
		g:Tubo({ por(f, s * 12.4, 15, 0.4), por(f, s * 12.4, 15.6, 1.4), por(f, s * 12.4, 14.8, 1.8) }, 0.14, cor("#3B3F48"), { Lados = 5 })
		o:De("Neon"):Bola(No(f, s * 12.4, 13.8, 1.8), 0.5, 0.7, 0.5, cor("#FFE9A6"), { U = 8, V = 6 })
		g:Cone(por(f, s * 12.4, 14.3, 1.8), Y, 0.85, 0.7, cor("#3B3F48"), nil, 7)
	end
	return R
end

-- CASA da base: 14.4 x 19, paredes até 9, telhado de duas águas ao longo de Z. O telhado é tingido com a cor da base ------------------------------
function T.casa(o)
	local br = cor("#FFF7EA")
	local parede, t1, t2 = o:Cor(1, "#E0452F"), o:Cor(2, "#F4F1EC"), o:Cor(3, "#D6CFC6")
	for _, l in { { 7.4, -9.7, 180, 14.8 }, { -7.4, 9.7, 0, 14.8 }, { -7.4, -9.7, -90, 19.4 }, { 7.4, 9.7, 90, 19.4 } } do
		o:Alvenaria("Slate", Em(l[1], 0, l[2], 0, l[3], 0), l[4], 1.7, cor("#B4AEB8"), cor("#8F8A98"), { Fora = 0.55, Alt = { 0.8, 0.95 }, Larg = { 1.2, 2.4 }, Treme = 0.1, Chanfro = 0.16 })
	end
	local function topo(x)
		return 9.2 + (7.2 - abs(x - 7.2)) * 0.9
	end
	lambri(o, Em(7.2, 0, -9.5, 0, 180, 0), 14.4, 9, parede, nil, topo)
	lambri(o, Em(-7.2, 0, 9.5, 0, 0, 0), 14.4, 9, parede, nil, topo)
	lambri(o, Em(-7.2, 0, -9.5, 0, -90, 0), 19, 9.2, tom(parede, -0.05))
	lambri(o, Em(7.2, 0, 9.5, 0, 90, 0), 19, 9.2, tom(parede, -0.05))
	local ang = math.atan2(6.5, 7.2)
	for _, s in { -1, 1 } do
		local uy = vec(-s * cos(ang), sin(ang), 0)
		local ux = Z * s
		ux = -ux
		local uz = cross(ux, uy)
		if uz.y < 0 then
			ux, uz = -ux, -uz
		end
		local comp = 7.2 / cos(ang) + 1.9
		local q = { vec(s * 8.6, 8.4, 0) - ux * 11, ux, uy, uz }
		o:Telhas("T_ClayRoofTiles", q, 22, comp, o:N(14, 8), o:N(8, 4), t1, t2, { Redonda = true })
		o:De("WoodPlanks"):Quad(por(q, 0, 0, -0.1), por(q, 0, comp, -0.1), por(q, 22, comp, -0.1), por(q, 22, 0, -0.1), tom(t2, -0.45))
		for _, z in { 0.1, 21.9 } do
			o:Tabua("WoodPlanks", No(q, z, comp / 2, 0, 0, 90, 0), 1, comp, 0.6, br, { Veios = 1 })
		end
		o:Tabua("WoodPlanks", No(Em(0, 0, -9.7, 0, 180, 0), s * 6.9, 4.8, 0.1), 1, 9.4, 0.7, br, { Veios = 1 })
	end
	-- cumeeira
	local ct = o:De("T_ClayRoofTiles")
	for i = 0, o:N(13, 7) do
		local z = -10.8 + i / o:N(13, 7) * 21.6
		ct:Tubo({ vec(0, 15.75, z - 0.9), vec(0, 15.9, z + 0.75) }, { 0.62, 0.72 }, varia(t1, o.R(), o.R(), 0.1), { Lados = 7 })
	end
	local f = Em(0, 0, -9.9, 0, 180, 0)
	porta(o, No(f, 0, 4.3, 0.1), 5, 7, tom(parede, -0.22), br)
	o:Moldura("WoodPlanks", No(f, 0, 4.4, 0.1), 5.1, 7.2, 0.7, 0.6, br)
	for i, y in { 0.35, 0.9 } do
		o:De("Slate"):Talha(Malha.Cantos(No(f, 0, y - 0.35, 2.6 - i * 0.8), 7.4 - i, 0.6, 2, 0.08, o.R), 0.14, cor("#B9B3C0"))
	end
	janela(o, No(f, 0, 12, 0), 2.4, 2.2, br, cor("#8FE3FF"))
	for _, z in { -4.6, 4.6 } do
		for _, s in { -1, 1 } do
			janela(o, No(Em(s * 7.5, 5.2, z, 0, if s > 0 then 90 else -90, 0), 0, 0, 0), 2.8, 3, br, cor("#8FE3FF"), true)
		end
	end
	-- chaminé de tijolo com fumacinha parada não: só o vaso
	for k = 0, 3 do
		local q = No(Em(3.6, 10.4, 4.4), 0, 0, 0, 0, k * 90, 0)
		o:Alvenaria("Brick", No(q, -1.1, 0, 1.1), 2.2, 6.6, cor("#C0563C"), cor("#9C4230"), { Fora = 0.14, Alt = { 0.6, 0.66 }, Larg = { 0.9, 1.3 }, Treme = 0.04, Chanfro = 0.07, Folga = 0.04 })
	end
	o:De("Slate"):Caixa(Em(3.6, 17.2, 4.4), 3, 0.6, 3, cor("#B4AEB8"), 0.14)
	o:De("ClayRoofTiles"):Torno(Em(3.6, 17.5, 4.4), { { 0.8, 0 }, { 0.6, 1.1 }, { 0.8, 1.3 }, { 0.6, 1.3 }, { 0.5, 0.4 } }, 10, cor("#C8603F"))
	-- lampião e flores da entrada
	o:De("Metal"):Tubo({ por(f, 4, 7.6, 0.3), por(f, 4, 8, 1), por(f, 4, 7.4, 1.2) }, 0.09, cor("#3B3F48"), { Lados = 5 })
	o:De("Neon"):Bola(No(f, 4, 6.8, 1.2), 0.32, 0.42, 0.32, cor("#FFE9A6"), { U = 7, V = 5 })
	for _, s in { -1, 1 } do
		local p = por(f, s * 5.4, 0.2, 1.4)
		o:Copa("Grass", p + Y * 0.5, 1.2, 0.9, 0.9, o:N(30, 12), 0.7, 0.45, cor("#2E8A2C"), cor("#84D94A"))
		for i = 1, 4 do
			o:Flor(p + vec((i - 2.5) * 0.5, 1.2 + (i % 2) * 0.2, 0) + f[4] * 0.6, unit(Y + f[4]), 0.34, 6, cor(if i % 2 == 0 then "#FFFFFF" else "#FF6B8A"), cor("#FFC92E"))
		end
	end
end

-- SILO: chapas de metal com nervuras, escada e cúpula. P = { altura, diâmetro } -------------------------------------------------------------
function T.silo(o)
	local h, d = tonumber(o.P[1] or "46") :: number, tonumber(o.P[2] or "15") :: number
	local r = d / 2
	local m = o:De("CorrodedMetal")
	m = o:De("Metal")
	local n = o:N(28, 14)
	local perfil = {}
	local aneis = floor(h / o:N(2.2, 4.4))
	for i = 0, aneis do
		local y = i / aneis * h
		table.insert(perfil, { r, y })
		if i < aneis then
			table.insert(perfil, { r * 1.025, y + h / aneis * 0.12 })
			table.insert(perfil, { r, y + h / aneis * 0.24 })
		end
	end
	m:Torno(Base, perfil, n, function(t, a, i)
		return tom(cor("#D2DCE8"), (if i % 3 == 2 then 0.2 else -0.02) + 0.05 * sin(a * 2 * pi * n / 4) - 0.1 * (1 - t))
	end)
	for i = 0, n - 1, 4 do
		local a = i / n * 2 * pi
		m:Caixa(Malha.Apoiar(vec(sin(a) * r * 1.02, h / 2, cos(a) * r * 1.02), Y, vec(sin(a), 0, cos(a))), 0.5, h, 0.4, cor("#AEBBCB"), 0.1)
	end
	-- cúpula vermelha em gomos
	m:Torno(Em(0, h, 0), { { r * 1.08, -0.5 }, { r * 1.1, 0.1 }, { r * 0.95, 1.6 }, { r * 0.68, 3.6 }, { r * 0.34, 5 }, { 0.7, 5.6 }, { 0.6, 6.6 }, { 0.95, 6.8 }, { 0, 8 } }, n, function(t, a)
		return tom(cor("#DE4A38"), if floor(a * n + 0.5) % 2 == 0 then 0.08 + t * 0.1 else -0.12)
	end)
	-- escada com gaiola
	for _, s in { -0.7, 0.7 } do
		m:Tubo({ vec(s, 1, -r - 0.5), vec(s, h + 0.6, -r - 0.5) }, 0.12, cor("#7E8A9C"), { Lados = 5 })
	end
	for i = 0, floor(h / o:N(1.4, 3)) - 1 do
		m:Tubo({ vec(-0.7, 1.6 + i * o:N(1.4, 3), -r - 0.5), vec(0.7, 1.6 + i * o:N(1.4, 3), -r - 0.5) }, 0.08, cor("#9AA6B8"), { Lados = 4, Fecha = false })
	end
	for i = 0, o:N(8, 3) do
		m:Toro(Em(0, 8 + i * (h - 9) / o:N(8, 3), -r - 0.5), 1.3, 0.07, 12, 4, cor("#7E8A9C"))
	end
	-- porta redonda e base
	o:De("Slate"):Torno(Base, { { r * 1.16, -0.2 }, { r * 1.14, 0.9 }, { r, 1 } }, n, function(_, a)
		return tom(cor("#9A97A6"), 0.1 * sin(a * 40))
	end)
end

-- MOINHO: torre de pedra caiada com faixas de alvenaria, varanda e chapéu de telhas -------------------------------------------------------------
function T.moinho(o)
	local R = o.R
	local n = o:N(20, 12)
	local cal, pedra = cor("#FFF3DC"), cor("#A79C98")
	local m = o:De("Plaster")
	m:Torno(Base, { { 7.3, 0 }, { 6.8, 5 }, { 6.2, 12 }, { 5.5, 20 }, { 4.7, 29 }, { 4.5, 32.4 } }, n, function(t, a)
		return tom(cal, 0.05 * sin(a * 30) - 0.12 * (1 - t))
	end)
	-- pedras aparentes: embaixo, em cacho e nas quinas
	for i = 1, o:N(90, 34) do
		local a = R() * 2 * pi
		local y = if i < 60 then R() * 4 else R() * 30
		local r = 7.3 - y * 0.09
		local d = vec(sin(a), 0, cos(a))
		local w = 0.7 + R() * 0.9
		o:De("Slate"):Talha(Malha.Cantos(Malha.Apoiar(d * r + Y * (y + 0.4), Y, d), w * 1.5, w, 0.7, 0.12, R), 0.16, varia(pedra, R(), R(), 0.16))
	end
	-- varanda
	local wd = o:De("WoodPlanks")
	local deck = cor("#9A6236")
	for i = 0, n - 1 do
		local a0, a1 = i / n * 2 * pi, (i + 1) / n * 2 * pi
		local function P(a, r, y)
			return vec(sin(a) * r, y, cos(a) * r)
		end
		local c = varia(deck, R(), R(), 0.14)
		wd:Talha({ P(a0, 6, 12), P(a1 - 0.02, 6, 12), P(a0, 6, 12.6), P(a1 - 0.02, 6, 12.6), P(a0, 8.8, 12), P(a1 - 0.02, 8.8, 12), P(a0, 8.8, 12.6), P(a1 - 0.02, 8.8, 12.6) }, 0.1, c)
		wd:Tubo({ P(a0, 8.5, 12.4), P(a0, 8.5, 15) }, 0.18, tom(deck, -0.1), { Lados = 5 })
		wd:Tubo({ P(a0, 8.5, 14.9), P(a1, 8.5, 14.9) }, 0.2, tom(deck, 0.12), { Lados = 5, Fecha = false })
		wd:Tubo({ P(a0, 8.5, 13.7), P(a1, 8.5, 13.7) }, 0.11, deck, { Lados = 4, Fecha = false })
		if i % 2 == 0 then
			wd:Tubo({ P(a0, 6.3, 9), P(a0, 8.4, 12) }, 0.26, tom(deck, -0.2), { Lados = 4 })
		end
	end
	-- chapéu
	local t1, t2 = cor("#D8503C"), cor("#B43E2C")
	local cols = o:N(22, 12)
	for j = 0, o:N(9, 5) - 1 do
		local nl = o:N(9, 5)
		local r0, r1 = 5.9 * (1 - j / nl) + 0.3, 5.9 * (1 - (j + 1.2) / nl) + 0.3
		local y0, y1 = 32 + j / nl * 9.4, 32 + (j + 1.2) / nl * 9.4
		local k = max(6, floor(cols * (1 - j / nl * 0.7)))
		for i = 0, k - 1 do
			local a0, a1 = (i + (j % 2) * 0.5) / k * 2 * pi, (i + 0.94 + (j % 2) * 0.5) / k * 2 * pi
			local function P(a, r, y)
				return vec(sin(a) * max(r, 0.02), y, cos(a) * max(r, 0.02))
			end
			local c = varia(mistura(t1, t2, R()), R(), R(), 0.1)
			local am = (a0 + a1) / 2
			local mr = o:De("RoofShingles")
			mr:Quad(P(a0, r0 + 0.3, y0), P(a1, r0 + 0.3, y0), P(a1, r1, y1), P(a0, r1, y1), tom(c, 0.12), tom(c, -0.1))
			mr:Tri(P(a0, r0 + 0.3, y0), P(am, r0 + 0.34, y0 - 0.44), P(a1, r0 + 0.3, y0), tom(c, 0.12))
			mr:Tri(P(a0, r0, y0), P(a1, r0, y0), P(am, r0 + 0.3, y0 - 0.44), tom(c, -0.3))
		end
	end
	o:De("Metal"):Torno(Em(0, 41, 0), { { 0.5, 0 }, { 0.3, 0.8 }, { 0.6, 1.2 }, { 0, 2.6 } }, 8, cor("#E8B53A"))
	-- porta e janelas
	porta(o, No(Em(0, 0, -7.2, 4, 180, 0), 0, 3.6, 0.3), 3.8, 6.6, cor("#8A5A33"), cor("#6B4332"))
	for i = 0, 6 do
		-- arco de pedra em volta da porta
		local a = pi * i / 6
		o:De("Slate"):Talha(Malha.Cantos(No(Em(0, 0, -7.1, 3, 180, 0), cos(a) * 2.5, 6.6 + sin(a) * 1.5, 0.3, 0, 0, math.deg(a) - 90), 1.1, 0.9, 1, 0.08, R), 0.14, varia(pedra, R(), R(), 0.12))
	end
	for _, q in { { 20, 5.6, 0 }, { 9.5, 6.4, 90 }, { 22, 5.3, 180 }, { 18, 5.6, 270 } } do
		janela(o, No(Em(0, q[1], 0, 0, 180 + q[3], 0), 0, 0, q[2]), 2.2, 2.6, cor("#8A5A33"), cor("#8FE3FF"), q[1] < 15)
	end
end
-- as pás: giram em volta do Z, com o eixo na origem
function T.helice(o)
	local pau = cor("#8A5A33")
	o:De("Wood"):Torno(Malha.Apoiar(vec(0, 0, 0), -Z), { { 1.3, -1.6 }, { 1.3, 0.8 }, { 0.8, 1.6 }, { 0, 2 } }, o:N(12, 8), function(t, a)
		return tom(pau, 0.1 * sin(a * 38) + t * 0.1)
	end)
	for i = 0, 3 do
		local q = No(Em(0, 0, -0.9), 0, 0, 0, 0, 180, 90 * i + 20)
		o:Tabua("Wood", No(q, 0, 10, 0), 0.8, 19.6, 0.6, pau, { Veios = 2 })
		for j = 0, 7 do
			o:Tabua("Wood", No(q, 2.3, 4.6 + j * 2, -0.05, 0, 0, 90), 0.24, 4.6, 0.24, tom(pau, 0.12), { Veios = 0 })
		end
		o:Tabua("Wood", No(q, 4.4, 11.6, -0.05), 0.26, 14.4, 0.26, tom(pau, 0.12), { Veios = 0 })
		-- pano enfunado
		local m = o:De("Fabric")
		local nx, ny = o:N(5, 3), 4
		local c = if i % 2 == 0 then cor("#FFFFFF") else cor("#FF6B5E")
		local function P(u, w)
			return por(q, 0.5 + u * 3.8, 4.8 + w * 13.6, 0.16 + sin(u * pi) * sin(w * pi) * 0.9)
		end
		for a = 0, nx - 1 do
			for b = 0, ny * 2 - 1 do
				local s = if (floor(b / 2) + i) % 2 == 0 then c else tom(c, -0.12)
				m:Quad(P(a / nx, b / ny / 2), P((a + 1) / nx, b / ny / 2), P((a + 1) / nx, (b + 1) / ny / 2), P(a / nx, (b + 1) / ny / 2), s)
				m:Quad(P((a + 1) / nx, b / ny / 2), P(a / nx, b / ny / 2), P(a / nx, (b + 1) / ny / 2), P((a + 1) / nx, (b + 1) / ny / 2), tom(s, -0.2))
			end
		end
	end
end

-- TRATOR ------------------------------------------------------------------------------------------------------------------------------------------
function T.trator(o)
	local verm, amar, preto = o:Cor(1, "#E8402F"), cor("#FFD34D"), cor("#2B2D33")
	local m, f, b = o:De("SmoothPlastic"), o:De("Metal"), o:De("Rubber")
	local function roda(x, y, z, r, larg)
		local q = Malha.Apoiar(vec(x, y, z), X)
		local n = o:N(26, 14)
		b:Torno(q, { { r * 0.62, -larg / 2 }, { r * 0.9, -larg / 2 }, { r, -larg * 0.34 }, { r, larg * 0.34 }, { r * 0.9, larg / 2 }, { r * 0.62, larg / 2 } }, n, tom(preto, 0.05))
		for i = 0, n - 1 do
			-- garras em V
			local a = i / n * 2 * pi
			for _, s in { -1, 1 } do
				b:Caixa(No(No(q, 0, 0, 0, 0, math.deg(a) + s * 4, 0), 0, s * larg * 0.24, r * 1.02, 0, 0, s * 28), larg * 0.62, r * 0.09, r * 0.13, tom(preto, 0.14), 0.03)
			end
		end
		for _, s in { -1, 1 } do
			local qa = Malha.Apoiar(vec(x + s * larg * 0.42, y, z), X * s)
			m:Torno(qa, { { r * 0.64, 0 }, { r * 0.6, larg * 0.08 }, { r * 0.4, -larg * 0.08 }, { r * 0.2, larg * 0.02 }, { r * 0.17, larg * 0.16 }, { 0, larg * 0.18 } }, o:N(20, 10), function(t)
				return tom(amar, -0.2 + t * 0.3)
			end)
			for i = 0, 5 do
				local a = i / 6 * 2 * pi
				f:Cone(por(qa, sin(a) * r * 0.42, larg * 0.0, cos(a) * r * 0.42), X * s, r * 0.05, larg * 0.09, cor("#8A93A2"), nil, 6)
			end
		end
	end
	for _, s in { -1, 1 } do
		roda(3.5 * s, 3.8, 2.6, 3.8, 2.1)
		roda(3.1 * s, 2.3, -5.6, 2.3, 1.5)
		-- para-lama
		local pts = {}
		for i = 0, o:N(12, 6) do
			local a = rad(-20 + i / o:N(12, 6) * 175)
			pts[i + 1] = vec(3.4 * s, 3.8 + sin(a) * 4.5, 2.6 - cos(a) * 4.5)
		end
		m:Tubo(pts, 0.3, verm, { Lados = 4, Achata = 4.4 })
	end
	f:Tubo({ vec(-3.4, 2.3, -5.6), vec(3.4, 2.3, -5.6) }, 0.34, cor("#5A606E"), { Lados = 8 })
	f:Tubo({ vec(-3.4, 3.8, 2.6), vec(3.4, 3.8, 2.6) }, 0.5, cor("#5A606E"), { Lados = 8 })
	-- chassi e capô
	f:Caixa(Em(0, 3, -2.4), 2.4, 1.6, 10, cor("#4A4E57"), 0.2)
	m:Talha({ vec(-2, 3.6, -8), vec(2, 3.6, -8), vec(-1.7, 6.6, -7.8), vec(1.7, 6.6, -7.8), vec(-2.3, 3.6, 0), vec(2.3, 3.6, 0), vec(-2.1, 7.2, 0), vec(2.1, 7.2, 0) }, 0.6, verm)
	for _, s in { -1, 1 } do
		m:Caixa(Em(s * 2.14, 5.4, -4, 0, 0, 0), 0.14, 0.5, 7.2, amar, 0.05)
		for i = 0, 5 do
			f:Caixa(Em(s * 2.08, 4.5, -6.6 + i * 0.7), 0.24, 1.1, 0.3, cor("#3B3F48"), 0.05)
		end
		m:Torno(Malha.Apoiar(vec(1.25 * s, 5.6, -8), -Z), { { 0.62, -0.1 }, { 0.66, 0.24 }, { 0.5, 0.3 } }, 12, amar)
	end
	for i = 0, 6 do
		f:Caixa(Em(0, 4 + i * 0.36, -8.02), 2 - i * 0.05, 0.16, 0.26, cor("#D8DEE8"), 0.04)
	end
	f:Tubo({ vec(1.1, 6.8, -5.6), vec(1.1, 9.6, -5.6), vec(1.1, 10.2, -5.3) }, { 0.3, 0.3, 0.36 }, cor("#3B3F48"), { Lados = 8 })
	f:Tubo({ vec(1.1, 7.6, -5.6), vec(1.1, 9.2, -5.6) }, 0.44, cor("#8A93A2"), { Lados = 8 })
	-- cabine: colunas, teto e vidro
	m:Caixa(Em(0, 5.4, 2.8), 5, 2.4, 5, verm, 0.4)
	for _, sx in { -1, 1 } do
		for _, z in { 0.6, 5 } do
			m:Tubo({ vec(sx * 2.2, 6.4, z), vec(sx * 2, 11, z + (if z > 3 then -0.3 else 0.3)) }, 0.18, verm, { Lados = 6 })
		end
	end
	m:Talha(Malha.Cantos(Em(0, 11.2, 2.8), 5.8, 0.8, 6.2, 0, o.R), 0.32, cor("#FFF7EA"))
	o:De("Glass0.5"):Caixa(Em(0, 8.8, 2.8), 3.9, 4, 4, cor("#9FE6FF"), 0.1)
	-- banco e volante
	o:De("Leather"):Caixa(Em(0, 7.1, 3.6), 2, 0.6, 1.8, cor("#7A4A2A"), 0.2)
	o:De("Leather"):Caixa(Em(0, 8.1, 4.5, -10, 0, 0), 2, 2, 0.5, cor("#7A4A2A"), 0.2)
	f:Toro(Em(0, 8.2, 1.7, -60, 0, 0), 0.8, 0.11, 14, 6, preto)
	f:Tubo({ vec(0, 6.6, 1), vec(0, 8.1, 1.65) }, 0.12, cor("#5A606E"), { Lados = 5 })
	-- giroflex e gancho
	o:De("Glass0"):Torno(Em(0, 11.6, 2.8), { { 0.5, 0 }, { 0.44, 0.7 }, { 0, 0.85 } }, 10, cor("#FF9A2E"))
end

-- NUVEM: bolas facetadas com a barriga achatada. Paleta: luz, sombra ------------------------------------------------------------------------------------
function T.nuvem(o, v)
	local R = o.R
	local luz, sombra = o:Cor(1, "#FFFFFF"), o:Cor(2, "#C9DDF2")
	local m = o:De("SmoothPlastic")
	local lista = { { 0, 0, 0, 10.5, 7, 7.6 }, { -11, -0.8, 1, 8, 5.4, 6.4 }, { 11, -1, -1, 8.4, 5.6, 6.8 }, { -5, 4.4, -1, 7, 5.6, 6 }, { 5.4, 4, 1, 6.4, 5, 5.6 }, { -18, -2.2, 0, 5, 3.6, 4.4 }, { 18.4, -2, 1, 5.4, 3.8, 4.8 } }
	if v == 2 then
		table.remove(lista, 6)
		table.insert(lista, { 0, 7, 0, 5, 4, 4.4 })
	elseif v == 3 then
		table.insert(lista, { 24, -2.6, 0, 3.6, 2.6, 3.2 })
		table.insert(lista, { -24, -2.8, 0, 3.4, 2.4, 3 })
	end
	for _, b in lista do
		local q = Em(b[1], b[2], b[3], 0, R() * 90, 0)
		m:Bola(q, b[4], b[5], b[6], function(x, y, z)
			local k = 0.5 + y * 0.5
			return mistura(sombra, luz, min(1, k * 1.25 + 0.06 * sin(x * 9 + z * 7)))
		end, { U = o:N(18, 11), V = o:N(11, 7), De = -34 })
		-- fundo
		local n = o:N(18, 11)
		local y0 = sin(rad(-34)) * b[5]
		local c0 = cos(rad(34))
		for i = 0, n - 1 do
			local a0, a1 = i / n * 2 * pi, (i + 1) / n * 2 * pi
			m:Tri(por(q, 0, y0 - 0.6, 0), por(q, sin(a1) * b[4] * c0, y0, cos(a1) * b[6] * c0), por(q, sin(a0) * b[4] * c0, y0, cos(a0) * b[6] * c0), tom(sombra, -0.04))
		end
	end
end

-- CACHOEIRA: lençol d'água em dobras, pedras e espuma. Cai de y = 24 em x = 0 para -X; largura em Z = 16 ----------------------------------------------------
function T.cachoeira(o)
	local R = o.R
	local a0, a1 = cor("#4FC4F2"), cor("#D6F6FF")
	local m = o:De("Glass0.1")
	local nz, ny = o:N(16, 8), o:N(9, 5)
	local ant
	for i = 0, nz do
		local z = -8 + i / nz * 16
		local fila = {}
		for j = 0, ny do
			local t = j / ny
			local arco = if t < 0.24 then vec(-t / 0.24 * 3.4, 24.6 + 0.5 * (1 - t), 0) else vec(-3.4 - (t - 0.24) * 2.6, 24.4 - ((t - 0.24) / 0.76) ^ 1.1 * 24.6, 0)
			fila[j] = arco + vec((if i % 2 == 0 then -0.5 else 0.2) * (0.5 + R() * 0.5), 0, z + (R() - 0.5) * 0.4)
		end
		if ant then
			for j = 0, ny - 1 do
				local c = varia(mistura(a0, a1, (if i % 3 == 0 then 0.75 else 0.2) + R() * 0.2), R(), R(), 0.05)
				m:Quad(ant[j], fila[j], fila[j + 1], ant[j + 1], c, tom(c, 0.15))
				m:Quad(fila[j], ant[j], ant[j + 1], fila[j + 1], c)
			end
		end
		ant = fila
	end
	for i = 1, o:N(34, 14) do
		-- espuma
		local s = 0.7 + R() * 1.3
		o:De("SmoothPlastic"):Pedra(Em(-6.4 - R() * 2.6, 0.2 + R() * 1.6, (R() - 0.5) * 18, R() * 90, R() * 90, 0), s, s * 0.8, s, function(_, y)
			return mistura(cor("#CFEFFF"), cor("#FFFFFF"), 0.5 + y * 0.5)
		end, 0.12, R, o.Q >= 2)
	end
	for _, s in { -1, 1 } do
		o:Rocha("Slate", vec(-3, 1.6, s * 10), 3, 3.4, 2.6, cor("#9E8A78"), cor("#6FC44A"), 0.16)
		o:Rocha("Slate", vec(-1.6, 23.4, s * 9.4), 2.6, 2.2, 2.2, cor("#9E8A78"), cor("#6FC44A"), 0.16)
		o:Rocha("Slate", vec(-6, 0.6, s * 11.4), 1.8, 1.5, 1.7, cor("#B3A08C"), nil, 0.16)
	end
	-- lagoa
	local p = {}
	local n = o:N(26, 14)
	for i = 0, n do
		local a = i / n * 2 * pi
		local r = 1 + 0.12 * sin(a * 3 + 1) + 0.06 * sin(a * 7)
		p[i] = vec(-9 + sin(a) * 9 * r, 0.14, cos(a) * 12 * r)
	end
	for i = 0, n - 1 do
		o:De("Glass0.1"):Tri(vec(-9, 0.16, 0), p[i], p[i + 1], a0, tom(a1, -0.05), tom(a1, -0.05))
		if i % 2 == 0 then
			local s = 0.7 + R() * 0.6
			o:Rocha("Slate", p[i], s, s * 0.7, s, cor("#C9BBA6"), nil, 0.18)
		end
	end
end

return T
