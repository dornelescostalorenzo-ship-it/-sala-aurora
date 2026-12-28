--!native
--!nonstrict
-- Quem tem barbatana: peixes, tubarões, golfinho, baleias, raias, focas, peixe-osso e cavalo-marinho.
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
-- estações { y / H, z / L, meia largura / W, cima / H, baixo / H, quadratura }
local function estacoes(L: number, H: number, W: number, lista)
	local r = {}
	for i, q in lista do
		r[i] = { 0, q[1] * H, q[2] * L, q[3] * W, q[4] * H, q[5] * H, q[6] }
	end
	return r
end

-- pintura de peixe: dorso, barriga, listras com contorno, manchas
local function pintura(d, o)
	o = o or {}
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local lis, pin = d.listras and cor(d.listras), d.pintas and cor(d.pintas)
	local esp = d.listrasE or 0.07
	local seed = #d.c1 + (string.byte(d.c1, 3) or 0) * 0.37
	return function(p, n, s, f)
		local g = ruido(p.x * 1.4 + seed, p.y * 1.4, p.z * 1.4)
		local c = mist(c1, c2, suave(o.B0 or -0.12, o.B1 or -0.55, n.y + g * 0.3))
		if n.y > 0.3 then
			c = mist(c, tom(c3, -0.06), suave(0.3, 0.95, n.y + g * 0.35) * (o.Dorso or 0.75))
		end
		if lis then
			if o.Tigre then
				local w = sin(p.z * 3.1 + g * 5) - 0.62 - suave(0.3, -0.5, n.y) * 0.9
				if w > 0 then
					c = lis
				end
			else
				local z = p.z / (o.L or 4) + 0.03 * cos(f * 4 * pi)
				for _, fx in o.Faixas or { -0.2, 0.09, 0.36 } do
					local dist = abs(z - fx)
					if dist < esp * 0.55 then
						c = lis
					elseif dist < esp * 0.55 + 0.018 then
						c = PRETO
					end
				end
			end
		end
		if pin and ruido(p.x * 0.95 + seed, p.y * 0.95 + 4, p.z * 0.95) > 0.12 then
			c = tom(pin, g * 0.2)
		end
		return c
	end
end

local T = {}

-- PEIXE ----------------------------------------------------------------------------------------------------------------------------------
function T.peixe(e, d)
	local L, H, W = d.comp or 4, d.alt or 2.2, d.larg or 1.6
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local pinta = pintura(d, { L = L })
	local boca = d.bocao
	local est = if boca
		then { { -0.02, -0.4, 0.4, 0.3, 0.42, 2.2 }, { 0.02, -0.28, 0.5, 0.46, 0.5, 2.1 }, { 0.02, -0.06, 0.5, 0.5, 0.5 }, { 0, 0.14, 0.38, 0.4, 0.38 }, { 0, 0.32, 0.22, 0.25, 0.24 } }
		elseif d.espinhosBaiacu then { { 0.02, -0.46, 0.2, 0.2, 0.2 }, { 0.01, -0.34, 0.42, 0.42, 0.42 }, { 0, -0.1, 0.5, 0.5, 0.5 }, { 0, 0.14, 0.42, 0.42, 0.42 }, { 0, 0.32, 0.22, 0.24, 0.24 } }
		else { { -0.02, -0.49, 0.13, 0.11, 0.1 }, { 0, -0.42, 0.3, 0.25, 0.23 }, { 0.01, -0.28, 0.44, 0.42, 0.4 }, { 0, -0.06, 0.5, 0.5, 0.5 }, { 0, 0.15, 0.41, 0.42, 0.42 }, { 0, 0.31, 0.26, 0.28, 0.28 } }
	local corpo = Forma.Nova(estacoes(L, H, W, est), { Capa0 = if boca then 0 else 0.55, Capa1 = 0.05 })
	e.Corpo = corpo
	local passo = 0.2 + 0.018 * H
	local fimCara = if boca then 0.27 elseif d.espinhosBaiacu then 0.3 else 0.31
	local pedra = d.brasas
	local mat = if pedra then "Slate" elseif d.metal then "Metal" else nil
	local op = { De = fimCara, Ate = 0.99, Mat = mat, Fundo = if pedra then d.brasas else nil, MatFundo = if pedra then "Neon" else nil }
	local cobre = if pedra then "mosaico" else "escamas"
	if pedra then
		op.Folga = 0.2
		op.Alt = 0.09
		op.Var = 0.2
	end
	e:Cobrir(corpo, cobre, passo, pinta, op)
	-- cara: placas menores
	if e.Q >= 2 then
		e:Cobrir(corpo, "mosaico", passo * 0.72, pinta, { De = 0.012, Ate = fimCara + 0.02, SemFundo = true, Mat = mat, Folga = if pedra then 0.16 else 0.05, Var = 0.07 })
	end
	-- tampa da guelra
	local corG = tom(c1, -0.26)
	for _, l in { 1, -1 } do
		local pts = {}
		for i = 0, 6 do
			local f = 0.085 + i / 6 * 0.3
			pts[i + 1] = { fimCara + 0.045 * sin(i / 6 * pi), f * l }
		end
		e:Risco(corpo, pts, 0.055 * H * 0.7, corG)
		if e.Q >= 3 then
			for k, q in pts do
				pts[k] = { q[1] + 0.03, q[2] * 0.96 + 0.02 * l }
			end
			e:Risco(corpo, pts, 0.03 * H * 0.7, tom(corG, -0.15))
		end
	end
	-- olhos grandes, bem de peixe
	local re = (d.olho or if boca then 0.13 else 0.165) * H * (if H > 3 then 0.82 else 1)
	e:OlhosEm(corpo, if boca then 0.15 elseif d.espinhosBaiacu then 0.2 else 0.185, if boca then 0.115 else 0.2, re, { Frente = 0.36, Salta = 0.55, Pele = tom(c1, -0.14), Tam = 52, Iris = d.iris or "#2A2230" })
	-- BOCA
	local frente = corpo:Ponto(0, 0)
	if boca then
		local m = e:Goela(corpo, 0.3 * L, "#5A1230", tom(c1, -0.12), 0.055 * H)
		local n = e:N(17, 7)
		for i = 0, n - 1 do
			local f = (i + 0.5) / n
			local p = corpo:Ponto(0, f)
			local para = unit(m - p)
			local alto = (0.16 + 0.17 * abs(sin(i * 2.3))) * H * (if f > 0.3 and f < 0.7 then 1.15 else 0.85)
			e:M():Cone(p + para * 0.02 * H - Z * 0.02, unit(para * 0.9 - Z * 0.6), 0.032 * H, alto, cor("#D9F2E6"), cor("#FFFFFF"), if e.Q >= 3 then 6 else 4, Z * alto * 0.2)
		end
		-- língua
		e:M():Bola({ m + vec(0, -0.2 * H, 0.1 * L), X, Y, Z }, 0.2 * W, 0.08 * H, 0.14 * L, cor("#C23B5E"), { U = e:N(14, 6), V = e:N(8, 4) })
	elseif d.focinhoPorco then
		local q = Malha.Apoiar(vec(0, 0.02 * H, -0.485 * L), -Z, Y)
		local r = 0.155 * H
		local rosa = tom(c3, 0.12)
		e:M("Leather"):Torno(q, { { 0.9 * r, -0.4 * r }, { 1.02 * r, 0.1 * r }, { 1.1 * r, 0.38 * r }, { 1.06 * r, 0.52 * r }, { 0.86 * r, 0.58 * r }, { 0.001, 0.5 * r } }, e:N(22, 8), function(t, a)
			return tom(rosa, t * 0.12 + (floor(a * 22) % 2) * 0.05)
		end, { Achata = 1.18 })
		for _, l in { 1, -1 } do
			e:M():Bola({ Malha.Por(q, 0.42 * r * l, 0.52 * r, 0), q[2], q[3], q[4] }, 0.2 * r, 0.1 * r, 0.32 * r, tom(c3, -0.55), { U = e:N(10, 6), V = e:N(6, 4) })
		end
		e:Risco(corpo, { { 0.17, 0.36 }, { 0.11, 0.43 }, { 0.1, 0.5 }, { 0.11, 0.57 }, { 0.17, 0.64 } }, 0.035 * H, tom(c3, -0.5))
	elseif d.bico then
		-- espada comprida e chata, com fio serrilhado
		local cb = cor(d.corBico or "#E9EDF7")
		local comp = 0.52 * L
		local a = vec(0, 0.02 * H, -0.47 * L)
		local n = e:N(18, 6)
		e:M("Metal"):Tubo(Malha.Bezier(a, a - Z * comp * 0.33, a - Z * comp * 0.66 + Y * 0.04 * H, a - Z * comp + Y * 0.08 * H, n), function(t)
			return 0.085 * H * (1 - t) + 0.008
		end, function(t, an, i)
			return tom(cb, if i % 2 == 0 then 0.1 else -0.08)
		end, { Gomos = true, Lados = 8, Achata = 1.7, Abre = 1.06 })
		if e.Q >= 2 then
			for i = 1, n - 2 do
				local t = i / n
				for _, l in { 1, -1 } do
					e:M("Metal"):Cone(a - Z * comp * t + vec(0.13 * H * (1 - t) * l, 0.08 * H * t * t, 0), vec(l, 0, -0.5), 0.03 * H, 0.1 * H * (1 - t * 0.6), cb, cor("#FFFFFF"), 4)
				end
			end
		end
		e:Risco(corpo, { { 0.2, 0.34 }, { 0.1, 0.4 }, { 0.06, 0.5 }, { 0.1, 0.6 }, { 0.2, 0.66 } }, 0.035 * H, tom(c1, -0.5))
	else
		-- lábios
		local cl = if d.metal then tom(c3, -0.1) else mist(tom(c1, -0.12), cor("#FF8E8E"), 0.35)
		local q = Malha.Apoiar(vec(0, -0.03 * H, frente.z - 0.035 * L), -Z, Y)
		local r = 0.095 * H
		e:M():Bola({ q[1] + Z * 0.02, X, Y, Z }, 0.8 * r, 0.55 * r, 0.25 * r, cor("#4A1626"), { U = e:N(12, 6), V = e:N(8, 4) })
		e:M():Toro({ q[1], q[2] * 1.05, q[3], q[4] * 0.74 }, r, 0.42 * r, e:N(22, 8), e:N(9, 5), cl)
	end
	if d.orelhaPorco then
		for _, l in { 1, -1 } do
			local p, n = corpo:Pele(0.27, 0.09 * l)
			e:Orelha(p - n * 0.05 * H, vec(0.62 * l, 0.8, -0.1), vec(0.2 * l, -0.2, -1), 0.3 * H, 0.27 * H, c1, tom(c3, 0.1), { Curva = 0.35, Mat = "Leather" })
		end
	end
	if d.espinhosBaiacu then
		local n = e:N(96, 20)
		for i = 0, n - 1 do
			local s = 0.3 + 0.66 * ((i + 0.5) / n)
			local f = (i * 0.381966) % 1
			local p, no, t = corpo:Pele(s, f)
			local c = pinta(p, no, s, f)
			e:M():Cone(p - no * 0.04, unit(no + t * 0.35), 0.07 * H / 3, 0.36 * H / 3 * e.rnd(0.8, 1.2), tom(c, -0.12), cor("#FFF6E6"), if e.Q >= 3 then 6 else 4, t * 0.06)
		end
	end
	-- BARBATANAS
	local b1, b2 = if d.listras and not pedra then tom(c1, -0.08) else tom(c3, -0.06), tom(c3, 0.22)
	if d.pintas and d.c1 == "#FFFFFF" then
		b1, b2 = tom(c3, 0.05), cor("#FFFFFF")
	end
	local matB = if pedra then "Slate" elseif d.metal then "Foil" else nil
	local lq = d.leque or 1
	local hd = (if lq > 1.1 then 0.52 else 0.4) * min(H, 2.6)
	if not d.semDorsal then
		e:Abrir("Dorsal", vec(0, 0, 0), function()
			e:Barbatana(function(t)
				return corpo:Ponto(0.32 + 0.52 * t, 0) - Y * 0.05
			end, function(t)
				local p = corpo:Ponto(0.32 + 0.52 * t, 0)
				local onda = if t < 0.55 then 1 - (t / 0.55 - 0.45) ^ 2 * 0.8 else 0.75 - (t - 0.55) * 0.55
				return p + vec(0, hd * onda, hd * (0.35 + 0.5 * t))
			end, b1, b2, { Raios = 12, Grosso = 0.04, Mat = matB, Faixas = d.listras ~= nil, Curva = function(t, w)
				return sin(t * 9) * w * hd * 0.04
			end })
		end)
	end
	-- anal e pélvicas
	e:Barbatana(function(t)
		return corpo:Ponto(0.66 + 0.24 * t, 0.5) + Y * 0.05
	end, function(t)
		local p = corpo:Ponto(0.66 + 0.24 * t, 0.5)
		return p + vec(0, -hd * (0.72 - 0.35 * t), hd * (0.45 + 0.3 * t))
	end, b1, b2, { Raios = 6, Grosso = 0.04, Mat = matB })
	for _, l in { 1, -1 } do
		local p, n = corpo:Pele(0.46, 0.4 * l)
		e:Nadadeira(p - n * 0.05, vec(0.45 * l, -1, 0.1), vec(0.1 * l, 0.1, 1), hd * 0.95, hd * 0.8, b1, b2, { Raios = 5, Mat = matB })
		-- peitorais, que batem
		local pp, pn = corpo:Pele(fimCara + 0.09, 0.285 * l)
		e:Abrir(if l == 1 then "NadD" else "NadE", pp - pn * 0.03, function()
			local t = 0.36 * min(H, 2.8) * (0.75 + 0.35 * lq)
			e:Nadadeira(vec(0, 0, 0), vec(1 * l, -0.25, 0.35), vec(0.15 * l, -0.2, 1), t * 1.25, t * 1.1, b1, b2, { Raios = 8, Grosso = 0.045, Mat = matB, Curva = function(_, w)
				return w * w * t * 0.12
			end })
		end)
	end
	-- CAUDA
	local z0 = 0.27 * L
	e:CaudaPeixe(vec(0, 0, z0), {
		Comp = 0.24 * L, Raio = 0.29 * W, Achata = 0.31 * H / (0.29 * W), Sobe = 0, Passo = passo * 0.85, Garfo = 0.42, H0 = 0.26 * H,
		LequeComp = 0.72 * lq * min(H, 2.7) * (if d.listras then 0.8 else 1), LequeAlt = 1.12 * lq * min(H, 2.7), Raios = 14, MatLeque = matB,
		Tipo = cobre,
		Op = { Mat = mat, Fundo = op.Fundo, MatFundo = op.MatFundo, Folga = op.Folga, Alt = op.Alt },
		Cor = function(p, n, s, f)
			return pinta(p + vec(0, 0, z0), n, s, f)
		end,
		C1 = b1, C2 = b2,
	})
	if d.emblema then
		-- moeda gravada nos dois lados
		for _, l in { 1, -1 } do
			local p, n = corpo:Pele(0.58, 0.25 * l)
			local q = Malha.Apoiar(p, n, Y)
			local r = 0.27 * H
			e:M("Metal"):Toro({ p + n * 0.02, q[2], q[3], q[4] }, r, 0.035 * H, e:N(30, 10), 6, tom(c1, 0.35))
			-- estrela com a face para fora
			e:M("Metal"):Recorte({ p + n * 0.03, unit(cross(Y, n)), Y, n }, Malha.Estrela(5, r * 0.78, r * 0.36), 0.07 * H, tom(c1, 0.3), { Chanfro = 0.02 * H, SemFundo = true })
		end
	end
	e.Cabeca = { Topo = corpo:Ponto(0.21, 0) - Y * 0.02 * H, R = 0.31 * min(H, W * 1.5), Centro = vec(0, 0, -0.3 * L), Raio = 0.62 * max(H * 0.9, W) }
	e.Dorso = corpo:Ponto(0.5, 0)
	e.LarguraDorso = 0.4 * W
end

-- TUBARÃO --------------------------------------------------------------------------------------------------------------------------------
function T.tubarao(e, d)
	local L, H, W = d.comp or 6, d.alt or 2.5, d.larg or 2.2
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local pinta = pintura({ c1 = d.c1, c2 = d.c2, c3 = tom(c1, -0.35), listras = d.listras }, { L = L, B0 = -0.1, B1 = -0.32, Dorso = 0.8, Tigre = true })
	local corpo = Forma.Nova(estacoes(L, H, W, { { 0.16, -0.51, 0.1, 0.07, 0.05 }, { 0.13, -0.45, 0.27, 0.2, 0.12 }, { 0.08, -0.34, 0.41, 0.36, 0.26 }, { 0.02, -0.2, 0.48, 0.48, 0.46 }, { 0, -0.02, 0.5, 0.5, 0.5 }, { 0, 0.16, 0.4, 0.42, 0.42 }, { 0.02, 0.32, 0.25, 0.28, 0.27 } }), { Capa0 = 0.6, Capa1 = 0.05 })
	e.Corpo = corpo
	e:Cobrir(corpo, "mosaico", 0.2 + 0.02 * H, pinta, { Mat = "Leather", Longo = 1.35, Var = 0.09 })
	-- mandíbula aberta com goela vermelha e duas fileiras de dentes
	local ab = 0.17
	local queixo = Forma.Nova(estacoes(L, H, W, { { -0.36 - ab, -0.42, 0.13, 0.04, 0.05 }, { -0.36 - ab * 0.8, -0.36, 0.27, 0.05, 0.09 }, { -0.33 - ab * 0.4, -0.26, 0.36, 0.07, 0.14 }, { -0.3, -0.14, 0.4, 0.12, 0.18 } }), { Capa0 = 0.5 })
	e:Cobrir(queixo, "mosaico", 0.19 + 0.015 * H, c2, { Mat = "Leather", Var = 0.06 })
	local goela = Forma.Nova(estacoes(L, H, W, { { -0.2, -0.38, 0.17, 0.08, 0.16 }, { -0.18, -0.28, 0.34, 0.14, 0.17 }, { -0.12, -0.14, 0.4, 0.2, 0.2 } }), { Capa0 = 0.4 })
	e:Cobrir(goela, "lisa", 0.3, function(p, n)
		return if n.y > 0.2 then cor("#8E1730") else cor("#C22B45")
	end)
	if e.Q >= 1 then
		e:M():Bola({ vec(0, (-0.3 - ab * 0.45) * H, -0.3 * L), X, unit(vec(0, 1, -0.2)), Z }, 0.19 * W, 0.045 * H, 0.09 * L, cor("#FF6B81"), { U = e:N(14, 6), V = e:N(8, 4) })
	end
	local dente = 0.105 * H
	for fila = 0, if e.Q >= 3 then 1 else 0 do
		for _, l in { 1, -1 } do
			e:Dentes(9, function(t)
				local a = t * 1.25
				return vec(sin(a) * 0.385 * W * l * (1 - fila * 0.14), (-0.1 - 0.05 * t) * H, (-0.4 + (1 - cos(a)) * 0.24 + fila * 0.02) * L)
			end, function()
				return vec(0.1 * l, -1, 0.06 - fila * 0.25)
			end, dente * 0.34, dente * (1.35 - fila * 0.4), "#FFFDF5", function(t)
				return 1.15 - 0.45 * t
			end)
			e:Dentes(8, function(t)
				local a = t * 1.2
				return vec(sin(a) * 0.31 * W * l * (1 - fila * 0.14), (-0.33 - ab * (1 - t * 0.55)) * H, (-0.41 + (1 - cos(a)) * 0.24 + fila * 0.02) * L)
			end, function()
				return vec(0.12 * l, 1, 0.08 - fila * 0.25)
			end, dente * 0.32, dente * (1.2 - fila * 0.35), "#FFFDF5", function(t)
				return 1.1 - 0.4 * t
			end)
		end
	end
	e:OlhosEm(corpo, 0.235, 0.17, (d.olho or 0.3) * 0.64 * (H / 2.5) ^ 0.5, { Frente = 0.32, Salta = 0.3, Pele = tom(c1, -0.22), Tam = 52, Pupila = "fenda", Alto = 30, Inclina = 20, Iris = d.iris })
	-- narinas e guelras
	for _, l in { 1, -1 } do
		local p, n = corpo:Pele(0.1, 0.2 * l)
		e:M():Bola(Malha.Apoiar(p, n), 0.035 * H, 0.015 * H, 0.06 * H, PRETO, { U = 8, V = 5 })
		for i = 0, 4 do
			local s = 0.4 + i * 0.026
			e:Risco(corpo, { { s, 0.17 * l }, { s + 0.012, 0.24 * l }, { s + 0.004, 0.32 * l } }, 0.022 * H, tom(c1, -0.62), { Sobe = 0.02 * H })
		end
	end
	-- BARBATANAS grossas
	local b1, b2 = tom(c1, -0.14), if d.olhar == "brilho" then tom(c3, 0.1) else tom(c1, -0.32)
	local function vela(s0, s1, f, alt, tras)
		local up = if f == 0 then 1 else -1
		e:Barbatana(function(t)
			return corpo:Ponto(s0 + (s1 - s0) * t, f) - Y * (0.08 * up)
		end, function(t)
			local p = corpo:Ponto(s0 + (s1 - s0) * t, f)
			local h = alt * (1 - t) ^ 0.75
			return p + vec(0, up * (h + 0.03), tras * (0.5 + 0.5 * (1 - t)))
		end, b1, b2, { Raios = 8, Grosso = 0.07 * H / 2.5, Recorte = 0.07, Mat = "Leather" })
	end
	e:Abrir("Dorsal", vec(0, 0, 0), function()
		vela(0.42, 0.63, 0, 0.62 * H, 0.42 * H)
	end)
	vela(0.86, 0.95, 0, 0.18 * H, 0.16 * H)
	vela(0.84, 0.93, 0.5, 0.18 * H, 0.16 * H)
	for _, l in { 1, -1 } do
		local p, n = corpo:Pele(0.5, 0.33 * l)
		e:Abrir(if l == 1 then "NadD" else "NadE", p - n * 0.1, function()
			e:Nadadeira(vec(0, 0, 0), vec(l, -0.42, 0.32), vec(0.12 * l, 0, 1), 0.92 * H, 0.5 * H, b1, b2, { Raios = 8, Grosso = 0.05 * H, Mat = "Leather", Recorte = 0.06 })
		end)
		local p2, n2 = corpo:Pele(0.78, 0.39 * l)
		e:Nadadeira(p2 - n2 * 0.05, vec(0.8 * l, -0.8, 0.3), vec(0, 0, 1), 0.3 * H, 0.26 * H, b1, b2, { Raios = 5, Mat = "Leather" })
	end
	-- CAUDA em foice, com o lobo de cima maior
	local z0 = 0.28 * L
	e:Abrir("Cauda", vec(0, 0.02 * H, z0), function()
		local rabo = Forma.Nova({ { 0, 0, -0.1, 0.28 * W, 0.31 * H, 0.3 * H }, { 0, 0.02 * H, 0.1 * L, 0.18 * W, 0.21 * H, 0.2 * H }, { 0, 0.07 * H, 0.22 * L, 0.09 * W, 0.13 * H, 0.12 * H } }, { Capa0 = 0.05 })
		e:Cobrir(rabo, "mosaico", 0.18 + 0.015 * H, function(p, n, s, f)
			return pinta(p + vec(0, 0, z0), n, s, f)
		end, { Mat = "Leather" })
		local p = vec(0, 0.07 * H, 0.2 * L)
		e:Barbatana(function(t)
			return p + Y * ((0.5 - t) * 0.24 * H)
		end, function(t)
			local w = 1 - 2 * t
			local a = abs(w)
			local alt = if w > 0 then 0.98 * H else 0.62 * H
			return p + vec(0, w * alt, H * (0.2 + 0.68 * a ^ 1.5))
		end, b1, b2, { Raios = 13, Grosso = 0.035 * H, Recorte = 0.05, Mat = "Leather" })
	end)
	if d.crista then
		-- crista, barbela e penas de galo
		local v = cor(d.c3)
		local topo = corpo:Ponto(0.26, 0)
		for i = 0, 4 do
			local p = corpo:Ponto(0.15 + i * 0.045, 0)
			local h = (0.3 + 0.22 * sin((i + 0.7) / 5 * pi)) * H
			e:M("Leather"):Tubo({ p - Y * 0.1, p + vec(0, h * 0.5, 0.02 * L), p + vec(0, h * 0.86, 0.045 * L), p + vec(0, h, 0.055 * L) }, function(t)
				return H * (0.085 + 0.035 * sin(t * pi))
			end, function(t, a, k)
				return tom(v, t * 0.16 + ((floor(a * 8) + k) % 2) * 0.06)
			end, { Lados = e:N(10, 5), Achata = 0.6, Bico = 0.06 * H, Cima = Z })
		end
		for _, l in { 1, -1 } do
			local p = vec(0.2 * W * l, (-0.42 - ab * 0.6) * H, -0.33 * L)
			e:M("Leather"):Tubo({ p, p + vec(0.02 * l, -0.18 * H, 0), p + vec(0, -0.34 * H, 0.03) }, function(t)
				return H * (0.05 + 0.055 * sin(t * pi * 0.8))
			end, function(_, a, k)
				return tom(v, ((floor(a * 8) + k) % 2) * 0.07 - 0.04)
			end, { Lados = e:N(9, 5), Achata = 0.55, Bico = 0.04 * H, Cima = Z })
		end
		e:Abrir("Cauda2", vec(0, 0.24 * H, z0 + 0.02 * L), function()
			local cores = { "#1FA36B", "#F0453A", "#FFB52E", "#1E63D8", "#0F6E66", "#FF7A24" }
			local n = e:N(18, 7)
			for i = 0, n - 1 do
				local a = (i / (n - 1) - 0.5) * 1.5
				local f = unit(vec(sin(a) * 0.6, 1 - abs(a) * 0.15, 0.6 + (i % 3) * 0.14))
				local c = cor(cores[i % #cores + 1])
				local no = unit(Z * -1 + Y * 0.5 - f * dot(Z * -1 + Y * 0.5, f))
				e:M("Fabric"):Pena(vec(sin(a) * 0.1 * W, 0, (i % 3) * 0.05 * H), f, no, H * (0.82 + 0.2 * cos(a * 2) + (i % 2) * 0.12), 0.18 * H, -0.42 * H, tom(c, -0.12), tom(c, 0.12), if e.Q >= 3 then 8 else 4)
			end
		end)
		e.Topo = topo
	end
	if d.chifres then
		for _, l in { 1, -1 } do
			local p, n = corpo:Pele(0.3, 0.1 * l)
			e:M("Leather"):Toro(Malha.Apoiar(p, unit(vec(l, 0.7, 0))), 0.115 * H, 0.04 * H, e:N(14), 6, tom(c1, -0.35))
			e:Gomos(p - n * 0.08, p + vec(0.4 * l, 0.12, 0) * H, p + vec(0.66 * l, 0.3, -0.42) * H, p + vec(0.5 * l, 0.66, -0.52) * H, 20, 0.115 * H, 0.02 * H, "#EADFC6", nil, { Ponta = "#FFFFFF", Lados = 10, Abre = 1.12 })
		end
		e:M("Metal"):Toro(Malha.Girado(vec(0, 0.02 * H, -0.505 * L), 72, 0, 0), 0.12 * H, 0.024 * H, e:N(22), 7, cor("#FFC93C"))
	end
	e.Cabeca = { Topo = corpo:Ponto(0.27, 0), R = 0.32 * H, Centro = vec(0, 0, -0.3 * L), Raio = 0.6 * H }
	e.Dorso = corpo:Ponto(0.52, 0)
	e.LarguraDorso = 0.4 * W
end

-- GOLFINHO ---------------------------------------------------------------------------------------------------------------------------------
function T.golfinho(e, d)
	local L, H, W = d.comp or 5, d.alt or 1.95, d.larg or 1.7
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local corpo = Forma.Nova(estacoes(L, H, W, { { -0.05, -0.56, 0.11, 0.07, 0.07 }, { -0.04, -0.49, 0.15, 0.1, 0.1 }, { 0, -0.425, 0.2, 0.16, 0.16 }, { 0.06, -0.37, 0.36, 0.34, 0.32 }, { 0.06, -0.24, 0.46, 0.46, 0.44 }, { 0.05, -0.04, 0.5, 0.5, 0.48 }, { 0, 0.16, 0.38, 0.4, 0.38 }, { -0.04, 0.32, 0.22, 0.25, 0.23 } }), { Capa0 = 0.7, Capa1 = 0.05 })
	e.Corpo = corpo
	local function pinta(p, n, s, f)
		local g = ruido(p.x * 1.2, p.y * 1.2, p.z * 1.2) * 0.3
		local k = n.y + g + sin(p.z * 1.1) * 0.12
		return if k < -0.32 then c2 elseif k < 0.12 then mist(c1, c2, 0.35) elseif k > 0.62 then c3 else c1
	end
	e:Cobrir(corpo, "mosaico", 0.2, pinta, { Longo = 1.4, Var = 0.06 })
	-- sorriso
	e:Risco(corpo, { { 0.27, 0.25 }, { 0.2, 0.3 }, { 0.1, 0.31 }, { 0.03, 0.35 }, { 0.012, 0.5 }, { 0.03, 0.65 }, { 0.1, 0.69 }, { 0.2, 0.7 }, { 0.27, 0.75 } }, 0.032 * H, tom(c1, -0.55), { Sobe = 0.012 * H })
	e:OlhosEm(corpo, 0.31, 0.225, 0.115 * H, { Frente = 0.36, Salta = 0.5, Pele = tom(c1, -0.12), Tam = 56, Iris = d.iris or "#241C2B" })
	e:M():Bola(Malha.Apoiar(corpo:Ponto(0.34, 0), Y), 0.05 * H, 0.02 * H, 0.05 * H, PRETO, { U = 10, V = 5 })
	local b1, b2 = tom(c3, -0.08), tom(c1, -0.02)
	e:Abrir("Dorsal", vec(0, 0, 0), function()
		e:Barbatana(function(t)
			return corpo:Ponto(0.52 + 0.17 * t, 0) - Y * 0.06
		end, function(t)
			return corpo:Ponto(0.52 + 0.17 * t, 0) + vec(0, 0.5 * H * (1 - t) ^ 0.7, 0.34 * H * (0.4 + 0.6 * (1 - t)))
		end, b1, b2, { Raios = 7, Grosso = 0.05 * H, Recorte = 0.03 })
	end)
	for _, l in { 1, -1 } do
		local p, n = corpo:Pele(0.44, 0.34 * l)
		e:Abrir(if l == 1 then "NadD" else "NadE", p - n * 0.06, function()
			e:Nadadeira(vec(0, 0, 0), vec(l, -0.5, 0.4), vec(0, 0, 1), 0.66 * H, 0.38 * H, b1, b2, { Raios = 6, Grosso = 0.045 * H, Recorte = 0.03 })
		end)
	end
	e:CaudaPeixe(vec(0, -0.04 * H, 0.29 * L), {
		Comp = 0.26 * L, Raio = 0.24 * W, Achata = 1.1 * H / W, Sobe = 0.06, Tipo = "mosaico", Passo = 0.18, Deitada = true, Garfo = 0.34, H0 = 0.3 * H,
		LequeComp = 0.52 * H, LequeAlt = 1.25 * H, Raios = 11, C1 = b1, C2 = b2,
		Cor = function(p, n, s, f)
			return pinta(p, n, s, f)
		end,
	})
	if d.prancha then
		-- prancha de surfe com longarina, faixas e quilhas
		local M = e:M()
		local n, m = e:N(30, 10), e:N(8, 4)
		local cp = { cor("#FFFFFF"), cor("#FF5C8A"), cor("#FFD23F"), cor("#35D6C2") }
		local PL, PW = 0.62 * L, 0.52 * W
		local function P(i, j, lado)
			local t = i / n * 2 - 1
			local w = PW * (1 - abs(t) ^ 2.6) ^ 0.62
			local x = (j / m * 2 - 1) * w
			local bico = max(0, -t) ^ 3 * 0.5 + max(0, t) ^ 4 * 0.12
			local gros = 0.1 * (1 - (j / m * 2 - 1) ^ 4 * 0.85) * (1 - abs(t) ^ 6)
			return vec(x, -0.62 * H + bico + lado * gros, t * PL)
		end
		for i = 0, n - 1 do
			for j = 0, m - 1 do
				local meio = abs((j + 0.5) / m * 2 - 1)
				local z = abs((i + 0.5) / n * 2 - 1)
				local c = if meio < 0.13 then cp[2] elseif z > 0.62 and z < 0.72 then cp[3] elseif z > 0.72 and z < 0.8 then cp[4] else cp[1]
				c = tom(c, ((i + j) % 2) * -0.04)
				M:Quad(P(i, j, 1), P(i + 1, j, 1), P(i + 1, j + 1, 1), P(i, j + 1, 1), c)
				M:Quad(P(i, j + 1, -1), P(i + 1, j + 1, -1), P(i + 1, j, -1), P(i, j, -1), if meio < 0.3 then cp[4] else tom(cp[2], 0.1))
			end
			M:Quad(P(i, 0, -1), P(i + 1, 0, -1), P(i + 1, 0, 1), P(i, 0, 1), cp[2])
			M:Quad(P(i, m, 1), P(i + 1, m, 1), P(i + 1, m, -1), P(i, m, -1), cp[2])
		end
		for _, q in { { 0, 0.82 }, { 0.42, 0.62 }, { -0.42, 0.62 } } do
			local b = vec(q[1] * PW, -0.72 * H, q[2] * PL)
			e:Barbatana(function(t)
				return b + Z * ((t - 0.5) * 0.4)
			end, function(t)
				return b + vec(0, -0.42 * (1 - t * 0.8), 0.12 + 0.2 * t)
			end, cp[4], tom(cp[4], 0.2), { Raios = 4, Grosso = 0.03, Recorte = 0 })
		end
	end
	e.Cabeca = { Topo = corpo:Ponto(0.33, 0), R = 0.36 * H, Centro = vec(0, 0.05 * H, -0.3 * L), Raio = 0.62 * H }
	e.Dorso = corpo:Ponto(0.5, 0)
end

-- BALEIA, NARVAL -----------------------------------------------------------------------------------------------------------------------------
function T.baleia(e, d)
	local L, H, W = d.comp or 6.8, d.alt or 3.5, d.larg or 3.6
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local narval = d.chifreNarval
	local corpo = Forma.Nova(estacoes(L, H, W, { { -0.02, -0.49, 0.26, 0.24, 0.2, 2.2 }, { 0, -0.42, 0.42, 0.4, 0.34, 2.2 }, { 0.02, -0.26, 0.5, 0.5, 0.46, 2.1 }, { 0, -0.04, 0.5, 0.5, 0.5 }, { -0.02, 0.16, 0.4, 0.4, 0.42 }, { -0.03, 0.32, 0.24, 0.25, 0.25 } }), { Capa0 = 0.5, Capa1 = 0.05 })
	e.Corpo = corpo
	local pin = d.pintas and cor(d.pintas)
	local estrelas = d.olhar == "brilho"
	local rnd = e.rnd
	local function pinta(p, n, s, f)
		local g = ruido(p.x * 0.8, p.y * 0.8, p.z * 0.8)
		if n.y + g * 0.18 < -0.16 then
			return c2
		end
		if pin and rnd() < (if estrelas then 0.1 else 0.16) then
			return if estrelas then pin else mist(c1, pin, 0.85)
		end
		if estrelas then
			-- véu de galáxia
			local v = ruido(p.x * 0.7 + 8, p.y * 0.7, p.z * 0.45)
			return mist(mist(c1, c2, suave(0, 0.5, v)), c3, suave(0.22, 0.6, v))
		end
		return mist(c1, c3, suave(0.2, 0.95, n.y + g * 0.4) * 0.7)
	end
	e:Cobrir(corpo, "mosaico", 0.29, pinta, { Mat = if estrelas then nil else "Leather", Longo = 1.35, Var = 0.08 })
	if estrelas and e.Q >= 2 then
		-- estrelas acesas no couro
		for i = 1, e:N(46) do
			local p, n = corpo:Pele(rnd(0.12, 0.95), rnd(-0.3, 0.3))
			local r = rnd(0.045, 0.11)
			e:M("Neon"):Recorte({ p + n * 0.05, Malha.Reto(n), cross(n, Malha.Reto(n)), n }, Malha.Estrela(4, r, r * 0.34, rnd() * pi), 0.05, cor("#FFFFFF"), { SemFundo = true })
		end
	end
	-- pregas da garganta
	if not narval then
		for i = -4, 4 do
			local f = 0.5 + i * 0.034
			e:Risco(corpo, { { 0.07, f }, { 0.2, f }, { 0.36, f }, { 0.5, 0.5 + i * 0.026 } }, 0.022 * H, tom(c2, -0.28), { Sobe = 0.03 * H })
		end
	end
	-- boca comprida e sorridente
	e:Risco(corpo, { { 0.27, 0.27 }, { 0.2, 0.315 }, { 0.12, 0.325 }, { 0.05, 0.34 }, { 0.02, 0.42 }, { 0.016, 0.5 }, { 0.02, 0.58 }, { 0.05, 0.66 }, { 0.12, 0.675 }, { 0.2, 0.685 }, { 0.27, 0.73 } }, 0.026 * H, tom(c1, -0.5), { Sobe = 0.03 * H })
	e:OlhosEm(corpo, 0.265, 0.235, 0.078 * H, { Frente = 0.3, Salta = 0.62, Pele = tom(c1, -0.16), Tam = 54, Iris = d.iris or "#241C2B" })
	local b1, b2 = tom(c1, -0.16), tom(if estrelas then c3 else c1, 0.08)
	for _, l in { 1, -1 } do
		local p, n = corpo:Pele(0.42, 0.33 * l)
		e:Abrir(if l == 1 then "NadD" else "NadE", p - n * 0.1, function()
			e:Nadadeira(vec(0, 0, 0), vec(l, -0.42, 0.45), vec(0, 0.1, 1), 0.56 * H, 0.3 * H, b1, b2, { Raios = 8, Grosso = 0.035 * H, Mat = "Leather", Recorte = 0.05 })
		end)
	end
	e:CaudaPeixe(vec(0, -0.03 * H, 0.29 * L), {
		Comp = 0.27 * L, Raio = 0.26 * W, Achata = 1.02 * H / W, Sobe = 0.2, Tipo = "mosaico", Passo = 0.26, Deitada = true, Garfo = 0.4, H0 = 0.26 * H,
		LequeComp = 0.42 * H, LequeAlt = 1.15 * H, Raios = 13, C1 = b1, C2 = b2, MatLeque = "Leather", Op = { Mat = if estrelas then nil else "Leather" },
		Cor = pinta,
	})
	if narval then
		-- presa em espiral, com fio de luz
		local a, b = vec(0, 0.1 * H, -0.5 * L), vec(0, 0.42 * H, -1.02 * L)
		local n = e:N(34, 10)
		local pts, fio = {}, {}
		for i = 0, n do
			local t = i / n
			pts[i + 1] = a + (b - a) * t
			local an = t * 9 * pi
			local r = 0.075 * H * (1 - t) + 0.01
			fio[i + 1] = pts[i + 1] + vec(cos(an), sin(an), 0) * r * 0.98
		end
		e:M("Metal"):Tubo(pts, function(t)
			return 0.078 * H * (1 - t) + 0.012
		end, function(t, _, i)
			return tom(cor("#FFE9B8"), if i % 2 == 0 then 0.25 else -0.1)
		end, { Gomos = true, Lados = e:N(10, 5), Abre = 1.12, Torce = 2 })
		e:M("Neon"):Tubo(fio, function(t)
			return 0.02 * H * (1 - t * 0.6)
		end, c3, { Lados = 5 })
		e:M("Leather"):Toro(Malha.Apoiar(a + Z * 0.03 * H, b - a), 0.085 * H, 0.03 * H, e:N(16), 6, tom(c1, -0.2))
	elseif not estrelas then
		-- cracas no queixo
		for i = 1, e:N(12, 4) do
			local p, n = corpo:Pele(0.06 + (i * 0.37 % 1) * 0.14, 0.4 + (i * 0.618 % 1) * 0.2)
			e:M("Slate"):Torno(Malha.Apoiar(p, n), { { 0.12, -0.02 }, { 0.1, 0.07 }, { 0.055, 0.1 }, { 0.03, 0.04 } }, 7, cor("#E6DFCF"))
		end
	end
	-- respiro com esguicho
	local r0 = corpo:Ponto(0.3, 0)
	e:M():Bola({ r0, X, Y, Z }, 0.07 * H, 0.02 * H, 0.05 * H, PRETO, { U = 10, V = 5 })
	if not d.Extra or not table.find(d.Extra, "jardim") then
		local agua = e:M("Glass0.25")
		for i = 0, e:N(9, 4) do
			local a = i / e:N(9, 4) * 2 * pi
			local f = vec(cos(a), 0, sin(a))
			agua:Tubo(Malha.Bezier(r0, r0 + Y * 0.22 * H, r0 + Y * 0.36 * H + f * 0.1 * H, r0 + Y * 0.22 * H + f * 0.24 * H, 6), function(t)
				return 0.02 * H + 0.028 * H * t
			end, function(t)
				return tom(cor("#9BE4FF"), t * 0.6)
			end, { Lados = 5, Bico = 0.04 * H })
		end
	end
	e.Cabeca = { Topo = corpo:Ponto(0.24, 0), R = 0.36 * H, Centro = vec(0, 0, -0.3 * L), Raio = 0.62 * H }
	e.Dorso = corpo:Ponto(0.5, 0)
	e.LarguraDorso = 0.4 * W
end

-- RAIA: asas em mosaico com desenho de borboleta ------------------------------------------------------------------------------------------------
function T.raia(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local L, W, H = 4.4, 1.7, 1.05
	local corpo = Forma.Nova(estacoes(L, H, W, { { -0.02, -0.5, 0.28, 0.2, 0.2, 2.4 }, { 0, -0.42, 0.42, 0.34, 0.32, 2.4 }, { 0.03, -0.24, 0.5, 0.48, 0.42, 2.2 }, { 0.02, 0, 0.48, 0.48, 0.4 }, { 0, 0.22, 0.34, 0.34, 0.28 }, { 0, 0.42, 0.14, 0.16, 0.14 } }), { Capa0 = 0.35, Capa1 = 0.3 })
	e.Corpo = corpo
	local neb = d.olhar == "brilho"
	local function dorso(x: number, z: number)
		-- x: 0 no corpo, 1 na ponta da asa. manchas em gota com anel, como asa de borboleta
		local c = mist(c1, tom(c1, -0.3), suave(0.55, 1, x))
		if neb then
			local v = ruido(x * 2.4, z * 1.1, 3.7)
			c = mist(mist(c1, c2, suave(-0.05, 0.42, v)), c3, suave(0.25, 0.55, v))
		end
		for _, m in { { 0.36, -0.12, 0.21 }, { 0.64, 0.04, 0.15 }, { 0.42, 0.36, 0.14 }, { 0.84, 0.14, 0.09 } } do
			local dist = sqrt((x - m[1]) ^ 2 + ((z - m[2]) * 0.8) ^ 2)
			if dist < m[3] * 0.45 then
				return tom(c3, 0.55)
			elseif dist < m[3] * 0.82 then
				return c3
			elseif dist < m[3] then
				return PRETO
			end
		end
		if x > 0.9 then
			return tom(c3, -0.1)
		end
		return c
	end
	e:Cobrir(corpo, "mosaico", 0.17, function(p, n, s, f)
		if n.y < -0.1 then
			return c2
		end
		if abs(p.x) < 0.09 * W then
			return tom(c3, 0.1)
		end
		return dorso(abs(p.x) / W * 0.25, p.z / L)
	end, { Var = 0.08 })
	e:OlhosEm(corpo, 0.17, 0.17, 0.21, { Frente = 0.4, Salta = 0.72, Pele = tom(c1, -0.15), Tam = 54 })
	-- sorriso por baixo e chifres enrolados
	e:Risco(corpo, { { 0.16, 0.33 }, { 0.07, 0.38 }, { 0.045, 0.5 }, { 0.07, 0.62 }, { 0.16, 0.67 } }, 0.035, tom(c1, -0.55))
	for _, l in { 1, -1 } do
		e:Barbatana(function(t)
			return vec((0.3 + 0.17 * t) * W * l, 0.02 - t * 0.12, -0.42 * L + t * 0.1)
		end, function(t)
			return vec((0.27 + 0.2 * t) * W * l, -0.02 - t * 0.2, -0.42 * L - 0.62 + t * 0.12)
		end, c1, tom(c3, 0.1), { Raios = 4, Grosso = 0.07 })
	end
	-- asas
	local env, nx, nz = 3.0, e:N(15, 5), e:N(15, 5)
	for _, l in { 1, -1 } do
		e:Abrir(if l == 1 then "AsaD" else "AsaE", vec(0.36 * W * l, 0.02, 0), function()
			local rnd = e.rnd
			local function borda(u)
				-- frente e trás de cada corda da asa
				local fr = -0.4 + 0.44 * u ^ 1.5
				local tr = 0.3 - 0.24 * u ^ 0.8 + 0.12 * sin(u * pi)
				return fr * L, tr * L
			end
			local function P(i, j, lado)
				local u = i / nx
				local a, b = borda(u)
				local v = j / nz
				local z = a + (b - a) * v
				local esp = (0.3 * (1 - u) ^ 1.3 + 0.03) * sin(pi * min(1, max(0, v * 0.92 + 0.04))) ^ 0.6
				return vec((u * env - 0.02) * l, 0.62 * u ^ 1.7 + lado * esp + 0.06 * sin(v * 5) * u, z)
			end
			local M = e:M()
			for i = 0, nx - 1 do
				if i % 3 == 0 then
					Malha.Pausa()
				end
				for j = 0, nz - 1 do
					local u, v = (i + 0.5) / nx, (j + 0.5) / nz
					local a, b = borda(u)
					local c = Tinta.Varia(dorso(0.12 + u * 0.88, (a + (b - a) * v) / L), rnd(), rnd(), 0.1)
					local cb = Tinta.Varia(mist(c2, c1, suave(0.6, 1, u) * 0.5), rnd(), rnd(), 0.05)
					local p1, p2, p3, p4 = P(i, j, 1), P(i, j + 1, 1), P(i + 1, j + 1, 1), P(i + 1, j, 1)
					local q1, q2, q3, q4 = P(i, j, -1), P(i, j + 1, -1), P(i + 1, j + 1, -1), P(i + 1, j, -1)
					if l > 0 then
						M:Ladrilho(p1, p2, p3, p4, rnd(0.015, 0.06), 0.05, c, e.Q < 3)
						M:Quad(q4, q3, q2, q1, cb)
					else
						M:Ladrilho(p4, p3, p2, p1, rnd(0.015, 0.06), 0.05, c, e.Q < 3)
						M:Quad(q1, q2, q3, q4, cb)
					end
				end
				-- fio da frente, em gomos
			end
			local fio, fio2 = {}, {}
			for i = 0, nx do
				fio[i + 1] = P(i, 0, 0)
				fio2[i + 1] = P(i, nz, 0)
			end
			M:Tubo(fio, function(t)
				return 0.1 * (1 - t * 0.7)
			end, tom(c1, -0.25), { Lados = e:N(7, 4) })
			M:Tubo(fio2, function(t)
				return 0.06 * (1 - t * 0.6)
			end, c3, { Lados = 5 })
		end)
	end
	-- pélvicas e cauda de chicote
	for _, l in { 1, -1 } do
		e:Nadadeira(vec(0.12 * W * l, 0, 0.38 * L), vec(0.55 * l, -0.05, 1), vec(-0.4 * l, 0, 1), 0.75, 0.5, tom(c1, -0.1), c3, { Raios = 5 })
	end
	e:Abrir("Cauda", vec(0, 0, 0.42 * L), function()
		e:Gomos(vec(0, 0, -0.1), vec(0, 0.05, 0.9), vec(0, 0.42, 1.9), vec(0, 0.2, 3.1), 30, 0.14, 0.02, c1, tom(c3, -0.05), { Lados = 8, Abre = 1.12 })
		e:M("Slate"):Cone(vec(0, 0.24, 1.2), vec(0, 0.7, 1), 0.05, 0.55, cor("#FFF6DE"), cor("#FFFFFF"), 6)
	end)
	e.Cabeca = { Topo = corpo:Ponto(0.24, 0), R = 0.4, Centro = vec(0, 0, -0.3 * L), Raio = 0.9 }
	e.Dorso = corpo:Ponto(0.55, 0)
	e.LarguraDorso = 0.3 * W
end

-- FOCA, LEÃO-MARINHO, MORSA -------------------------------------------------------------------------------------------------------------------------
function T.foca(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local morsa = d.presas
	-- corpo em S: cauda no chão, peito erguido
	local corpo = Forma.Nova({
		{ 0, 1.25, -1.35, 0.6, 0.62, 0.6 },
		{ 0, 0.7, -1.05, 0.86, 0.84, 0.86 },
		{ 0, 0.02, -0.45, 1.12, 1.06, 1.08 },
		{ 0, -0.32, 0.5, 1.02, 0.92, 0.86 },
		{ 0, -0.6, 1.5, 0.66, 0.56, 0.56 },
		{ 0, -0.78, 2.15, 0.36, 0.3, 0.32 },
	}, { Capa0 = 0.5, Capa1 = 0.1, Cima = vec(0, 1, 0.6) })
	e.Corpo = corpo
	local pin = d.c1 == "#F4F9FF"
	local function pinta(p, n, s, f)
		local g = ruido(p.x * 1.3, p.y * 1.3, p.z * 1.3)
		local c = mist(c1, c2, suave(0.1, -0.5, n.y * 0.8 + n.z * 0.7 + g * 0.35))
		if n.y > 0.4 then
			c = mist(c, c3, suave(0.4, 1, n.y + g * 0.6) * 0.8)
		end
		if pin and g > 0.27 then
			c = tom(c3, -0.12)
		end
		return c
	end
	e:Cobrir(corpo, if morsa then "mosaico" else "pelo", if morsa then 0.24 else 0.21, pinta, if morsa then { Mat = "Leather", Var = 0.1 } else { Comp = 1.8, Larg = 1.15, Cai = 0.1, Ergue = 0.1, Alt = 0.18, Var = 0.07, Bagunca = 0.14 })
	if morsa then
		for i = 0, 5 do -- dobras do pescoço
			local s = 0.2 + i * 0.05
			e:Risco(corpo, { { s, 0.2 }, { s + 0.014, 0.36 }, { s + 0.018, 0.5 }, { s + 0.014, 0.64 }, { s, 0.8 } }, 0.055, tom(c1, -0.2))
		end
	end
	-- nadadeiras da frente
	for _, l in { 1, -1 } do
		e:Abrir(if l == 1 then "NadD" else "NadE", vec(0.78 * l, -0.32, -0.62), function()
			local m = Forma.Nova({ { 0, 0.05, 0, 0.3, 0.26, 0.26 }, { 0.34 * l, -0.3, -0.05, 0.3, 0.18, 0.18 }, { 0.72 * l, -0.62, -0.18, 0.34, 0.12, 0.12 } }, { Capa0 = 0.5 })
			e:Cobrir(m, "mosaico", 0.17, tom(c3, -0.05), { Mat = "Leather" })
			e:Nadadeira(vec(0.66 * l, -0.58, -0.2), vec(0.72 * l, -0.32, -0.5), vec(0.3 * l, -0.1, 1), 0.85, 0.75, tom(c3, -0.08), tom(c3, 0.1), { Raios = 5, Grosso = 0.07, Mat = "Leather" })
		end)
	end
	e:Abrir("Cauda", vec(0, -0.78, 2.1), function()
		for _, l in { 1, -1 } do
			e:Nadadeira(vec(0.12 * l, 0, 0), vec(0.55 * l, 0.08, 1), vec(-0.7 * l, 0, 0.8), 1.15, 0.62, tom(c3, -0.08), tom(c3, 0.1), { Raios = 6, Grosso = 0.07, Mat = "Leather" })
		end
	end)
	-- CABEÇA
	local k = if morsa then 0.86 else 0.92
	e:Abrir("Cabeca", vec(0, 1.75, -1.55), function()
		local cranio = Forma.Nova(Escultor.Escalar(k, { { 0, -0.12, -0.95, 0.32, 0.28, 0.26 }, { 0, -0.02, -0.7, 0.58, 0.48, 0.46 }, { 0, 0.08, -0.25, 0.8, 0.72, 0.66 }, { 0, 0.06, 0.2, 0.78, 0.7, 0.72 }, { 0, -0.1, 0.55, 0.6, 0.52, 0.66 } }))
		e:Cobrir(cranio, if morsa then "mosaico" else "pelo", if morsa then 0.18 else 0.18, pinta, if morsa then { Mat = "Leather" } else { Comp = 1.7, Larg = 1.1, Cai = 0.1, Ergue = 0.1, Alt = 0.18, Var = 0.06, Bagunca = 0.14 })
		-- bochechas de bigode
		for _, l in { 1, -1 } do
			local g = if morsa then 1.35 else 1
			local b = Forma.Nova(Escultor.Escalar(k, { { 0.13 * l, -0.2, -1.12, 0.12 * g, 0.12 * g, 0.12 * g }, { 0.19 * l * g, -0.21, -0.98, 0.22 * g, 0.2 * g, 0.2 * g }, { 0.22 * l * g, -0.2, -0.76, 0.24 * g, 0.2 * g, 0.2 * g } }))
			e:Cobrir(b, "mosaico", 0.1, tom(c2, 0.08), { Var = 0.05, Mat = "Leather" })
			if morsa then
				e:Gomos(vec(0.24 * l, -0.34, -0.98) * k, vec(0.27 * l, -0.9, -1.06) * k, vec(0.25 * l, -1.4, -1.02) * k, vec(0.17 * l, -1.75, -0.82) * k, 20, 0.12 * k, 0.03 * k, "#F3E6C4", "#DEC994", { Ponta = "#FFFFFF", Lados = 9 })
			end
		end
		e:M("Leather"):Bola({ vec(0, -0.02, -1.13) * k, X, Y, Z }, 0.14 * k, 0.1 * k, 0.09 * k, function(_, y)
			return tom(PRETO, 0.06 + max(0, y) * 0.25)
		end, { U = e:N(14, 7), V = e:N(8, 5) })
		e:OlhosEm(cranio, 0.36, 0.155, (if morsa then 0.17 else 0.24) * k, { Frente = 0.55, Salta = 0.42, Pele = tom(c1, -0.14), Tam = 58, Iris = d.iris or "#241C2B" })
		if morsa then
			-- bigodão
			for _, l in { 1, -1 } do
				for i = 1, e:N(26, 8) do
					local a = i / e:N(26, 8)
					local p = vec((0.08 + 0.3 * a) * l, -0.16 - 0.1 * sin(a * 9), -1.2 + 0.2 * a) * k
					e:M("Fabric"):Cone(p, unit(vec((0.3 + a * 0.8) * l, -1, -0.35)), 0.028, 0.5 + 0.18 * sin(i * 3), cor(d.bigode or "#FFF3D6"), nil, 4, vec(0.05 * l, -0.05, 0.1))
				end
			end
		else
			e:Bigodes(0.24 * k, -0.18 * k, -1.08 * k, 0.75 * k, "#FFFFFF", 4)
			e:M():Tubo(Malha.Suave({ vec(-0.16, -0.36, -1.08) * k, vec(0, -0.4, -1.14) * k, vec(0.16, -0.36, -1.08) * k }, 4), 0.022, PRETO, { Lados = 5 })
		end
		for _, l in { 1, -1 } do -- orelhinhas
			e:Orelha(vec(0.72 * l, 0.12, 0.02) * k, vec(l, -0.5, 0.5), vec(0, 0.2, -1), 0.24, 0.16, tom(c1, -0.15), tom(c1, -0.4), {})
		end
		e.Cabeca = { Junta = e.Junta, Topo = vec(0, 0.72, 0) * k, R = 0.72 * k, Centro = vec(0, 0, -0.25) * k, Raio = 1.05 * k }
	end)
	if d.jubaCor then
		-- juba de leão em volta do pescoço
		local j1, j2 = cor(d.jubaCor), cor(d.jubaCor2 or d.jubaCor)
		local rnd = e.rnd
		for cam = 0, if e.Q >= 2 then 4 else 1 do
			local n = e:N(24, 9)
			for i = 0, n - 1 do
				local f = (i + cam * 0.5) / n
				local p, no, t = corpo:Pele(0.03 + cam * 0.055, f)
				local dir = unit(t + no * (0.95 - cam * 0.13))
				local nn = unit(no - dir * dot(no, dir))
				local c = Tinta.Varia(if (i + cam) % 2 == 0 then j1 else j2, rnd(), rnd(), 0.14)
				e:M("Fabric"):Lasca(p - no * 0.05, dir, nn, rnd(0.95, 1.3), rnd(0.32, 0.46), 0.1, -0.22, tom(c, -0.16), tom(c, 0.15), e.Q < 3)
			end
		end
	end
	e.Dorso = corpo:Ponto(0.55, 0)
	e.Gola = { vec(0, 1.2, -1.25), 0.72, -30 }
end

-- PEIXE-OSSO: só espinha, costelas e muita dignidade -----------------------------------------------------------------------------------------------------
function T.peixeosso(e, d)
	local osso, osso2 = cor(d.c1), cor(d.c2)
	local rnd = e.rnd
	local M = e:M("Slate")
	local function coluna(z0, z1, n, r0, r1)
		for i = 0, n - 1 do
			local t = i / n
			local z = z0 + (z1 - z0) * (t + 0.5 / n)
			local r = r0 + (r1 - r0) * t
			local q = Malha.Apoiar(vec(0, 0, z), Z, Y)
			local h = (z1 - z0) / n * 0.46
			M:Torno(q, { { 0.001, -h }, { r, -h }, { r * 0.62, -h * 0.4 }, { r * 0.62, h * 0.4 }, { r, h }, { 0.001, h } }, e:N(10, 5), function(tt, a)
				return tom(osso, ((floor(a * 10)) % 2) * -0.08)
			end)
		end
	end
	coluna(-0.75, 1.15, e:N(11, 6), 0.16, 0.11)
	local nc = e:N(9, 5)
	for i = 0, nc - 1 do
		local t = i / (nc - 1)
		local z = -0.62 + 1.6 * t
		local h = 0.92 * sin(pi * (0.28 + t * 0.62))
		for _, l in { 1, -1 } do -- costelas
			M:Tubo(Malha.Bezier(vec(0, -0.05, z), vec(0.62 * l * h, 0.12, z + 0.04), vec(0.66 * l * h, -0.75 * h, z + 0.18), vec(0.14 * l, -1.02 * h, z + 0.34), e:N(9, 4)), function(k)
				return 0.065 * (1 - k * 0.55)
			end, function(k, a, j)
				return tom(osso, (j % 2) * -0.06 - k * 0.05)
			end, { Lados = e:N(7, 4), Bico = 0.05 })
		end
		M:Tubo({ vec(0, 0.08, z), vec(0, 0.08 + h * 0.5, z + 0.14), vec(0, 0.08 + h * 0.86, z + 0.34) }, function(k)
			return 0.055 * (1 - k * 0.6)
		end, osso2, { Lados = e:N(6, 4), Bico = 0.05 })
	end
	-- crânio
	local cr = Forma.Nova({ { 0, -0.06, -1.98, 0.13, 0.12, 0.1 }, { 0, 0, -1.72, 0.34, 0.36, 0.22 }, { 0, 0.05, -1.32, 0.52, 0.62, 0.34 }, { 0, 0.05, -0.95, 0.46, 0.56, 0.38 }, { 0, 0, -0.72, 0.24, 0.28, 0.24 } })
	e:Cobrir(cr, "mosaico", 0.17, function(p, n)
		return if ruido(p.x * 3, p.y * 3, p.z * 3) > 0.25 then osso2 else osso
	end, { Mat = "Slate", Var = 0.08 })
	local qx = Forma.Nova({ { 0, -0.42, -1.86, 0.1, 0.05, 0.07 }, { 0, -0.45, -1.55, 0.26, 0.07, 0.1 }, { 0, -0.36, -1.12, 0.34, 0.12, 0.13 } })
	e:Cobrir(qx, "mosaico", 0.14, osso2, { Mat = "Slate" })
	for _, l in { 1, -1 } do
		e:Dentes(8, function(t)
			return vec((0.1 + 0.27 * t) * l, -0.14, -1.86 + 0.62 * t)
		end, function()
			return -Y
		end, 0.045, 0.17, osso)
		e:Dentes(7, function(t)
			return vec((0.08 + 0.2 * t) * l, -0.4, -1.8 + 0.5 * t)
		end, function()
			return Y
		end, 0.04, 0.14, osso)
		-- órbita funda com brasa verde
		local p, n = cr:Pele(0.42, 0.2 * l)
		local q = Malha.Apoiar(p, unit(n + vec(0, 0.1, -0.5)))
		M:Toro(q, 0.215, 0.055, e:N(18, 8), 6, tom(osso, 0.1))
		e:M():Bola(q, 0.2, 0.08, 0.2, PRETO, { U = e:N(16, 8), V = 6 })
		e:M("Neon"):Bola({ q[1] + q[3] * 0.06, q[2], q[3], q[4] }, 0.085, 0.07, 0.085, cor(d.iris or "#6CFFB8"), { U = 12, V = 8 })
	end
	e.Rosto = { Junta = e.Junta, X = 0.45, Y = 0.18, Z = -1.4, R = 0.2, D = unit(vec(0.7, 0.1, -0.7)) }
	e:Abrir("Cauda", vec(0, 0, 1.12), function()
		coluna(0, 0.55, e:N(4, 3), 0.11, 0.08)
		for i = -4, 4 do
			local a = i * 0.21
			M:Tubo(Malha.Bezier(vec(0, i * 0.02, 0.5), vec(0, sin(a) * 0.3, 0.75), vec(0, sin(a) * 0.75, 0.95 + abs(i) * 0.05), vec(0, sin(a) * 1.15, 1.18 + abs(i) * 0.09), 5), function(k)
				return 0.055 * (1 - k * 0.5)
			end, if i % 2 == 0 then osso else osso2, { Lados = 6, Bico = 0.05 })
		end
	end)
	e.Dorso = vec(0, 0.7, 0.2)
	e.Cabeca = { Topo = vec(0, 0.66, -1.2), R = 0.5, Centro = vec(0, 0, -1.3), Raio = 0.85 }
end

-- CAVALINHO-MARINHO DE MÁRMORE ----------------------------------------------------------------------------------------------------------------------------------
function T.cavalomarinho(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local ouro = cor("#FFC93C")
	local mat = "Marble"
	local function pedra(p, n)
		-- veios de mármore
		local v = abs(ruido(p.x * 1.5 + 2, p.y * 1.5, p.z * 1.5) + ruido(p.x * 3.7, p.y * 3.7 + 5, p.z * 3.7) * 0.4)
		return if v < 0.05 then tom(c3, -0.12) else mist(c1, c2, suave(0.05, 0.35, v))
	end
	local corpo = Forma.Nova({ { 0, 1.35, 0.05, 0.36, 0.4, 0.38 }, { 0, 0.85, 0.12, 0.5, 0.52, 0.55 }, { 0, 0.2, 0.05, 0.68, 0.6, 0.86 }, { 0, -0.45, 0.12, 0.58, 0.5, 0.72 }, { 0, -1.0, 0.2, 0.34, 0.32, 0.38 } }, { Cima = Z, Capa0 = 0.2, Capa1 = 0.1 })
	e.Corpo = corpo
	e:Cobrir(corpo, "mosaico", 0.19, pedra, { Mat = mat, Var = 0.05 })
	-- anéis de ouro no corpo
	for i = 0, 6 do
		local s = 0.1 + i * 0.125
		local pts = {}
		for j = 0, e:N(24, 10) do
			local p, n = corpo:Pele(s, j / e:N(24, 10))
			pts[j + 1] = p + n * 0.025
		end
		e:M("Metal"):Tubo(pts, 0.045, tom(ouro, (i % 2) * 0.2), { Lados = 6, Fecha = false })
		for _, f in { 0.38, 0.5, 0.62 } do
			local p, n = corpo:Pele(s, f)
			e:M("Metal"):Cone(p, n, 0.06, 0.2, ouro, cor("#FFF1C4"), 6)
		end
	end
	e:Abrir("Cabeca", vec(0, 1.55, -0.02), function()
		local cab = Forma.Nova({ { 0, 0.02, 0.36, 0.3, 0.3, 0.42 }, { 0, 0.18, 0.05, 0.42, 0.42, 0.44 }, { 0, 0.14, -0.35, 0.34, 0.32, 0.32 }, { 0, 0.02, -0.66, 0.17, 0.16, 0.16 }, { 0, -0.03, -1.1, 0.13, 0.13, 0.12 }, { 0, -0.03, -1.32, 0.19, 0.19, 0.18 } }, { Capa1 = 0.3 })
		e:Cobrir(cab, "mosaico", 0.14, pedra, { Mat = mat, Var = 0.05 })
		e:M("Metal"):Toro(Malha.Apoiar(vec(0, -0.03, -1.36), -Z), 0.15, 0.045, e:N(18, 8), 6, ouro)
		e:OlhosEm(cab, 0.33, 0.2, 0.17, { Frente = 0.32, Salta = 0.5, Pele = tom(c3, 0.1), Tam = 52, Iris = "#2F8FD6" })
		-- coroa de espinhos arredondados
		for i = -3, 3 do
			local p = vec(0, 0.58 - abs(i) * 0.05, 0.08 + i * 0.11)
			e:M(mat):Tubo({ p - Y * 0.1, p + vec(0, 0.2 + 0.06 * (3 - abs(i)), i * 0.035) }, function(t)
				return 0.075 * (1 - t * 0.5)
			end, tom(c1, (i % 2) * -0.08), { Lados = 7, Bico = 0.05 })
			e:M("Metal"):Bola({ p + vec(0, 0.24 + 0.06 * (3 - abs(i)), i * 0.04), X, Y, Z }, 0.06, 0.06, 0.06, ouro, { U = 10, V = 6 })
		end
		for _, l in { 1, -1 } do
			e:Nadadeira(vec(0.34 * l, 0, 0.22), vec(0.7 * l, 0.25, 0.6), vec(0, -0.5, 0.7), 0.42, 0.36, tom(c3, -0.05), c2, { Raios = 5 })
		end
		e.Cabeca = { Junta = e.Junta, Topo = vec(0, 0.62, 0.05), R = 0.44, Centro = vec(0, 0.1, -0.3), Raio = 0.85 }
	end)
	-- cauda em caracol
	e:Abrir("Cauda", vec(0, -0.95, 0.2), function()
		local pts = {}
		local n = e:N(44, 16)
		for i = 0, n do
			local t = i / n
			local a = t * 2.15 * 2 * pi
			local r = 0.62 * (1 - t) ^ 0.9 + 0.05
			if t < 0.16 then
				local u = t / 0.16
				pts[i + 1] = vec(0, 0.06 - u * 0.55, 0.02 * u)
			else
				local u = (t - 0.16) / 0.84
				local a2 = u * 1.75 * 2 * pi
				local r2 = 0.5 * (1 - u * 0.86)
				pts[i + 1] = vec(0, -0.49 - sin(a2) * r2, -0.48 + cos(a2) * r2)
			end
		end
		e:M(mat):Tubo(pts, function(t)
			return 0.3 * (1 - t) ^ 0.8 + 0.035
		end, function(t, a, i)
			return if i % 5 == 0 then ouro else pedra(pts[min(i, #pts)] * 2 + vec(a * 3, 0, 0), Y)
		end, { Gomos = true, Lados = e:N(10, 5), Abre = 1.1, Cima = X })
	end)
	e:Abrir("Dorsal", vec(0, 0.15, 0.62), function()
		e:Barbatana(function(t)
			return vec(0, 0.55 - t * 1.05, -0.06 + 0.1 * sin(t * pi))
		end, function(t)
			return vec(0, 0.72 - t * 1.25, 0.5 + 0.28 * sin(t * pi))
		end, tom(c3, -0.02), c2, { Raios = 9, Grosso = 0.045, Curva = function(t, w)
			return sin(t * 14) * w * 0.05
		end })
	end)
	e.Dorso = vec(0, 0.7, 0.5)
end

return T
