--!native
--!nonstrict
-- Serpentes marinhas, dragões e axolotes: corpo de escamas, placas na barriga, crista de raios, chifres em gomos.
local Escultor = require(script.Parent.Escultor)
local Malha, Forma, Tinta = Escultor.Malha, Escultor.Forma, Escultor.Malha.Tinta

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, abs, max, min, floor, rad, sqrt = math.sin, math.cos, math.pi, math.abs, math.max, math.min, math.floor, math.rad, math.sqrt
local tom, cor, mist = Tinta.Tom, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local ruido = math.noise
local PRETO, OSSO = cor("#17121F"), cor("#FFF3DC")

local function suave(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- PLACAS sobrepostas ao longo da barriga: de s0 a s1, entre as voltas f0 e f1
local function placas(e, forma, s0: number, s1: number, n: number, f0: number, f1: number, c, alt: number, mat)
	n = e:N(n, 4)
	local M = e:M(mat)
	local m = if e.Q >= 3 then 6 elseif e.Q == 2 then 4 else 2
	local ds = (s1 - s0) / n
	for i = 0, n - 1 do
		local a, b = s0 + ds * i, min(0.995, s0 + ds * (i + 1.16))
		local cc = tom(c, e.rnd(-0.07, 0.05))
		local cima, baixo = {}, {}
		for j = 0, m do
			local t = j / m
			local f = f0 + (f1 - f0) * t
			local borda = 1 - abs(t * 2 - 1) ^ 3
			local p, no = forma:Pele(a, f)
			local q, no2 = forma:Pele(b, f)
			cima[j] = p + no * (alt * 0.5)
			baixo[j] = { q + no2 * (alt * (0.4 + 0.85 * borda)), q + no2 * 0.01 }
		end
		for j = 0, m - 1 do
			M:Quad(cima[j + 1], cima[j], baixo[j][1], baixo[j + 1][1], cc, tom(cc, 0.12))
			M:Quad(baixo[j + 1][1], baixo[j][1], baixo[j][2], baixo[j + 1][2], tom(cc, -0.28))
		end
	end
end

-- CABEÇA de dragão marinho. H = centro do crânio, k = tamanho. Vai dentro da junta aberta
local function cabeca(e, d, H: vector, k: number, principal: boolean)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local aberta = d.dentes
	local brasa = d.T == "dragao" and d.olhar == "brilho"
	local function em(est)
		for _, q in est do
			q[1], q[2], q[3] = H.x + q[1] * k, H.y + q[2] * k, H.z + q[3] * k
			q[4], q[5], q[6] = q[4] * k, q[5] * k, q[6] * k
		end
		return est
	end
	local cranio = Forma.Nova(em({
		{ 0, 0.0, -1.62, 0.34, 0.24, 0.14, 2.3 },
		{ 0, 0.06, -1.36, 0.5, 0.32, 0.18, 2.4 },
		{ 0, 0.05, -0.92, 0.5, 0.36, 0.2, 2.3 },
		{ 0, 0.16, -0.38, 0.72, 0.52, 0.34, 2.2 },
		{ 0, 0.18, 0.12, 0.8, 0.6, 0.52 },
		{ 0, 0.02, 0.62, 0.62, 0.56, 0.56 },
	}), { Capa0 = 0.45, Capa1 = 0.4 })
	local function pele(p, n, s, f)
		local g = ruido(p.x * 2.4, p.y * 2.4, p.z * 2.4 + 3)
		if n.y < -0.35 then
			return c2
		end
		return if g > 0.22 then tom(c1, 0.16) elseif g < -0.28 then mist(c1, c3, 0.25) else c1
	end
	e:Cobrir(cranio, "mosaico", 0.17 * k, pele, { Var = 0.09, Mat = if brasa then "Slate" else nil })
	-- mandíbula
	local ab = if aberta then 0.36 else 0
	local mand = Forma.Nova(em({
		{ 0, -0.24 - ab, -1.46, 0.3, 0.1, 0.12, 2.4 },
		{ 0, -0.25 - ab * 0.82, -1.14, 0.44, 0.12, 0.17, 2.4 },
		{ 0, -0.27 - ab * 0.5, -0.6, 0.5, 0.14, 0.22, 2.3 },
		{ 0, -0.24 - ab * 0.12, -0.05, 0.62, 0.22, 0.28 },
		{ 0, -0.16, 0.35, 0.52, 0.24, 0.3 },
	}), { Capa0 = 0.5, Capa1 = 0.4 })
	e:Cobrir(mand, "mosaico", 0.16 * k, function(p, n)
		return if n.y > 0.55 and aberta then cor("#C2274B") else tom(c2, if n.y < -0.5 then -0.08 else 0)
	end, { Var = 0.07 })
	local function P(x, y, z)
		return H + vec(x, y, z) * k
	end
	local M = e:M()
	-- arcada: do canto direito, passa pela frente, ao canto esquerdo
	local function arco(t: number, w: number, z0: number, z1: number, y0: number, y1: number): vector
		local a = (t - 0.5) * pi
		local fr = cos(a) ^ 0.55
		return P(sin(a) * w * (0.86 + 0.14 * (1 - fr)), y0 + (y1 - y0) * (1 - fr), z0 + (z1 - z0) * (1 - fr))
	end
	if aberta then
		-- céu da boca, garganta e língua
		e:M(if brasa then "Neon" else nil):Bola({ P(0, -0.2, -0.36), X, Y, Z }, 0.44 * k, 0.2 * k, 0.5 * k, if brasa then cor("#FF9A2E") else cor("#5E0F26"), { U = e:N(16, 6), V = e:N(8, 4) })
		local lin = Malha.Suave({ P(0, -0.34, -0.3), P(0, -0.38, -0.8), P(0, -0.44, -1.25), P(0, -0.36, -1.62) }, 4)
		e:M("Leather"):Tubo(lin, function(t)
			return 0.17 * k * (1 - t * 0.45)
		end, function(t, a)
			return tom(cor("#FF5A7A"), if a > 0.4 and a < 0.6 then -0.25 else t * 0.1)
		end, { Lados = e:N(10, 5), Achata = 0.42, Bico = 0.06 * k })
		e:Dentes(15, function(t)
			return arco(t, 0.46, -1.6, -0.35, -0.1, -0.12)
		end, function(t)
			return unit(vec((t - 0.5) * 0.25, -1, -0.12))
		end, 0.06 * k, 0.26 * k, OSSO, function(t)
			local a = abs(t - 0.5)
			return if a > 0.13 and a < 0.24 then 1.75 else 0.85
		end)
		e:Dentes(13, function(t)
			return arco(t, 0.42, -1.42, -0.3, -0.5, -0.36)
		end, function(t)
			return unit(vec((t - 0.5) * 0.3, 1, -0.1))
		end, 0.055 * k, 0.21 * k, OSSO, function(t)
			local a = abs(t - 0.5)
			return if a > 0.1 and a < 0.2 then 1.5 else 0.85
		end)
	else
		-- sorriso e língua bifurcada
		for _, l in { 1, -1 } do
			local pts = {}
			for i = 0, 8 do
				local t = 0.5 + i / 8 * 0.5
				local q = arco(t, 0.5, -1.66, -0.15, -0.14, -0.05 + 0.1 * (i / 8) ^ 2)
				pts[i + 1] = vec(q.x * l, q.y, q.z)
			end
			M:Tubo(pts, 0.032 * k, tom(c1, -0.62), { Lados = 5 })
			if e.Q >= 1 then
				M:Bola(Malha.Apoiar(P(0.6 * l, -0.08, -0.42), unit(vec(0.9 * l, 0, -0.5))), 0.13 * k, 0.03 * k, 0.1 * k, cor("#FF8FA0"), { U = 12, V = 5 })
				M:Cone(P(0.2 * l, -0.12, -1.56), vec(0.05 * l, -1, -0.1), 0.05 * k, 0.24 * k, OSSO, cor("#FFFFFF"), 6)
			end
			e:M("Leather"):Tubo(Malha.Suave({ P(0, -0.16, -1.4), P(0, -0.2, -1.85), P(0.03 * l, -0.18, -2.05), P(0.16 * l, -0.05, -2.3) }, 4), function(t)
				return 0.05 * k * (1 - t * 0.7)
			end, cor("#FF4767"), { Lados = 5, Achata = 0.5 })
		end
	end
	-- narinas e sobrancelhas
	for _, l in { 1, -1 } do
		M:Toro(Malha.Apoiar(P(0.2 * l, 0.27, -1.52), unit(vec(0.35 * l, 0.8, -0.6))), 0.085 * k, 0.04 * k, e:N(12, 6), 6, tom(c1, 0.12))
		M:Bola(Malha.Apoiar(P(0.2 * l, 0.265, -1.52), unit(vec(0.35 * l, 0.8, -0.6))), 0.06 * k, 0.03 * k, 0.06 * k, PRETO, { U = 8, V = 5 })
	end
	-- olhos
	if principal then
		e:OlhosEm(cranio, 0.5, 0.155, 0.25 * k, { Frente = 0.5, Salta = 0.46, Pele = tom(c1, -0.2), Tam = 50, Pupila = "fenda" })
	else
		local r = e.Rosto
		e:OlhosEm(cranio, 0.5, 0.155, 0.25 * k, { Frente = 0.5, Salta = 0.46, Pele = tom(c1, -0.2), Tam = 50, Pupila = "fenda" })
		if r then
			e.Rosto = r
		end
	end
	if e.Q >= 1 then
		for _, l in { 1, -1 } do -- crista óssea sobre os olhos
			for i = 0, 3 do
				local p, n = cranio:Pele(0.4 + i * 0.075, 0.075 * l)
				M:Cone(p - n * 0.04 * k, unit(n + vec(0.2 * l, 0.1, 0.9)), 0.085 * k, (0.24 + 0.06 * i) * k, tom(c1, 0.1), c3, e:N(7, 4))
			end
		end
	end
	-- chifres
	if d.chifres then
		local ch = cor(d.chifres)
		for _, l in { 1, -1 } do
			e:Gomos(P(0.34 * l, 0.56, 0.2), P(0.62 * l, 1.15, 0.2), P(0.95 * l, 1.25, 1.05), P(0.72 * l, 2.05, 1.6), 13, 0.24 * k, 0.045 * k, ch, tom(ch, -0.22), { Ponta = "#FFFFFF", Abre = 1.13 })
			e:Gomos(P(0.66 * l, 0.1, 0.3), P(0.95 * l, 0.12, 0.5), P(1.15 * l, 0.18, 0.75), P(1.2 * l, 0.45, 1.15), 7, 0.14 * k, 0.03 * k, ch, tom(ch, -0.22), { Abre = 1.13 })
			e:Gomos(P(0.56 * l, -0.28, 0.25), P(0.74 * l, -0.34, 0.4), P(0.88 * l, -0.34, 0.62), P(0.98 * l, -0.2, 0.92), 5, 0.1 * k, 0.025 * k, ch, tom(ch, -0.22), { Abre = 1.13 })
		end
	end
	-- leques na nuca
	if d.leque or d.T == "dragao" then
		for _, l in { 1, -1 } do
			e:Barbatana(function(t)
				local a = -0.55 + t * 1.55
				return P((0.7 - 0.12 * abs(t - 0.5)) * l, 0.12 + sin(a) * 0.5, 0.3 + (1 - cos(a)) * 0.3)
			end, function(t)
				local a = rad(-52 + t * 118)
				local L = 1.0 + 0.32 * sin(t * pi)
				return P((0.62 + cos(a) * L * 0.72) * l, 0.1 + sin(a) * L, 0.55 + L * 0.62)
			end, tom(c3, -0.22), tom(c3, 0.24), { Raios = 7, Grosso = 0.035 * k, Recorte = 0.24, Vira = l < 0, Mat = "Fabric", CorRaio = tom(c1, 0.12) })
		end
	elseif e.Q >= 1 then
		-- barbatana de moreia
		e:Barbatana(function(t)
			local p = cranio:Ponto(0.55 + t * 0.4, 0)
			return p - Y * 0.04 * k
		end, function(t)
			local p = cranio:Ponto(0.55 + t * 0.4, 0)
			return p + vec(0, (0.12 + 0.3 * sin((0.15 + t * 0.7) * pi)) * k, 0.2 * k)
		end, tom(c3, -0.1), tom(c3, 0.2), { Raios = 5, Grosso = 0.035 * k })
	end
	if d.bigodes then
		for _, l in { 1, -1 } do
			e:Gomos(P(0.36 * l, 0.08, -1.45), P(1.1 * l, 0.5, -2.0), P(1.6 * l, -0.5, -1.4), P(2.3 * l, 0.25, -0.5), 18, 0.075 * k, 0.018 * k, d.bigodes, tom(cor(d.bigodes), 0.25), { Lados = 7, Abre = 1.06 })
			e:Mecha(P(0.1 * l, -0.42, -1.25), vec(0.15 * l, -1, 0.3), 7, 0.62 * k, 0.16 * k, { d.bigodes, tom(cor(d.bigodes), 0.25) }, { Abre = 0.35, Raio = 0.12 * k })
		end
	end
	return cranio
end

local T = {}

-- SERPENTE enrolada, de pescoço erguido ---------------------------------------------------------------------------------------------------
function T.serpente(e, d)
	local g = 0.86 + 0.24 * ((d.grosso or 1) - 0.6)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local luz = d.olhar == "brilho"
	local ncab = d.cabecas or 1
	local r0 = 0.66 * g
	-- espiral: nasce no pé do pescoço, dá duas voltas descendo e termina atrás
	local est, giro = {}, {}
	local N = 26
	local A0, A1 = 0.12 * pi, 3.62 * pi
	local function raioDe(t: number): number
		return r0 * (1 - 0.34 * suave(0.35, 1, t))
	end
	local function centro(t: number): (vector, number)
		local a = A0 + (A1 - A0) * t
		local volta = a / (2 * pi)
		local R = (1.0 + 0.52 * suave(0.55, 1.15, volta) + 0.1 * volta) * g * (if ncab > 1 then 1.12 else 1)
		local y = (0.28 - 1.22 * suave(0.5, 1.22, volta)) * g
		return vec(sin(a) * R, y, cos(a) * R + 0.25), a
	end
	est[1] = { 0, 0.72 * g, 0.12, r0 * 0.86, r0 * 0.86, r0 * 0.86 }
	est[2] = { 0.06, 0.42 * g, 0.72 * g + 0.1, r0 * 0.96, r0 * 0.96, r0 * 0.96 }
	for i = 0, N do
		local t = i / N
		local p, a = centro(t)
		local r = raioDe(t)
		est[#est + 1] = { p.x, p.y, p.z, r, r * 0.94, r * 0.86 }
		giro[i] = a
	end
	local corpo = Forma.Nova(est, { Fino = 2, Capa0 = 0.2, Capa1 = 0.1 })
	e.Corpo = corpo
	local comp = corpo.Comp
	local function pele(p, n, s, f)
		if n.y < -0.45 then
			return c2
		end
		local u = s * comp / g
		local fx = if f > 0.5 then f - 1 else f
		if d.aneis then
			local w = (u / 0.95) % 1
			local borda = 0.33 + 0.1 * cos(fx * 4 * pi)
			return if w < borda then (if w < 0.06 or w > borda - 0.06 then tom(c3, 0.25) else c3) else (if ruido(p.x * 2.4, p.y * 2.4, p.z * 2.4) > 0.24 then tom(c1, 0.16) else c1)
		end
		-- losangos no dorso
		local w = abs((u / 1.15) % 1 - 0.5) * 2 + abs(fx) * 5.2
		return if w < 0.46 then c3 elseif w < 0.72 then tom(c1, -0.4) elseif ruido(p.x * 2, p.y * 2, p.z * 2) > 0.2 then mist(c1, c2, 0.28) else c1
	end
	e:Cobrir(corpo, "escamas", 0.3 * g, pele, { Alt = 0.15, Var = 0.09 })
	-- crista de raios por todo o corpo, virada para fora da espiral
	local alt = if d.leque then 0.62 else 0.3
	e:Barbatana(function(t)
		local s = 0.1 + t * 0.89
		local p, n = corpo:Pele(s, -0.03 - 0.1 * suave(0.35, 0.6, s))
		return p - n * 0.06
	end, function(t)
		local s = 0.1 + t * 0.89
		local p, n, ds = corpo:Pele(min(s + 0.012, 0.995), -0.03 - 0.1 * suave(0.35, 0.6, s))
		return p + unit(n + Y * 0.35) * (alt * g * (0.35 + 0.65 * suave(0, 0.12, t)) * (1 - 0.45 * t)) + ds * 0.18
	end, tom(c3, -0.24), tom(c3, 0.22), { Raios = if d.leque then 40 else 34, Grosso = 0.04, Recorte = if d.leque then 0.3 else 0.16, Mat = "Fabric", CorRaio = if d.leque then tom(c1, 0.1) else c3 })
	-- pintas de luz nas laterais
	if luz and e.Q >= 1 then
		local n = e:N(34, 10)
		for i = 0, n - 1 do
			local s = 0.12 + 0.86 * i / n
			local p, no, ds = corpo:Pele(s, -0.27)
			local r = (0.085 - 0.04 * i / n) * g * (if i % 3 == 0 then 1.35 else 0.9)
			e:M("Neon"):Bola(Malha.Apoiar(p + no * 0.045, no, ds), r, r * 0.6, r * 1.3, if i % 3 == 0 then tom(c3, 0.35) else c3, { U = e:N(10, 6), V = e:N(6, 4) })
		end
	end
	-- CAUDA erguida
	local pf, af = centro(1)
	local tg = unit(vec(cos(af), 0, -sin(af)))
	e:Abrir("Cauda", pf, function()
		local lado = vec(-tg.z, 0, tg.x) -- para fora da espiral
		if dot(lado, vec(sin(af), 0, cos(af))) < 0 then
			lado = -lado
		end
		local rc = raioDe(1)
		local pts = { { -0.12, 0, 0, 1 }, { 0.6, 0.02, 0.05, 0.86 }, { 1.3, 0.16, 0.18, 0.66 }, { 1.85, 0.62, 0.3, 0.46 }, { 2.05, 1.25, 0.3, 0.28 }, { 1.95, 1.8, 0.2, 0.14 } }
		local es = {}
		for i, q in pts do
			local p = tg * (q[1] * g) + Y * (q[2] * g) + lado * (q[3] * g)
			es[i] = { p.x, p.y, p.z, rc * q[4], rc * q[4] * 0.94, rc * q[4] * 0.88 }
		end
		local f = Forma.Nova(es, { Capa0 = 0.1, Capa1 = 0.6, Fino = 4 })
		e:Cobrir(f, "escamas", 0.25 * g, function(p, n, s, w)
			return if s > 0.86 then c3 else pele(p, n, s * 0.2, w)
		end, { Alt = 0.15 })
		local fim = tg * (1.97 * g) + Y * (1.72 * g) + lado * (0.22 * g)
		if d.leque then
			e:Caudal(fim, unit(Y + tg * 0.05), 0.24 * g, 1.35 * g, 1.7 * g, tom(c3, -0.2), tom(c3, 0.25), { Garfo = 0.4, Raios = 10, Mat = "Fabric", Deitada = true })
		else
			e:Caudal(fim, unit(Y + tg * 0.05), 0.2 * g, 0.7 * g, 0.75 * g, tom(c3, -0.1), tom(c3, 0.25), { Garfo = -0.3, Raios = 7, Mat = "Fabric", Deitada = true })
		end
	end)
	-- PESCOÇOS E CABEÇAS
	for i = 1, ncab do
		local l = i - (ncab + 1) / 2
		local k = (if ncab > 1 then 0.78 else 0.98) * g
		local base = vec(l * 0.62 * g, 0.5 * g, 0.2 + abs(l) * 0.15)
		local quadro = Malha.Girado(base, 0, -l * 30, -l * 13)
		e:Abrir(if i == 1 then "Cabeca" else "Cabeca" .. i, quadro, function()
			local rn = (if ncab > 1 then 0.5 else 0.62) * g
			local h = if ncab > 1 then 1.02 + (1 - abs(l)) * 0.24 else 1
			local pes = Forma.Nova({
				{ 0, -0.55 * g, 0.3 * g, rn * 1.12, rn * 1.12, rn * 1.12 },
				{ 0, 0.25 * g, 0.42 * g, rn * 1.04, rn, rn },
				{ 0, 1.05 * g * h, 0.3 * g, rn * 0.96, rn * 0.92, rn * 0.92 },
				{ 0, 1.75 * g * h, -0.02 * g, rn * 0.92, rn * 0.88, rn * 0.88 },
				{ 0, 2.22 * g * h, -0.5 * g, rn * 0.9, rn * 0.84, rn * 0.84 },
			}, { Cima = Z, Capa0 = 0.1, Capa1 = 0.3, Fino = 4 })
			e:Cobrir(pes, "escamas", 0.27 * g, function(p, n, s, w)
				return if n.z < -0.55 then tom(c2, -0.1) else pele(p, vec(n.x, 0, n.z), s * 0.3, w)
			end, { Alt = 0.15 })
			placas(e, pes, 0.06, 0.98, 13, 0.335, 0.665, c2, 0.1 * g)
			e:Barbatana(function(t)
				local p, n = pes:Pele(0.04 + t * 0.94, 0)
				return p - n * 0.05
			end, function(t)
				local p, n = pes:Pele(0.04 + t * 0.94, 0)
				return p + n * (alt * 1.05 * g * (0.75 + 0.25 * sin(t * pi))) + Y * 0.16
			end, tom(c3, -0.24), tom(c3, 0.22), { Raios = 11, Grosso = 0.04, Recorte = 0.24, Mat = "Fabric", CorRaio = if d.leque then tom(c1, 0.1) else c3 })
			local H = vec(0, 2.42 * g * h, -0.78 * g)
			local meio = i == (ncab + 1) // 2
			cabeca(e, d, H, k, meio)
			if meio then
				e.Cabeca = { Junta = e.Junta, Topo = H + vec(0, 0.72 * k, 0.05 * k), R = 0.62 * k, Centro = H, Raio = 1.25 * k }
			end
		end)
	end
	e.Dorso = vec(0.1, 0.95 * g, 1.15 * g)
	e.LarguraDorso = 0.5
end

-- DRAGÃO -----------------------------------------------------------------------------------------------------------------------------------------
function T.dragao(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local brasa = d.olhar == "brilho"
	local gelo = not brasa
	local corpo = Forma.Nova({
		{ 0, 0.42, -1.55, 0.72, 0.7, 0.8 },
		{ 0, 0.16, -1.0, 1.16, 1.05, 1.2 },
		{ 0, 0.0, -0.1, 1.28, 1.1, 1.18 },
		{ 0, 0.04, 0.85, 1.12, 0.98, 0.98 },
		{ 0, 0.14, 1.6, 0.78, 0.74, 0.7 },
		{ 0, 0.2, 2.0, 0.6, 0.58, 0.55 },
	}, { Capa0 = 0.3, Capa1 = 0.2 })
	e.Corpo = corpo
	local function pele(p, n, s, f)
		if n.y < -0.5 then
			return if brasa then tom(c1, -0.2) else c2
		end
		local g = ruido(p.x * 1.6, p.y * 1.6, p.z * 1.6 + 7)
		if brasa then
			return if g > 0.26 then mist(c1, c3, 0.35) elseif g < -0.2 then tom(c1, -0.3) else tom(c1, 0.1)
		end
		return if g > 0.2 then mist(c1, c2, 0.55) elseif g < -0.24 then mist(c1, c3, 0.45) else mist(c1, c3, suave(-0.1, 0.9, n.y) * 0.3)
	end
	local function vestir(forma, passo)
		if brasa then
			-- rocha rachada com lava nas frestas
			e:Cobrir(forma, "mosaico", passo * 1.05, pele, { Var = 0.16, Mat = "Slate", Fundo = "#FF8A24", MatFundo = "Neon", Folga = 0.13, Alt = 0.1, Salto = 0.12 })
		else
			e:Cobrir(forma, "escamas", passo, pele, { Alt = 0.2, Var = 0.08 })
		end
	end
	vestir(corpo, 0.3)
	placas(e, corpo, 0.04, 0.9, 12, 0.345, 0.655, if brasa then c2 else cor("#FFFFFF"), 0.13)
	-- pescoço e cabeça
	e:Abrir("Cabeca", vec(0, 0.85, -1.2), function()
		local pes = Forma.Nova({
			{ 0, -0.55, 0.42, 0.8, 0.8, 0.82 },
			{ 0, 0.15, -0.08, 0.66, 0.66, 0.68 },
			{ 0, 0.95, -0.42, 0.54, 0.55, 0.56 },
			{ 0, 1.62, -0.72, 0.5, 0.5, 0.52 },
			{ 0, 1.95, -1.05, 0.5, 0.48, 0.5 },
		}, { Cima = Z, Capa0 = 0.2, Capa1 = 0.3 })
		vestir(pes, 0.26)
		placas(e, pes, 0.05, 0.97, 11, 0.34, 0.66, if brasa then c2 else cor("#FFFFFF"), 0.1)
		local H = vec(0, 2.12, -1.38)
		d.dentes = true
		cabeca(e, d, H, 1.08, true)
		e.Cabeca = { Junta = e.Junta, Topo = H + vec(0, 0.8, 0.1), R = 0.66, Centro = H, Raio = 1.4 }
		-- espinhos da nuca
		for i = 0, e:N(6, 3) - 1 do
			local s = 0.2 + i / e:N(6, 3) * 0.78
			local p, n = pes:Pele(s, 0)
			local h = 0.5 + 0.12 * sin(s * pi)
			if gelo then
				e:M("Glass0.12"):Cristal(p - n * 0.06, unit(n + Y * 0.45), 0.13, h * 1.25, tom(c3, 0.3), 6)
			else
				e:M("Slate"):Cone(p - n * 0.05, unit(n + Y * 0.45), 0.17, h, tom(c1, -0.1), c3, e:N(8, 4), vec(0, 0.05, 0.1))
			end
		end
	end)
	-- espinhos das costas
	local ne = e:N(8, 4)
	for i = 0, ne - 1 do
		local s = 0.12 + i / (ne - 1) * 0.84
		local p, n = corpo:Pele(s, 0)
		local h = 0.62 + 0.42 * sin(s * pi)
		if gelo then
			e:M("Glass0.12"):Cristal(p - n * 0.08, unit(n + Z * 0.4), 0.17, h * 1.2, tom(c3, 0.3), 6)
			if e.Q >= 2 then
				for _, l in { 1, -1 } do
					local p2, n2 = corpo:Pele(s, 0.045 * l)
					e:M("Glass0"):Cristal(p2 - n2 * 0.06, unit(n2 + Z * 0.5 + X * (0.35 * l)), 0.09, h * 0.62, cor("#FFFFFF"), 6)
				end
			end
		else
			e:M("Slate"):Cone(p - n * 0.06, unit(n + Z * 0.35), 0.24, h, tom(c1, -0.1), c3, e:N(8, 4), vec(0, 0, 0.16))
			if e.Q >= 1 then
				e:M("Neon"):Toro(Malha.Apoiar(p + n * 0.05, unit(n + Z * 0.35)), 0.2, 0.04, e:N(12, 6), 5, cor("#FF9A2E"))
			end
		end
	end
	-- cauda comprida com lança na ponta
	e:Abrir("Cauda", vec(0, 0.2, 1.95), function()
		local f = Forma.Nova({
			{ 0, 0, -0.35, 0.64, 0.62, 0.58 },
			{ 0.1, -0.25, 0.65, 0.52, 0.5, 0.46 },
			{ 0.45, -0.72, 1.6, 0.4, 0.38, 0.35 },
			{ 0.6, -0.78, 2.6, 0.28, 0.27, 0.25 },
			{ 0.2, -0.3, 3.35, 0.18, 0.18, 0.16 },
			{ -0.15, 0.42, 3.75, 0.1, 0.1, 0.09 },
		}, { Capa0 = 0.1, Capa1 = 0.4 })
		vestir(f, 0.25)
		placas(e, f, 0.02, 0.9, 16, 0.36, 0.64, if brasa then c2 else cor("#FFFFFF"), 0.08)
		local n = e:N(9, 4)
		for i = 0, n - 1 do
			local s = 0.06 + i / n * 0.86
			local p, no, ds = f:Pele(s, 0)
			local h = 0.55 * (1 - s * 0.62)
			if gelo then
				e:M("Glass0.12"):Cristal(p - no * 0.05, unit(no + ds * 0.4), 0.12 * (1 - s * 0.5), h * 1.2, tom(c3, 0.3), 6)
			else
				e:M("Slate"):Cone(p - no * 0.05, unit(no + ds * 0.35), 0.17 * (1 - s * 0.5), h, tom(c1, -0.1), c3, e:N(7, 4), ds * 0.1)
			end
		end
		-- lança
		local p0 = vec(-0.15, 0.4, 3.74)
		local dir = unit(vec(-0.35, 1, 0.25))
		local lado = unit(cross(dir, Z))
		local cont = { { 0, -0.1 }, { 0.2, 0.16 }, { 0.58, 0.12 }, { 0.42, 0.5 }, { 0.2, 0.95 }, { 0, 1.5 }, { -0.2, 0.95 }, { -0.42, 0.5 }, { -0.58, 0.12 }, { -0.2, 0.16 } }
		if gelo then
			for i, q in { { 0, 1.5, 0.2 }, { 0.42, 0.95, 0.13 }, { -0.42, 0.95, 0.13 }, { 0.2, 0.7, 0.1 }, { -0.2, 0.7, 0.1 } } do
				e:M("Glass0.12"):Cristal(p0 - dir * 0.05, unit(dir + lado * q[1] * 1.4 + Z * (if i > 3 then 0.5 else 0)), q[3], q[2], if i % 2 == 0 then cor("#FFFFFF") else tom(c3, 0.3), 6)
			end
		else
			e:M("Slate"):Recorte({ p0, lado, dir, cross(lado, dir) }, cont, 0.26, tom(c1, 0.05), { Chanfro = 0.09, Lado = c3 })
			local miolo = {}
			for i, q in cont do
				miolo[i] = { q[1] * 0.5, 0.2 + q[2] * 0.55 }
			end
			e:M("Neon"):Recorte({ p0, lado, dir, cross(lado, dir) }, miolo, 0.3, cor("#FF9A2E"), { Chanfro = 0.02 })
		end
	end)
	-- pernas
	local chao = -2.0
	for nome, s in { PataDF = { 1, -0.95, -0.2 }, PataEF = { -1, -0.95, -0.2 }, PataDT = { 1, 1.05, 0.28 }, PataET = { -1, 1.05, 0.28 } } do
		local tras = s[2] > 0
		e:Abrir(nome, vec(0.92 * s[1], -0.35, s[2]), function()
			e:Perna(vec(0, 0.05, 0), vec(0.12 * s[1], chao + 0.35, s[3]), {
				Raio = if tras then 0.6 else 0.52, Canela = 0.31, Joelho = if tras then 0.22 else -0.12, Pe = "pata", RaioPe = 0.4, AltoPe = 0.34,
				CorPe = tom(c1, -0.05), Tipo = if brasa then "mosaico" else "escamas", Passo = 0.25, Cor = pele, Dedos = 4, TamDedo = 0.5, CorUnha = d.chifres or "#FFF3DC", TamGarra = 1.35,
				Pelo = if brasa then { Mat = "Slate", Fundo = "#FF8A24", MatFundo = "Neon", Folga = 0.12, Alt = 0.09 } else { Alt = 0.2 },
			})
		end)
	end
	e.Dorso = vec(0, 1.1, -0.35)
	e.LarguraDorso = 0.72
	e.AsaZ = 0
	e.EscalaAsa = 1.1
	table.insert(e.Fx, { "luz", e.Junta, vec(0, 0.4, -1), if brasa then cor("#FF8A24") else tom(c1, 0.2), 12 })
end

-- AXOLOTE -----------------------------------------------------------------------------------------------------------------------------------------
function T.axolote(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local pin = d.pintas and cor(d.pintas)
	local gu = cor(d.guelra2 or d.c3)
	local iris = d.guelra2 == "#4DE8FF" -- o arco-íris muda de cor ao longo do corpo
	local ARCO = { cor("#FF7AC8"), cor("#FFB35C"), cor("#FFE66D"), cor("#8CF0A0"), cor("#6FD8FF"), cor("#B79BFF") }
	local function arco(t: number)
		local x = math.clamp(t, 0, 0.999) * (#ARCO - 1)
		local i = floor(x)
		return mist(ARCO[i + 1], ARCO[i + 2], suave(0, 1, x - i))
	end
	local corpo = Forma.Nova({
		{ 0, 0.02, -0.75, 0.8, 0.7, 0.6 },
		{ 0, 0.04, -0.1, 0.98, 0.86, 0.68 },
		{ 0, 0.02, 0.8, 0.94, 0.84, 0.64 },
		{ 0, 0.04, 1.55, 0.64, 0.64, 0.48 },
		{ 0, 0.08, 1.95, 0.46, 0.5, 0.38 },
	}, { Capa0 = 0.3, Capa1 = 0.2 })
	e.Corpo = corpo
	local function pele(z0: number)
		return function(p, n, s, f)
			if n.y < -0.4 then
				return c2
			end
			local w = p + vec(0, 0, z0)
			if pin and ruido(w.x * 1.35 + 5, w.y * 1.35, w.z * 1.35) > 0.27 then
				return pin
			end
			local c = if iris then mist(c1, arco((w.z + 1.9) / 6.4), 0.62) else (if ruido(w.x * 2, w.y * 2, w.z * 2) < -0.2 then tom(c1, 0.16) else c1)
			return mist(c, c2, suave(0.05, -0.4, n.y))
		end
	end
	e:Cobrir(corpo, "mosaico", 0.2, pele(0), { Var = 0.07, Longo = 1.15 })
	-- barbatana do dorso
	e:Barbatana(function(t)
		return corpo:Ponto(0.34 + t * 0.62, 0) - Y * 0.05
	end, function(t)
		return corpo:Ponto(0.34 + t * 0.62, 0) + vec(0, 0.1 + 0.5 * suave(0, 1, t), 0.16)
	end, if iris then c3 else tom(c3, -0.08), tom(gu, 0.15), { Raios = 9, Grosso = 0.045, Mat = "Fabric", Recorte = 0.1 })
	-- CABEÇA larga e sorridente
	e:Abrir("Cabeca", vec(0, 0.12, -0.72), function()
		local cr = Forma.Nova({
			{ 0, -0.02, -1.62, 0.82, 0.38, 0.36, 2.3 },
			{ 0, 0.04, -1.34, 1.2, 0.68, 0.56, 2.3 },
			{ 0, 0.1, -0.82, 1.42, 0.92, 0.7, 2.25 },
			{ 0, 0.1, -0.25, 1.26, 0.9, 0.7, 2.1 },
			{ 0, 0.0, 0.25, 0.84, 0.72, 0.6 },
		}, { Capa0 = 0.35, Capa1 = 0.2 })
		e:Cobrir(cr, "mosaico", 0.19, pele(-0.9), { Var = 0.07, Longo = 1.1 })
		e:OlhosEm(cr, 0.35, 0.165, 0.29, { Frente = 0.55, Salta = 0.3, Pele = tom(c1, -0.12), Tam = 62, Iris = d.iris or "#2A2028" })
		-- boca: sorriso de orelha a orelha, língua de fora
		e:Risco(cr, { { 0.4, 0.27 }, { 0.3, 0.315 }, { 0.17, 0.36 }, { 0.09, 0.43 }, { 0.075, 0.5 }, { 0.09, 0.57 }, { 0.17, 0.64 }, { 0.3, 0.685 }, { 0.4, 0.73 } }, 0.055, tom(c1, -0.62), { Sobe = 0.02 })
		local pl = cr:Pele(0.085, 0.545)
		e:M("Leather"):Tubo(Malha.Suave({ pl + vec(0, 0.05, 0.16), pl + vec(0, -0.02, -0.1), pl + vec(0, -0.2, -0.2), pl + vec(0, -0.36, -0.16) }, 3), function(t)
			return 0.15 * (1 - t * 0.25)
		end, function(_, a)
			return if a > 0.42 and a < 0.58 then cor("#E8456A") else cor("#FF7A96")
		end, { Lados = e:N(10, 5), Achata = 0.4, Bico = 0.09, Cima = -Z })
		for _, l in { 1, -1 } do
			local p, n = cr:Pele(0.3, 0.255 * l)
			e:M():Bola(Malha.Apoiar(p + n * 0.02, n), 0.17, 0.03, 0.12, tom(cor("#FF7FA5"), 0.05), { U = 14, V = 5 })
			e:M():Bola(Malha.Apoiar(cr:Ponto(0.075, 0.07 * l), unit(vec(0.2 * l, 0.5, -1))), 0.035, 0.02, 0.035, tom(c1, -0.6), { U = 8, V = 5 })
			-- três guelras em ramo, com franja dos dois lados
			for i, q in { { 0.62, 52, 1.55 }, { 0.2, 14, 1.75 }, { -0.22, -20, 1.45 } } do
				local a = rad(q[2])
				local p0 = vec(1.12 * l, 0.1 + q[1], -0.25)
				local dir = vec(cos(a) * l, sin(a), 0)
				local L = q[3]
				local pts = Malha.Bezier(p0 - dir * 0.2, p0 + dir * (L * 0.4) + Z * 0.05, p0 + dir * (L * 0.72) + Z * 0.5, p0 + dir * L + vec(0, 0.32, 0.72), e:N(12, 4))
				e:M():Tubo(pts, function(t)
					return 0.15 * (1 - t * 0.68)
				end, function(t, _, j)
					return tom(mist(c3, gu, t), (j % 2) * 0.12 - 0.05)
				end, { Gomos = true, Lados = e:N(8, 4), Abre = 1.1, Bico = 0.06 })
				if e.Q >= 1 then
					local m = #pts
					for j = 2, m do
						local t = (j - 1) / (m - 1)
						local tg = unit(pts[j] - pts[j - 1])
						local fora = unit(cross(tg, Z))
						for _, w in { 1, -1 } do
							for v = 0, if e.Q >= 3 then 1 else 0 do
								local f = unit(fora * w + tg * 0.75 + Z * (0.25 + v * 0.55))
								local no = unit(-Z - f * dot(-Z, f))
								e:M("Fabric"):Lasca(pts[j], f, no, 0.62 * (0.7 + 0.45 * sin(t * pi)), 0.17, 0.04, -0.08, mist(c3, gu, 0.55 + v * 0.2), tom(gu, 0.28), e.Q < 3)
							end
						end
					end
				end
			end
		end
		e.Cabeca = { Junta = e.Junta, Topo = vec(0, 1.0, -0.7), R = 0.78, Centro = vec(0, 0.1, -0.7), Raio = 1.5 }
	end)
	-- CAUDA de girino
	e:Abrir("Cauda", vec(0, 0.08, 1.85), function()
		local f = Forma.Nova({
			{ 0, 0, -0.25, 0.5, 0.52, 0.4 },
			{ 0.05, 0.02, 0.5, 0.36, 0.38, 0.3 },
			{ 0.2, 0.08, 1.3, 0.22, 0.24, 0.2 },
			{ 0.05, 0.2, 2.1, 0.08, 0.09, 0.08 },
		}, { Capa0 = 0.1, Capa1 = 0.6 })
		e:Cobrir(f, "mosaico", 0.18, pele(1.9), { Var = 0.07 })
		local function membrana(sinal, c, alt)
			e:Barbatana(function(t)
				return f:Ponto(0.02 + t * 0.95, if sinal > 0 then 0 else 0.5) - Y * (0.05 * sinal)
			end, function(t)
				local p = f:Ponto(0.02 + t * 0.95, if sinal > 0 then 0 else 0.5)
				return p + vec(0, sinal * alt * (0.55 + 0.62 * sin((0.12 + t * 0.62) * pi)) * (1 - 0.35 * t), 0.18 + t * 0.5)
			end, c, tom(gu, 0.18), { Raios = 13, Grosso = 0.045, Mat = "Fabric", Recorte = 0.1, Curva = function(t, w)
				return sin(t * 9) * w * 0.07
			end })
		end
		membrana(1, if iris then c3 else tom(c3, -0.08), 0.78)
		membrana(-1, if iris then c3 else tom(c3, -0.08), 0.5)
	end)
	-- patinhas com dedos de bolinha
	for nome, s in { PataDF = { 1, -0.35, -0.35 }, PataEF = { -1, -0.35, -0.35 }, PataDT = { 1, 1.1, 0.2 }, PataET = { -1, 1.1, 0.2 } } do
		e:Abrir(nome, vec(0.72 * s[1], -0.3, s[2]), function()
			local pe = vec(0.62 * s[1], -0.62, s[3])
			e:M():Tubo(Malha.Suave({ vec(-0.1 * s[1], 0.05, 0), vec(0.38 * s[1], -0.16, s[3] * 0.2), pe }, 4), function(t)
				return 0.27 - 0.08 * t
			end, function(t, _, j)
				return tom(c1, (j % 2) * 0.09 - 0.03)
			end, { Gomos = true, Lados = e:N(12, 5), Abre = 1.05, Bico = 0.1 })
			for k = -1.5, 1.5 do
				local a = rad(k * 30) + (if s[1] > 0 then 0.35 else -0.35)
				local f = vec(sin(a), 0, -cos(a))
				local ponta = pe + f * 0.42 - Y * 0.08
				e:M():Tubo({ pe, pe + f * 0.24 - Y * 0.02, ponta }, function(t)
					return 0.1 - 0.025 * t
				end, tom(c1, 0.06), { Lados = e:N(8, 4) })
				e:M():Bola({ ponta, X, Y, Z }, 0.105, 0.085, 0.105, c3, { U = e:N(10, 5), V = e:N(7, 4) })
			end
		end)
	end
	if iris then
		table.insert(e.Fx, { "luz", e.Junta, vec(0, 0.6, 0), cor("#FF9DE8"), 9 })
	end
	e.Dorso = vec(0, 0.88, 0.3)
	e.LarguraDorso = 0.6
end

return T
