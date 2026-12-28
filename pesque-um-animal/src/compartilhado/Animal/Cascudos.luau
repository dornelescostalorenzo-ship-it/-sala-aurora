--!native
--!nonstrict
-- Quem anda de casca: siri, ermitão, camarão, aranha e tartarugas.
local Escultor = require(script.Parent.Escultor)
local Malha, Forma, Tinta = Escultor.Malha, Escultor.Forma, Escultor.Malha.Tinta

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, abs, max, min, floor, rad, sqrt = math.sin, math.cos, math.pi, math.abs, math.max, math.min, math.floor, math.rad, math.sqrt
local tom, cor, mist = Tinta.Tom, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local ruido = math.noise
local PRETO, OURO = cor("#17121F"), cor("#FFC93C")

local function suave(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- segmento de pata: tronco em gomos com espinhos
local function segmento(e, a: vector, b: vector, r0: number, r1: number, c1, c2, mat)
	local m = (a + b) / 2 + Y * mag(b - a) * 0.08
	e:M(mat):Tubo(Malha.Suave({ a, m, b }, e:N(4, 1)), function(t)
		return r0 + (r1 - r0) * t
	end, function(t, _, i)
		return tom(mist(c1, c2, t), (i % 2) * 0.1 - 0.04)
	end, { Gomos = true, Lados = e:N(9, 5), Abre = 1.1, Bico = r1 * 0.6 })
end

-- BOTA de couro com sola, salto e fivela
local function bota(e, p: vector, r: number, frente: vector)
	local M = e:M("Leather")
	local couro, sola = cor("#8A5A2B"), cor("#3A2416")
	local q = Malha.Apoiar(p, Y, frente)
	local n = e:N(16, 7)
	M:Torno(q, { { r * 1.02, 0.1 * r }, { r, 0.6 * r }, { r * 0.92, 1.4 * r }, { r * 1.05, 2.1 * r }, { r * 1.18, 2.25 * r }, { r * 1.1, 2.45 * r }, { r * 0.9, 2.4 * r } }, n, function(t, a, i)
		return if i >= 5 then tom(couro, 0.3) else tom(couro, (floor(a * n) % 2) * 0.07 - 0.03)
	end)
	M:Bola({ Malha.Por(q, 0, 0.42 * r, -0.85 * r), q[2], q[3], q[4] }, 0.92 * r, 0.62 * r, 1.15 * r, function(_, y)
		return tom(couro, y * 0.12 + 0.03)
	end, { U = n, V = e:N(8, 4) })
	local pts = {}
	for i = 0, n - 1 do
		local a = i / n * 2 * pi
		pts[i + 1] = { cos(a) * r * 1.05, sin(a) * r * 1.58 + 0.5 * r }
	end
	M:Recorte({ Malha.Por(q, 0, -0.06 * r, 0), q[2], -q[4], q[3] }, pts, 0.26 * r, sola, { Chanfro = 0.05 * r })
	e:M("Metal"):Caixa({ Malha.Por(q, 0, 1.0 * r, -1.02 * r), q[2], q[3], q[4] }, 0.5 * r, 0.42 * r, 0.14 * r, OURO, 0.05 * r)
	M:Toro({ Malha.Por(q, 0, 1.0 * r, 0), q[2], q[3], q[4] }, 0.99 * r, 0.12 * r, n, 5, sola, { Alto = 1.4 })
end

-- PINÇA grande com dentes; vai dentro da junta já aberta. l = lado, t = tamanho
local function pinca(e, l: number, t: number, c1, c2, c3, pele)
	-- braço em dois gomos
	segmento(e, vec(-0.1 * l, 0, 0.05) * t, vec(0.62 * l, 0.2, -0.45) * t, 0.2 * t, 0.24 * t, c1, c1)
	segmento(e, vec(0.62 * l, 0.2, -0.45) * t, vec(0.55 * l, 0.3, -1.05) * t, 0.24 * t, 0.28 * t, c1, c3)
	-- palma e dedo fixo
	local o = vec(0.5 * l, 0.32, -1.1) * t
	local palma = Forma.Nova({
		{ o.x, o.y, o.z, 0.28 * t, 0.26 * t, 0.26 * t },
		{ o.x - 0.02 * l * t, o.y + 0.08 * t, o.z - 0.5 * t, 0.46 * t, 0.56 * t, 0.52 * t },
		{ o.x - 0.1 * l * t, o.y - 0.02 * t, o.z - 1.0 * t, 0.36 * t, 0.3 * t, 0.48 * t },
		{ o.x - 0.2 * l * t, o.y - 0.22 * t, o.z - 1.5 * t, 0.2 * t, 0.16 * t, 0.24 * t },
		{ o.x - 0.32 * l * t, o.y - 0.12 * t, o.z - 1.95 * t, 0.06 * t, 0.06 * t, 0.07 * t },
	}, { Capa0 = 0.4, Capa1 = 0.8 })
	e:Cobrir(palma, "mosaico", 0.19, pele, { Var = 0.09 })
	-- dedo que abre
	local dedo = Forma.Nova({
		{ o.x - 0.04 * l * t, o.y + 0.42 * t, o.z - 0.72 * t, 0.26 * t, 0.26 * t, 0.24 * t },
		{ o.x - 0.1 * l * t, o.y + 0.7 * t, o.z - 1.18 * t, 0.24 * t, 0.26 * t, 0.17 * t },
		{ o.x - 0.2 * l * t, o.y + 0.56 * t, o.z - 1.62 * t, 0.16 * t, 0.18 * t, 0.12 * t },
		{ o.x - 0.32 * l * t, o.y + 0.2 * t, o.z - 1.94 * t, 0.05 * t, 0.06 * t, 0.05 * t },
	}, { Capa0 = 0.5, Capa1 = 0.8 })
	e:Cobrir(dedo, "mosaico", 0.17, function(p, n, s, f)
		return if s > 0.72 then tom(c1, -0.35) else pele(p, n, s, f)
	end, { Var = 0.09 })
	if e.Q >= 1 then
		local M = e:M()
		for i = 0, 5 do
			local s = 0.5 + i * 0.075
			local p, n = palma:Pele(s, 0)
			M:Pedra({ p, X, Y, Z }, 0.085 * t * (1 - i * 0.1), 0.1 * t * (1 - i * 0.1), 0.085 * t, cor("#FFF6E6"), 0.06, e.rnd, e.Q >= 3)
			local p2 = dedo:Pele(0.3 + i * 0.1, 0.5)
			M:Pedra({ p2, X, Y, Z }, 0.075 * t * (1 - i * 0.1), 0.09 * t * (1 - i * 0.1), 0.075 * t, cor("#FFF6E6"), 0.06, e.rnd, e.Q >= 3)
		end
		for i = 0, 4 do -- crista de espinhos por cima
			local p, n = palma:Pele(0.16 + i * 0.07, 0.03 * (if i % 2 == 0 then 1 else -1))
			M:Cone(p - n * 0.02, n, 0.07 * t, 0.2 * t, tom(c1, 0.1), c2, 6)
		end
	end
end

local T = {}

-- olhos na ponta de hastes
local function hastes(e, d, x: number, y: number, z: number, h: number, r: number, c1)
	for _, l in { 1, -1 } do
		e:M():Tubo(Malha.Suave({ vec(x * l, y, z), vec(x * 1.12 * l, y + h * 0.5, z - 0.05), vec(x * 1.2 * l, y + h, z - 0.08) }, 3), function(t)
			return r * (0.62 - 0.14 * t)
		end, function(t, _, i)
			return tom(c1, (i % 2) * 0.1 - 0.02)
		end, { Gomos = true, Lados = e:N(10, 5), Abre = 1.1 })
	end
	e:Olhos(x * 1.2, y + h + r * 0.55, z - 0.1, r, { Gira = 14, Pele = tom(c1, -0.06), Tam = 52, Iris = d.iris or "#3A2030" })
	e.Rosto = { Junta = e.Junta, X = x * 1.2, Y = y + h + r * 0.55, Z = z - 0.1, R = r, D = unit(vec(0.24, 0.03, -0.97)) }
end

function T.caranguejo(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local function pele(p, n, s, f)
		local g = ruido(p.x * 1.7 + 2, p.y * 1.7, p.z * 1.7)
		if n.y < -0.25 then
			return c2
		end
		return if g > 0.3 then tom(c2, -0.05) elseif g < -0.22 then c3 else c1
	end
	local bau = d.casa == "bau"
	local k = if bau then 0.72 else 1
	local oz = if bau then -0.75 else 0
	local corpo = Forma.Nova({
		{ 0, 0.05, -1.0 * k + oz, 0.95 * k, 0.24 * k, 0.24 * k, 2.6 },
		{ 0, 0.1, -0.7 * k + oz, 1.5 * k, 0.5 * k, 0.4 * k, 2.4 },
		{ 0, 0.12, -0.05 * k + oz, 1.75 * k, 0.74 * k, 0.5 * k, 2.2 },
		{ 0, 0.08, 0.6 * k + oz, 1.42 * k, 0.56 * k, 0.42 * k, 2.3 },
		{ 0, 0, 0.98 * k + oz, 0.8 * k, 0.28 * k, 0.24 * k, 2.4 },
	}, { Capa0 = 0.4, Capa1 = 0.4 })
	e.Corpo = corpo
	e:Cobrir(corpo, "mosaico", 0.21, pele, { Var = 0.1, Longo = 1.3 })
	if e.Q >= 1 and not bau then
		for i = 0, e:N(9, 4) - 1 do -- borda de espinhos
			local s = 0.2 + i / e:N(9, 4) * 0.62
			for _, l in { 1, -1 } do
				local p, n = corpo:Pele(s, 0.225 * l)
				e:M():Cone(p - n * 0.05, unit(n + Y * 0.25), 0.13, 0.36 * (0.7 + 0.5 * sin(s * pi)), c3, c2, if e.Q >= 3 then 7 else 4)
			end
		end
		for i = 1, 11 do -- verrugas do casco
			local p, n = corpo:Pele(0.3 + (i * 0.618 % 1) * 0.5, -0.12 + (i * 0.381 % 1) * 0.24)
			e:M():Bola(Malha.Apoiar(p, n), 0.11, 0.09, 0.11, tom(c2, -0.03), { U = e:N(10, 6), V = 5, De = -10 })
		end
	end
	hastes(e, d, 0.42 * k, 0.5 * k, -0.78 * k + oz, 0.46 * k, 0.34 * k, c1)
	-- boca: mandíbulas e sorriso
	e:Risco(corpo, { { 0.16, 0.34 }, { 0.09, 0.42 }, { 0.075, 0.5 }, { 0.09, 0.58 }, { 0.16, 0.66 } }, 0.05 * k, tom(c1, -0.6))
	for _, l in { 1, -1 } do
		e:M():Tubo(Malha.Suave({ vec(0.3 * l, -0.02, -1.0) * k + Z * oz, vec(0.26 * l, -0.2, -1.14) * k + Z * oz, vec(0.08 * l, -0.3, -1.12) * k + Z * oz }, 3), 0.055 * k, c3, { Lados = 6 })
		e:M():Bola(Malha.Apoiar(vec(0.8 * l, 0.08, -0.92) * k + Z * oz, unit(vec(0.3 * l, 0, -1))), 0.14 * k, 0.03, 0.1 * k, cor("#FF9A8E"), { U = 10, V = 5 })
		-- anteninhas
		e:M():Tubo(Malha.Suave({ vec(0.16 * l, 0.34, -0.98) * k + Z * oz, vec(0.24 * l, 0.6, -1.3) * k + Z * oz, vec(0.42 * l, 0.62, -1.62) * k + Z * oz }, 3), function(t)
			return 0.04 * (1 - t * 0.7) * k
		end, c2, { Lados = 5 })
	end
	-- pinças (a direita é maior)
	for _, l in { 1, -1 } do
		e:Abrir(if l == 1 then "GarraD" else "GarraE", vec(1.4 * l, 0.06, -0.55) * k + Z * oz, function()
			pinca(e, l, (if l == 1 then 1.02 else 0.84) * k, c1, c2, c3, pele)
		end)
	end
	-- pernas
	local chao = -1.12
	for _, l in { 1, -1 } do
		for i = 1, 3 do
			local z = (-0.25 + (i - 1) * 0.42) * k + oz
			e:Abrir("Pata" .. (if l == 1 then "D" else "E") .. i, vec(1.35 * l * k, -0.05, z), function()
				local abre = (i - 2) * 0.55
				local joelho = vec(0.75 * l, 0.42, abre * 0.7) * k
				local canela = vec(1.28 * l, -0.32, abre * 1.15) * k
				local pe = vec(1.42 * l * k, chao + 0.05, abre * 1.3 * k)
				segmento(e, vec(-0.1 * l, 0, 0), joelho, 0.19 * k, 0.17 * k, c1, c1)
				segmento(e, joelho, canela, 0.17 * k, 0.12 * k, c1, c3)
				if d.botas then
					segmento(e, canela, pe + Y * 0.45, 0.12, 0.11, c3, c3)
					bota(e, pe + Y * 0.06, 0.225, unit(vec(l, 0, abre * 0.6)))
				else
					segmento(e, canela, pe + Y * 0.12, 0.12 * k, 0.05 * k, c3, tom(c1, -0.35))
					e:M():Cone(pe + Y * 0.14, unit(vec(0.15 * l, -1, 0)), 0.05 * k, 0.16, tom(c1, -0.4), nil, 5)
				end
				if e.Q >= 3 then
					for j = 0, 2 do
						local p = vec(0, 0, 0) + joelho * ((j + 1) / 3.4)
						e:M():Cone(p + Y * 0.15 * k, Y, 0.05 * k, 0.15 * k, c2, nil, 5)
					end
				end
			end)
		end
	end
	if bau then
		-- baú do tesouro no lugar da concha
		local W, H, C = 2.5, 1.25, 1.75
		local o = vec(0, -0.28, 0.72)
		local Md, Me = e:M("Wood"), e:M("Metal")
		local rnd = e.rnd
		local function P(x, y, z)
			return o + vec(x, y, z)
		end
		-- tábuas da caixa
		for i = 0, 3 do
			local y = -H / 2 + H * (i + 0.5) / 4
			for _, q in { { 0, C / 2, W, 0.14 }, { 0, -C / 2, W, 0.14 } } do
				Md:Caixa({ P(q[1], y, q[2]), X, Y, Z }, q[3], H / 4 * 0.94, q[4], Tinta.Varia(cor("#8A5630"), rnd(), rnd(), 0.18), 0.03)
			end
			for _, l in { 1, -1 } do
				Md:Caixa({ P(W / 2 * l, y, 0), X, Y, Z }, 0.14, H / 4 * 0.94, C, Tinta.Varia(cor("#7A4A28"), rnd(), rnd(), 0.18), 0.03)
			end
		end
		Md:Caixa({ P(0, -H / 2, 0), X, Y, Z }, W, 0.12, C, cor("#5E3A1E"), 0)
		-- cintas e cantoneiras
		for _, x in { -0.92, 0, 0.92 } do
			for _, z in { 1, -1 } do
				Me:Caixa({ P(x, 0, (C / 2 + 0.06) * z), X, Y, Z }, 0.24, H * 1.03, 0.1, OURO, 0.03)
				if e.Q >= 2 then
					for i = -1, 1 do
						Me:Bola(Malha.Apoiar(P(x, i * 0.42, (C / 2 + 0.11) * z), Z * z), 0.055, 0.05, 0.055, cor("#FFE69A"), { U = 8, V = 4, De = 0 })
					end
				end
			end
		end
		for _, l in { 1, -1 } do
			for _, z in { 1, -1 } do
				Me:Caixa({ P(W / 2 * l, 0, C / 2 * z), X, Y, Z }, 0.24, H * 1.05, 0.24, tom(OURO, -0.08), 0.05)
			end
		end
		-- tampa abaulada, entreaberta
		local eixo = P(0, H / 2, C / 2)
		local ab = rad(-34)
		local function Tp(x, a, r)
			-- arco da tampa em volta de um eixo ao longo de X
			local yy, zz = sin(a) * r * 0.78, -C / 2 + cos(a) * r
			local ry = yy * cos(ab) - zz * sin(ab)
			local rz = yy * sin(ab) + zz * cos(ab)
			return eixo + vec(x, ry + 0.08, rz)
		end
		local nA = e:N(10, 5)
		for i = 0, nA - 1 do
			local a0, a1 = (i + 0.03) / nA * pi, (i + 0.97) / nA * pi
			local c = Tinta.Varia(cor("#94602F"), rnd(), rnd(), 0.16)
			local r = C / 2 + 0.04
			Md:Quad(Tp(W / 2, a0, r), Tp(-W / 2, a0, r), Tp(-W / 2, a1, r), Tp(W / 2, a1, r), c)
			Md:Quad(Tp(-W / 2, a0, r - 0.14), Tp(W / 2, a0, r - 0.14), Tp(W / 2, a1, r - 0.14), Tp(-W / 2, a1, r - 0.14), tom(c, -0.35))
			for _, l in { 1, -1 } do
				local x = W / 2 * l
				local p0, p1, m = Tp(x, a0, r), Tp(x, a1, r), Tp(x, pi / 2, 0)
				if l > 0 then
					Md:Tri(m, p1, p0, tom(c, -0.12))
				else
					Md:Tri(m, p0, p1, tom(c, -0.12))
				end
			end
			for _, x in { -0.92, 0, 0.92 } do
				Me:Quad(Tp(x + 0.13, a0, r + 0.05), Tp(x - 0.13, a0, r + 0.05), Tp(x - 0.13, a1, r + 0.05), Tp(x + 0.13, a1, r + 0.05), tom(OURO, (i % 2) * 0.12))
			end
		end
		-- fechadura
		Me:Caixa({ P(0, 0.42, -C / 2 - 0.12), X, Y, Z }, 0.42, 0.46, 0.12, cor("#FFE69A"), 0.06)
		e:M():Bola({ P(0, 0.46, -C / 2 - 0.19), X, Y, Z }, 0.075, 0.075, 0.03, PRETO, { U = 10, V = 5 })
		-- moedas transbordando
		for i = 1, e:N(46, 10) do
			local x, z = rnd(-W / 2 + 0.3, W / 2 - 0.3), rnd(-C / 2 + 0.15, C / 2 - 0.3)
			local y = H / 2 - 0.05 + 0.26 * (1 - (x / 1.1) ^ 2) + rnd(-0.05, 0.05)
			local q = Malha.Girado(P(x, y, z), rnd(-40, 40), rnd(0, 360), rnd(-40, 40))
			Me:Torno(q, { { 0.001, -0.04 }, { 0.2, -0.04 }, { 0.215, 0 }, { 0.2, 0.04 }, { 0.13, 0.045 }, { 0.12, 0.03 }, { 0.001, 0.03 } }, if e.Q >= 3 then 12 else 7, function(_, _, k)
				return if k == 4 or k == 5 then cor("#FFE69A") else tom(OURO, rnd(-0.08, 0.05))
			end)
		end
		for i, c in { "#FF3D5E", "#3FC1FF", "#5CE88A", "#C27BFF" } do
			e:M("Glass0"):Cristal(P(-0.8 + i * 0.38, H / 2 + 0.2, -0.3 + (i % 2) * 0.35), unit(vec(0.3 * (i - 2.5), 1, -0.3)), 0.15, 0.32, cor(c), 8)
		end
	end
	e.Cabeca = { Topo = if bau then vec(0, 0.95, -1.2) else vec(0, 0.72, -0.05), R = if bau then 0.5 else 0.86, Centro = vec(0, 0.4, -0.6), Raio = 1.2 }
	e.Dorso = vec(0, 0.8, 0.2)
end

-- CAMARÃO PIMENTA ------------------------------------------------------------------------------------------------------------------------------
function T.camarao(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local esp = Malha.Suave({ vec(0, 0.55, -0.55), vec(0, 0.95, 0.05), vec(0, 0.95, 0.75), vec(0, 0.45, 1.35), vec(0, -0.28, 1.5), vec(0, -0.82, 1.18) }, 3)
	-- placas sobrepostas do corpo
	local n = #esp
	for i = 1, n - 1, 2 do
		local t = (i - 1) / (n - 1)
		local a, b = esp[i], esp[min(i + 2, n)]
		local r = 0.72 * (1 - t * 0.62)
		local f = Forma.Nova({ { a.x, a.y, a.z, r * 0.94, r, r * 0.9 }, { (a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2, r * 1.0, r * 1.06, r * 0.92 }, { b.x, b.y, b.z, r * 0.92, r * 1.0, r * 0.84 } }, { Capa0 = 0.15, Capa1 = 0.12, Fino = 3 })
		e:Cobrir(f, "mosaico", 0.17, function(p, no, s, w)
			return if no.y < -0.3 and abs(w - 0.5) < 0.18 then c2 elseif s > 0.72 then tom(c2, 0.08) else mist(c1, tom(c1, -0.2), suave(0.3, 0.9, no.y))
		end, { Var = 0.08 })
		if e.Q >= 1 and t < 0.75 then
			for _, l in { 1, -1 } do -- patinhas de nado
				local p = (a + b) / 2 - Y * r * 0.8 + X * (0.3 * l * r)
				e:Nadadeira(p, vec(0.22 * l, -1, 0.2), vec(0, -0.2, 1), 0.42 * (1 - t * 0.4), 0.3, tom(c2, -0.05), tom(c2, 0.25), { Raios = 3, Grosso = 0.03 })
			end
		end
	end
	-- cabeça
	local cab = Forma.Nova({ { 0, 0.3, -1.75, 0.26, 0.26, 0.24 }, { 0, 0.38, -1.45, 0.52, 0.48, 0.44 }, { 0, 0.5, -0.95, 0.74, 0.72, 0.64 }, { 0, 0.58, -0.4, 0.76, 0.78, 0.68 }, { 0, 0.66, -0.05, 0.64, 0.66, 0.6 } }, { Capa0 = 0.5, Capa1 = 0.2 })
	e.Corpo = cab
	e:Cobrir(cab, "mosaico", 0.18, function(p, no, s)
		return if no.y < -0.3 then c2 elseif ruido(p.x * 2.2, p.y * 2.2, p.z * 2.2) > 0.3 then tom(c2, 0.1) else c1
	end, { Var = 0.09 })
	-- ferrão serrilhado
	e:M():Tubo({ vec(0, 0.95, -1.0), vec(0, 0.9, -1.55), vec(0, 1.12, -2.3) }, function(t)
		return 0.16 * (1 - t) + 0.01
	end, tom(c1, -0.12), { Lados = 7, Achata = 0.6 })
	for i = 0, 5 do
		local t = i / 5
		e:M():Cone(vec(0, 1.0 + 0.1 * t, -1.1 - t * 0.95), vec(0, 1, -0.5), 0.06 * (1 - t * 0.5), 0.24 * (1 - t * 0.5), c1, c2, 5)
	end
	-- olhos em haste curta
	for _, l in { 1, -1 } do
		e:M():Tubo({ vec(0.3 * l, 0.7, -1.3), vec(0.48 * l, 0.86, -1.46) }, 0.13, tom(c1, -0.12), { Lados = e:N(9, 5) })
	end
	e:Olhos(0.52, 0.9, -1.5, 0.28, { Gira = 26, Pele = tom(c1, -0.1), Tam = 58, Iris = d.iris or "#2A1A20" })
	e.Rosto = { Junta = e.Junta, X = 0.52, Y = 0.9, Z = -1.5, R = 0.28, D = unit(vec(0.44, 0.03, -0.9)) }
	e:Risco(cab, { { 0.18, 0.32 }, { 0.09, 0.4 }, { 0.07, 0.5 }, { 0.09, 0.6 }, { 0.18, 0.68 } }, 0.04, tom(c1, -0.6))
	-- cálice e cabinho de pimenta na cabeça
	local topo = vec(0, 1.3, -0.42)
	for i = 0, 6 do
		local a = i / 7 * 2 * pi
		local f = unit(vec(sin(a), -0.42, cos(a)))
		local no = unit(Y - f * f.y)
		e:M("Grass"):Lasca(topo + Y * 0.02, f, no, 0.72, 0.44, 0.09, -0.12, tom(c3, -0.12), tom(c3, 0.2))
	end
	e:M("Grass"):Tubo(Malha.Suave({ topo - Y * 0.05, topo + vec(0.02, 0.3, 0.05), topo + vec(0.05, 0.62, 0.22), topo + vec(0.02, 0.72, 0.52) }, 4), function(t)
		return 0.13 - 0.05 * t
	end, function(t, _, i)
		return tom(c3, (i % 2) * 0.12 - 0.1)
	end, { Lados = 8, Gomos = true, Abre = 1.08 })
	-- antenas compridas
	for _, l in { 1, -1 } do
		e:Abrir(if l == 1 then "AntenaD" else "AntenaE", vec(0.2 * l, 0.62, -1.62), function()
			e:M():Tubo(Malha.Bezier(vec(0, 0, 0.1), vec(0.5 * l, 0.9, -1.1), vec(1.5 * l, 1.5, 0.2), vec(1.7 * l, 0.6, 2.4), e:N(26, 8)), function(t)
				return 0.055 * (1 - t * 0.75)
			end, function(t, _, i)
				return if i % 4 < 2 then c1 else c2
			end, { Lados = 5, Gomos = true, Abre = 1.15 })
		end)
		e:M():Tubo(Malha.Bezier(vec(0.12 * l, 0.5, -1.72), vec(0.2 * l, 0.6, -2.1), vec(0.4 * l, 0.8, -2.4), vec(0.55 * l, 0.6, -2.75), 6), function(t)
			return 0.04 * (1 - t * 0.7)
		end, c2, { Lados = 5 })
	end
	-- pernas finas
	for _, l in { 1, -1 } do
		for i = 1, 4 do
			e:Abrir("Pata" .. (if l == 1 then "D" else "E") .. i, vec(0.42 * l, 0.12, -1.25 + i * 0.28), function()
				local ab = (i - 2.5) * 0.2
				local j1, j2 = vec(0.5 * l, -0.2, ab), vec(0.72 * l, -0.72, ab * 1.6)
				segmento(e, vec(0, 0, 0), j1, 0.1, 0.075, c1, c2)
				segmento(e, j1, j2, 0.075, 0.05, c2, c1)
				segmento(e, j2, vec(0.62 * l, -1.18, ab * 1.9), 0.05, 0.015, c1, tom(c1, -0.4))
			end)
		end
	end
	-- leque da cauda
	e:Abrir("Cauda", vec(0, -0.82, 1.18), function()
		for i = -2, 2 do
			local a = i * 0.52
			local f = unit(vec(sin(a) * 0.95, -0.5, -0.62 * cos(a)))
			local no = unit(vec(0, 0.7, -1) - f * dot(vec(0, 0.7, -1), f))
			e:M():Pena(vec(sin(a) * 0.1, 0, 0), f, no, 0.92 - abs(i) * 0.08, 0.46, 0.18, tom(c1, -0.06), c2, if e.Q >= 3 then 6 else 3, c3)
		end
	end)
	e.Cabeca = { Topo = vec(0, 1.2, -0.8), R = 0.5, Centro = vec(0, 0.5, -1.0), Raio = 1.0 }
	e.Dorso = vec(0, 1.6, 0.2)
end

-- ARANHA ------------------------------------------------------------------------------------------------------------------------------------------
function T.aranha(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local rnd = e.rnd
	local abd = Forma.Nova({ { 0, 0.32, 0.55, 0.5, 0.5, 0.46 }, { 0, 0.6, 1.05, 1.12, 1.0, 0.9 }, { 0, 0.72, 1.85, 1.3, 1.16, 1.02 }, { 0, 0.55, 2.6, 0.9, 0.84, 0.74 }, { 0, 0.38, 3.0, 0.34, 0.32, 0.3 } }, { Capa0 = 0.2, Capa1 = 0.6 })
	e:Cobrir(abd, "pelo", 0.24, function(p, n, s, f)
		-- losangos acesos no dorso
		local fx = if f > 0.5 then f - 1 else f
		local w = abs(fx) * 2.2 + abs((s * 3.2) % 1 - 0.5) * 0.7
		if n.y > 0.15 and w < 0.3 then
			return c3
		elseif w < 0.42 and n.y > 0.1 then
			return tom(c1, -0.5)
		end
		return if rnd() < 0.2 then c2 else c1
	end, { Comp = 2.3, Larg = 1.05, Cai = 0.15, Ergue = 0.24, Alt = 0.26, Var = 0.14 })
	local torax = Forma.Nova({ { 0, 0.2, -1.12, 0.44, 0.4, 0.36 }, { 0, 0.26, -0.75, 0.78, 0.66, 0.5 }, { 0, 0.24, -0.1, 0.92, 0.7, 0.52 }, { 0, 0.2, 0.5, 0.56, 0.46, 0.42 } }, { Capa0 = 0.5, Capa1 = 0.4 })
	e.Corpo = abd
	e:Cobrir(torax, "pelo", 0.21, function()
		return if rnd() < 0.18 then c2 else tom(c1, -0.08)
	end, { Comp = 2.1, Larg = 1.05, Cai = 0.1, Ergue = 0.22, Alt = 0.25, Var = 0.13 })
	-- oito olhos: dois grandes, seis pequenos
	e:Olhos(0.3, 0.46, -1.12, 0.27, { Gira = 12, Tam = 50, Pele = tom(c1, -0.25) })
	e.Rosto = { Junta = e.Junta, X = 0.3, Y = 0.46, Z = -1.12, R = 0.27, D = unit(vec(0.2, 0.03, -1)) }
	for _, l in { 1, -1 } do
		for i, q in { { 0.62, 0.52, -0.95, 0.12 }, { 0.5, 0.8, -0.86, 0.1 }, { 0.2, 0.84, -1.0, 0.11 } } do
			local p = vec(q[1] * l, q[2], q[3])
			local n = unit(vec(q[1] * l, q[2] - 0.2, q[3]))
			e:M("Glass0"):Bola(Malha.Apoiar(p, n), q[4], q[4], q[4], PRETO, { U = e:N(12, 6), V = e:N(8, 5) })
			e:M("Neon"):Bola(Malha.Apoiar(p + n * q[4] * 0.62, n), q[4] * 0.56, q[4] * 0.45, q[4] * 0.56, c3, { U = 10, V = 6 })
		end
		-- quelíceras com presas
		local b = vec(0.2 * l, 0.08, -1.3)
		e:Cobrir(Forma.Nova({ { b.x, b.y + 0.12, b.z + 0.12, 0.17, 0.2, 0.2 }, { b.x, b.y - 0.14, b.z - 0.04, 0.17, 0.17, 0.17 }, { b.x, b.y - 0.36, b.z - 0.02, 0.12, 0.12, 0.12 } }, { Cima = -Z }), "mosaico", 0.12, c2, { Mat = "Fabric" })
		e:M():Cone(b - Y * 0.38, vec(0.05 * l, -1, 0.1), 0.085, 0.42, cor("#FFF1D0"), cor("#FFFFFF"), 7, vec(-0.1 * l, 0, 0.14))
	end
	-- pernas peludas com juntas de luz
	for _, l in { 1, -1 } do
		for i = 1, 4 do
			e:Abrir("Pata" .. (if l == 1 then "D" else "E") .. i, vec(0.72 * l, 0.22, -0.75 + i * 0.27), function()
				local ang = rad(-52 + (i - 1) * 36)
				local f = vec(cos(ang) * l, 0, sin(ang))
				local alt = if i == 1 or i == 4 then 1.42 else 1.2
				local j1 = f * 1.15 + Y * alt
				local j2 = f * 2.25 + Y * 0.32
				local pe = f * 2.75 - Y * 1.18
				segmento(e, vec(0, 0, 0), j1, 0.2, 0.17, c1, c1, "Fabric")
				segmento(e, j1, j2, 0.17, 0.12, c1, c2, "Fabric")
				segmento(e, j2, pe, 0.12, 0.035, c2, tom(c1, -0.3), "Fabric")
				for _, j in { j1, j2 } do
					e:M("Neon"):Bola({ j, X, Y, Z }, 0.17, 0.17, 0.17, c3, { U = e:N(10, 6), V = e:N(7, 4) })
				end
				if e.Q >= 2 then
					for t = 1, e:N(9) do -- cerdas
						local k = t / e:N(9)
						local p = if k < 0.5 then j1 * (k * 2) else j1 + (j2 - j1) * (k * 2 - 1)
						local a = t * 2.4
						local no = unit(vec(cos(a) * 0.6, 0.9, sin(a) * 0.6))
						local ff = unit(f + no * 0.55)
						e:M("Fabric"):Lasca(p + no * 0.1, ff, unit(no - ff * dot(no, ff)), 0.42, 0.13, 0.04, -0.04, tom(c1, -0.1), c2, true)
					end
				end
			end)
		end
	end
	e.Cabeca = { Topo = vec(0, 0.92, -0.6), R = 0.5, Centro = vec(0, 0.3, -0.8), Raio = 1 }
	e.Dorso = vec(0, 1.72, 1.8)
end

-- TARTARUGAS: melancia, vulcão e planeta ------------------------------------------------------------------------------------------------------------------
function T.tartaruga(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local pele1 = cor(d.pele or d.c1)
	local tipo = d.casco
	local rnd = e.rnd
	local L, W = 3.7, 3.2
	local alto = if tipo == "mundo" then 1.55 elseif tipo == "vulcao" then 1.2 else 1.35
	local casco = Forma.Nova({ { 0, 0.05, -0.47 * L, 0.24 * W, 0.2 * alto, 0.14 }, { 0, 0.05, -0.38 * L, 0.38 * W, 0.56 * alto, 0.24 }, { 0, 0.05, -0.16 * L, 0.5 * W, 0.94 * alto, 0.3 }, { 0, 0.05, 0.1 * L, 0.5 * W, 1.0 * alto, 0.3 }, { 0, 0.05, 0.32 * L, 0.4 * W, 0.66 * alto, 0.25 }, { 0, 0.05, 0.46 * L, 0.2 * W, 0.24 * alto, 0.14 } }, { Capa0 = 0.35, Capa1 = 0.4 })
	e.Corpo = casco
	if tipo == "melancia" then
		e:Cobrir(casco, "mosaico", 0.2, function(p, n, s, f)
			if n.y < -0.05 then
				return if ruido(p.x * 4, 1, p.z * 4) > 0.3 then cor("#2A1A20") else c3
			end
			local fx = if f > 0.5 then f - 1 else f
			local w = sin((fx * 26) + ruido(p.x * 1.6, p.y * 1.6, p.z * 2.2) * 3.2)
			return if w > 0.18 then tom(c1, 0.1) elseif w > -0.1 then tom(c1, -0.22) else cor("#1F6B34")
		end, { Var = 0.08, Longo = 1.2, Mat = nil })
		-- mordida mostrando a polpa
		local M = e:M()
		local cen, n0 = casco:Pele(0.66, 0.11)
		local q = Malha.Apoiar(cen, n0)
		M:Torno({ cen - n0 * 0.04, q[2], q[3], q[4] }, { { 0.001, 0.02 }, { 0.42, 0.05 }, { 0.5, 0.1 }, { 0.58, 0.16 }, { 0.66, 0.15 }, { 0.7, 0.02 } }, e:N(26, 10), function(t, a, i)
			return if i <= 2 then tom(c3, (floor(a * 26) % 2) * 0.08) elseif i == 3 then cor("#FFE3DC") elseif i == 4 then cor("#EAFBD0") else tom(c1, -0.1)
		end)
		for i = 1, 11 do
			local a, r = i * 2.4, 0.1 + 0.3 * sqrt(i / 11)
			M:Bola(Malha.Apoiar(Malha.Por(q, sin(a) * r, 0.05, cos(a) * r), n0, unit(q[2] * sin(a) + q[4] * cos(a))), 0.032, 0.022, 0.055, PRETO, { U = 8, V = 5 })
		end
	elseif tipo == "vulcao" then
		e:Cobrir(casco, "mosaico", 0.3, function(p, n, s, f)
			return if n.y < -0.05 then tom(c1, -0.25) elseif ruido(p.x * 1.3, p.y * 1.3, p.z * 1.3) > 0.18 then tom(c1, 0.12) else c3
		end, { Var = 0.2, Mat = "Slate", Fundo = d.fx1 or "#FF9A2E", MatFundo = "Neon", Folga = 0.17, Alt = 0.13, Salto = 0.2 })
		-- cone com cratera e rios de lava
		local base = vec(0, 0.92 * alto, 0.06 * L)
		local n = e:N(26, 10)
		local tr = {}
		for i = 1, 12 do
			tr[i] = {}
			for j = 0, n do
				tr[i][j] = 1 + (rnd() - 0.5) * 0.2
			end
			tr[i][n] = tr[i][0]
		end
		local function treme(i, j)
			return tr[i][j]
		end
		e:M("Slate"):Torno({ base, X, Y, Z }, { { 1.25, -0.42 }, { 1.05, -0.05 }, { 0.84, 0.3 }, { 0.64, 0.68 }, { 0.5, 1.02 }, { 0.46, 1.2 }, { 0.34, 1.22 }, { 0.28, 1.02 } }, n, function(t, a, i)
			return Tinta.Varia(tom(c1, if i >= 6 then 0.05 else -0.12 + t * 0.2), rnd(), rnd(), 0.22)
		end, { Treme = treme })
		e:M("Neon"):Bola({ base + Y * 1.02, X, Y, Z }, 0.33, 0.1, 0.33, cor("#FFD24A"), { U = n, V = 6, De = 0 })
		for i = 0, 5 do
			local a = i / 6 * 2 * pi + 0.35
			local f = vec(sin(a), 0, cos(a))
			local pts = {}
			for k = 0, 9 do
				local t = k / 9
				local r = 0.4 + t * (0.72 + 0.2 * (i % 2))
				local h = 1.2 - t ^ 0.9 * (1.45 + 0.25 * (i % 2))
				local s = vec(f.z, 0, -f.x) * sin(t * 6 + i) * 0.1
				pts[k + 1] = base + f * r + Y * h + s
			end
			e:M("Neon"):Tubo(pts, function(t)
				return 0.085 * (1 - t * 0.3) + 0.045 * sin(t * 9)
			end, if i % 2 == 0 then cor("#FF7A1E") else cor("#FFB52E"), { Lados = e:N(7, 4), Bico = 0.05 })
		end
		for i = 1, e:N(9, 3) do -- fumaça de pedra-pomes
			local a = i * 1.9
			e:M("Slate"):Pedra({ base + vec(sin(a) * 0.12 * i ^ 0.5, 1.35 + i * 0.13, cos(a) * 0.12 * i ^ 0.5), X, Y, Z }, 0.12 + i * 0.018, 0.1 + i * 0.016, 0.12 + i * 0.018, tom(cor("#8A7F88"), i * 0.05), 0.15, rnd, true)
		end
	else
		-- planeta: mar em ladrilhos baixos, continentes altos, gelo em cima, nuvens
		local mar, verde, areia, neve = c1, cor("#5CC24A"), cor("#F2D28A"), cor("#FFFFFF")
		local function terra(p)
			return ruido(p.x * 0.72 + 2.3, p.y * 0.72, p.z * 0.72 + 1.1) + ruido(p.x * 1.9, p.y * 1.9 + 4, p.z * 1.9) * 0.35
		end
		e:Cobrir(casco, "mosaico", 0.16, function(p, n)
			if n.y < -0.05 then
				return c2
			end
			local h = terra(p)
			if p.y > 1.42 then
				return neve
			end
			return if h > 0.2 then tom(verde, h * 0.25 - 0.12) elseif h > 0.09 then areia elseif h > 0.0 then tom(mar, 0.22) else tom(mar, h * 0.45)
		end, { Var = 0.08, Longo = 1.2, Relevo = function(p)
			local h = terra(p)
			return if p.y > 1.42 then 0.09 elseif h > 0.09 then 0.05 + h * 0.2 else 0
		end })
		if e.Q >= 1 then
			for i = 1, e:N(60) do -- montanhas e arvorezinhas
				local s, f = 0.12 + (i * 0.618 % 1) * 0.76, ((i * 0.381966) % 0.44) - 0.22
				local p, n = casco:Pele(s, f)
				local h = terra(p)
				if h > 0.24 and p.y < 1.4 then
					local b = p + n * (0.05 + h * 0.2)
					if i % 4 == 0 then
						e:M("Slate"):Cone(b, n, 0.15, 0.32, cor("#8A7F78"), neve, 6)
					else
						e:M("Wood"):Tubo({ b, b + n * 0.12 }, 0.025, cor("#7A4A28"), { Lados = 4 })
						e:M("Grass"):Cone(b + n * 0.09, n, 0.1, 0.24, cor("#2F8A3A"), cor("#7ED957"), 6)
					end
				end
			end
			for i = 1, 9 do -- nuvens
				local s, f = 0.2 + (i * 0.755 % 1) * 0.6, -0.2 + (i * 0.569 % 1) * 0.4
				local p, n, t = casco:Pele(s, f)
				for k = -2, 2 do
					local q = p + n * (0.34 + 0.03 * (k % 2)) + t * (k * 0.15)
					e:M("Fabric"):Pedra({ q, X, Y, Z }, 0.15 - abs(k) * 0.03, 0.1 - abs(k) * 0.015, 0.15 - abs(k) * 0.03, neve, 0.05, rnd, e.Q >= 3)
				end
			end
		end
	end
	-- beirada do casco
	local cb = if tipo == "melancia" then cor("#EAFBD0") elseif tipo == "vulcao" then tom(c1, -0.1) else c2
	local nb = e:N(28, 12)
	for i = 0, nb - 1 do
		local a = i / nb * 2 * pi
		local s = 0.5 - cos(a) * 0.46
		local p, n = casco:Pele(math.clamp(s, 0.03, 0.97), if sin(a) >= 0 then 0.262 else 0.738)
		local f = unit(vec(n.x, -0.18, n.z))
		e:M(if tipo == "vulcao" then "Slate" else nil):Escama(p - f * 0.12 + Y * 0.02, f, unit(Y - f * f.y), 0.46, 0.44, 0.13, tom(cb, (i % 2) * -0.1), tom(cb, 0.12))
	end
	-- barriga
	local plast = Forma.Nova({ { 0, -0.2, -0.42 * L, 0.24 * W, 0.12, 0.12, 2.6 }, { 0, -0.26, -0.2 * L, 0.4 * W, 0.2, 0.2, 2.8 }, { 0, -0.26, 0.2 * L, 0.36 * W, 0.2, 0.2, 2.8 }, { 0, -0.2, 0.42 * L, 0.18 * W, 0.12, 0.12, 2.6 } })
	e:Cobrir(plast, "mosaico", 0.32, c2, { Var = 0.07 })
	local function couro(p, n, s, f)
		local g = ruido(p.x * 2.6, p.y * 2.6, p.z * 2.6)
		return if n.y < -0.3 then tom(pele1, 0.3) elseif g > 0.16 then tom(pele1, -0.2) elseif g < -0.26 then tom(pele1, 0.18) else pele1
	end
	-- nadadeiras
	for _, l in { 1, -1 } do
		e:Abrir(if l == 1 then "NadD" else "NadE", vec(0.38 * W * l, -0.12, -0.26 * L), function()
			local f = Forma.Nova({ { -0.1 * l, 0, 0, 0.34, 0.22, 0.2 }, { 0.5 * l, -0.05, -0.12, 0.42, 0.17, 0.15 }, { 1.12 * l, -0.16, 0.18, 0.36, 0.11, 0.1 }, { 1.62 * l, -0.3, 0.72, 0.18, 0.06, 0.06 } }, { Capa0 = 0.4, Capa1 = 0.9 })
			e:Cobrir(f, "escamas", 0.2, couro, { Alt = 0.16, Mat = "Leather" })
		end)
		e:Abrir(if l == 1 then "PataDT" else "PataET", vec(0.32 * W * l, -0.16, 0.32 * L), function()
			local f = Forma.Nova({ { -0.05 * l, 0, 0, 0.27, 0.2, 0.18 }, { 0.36 * l, -0.12, 0.3, 0.3, 0.14, 0.13 }, { 0.62 * l, -0.24, 0.66, 0.17, 0.07, 0.07 } }, { Capa0 = 0.4, Capa1 = 0.9 })
			e:Cobrir(f, "escamas", 0.19, couro, { Alt = 0.16, Mat = "Leather" })
		end)
	end
	e:Abrir("Cauda", vec(0, -0.06, 0.46 * L), function()
		e:M("Leather"):Cone(vec(0, 0, -0.1), vec(0, -0.12, 1), 0.2, 0.62, pele1, tom(pele1, 0.2), e:N(9, 5))
	end)
	-- cabeça
	e:Abrir("Cabeca", vec(0, 0.18, -0.46 * L), function()
		local pes = Forma.Nova({ { 0, -0.1, 0.3, 0.4, 0.38, 0.36 }, { 0, 0.1, -0.18, 0.36, 0.36, 0.36 }, { 0, 0.42, -0.62, 0.38, 0.38, 0.38 } })
		e:Cobrir(pes, "escamas", 0.19, couro, { Alt = 0.14, Mat = "Leather" })
		local cr = Forma.Nova({ { 0, 0.42, -1.42, 0.3, 0.26, 0.24 }, { 0, 0.5, -1.18, 0.52, 0.46, 0.4 }, { 0, 0.62, -0.78, 0.68, 0.64, 0.54 }, { 0, 0.58, -0.35, 0.56, 0.54, 0.5 } })
		e:Cobrir(cr, "mosaico", 0.16, couro, { Var = 0.08, Mat = "Leather" })
		e:OlhosEm(cr, 0.42, 0.165, 0.24, { Frente = 0.5, Salta = 0.48, Pele = tom(pele1, -0.16), Tam = 54, Iris = d.iris or "#2A2030" })
		e:Risco(cr, { { 0.42, 0.31 }, { 0.24, 0.35 }, { 0.12, 0.39 }, { 0.085, 0.5 }, { 0.12, 0.61 }, { 0.24, 0.65 }, { 0.42, 0.69 } }, 0.042, tom(pele1, -0.6), { Sobe = 0.02 })
		for _, l in { 1, -1 } do
			e:M():Bola(Malha.Apoiar(vec(0.1 * l, 0.58, -1.52), unit(vec(0.3 * l, 0.3, -1))), 0.035, 0.015, 0.045, tom(pele1, -0.65), { U = 8, V = 5 })
			e:M():Bola(Malha.Apoiar(vec(0.44 * l, 0.36, -1.22), unit(vec(0.6 * l, 0, -1))), 0.11, 0.03, 0.08, cor("#FF8E8E"), { U = 10, V = 5 })
		end
		e.Cabeca = { Junta = e.Junta, Topo = vec(0, 1.24, -0.72), R = 0.62, Centro = vec(0, 0.55, -0.9), Raio = 0.95 }
	end)
	e.Dorso = vec(0, alto, 0.05 * L)
	e.LarguraDorso = 0.35 * W
end

return T
