--!native
--!nonstrict
--[[
	Ícones da interface em malha (ic_<nome>). Cada um cabe numa caixa de uns 4 x 4 e olha para -Z.
	Formas gordas e poucas cores: precisam ser lidas com 40 pixels de lado.
]]
local Malha = require(script.Parent.Parent.Malha)
local Obra = require(script.Parent.Obra)
local Tinta = Malha.Tinta

local vec, cross, unit = vector.create, vector.cross, vector.normalize
local sin, cos, pi, max, min, floor, abs = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs
local tom, cor, mistura = Tinta.Tom, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local No, Em, por = Obra.No, Obra.Em, Malha.Por

local T = {}
local LISO = "SmoothPlastic"
-- quadro virado para quem olha: X para a esquerda da tela, Z para a câmera
local function frente(x, y, z, rz)
	return Em(x, y, z, 0, 180, rz or 0)
end
-- disco virado para quem olha (o topo do torno aponta para a câmera)
local function disco(x, y, z)
	return Em(x, y, z, -90, 0, 0)
end
local function patinha(o, q, k, c)
	local m = o:De("Foil")
	m:Bola(No(q, 0, -0.28 * k, 0), 0.56 * k, 0.44 * k, 0.16 * k, c, { U = 14, V = 8 })
	for i = 0, 3 do
		local x = (i - 1.5) * 0.36 * k
		m:Bola(No(q, x, (0.34 - abs(i - 1.5) * 0.14) * k, 0, 0, 0, -(i - 1.5) * 12), 0.17 * k, 0.25 * k, 0.14 * k, c, { U = 10, V = 7 })
	end
end
-- estrela facetada, gorda no meio
local function estrela(o, mat, q, r, esp, c)
	local p = Malha.Estrela(5, r, r * 0.5)
	local n = #p
	local m = o:De(mat)
	for _, s in { 1, -1 } do
		local meio = por(q, 0, 0, esp * s)
		for i = 1, n do
			local a, b = p[i], p[i % n + 1]
			local A, B = por(q, a[1], a[2], 0), por(q, b[1], b[2], 0)
			local cc = tom(c, if i % 2 == 0 then 0.22 else -0.08)
			if s > 0 then
				m:Tri(A, B, meio, cc, cc, tom(cc, 0.25))
			else
				m:Tri(B, A, meio, tom(cc, -0.2))
			end
		end
	end
end
local function argola(o, mat, pts, r, c, lados)
	o:De(mat):Tubo(Malha.Suave(pts, 4), r, c, { Lados = lados or 8, Fecha = true })
end

T.ic_mochila = function(o)
	local v, e, claro = cor("#E8403C"), cor("#B82A36"), cor("#FF7060")
	o:De("Fabric"):Caixa(Em(0, -0.25, 0), 2.8, 3, 1.6, v, 0.5, tom(v, 0.1))
	o:De("Fabric"):Caixa(Em(0, -0.95, -0.85), 2, 1.3, 0.7, e, 0.26, tom(e, 0.12))
	-- tampa curva
	local n = 8
	for i = 0, n - 1 do
		local function P(k, x, f)
			local a = k / n * 2.1 - 0.25
			return vec(x * (1.5 + 0.06 * sin(k)), 0.55 + cos(a) * 1.02 * f, 0.1 - sin(a) * 1.16 * f)
		end
		local c = tom(claro, -0.03 * i)
		o:De("Fabric"):Quad(P(i, 1, 1), P(i, -1, 1), P(i + 1, -1, 1), P(i + 1, 1, 1), c)
		for _, s in { -1, 1 } do
			local a, b = P(i, s, 1), P(i + 1, s, 1)
			local k = vec(s * 1.4, 0.5, 0.1)
			if s > 0 then
				o:De("Fabric"):Tri(a, b, k, tom(c, -0.16))
			else
				o:De("Fabric"):Tri(b, a, k, tom(c, -0.16))
			end
		end
	end
	o:De("Leather"):Caixa(Em(0, -0.12, -1.2), 0.42, 1.2, 0.16, cor("#7A4A2C"), 0.05)
	o:De("Foil"):Caixa(Em(0, -0.42, -1.3), 0.74, 0.56, 0.16, cor("#FFD23F"), 0.08)
	o:De("Leather"):Caixa(Em(0, -0.42, -1.36), 0.34, 0.24, 0.12, cor("#7A4A2C"), 0)
	-- colchonete enrolado em cima
	o:De("Fabric"):Torno(Em(-1.6, 1.72, 0.05, 0, 0, -90), { { 0, 0 }, { 0.52, 0 }, { 0.58, 0.1 }, { 0.58, 3.1 }, { 0.52, 3.2 }, { 0, 3.2 } }, 16, function(t, a)
		return if t < 0.15 or t > 0.85 then (if floor(a * 16) % 2 == 0 then cor("#FFF1D0") else cor("#E8CF96")) else cor("#4FB04A")
	end)
	for _, s in { -1, 1 } do
		o:De("Leather"):Toro(Em(0.85 * s, 1.72, 0.05, 0, 0, 90), 0.6, 0.09, 16, 6, cor("#7A4A2C"))
		o:De("Fabric"):Caixa(Em(1.55 * s, -0.8, 0), 0.6, 1.5, 1.2, e, 0.22)
		argola(o, "Leather", { vec(1.2 * s, 1, 0.7), vec(1.9 * s, 0.6, 1.1), vec(1.8 * s, -1, 1.1), vec(1.2 * s, -1.5, 0.7) }, 0.16, cor("#7A4A2C"))
	end
end

T.ic_livro = function(o)
	local roxo, ouro = cor("#8A3FF5"), cor("#FFD34D")
	for _, s in { -1, 1 } do
		o:De("Leather"):Caixa(Em(0.05, 0, 0.46 * s), 3.05, 3.8, 0.24, if s < 0 then roxo else tom(roxo, -0.2), 0.1)
	end
	o:De("Leather"):Tubo({ vec(1.45, -1.9, 0), vec(1.45, 0, 0), vec(1.45, 1.9, 0) }, 0.56, tom(roxo, -0.16), { Lados = 12, Fecha = true, Achata = 0.62 })
	for _, y in { -1.2, 0, 1.2 } do
		o:De("Foil"):Toro(Em(1.45, y, 0), 0.5, 0.09, 14, 6, ouro)
	end
	for i = 0, 7 do -- folhas
		o:De(LISO):Caixa(Em(-0.06, 0, -0.29 + i * 0.083), 2.78, 3.48, 0.07, if i % 2 == 0 then cor("#FFF6E0") else cor("#E2D3AE"), 0)
	end
	for _, x in { -1, 1 } do
		for _, y in { -1, 1 } do
			local q = frente(-0.05 + 1.3 * x, 1.68 * y, -0.56)
			local a, b = -x * 0.0, 0
			local k = { { a, b }, { a + 0.85 * x, b }, { a, b - 0.85 * y } }
			if x * y < 0 then
				k = { k[1], k[2], k[3] }
			else
				k = { k[1], k[3], k[2] }
			end
			if x < 0 or true then
				o:De("Foil"):Recorte(q, k, 0.12, ouro)
			end
		end
	end
	patinha(o, frente(-0.1, 0.05, -0.62), 1.35, ouro)
	o:De("Fabric"):Recorte(frente(-0.9, -2.1, 0), { { -0.22, 0.5 }, { -0.22, -0.4 }, { 0, -0.18 }, { 0.22, -0.4 }, { 0.22, 0.5 } }, 0.1, cor("#FF5A78"))
end

T.ic_estrela = function(o)
	estrela(o, "Foil", frente(0, -0.12, 0.1), 2.3, 0.5, cor("#F08A1C"))
	estrela(o, "Foil", frente(0, -0.12, -0.12), 1.86, 0.72, cor("#FFD23F"))
end

T.ic_presente = function(o)
	local v, ouro = cor("#F0383C"), cor("#FFD23F")
	local q = Em(0, 0, 0, 0, 28, 0)
	o:De(LISO):Caixa(No(q, 0, -0.75, 0), 2.9, 2.2, 2.9, v, 0.14)
	o:De(LISO):Caixa(No(q, 0, 0.62, 0), 3.3, 0.8, 3.3, tom(v, 0.18), 0.16)
	for _, g in { 0, 90 } do
		o:De("Fabric"):Caixa(No(q, 0, -0.74, 0, 0, g, 0), 0.7, 2.22, 3, ouro, 0.04)
		o:De("Fabric"):Caixa(No(q, 0, 0.63, 0, 0, g, 0), 0.76, 0.86, 3.4, tom(ouro, 0.12), 0.04)
	end
	for i = 0, 5 do -- laço
		local a = i * 60 + 28
		local d = vec(sin(math.rad(a)), 0, cos(math.rad(a)))
		local alto = if i % 2 == 0 then 1 else 0.7
		o:De("Fabric"):Tubo(Malha.Suave({ vec(0, 1.1, 0), d * 0.9 + Y * (1.4 + alto), d * 1.35 + Y * (1.1 + alto * 0.5), d * 0.5 + Y * 1.12 }, 4), 0.2, if i % 2 == 0 then ouro else tom(ouro, -0.12), { Lados = 6, Achata = 0.36, Cima = Y })
	end
	o:De("Fabric"):Bola(Em(0, 1.3, 0), 0.34, 0.3, 0.34, tom(ouro, 0.2), { U = 10, V = 7 })
	for i = 0, 5 do -- bolinhas do papel
		local x, y = -0.95 + (i % 3) * 0.95 + (if i > 2 then 0.1 else 0), -0.3 - floor(i / 3) * 0.95
		if abs(x) > 0.5 then
			o:De(LISO):Torno(No(No(q, x, y, -1.46), 0, 0, 0, -90, 0, 0), { { 0.2, 0 }, { 0.17, 0.04 }, { 0, 0.05 } }, 10, cor("#FFFFFF"))
			o:De(LISO):Torno(No(No(q, -1.46, y, x), 0, 0, 0, 0, 0, 90), { { 0.2, 0 }, { 0.17, 0.04 }, { 0, 0.05 } }, 10, cor("#FFFFFF"))
		end
	end
end

T.ic_engrenagem = function(o)
	local c = cor("#C2CDE2")
	o:De("Metal"):Recorte(frente(0, 0, 0), Malha.Engrenagem(9, 1.5, 2.05), 0.8, c, { Chanfro = 0.14, Lado = tom(c, -0.3) })
	o:De("Metal"):Torno(disco(0, 0, 0), { { 1.32, 0.36 }, { 1.24, 0.5 }, { 1.02, 0.5 }, { 0.94, 0.38 }, { 0.9, 0.2 } }, 26, function(t)
		return if t < 0.6 then tom(c, 0.2) else cor("#6E7C9A")
	end)
	o:De("Metal"):Torno(disco(0, 0, 0), { { 0.94, 0.3 }, { 0.66, 0.34 }, { 0.6, 0.6 }, { 0.46, 0.62 }, { 0.42, 0.3 }, { 0, 0.28 } }, 22, function(t)
		return if t > 0.7 then cor("#262C3E") elseif t > 0.3 then cor("#FFC93A") else cor("#7E8CAA")
	end)
	for i = 0, 5 do
		local a = i / 6 * 2 * pi
		o:Prego(vec(sin(a) * 1.13, cos(a) * 1.13, -0.5), -Z, 0.13)
	end
end

T.ic_praia = function(o)
	local areia = cor("#FFDD94")
	o:De("Glass0"):Torno(Em(0, -1.95, 0), { { 0, 0 }, { 2.1, 0 }, { 2.2, 0.12 }, { 2, 0.3 }, { 0, 0.34 } }, 20, cor("#2FC4FF"), { Treme = function(_, j)
		return 1 + 0.05 * sin(j * 1.9)
	end })
	o:De("Sand"):Pedra(Em(0, -1.6, 0), 1.75, 0.55, 1.5, function(_, y)
		return tom(areia, 0.1 * y)
	end, 0.06, o.R, true)
	-- guarda-sol de gomos
	local q = Em(0.15, -1.2, 0, 0, 0, -9)
	o:De("Wood"):Tubo({ por(q, 0, 0, 0), por(q, 0, 2.6, 0) }, 0.1, cor("#FFFFFF"), { Lados = 8 })
	o:De("Fabric"):Torno(No(q, 0, 1.55, 0), { { 1.85, 0 }, { 1.5, 0.62 }, { 0.85, 1.1 }, { 0, 1.32 } }, 16, function(_, _, _, j)
		return if floor(j / 2) % 2 == 0 then cor("#F0383C") else cor("#FFFFFF")
	end, { Treme = function(i, j)
		return if i == 1 and j % 2 == 1 then 0.93 else 1
	end })
	o:De("Fabric"):Torno(No(q, 0, 1.5, 0), { { 0, 1.1 }, { 0.8, 0.9 }, { 1.45, 0.45 }, { 1.82, 0 } }, 16, cor("#C22A34"))
	o:De("Foil"):Bola(No(q, 0, 2.95, 0), 0.15, 0.15, 0.15, cor("#FFD23F"), { U = 9, V = 6 })
	o:De(LISO):Bola(Em(-1, -0.95, -0.75, 20, 0, 24), 0.48, 0.48, 0.48, function(x, _, z)
		local a = math.atan2(x, z) / (2 * pi) * 6
		return if floor(a + 6) % 2 == 0 then cor("#FFFFFF") else cor(({ "#22B4FF", "#FFC928", "#F0383C" })[floor((a + 6) / 2) % 3 + 1])
	end, { U = 24, V = 12 })
	o:Usar("estrela", Em(1, -1.1, -0.85, -30, 0, 0), 0.36)
end

T.ic_casa = function(o)
	local par, tel = cor("#FFF1D6"), cor("#F0383C")
	o:De("Grass"):Torno(Em(0, -2.05, 0), { { 0, 0 }, { 1.9, 0 }, { 2.1, 0.16 }, { 1.95, 0.4 }, { 0, 0.44 } }, 18, function(t)
		return if t > 0.6 then cor("#6FD84A") else cor("#A8703E")
	end)
	o:De("Plaster"):Caixa(Em(0, -0.72, 0), 2.7, 2, 2.1, par, 0.06)
	o:De("Plaster"):Recorte(frente(0, 0.28, -0.03), { { -1.35, 0 }, { 1.35, 0 }, { 0, 1.3 } }, 2.02, par)
	for _, s in { -1, 1 } do -- duas águas de telhas grandes
		local base = Malha.Apoiar(vec(1.95 * s, 0.02, 1.35 * s), unit(vec(-1.95 * s, 1.82, 0)), unit(vec(-1.82 * s, -1.95, 0)))
		local q = { vec(1.95 * s, 0.02, 1.35 * s), vec(0, 0, -s), unit(vec(-1.95 * s, 1.82, 0)), unit(vec(1.82 * s, 1.95, 0)) }
		o:Telhas(LISO, q, 2.7, 2.7, 4, 5, tel, tom(tel, -0.2), { Esp = 0.16, Redonda = true })
		o:De(LISO):Caixa({ vec(0.98 * s, 0.92, 0), Z, unit(vec(-1.95 * s, 1.82, 0)), unit(vec(1.82 * s, 1.95, 0)) }, 2.7, 2.72, 0.14, tom(tel, -0.35), 0)
		local _ = base
	end
	o:De(LISO):Tubo({ vec(0, 1.92, -1.4), vec(0, 1.92, 1.4) }, 0.15, tom(tel, 0.2), { Lados = 8, Fecha = true })
	o:De("Wood"):Recorte(frente(0, -1.68, -1.08), { { -0.42, 0 }, { 0.42, 0 }, { 0.42, 0.9 }, { 0.26, 1.2 }, { 0, 1.32 }, { -0.26, 1.2 }, { -0.42, 0.9 } }, 0.16, cor("#A5642F"), { Chanfro = 0.04 })
	o:De("Foil"):Bola(Em(-0.24, -1.1, -1.2), 0.07, 0.07, 0.07, cor("#FFD23F"), { U = 8, V = 5 })
	for _, s in { -1, 1 } do
		o:De("Neon"):Caixa(Em(0.9 * s, -0.55, -1.06), 0.5, 0.56, 0.08, cor("#FFE58A"), 0)
		o:Moldura("Wood", frente(0.9 * s, -0.55, -1.08), 0.5, 0.56, 0.12, 0.14, cor("#FFFFFF"), { Travessas = { 0 }, Longarinas = { 0 } })
	end
	o:De("Brick"):Caixa(Em(-0.95, 1.55, 0.3), 0.5, 1.2, 0.5, cor("#C8604A"), 0.04)
	o:De("Brick"):Caixa(Em(-0.95, 2.15, 0.3), 0.66, 0.2, 0.66, cor("#9C4436"), 0.05)
end

T.ic_diamante = function(o)
	local c = cor("#4FD4FF")
	local m = o:De("Glass0")
	local n = 8
	local q = Em(0, 0.2, 0, 16, 12, 0)
	local function R(r, y, i)
		local a = i / n * 2 * pi
		return por(q, sin(a) * r, y, cos(a) * r)
	end
	local claros = { 0.55, 0.05, 0.35, -0.12, 0.45, 0, 0.25, -0.2 }
	for i = 0, n - 1 do
		local k = claros[i % 8 + 1]
		-- mesa, estrelas, coroa, cinta e pavilhão
		m:Tri(por(q, 0, 1.15, 0), R(1.15, 1.15, i), R(1.15, 1.15, i + 1), tom(c, 0.62))
		m:Tri(R(1.15, 1.15, i + 1), R(1.15, 1.15, i), R(1.65, 0.8, i + 0.5), tom(c, k * 0.6 + 0.3))
		m:Tri(R(1.15, 1.15, i), R(2, 0.3, i), R(1.65, 0.8, i + 0.5), tom(c, k * 0.7 + 0.12))
		m:Tri(R(1.15, 1.15, i + 1), R(1.65, 0.8, i + 0.5), R(2, 0.3, i + 1), tom(c, k * 0.7))
		m:Tri(R(1.65, 0.8, i + 0.5), R(2, 0.3, i), R(2, 0.3, i + 0.5), tom(c, k))
		m:Tri(R(1.65, 0.8, i + 0.5), R(2, 0.3, i + 0.5), R(2, 0.3, i + 1), tom(c, k - 0.1))
		m:Tri(R(2, 0.3, i), R(0.62, -1.15, i), R(2, 0.3, i + 0.5), tom(c, k * 0.6 - 0.1))
		m:Tri(R(2, 0.3, i + 0.5), R(0.62, -1.15, i), R(0.62, -1.15, i + 1), tom(c, k * 0.5 + 0.08))
		m:Tri(R(2, 0.3, i + 0.5), R(0.62, -1.15, i + 1), R(2, 0.3, i + 1), tom(c, k * 0.6 - 0.2))
		m:Tri(R(0.62, -1.15, i), por(q, 0, -1.95, 0), R(0.62, -1.15, i + 1), tom(c, k * 0.5))
	end
	for _, p in { { -1.5, 1.5, 0.42 }, { 1.7, -0.9, 0.3 } } do -- brilhos
		o:De("Neon"):Recorte(frente(p[1], p[2], -1.4), Malha.Estrela(4, p[3], p[3] * 0.22), 0.08, cor("#FFFFFF"))
	end
end

T.ic_trevo = function(o)
	for i = 0, 3 do
		local q = No(frente(0, 0.25, 0), 0, 0, 0, 0, 0, 45 + i * 90)
		local pts = {}
		for k = 0, 17 do -- coração
			local t = k / 18 * 2 * pi
			pts[k + 1] = { -0.066 * 16 * sin(t) ^ 3 * 0.98, 0.98 + 0.066 * (13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t)) }
		end
		local c = cor(if i % 2 == 0 then "#3FCB3A" else "#58DE4C")
		o:De(LISO):Recorte(q, pts, 0.5, c, { Chanfro = 0.13 })
		o:De(LISO):Lasca(por(q, 0, 0.3, 0.22), q[3], q[4], 1.25, 0.16, 0.08, 0, cor("#A6F58A"), cor("#D6FFC0"))
		for _, s in { -1, 1 } do
			o:De(LISO):Lasca(por(q, 0, 0.72, 0.24), unit(q[3] + q[2] * s), q[4], 0.62, 0.1, 0.05, 0, cor("#A6F58A"), cor("#D6FFC0"))
		end
	end
	argola(o, LISO, { vec(0, 0.2, 0.1), vec(-0.25, -0.8, 0.1), vec(-0.7, -1.6, 0.1), vec(-0.6, -2.1, 0.1) }, 0.17, cor("#2E9E33"))
end

local function moeda(o, q, r, esp)
	local ouro = cor("#FFC52E")
	o:De("Foil"):Torno(q, { { 0, -esp }, { r, -esp }, { r, esp }, { r * 0.84, esp }, { r * 0.8, esp * 0.55 }, { 0, esp * 0.55 } }, 26, function(t, _, _, j)
		return if t > 0.7 then cor("#F0A41C") elseif t > 0.15 and t < 0.5 and j % 2 == 0 then tom(ouro, -0.2) else ouro
	end)
end
T.ic_dinheiro = function(o)
	local v = cor("#46CC3E")
	for i = 0, 2 do
		local q = Em((i - 1) * 0.12, -1.45 + i * 0.86, 0.2, 0, 14 + i * 10, 0)
		for k = 0, 4 do -- cédulas
			o:De("Fabric"):Caixa(No(q, 0, -0.3 + k * 0.15, 0, 0, sin(k * 2 + i) * 1.6, 0), 3.4, 0.14, 1.9, if k % 2 == 0 then v else tom(v, 0.3), 0.02)
		end
		o:De(LISO):Caixa(q, 0.86, 0.84, 1.98, cor("#F4FFE8"), 0.05)
		o:De(LISO):Caixa(No(q, 0, 0, 0), 0.5, 0.86, 2, cor("#FFD23F"), 0.05)
	end
	local topo = Em(0.12, 0.76, 0.2, 0, 34, 0)
	for _, s in { -1, 1 } do
		o:De(LISO):Torno(No(topo, 1.05 * s, 0, 0), { { 0.44, 0 }, { 0.42, 0.04 }, { 0.3, 0.04 }, { 0.28, 0 } }, 16, cor("#E8FFD8"))
	end
	moeda(o, Em(-1.3, -1.1, -1.35, -72, 18, 0), 0.86, 0.13)
	moeda(o, Em(1.25, -1.75, -1.3, -6, 0, 6), 0.72, 0.13)
	moeda(o, Em(1.32, -1.48, -1.34, -4, 40, -5), 0.72, 0.13)
end

T.ic_halter = function(o)
	local q = Em(0, 0, 0, 0, 24, -26)
	local aco = cor("#E4ECF7")
	o:De("Foil"):Tubo({ por(q, -2.2, 0, 0), por(q, 2.2, 0, 0) }, 0.22, aco, { Lados = 10, Fecha = true })
	for i = -2, 2 do
		o:De("Rubber"):Torno(No(q, i * 0.24, 0, 0, 0, 0, 90), { { 0.24, -0.1 }, { 0.34, 0 }, { 0.24, 0.1 } }, 12, cor("#3A4258"))
	end
	for _, s in { -1, 1 } do
		for _, p in { { 1, 1.5, 0.56, "#F0383C" }, { 1.5, 1.15, 0.42, "#FF7A4A" }, { 1.9, 0.76, 0.34, "#FFD23F" } } do
			local c, r, h = cor(p[4]), p[2], p[3] / 2
			o:De("Rubber"):Torno(No(q, p[1] * s, 0, 0, 0, 0, -90 * s), { { 0.2, -h }, { r * 0.86, -h }, { r, -h * 0.5 }, { r, h * 0.5 }, { r * 0.86, h }, { r * 0.7, h }, { r * 0.64, h * 0.6 }, { r * 0.36, h * 0.6 }, { r * 0.3, h * 1.1 }, { 0.2, h * 1.1 } }, 22, function(t)
				return if t > 0.6 and t < 0.8 then tom(c, -0.2) elseif t > 0.35 and t < 0.55 then tom(c, 0.2) else c
			end)
		end
	end
end

T.ic_dado = function(o)
	local q = Em(0, 0, 0, -22, 34, 0)
	local c = cor("#FFCF36")
	o:De(LISO):Caixa(q, 2.9, 2.9, 2.9, c, 0.42, tom(c, 0.2))
	local function ponto(f, x, y)
		o:De(LISO):Torno(No(f, x, 1.45, y), { { 0.38, 0 }, { 0.35, 0.05 }, { 0.26, 0.025 }, { 0, 0.02 } }, 14, function(t)
			return if t > 0.5 then cor("#E8E4F2") else cor("#FFFFFF")
		end)
	end
	local a, b, d = No(q, 0, 0, 0, -90, 0, 0), No(q, 0, 0, 0, 0, 0, 90), q
	for _, p in { { -0.72, 0.72 }, { 0.72, -0.72 }, { 0, 0 } } do
		ponto(a, p[1], p[2])
	end
	for _, p in { { -0.68, -0.68 }, { 0.68, 0.68 }, { -0.68, 0.68 }, { 0.68, -0.68 } } do
		ponto(b, p[1], p[2])
		ponto(No(q, 0, 0, 0, 0, 0, -90), p[1], p[2])
	end
	for _, p in { { -0.68, 0.68 }, { 0.68, -0.68 } } do
		ponto(d, p[1], p[2])
	end
end

T.ic_ferramenta = function(o)
	-- chave de boca atrás, martelo na frente
	local c = No(frente(0, 0, 0.45), 0, 0, 0, 0, 0, -38)
	o:De("Metal"):Recorte(c, { { -0.3, -1.6 }, { -0.62, -1.9 }, { -0.4, -2.35 }, { 0.4, -2.35 }, { 0.62, -1.9 }, { 0.3, -1.6 }, { 0.3, 1 }, { 0.8, 1.4 }, { 0.8, 2.1 }, { 0.42, 2.4 }, { 0.42, 1.75 }, { 0, 1.5 }, { -0.42, 1.75 }, { -0.42, 2.4 }, { -0.8, 2.1 }, { -0.8, 1.4 }, { -0.3, 1 } }, 0.42, cor("#7FB2FF"), { Chanfro = 0.1 })
	local q = No(frente(0, 0, -0.35), 0, 0, 0, 0, 0, 38)
	o:De("Wood"):Tubo({ por(q, 0, -2.3, 0), por(q, 0, -1, 0), por(q, 0, 0.5, 0), por(q, 0, 1.4, 0) }, function(t)
		return 0.34 - 0.1 * sin(t * pi)
	end, function(_, a)
		return tom(cor("#D08A48"), if floor(a * 10) % 2 == 0 then 0.1 else -0.08)
	end, { Lados = 10, Fecha = true })
	o:De("Rubber"):Tubo({ por(q, 0, -2.35, 0), por(q, 0, -0.9, 0) }, 0.38, cor("#E8403C"), { Lados = 10, Fecha = true })
	local h = No(q, 0, 1.4, 0, 0, 0, 90)
	o:De("Metal"):Torno(h, { { 0, -1.35 }, { 0.6, -1.35 }, { 0.68, -1.2 }, { 0.68, -0.86 }, { 0.44, -0.66 }, { 0.5, -0.4 }, { 0.5, 0.4 }, { 0.36, 0.62 }, { 0.2, 1.4 }, { 0, 1.46 } }, 14, cor("#AEB9CE"))
end

T.ic_peixe = function(o)
	local c, am = cor("#27B2FF"), cor("#FFC62A")
	local q = Em(0, 0, 0, 0, -8, 4)
	o:De(LISO):Bola(No(q, -0.25, 0, 0), 1.65, 1.2, 0.86, function(x, y)
		return if y < -0.45 then cor("#D8F6FF") elseif x > 0.05 and x < 0.3 then cor("#FFFFFF") else tom(c, 0.16 * y)
	end, { U = 28, V = 18 })
	for i = 0, 3 do -- escamas do lado que aparece
		for k = 0, 3 - floor(i / 2) do
			local x, y = 0.2 + i * 0.32, 0.52 - k * 0.36 - (i % 2) * 0.16
			local u = 1 - ((x + 0.25) / 1.65) ^ 2 - (y / 1.2) ^ 2
			if u > 0.05 then
				o:De(LISO):Escama(por(q, x, y, -math.sqrt(u) * 0.86), q[2], unit(vec((x + 0.25) * 0.4, y * 0.6, -1)), 0.46, 0.4, 0.07, tom(c, -0.14), tom(c, 0.2))
			end
		end
	end
	-- cauda, nadadeiras
	o:De(LISO):Recorte(No(q, 1.25, 0, 0), { { 0, -0.28 }, { 0.62, -1.05 }, { 1.1, -0.98 }, { 0.72, 0 }, { 1.1, 0.98 }, { 0.62, 1.05 }, { 0, 0.28 } }, 0.3, am, { Chanfro = 0.08 })
	o:De(LISO):Recorte(No(q, -0.1, 0.95, 0), { { -0.75, -0.1 }, { 0.85, -0.2 }, { 0.95, 0.42 }, { 0.5, 0.36 }, { 0.3, 0.72 }, { -0.05, 0.5 }, { -0.35, 0.66 } }, 0.24, am, { Chanfro = 0.06 })
	o:De(LISO):Recorte(No(q, -0.1, -1, 0), { { -0.3, 0.1 }, { 0.1, -0.5 }, { 0.6, -0.42 }, { 0.6, 0.1 } }, 0.24, am, { Chanfro = 0.06 })
	o:De(LISO):Recorte(No(q, 0.2, -0.2, -0.92, 0, 24, 0), { { -0.3, 0.1 }, { 0.45, 0.42 }, { 0.7, 0.05 }, { 0.42, -0.35 }, { -0.2, -0.2 } }, 0.14, tom(am, 0.1), { Chanfro = 0.04 })
	-- olho e boca
	o:De(LISO):Bola(No(q, -1.05, 0.3, -0.6), 0.36, 0.4, 0.22, cor("#FFFFFF"), { U = 14, V = 9 })
	o:De(LISO):Bola(No(q, -1.13, 0.28, -0.77), 0.2, 0.25, 0.12, cor("#10131C"), { U = 12, V = 8 })
	o:De("Neon"):Bola(No(q, -1.2, 0.4, -0.88), 0.07, 0.07, 0.05, cor("#FFFFFF"), { U = 7, V = 5 })
	o:De(LISO):Toro(No(q, -1.8, -0.22, -0.1, 0, 0, 90), 0.2, 0.1, 14, 7, cor("#FF8A6A"))
end

T.ic_robo = function(o)
	local c, claro = cor("#C2CFE6"), cor("#EEF4FF")
	o:De(LISO):Caixa(Em(0, -0.15, 0), 3.1, 2.6, 2, c, 0.42)
	o:De(LISO):Caixa(Em(0, -0.15, -0.16), 2.7, 2.2, 2, claro, 0.4)
	o:De("Glass0"):Caixa(Em(0, 0.05, -1.12), 2.24, 1.24, 0.2, cor("#1A2140"), 0.14)
	for _, s in { -1, 1 } do
		o:De("Neon"):Bola(Em(0.54 * s, 0.1, -1.22), 0.27, 0.34, 0.08, cor("#4DE8FF"), { U = 14, V = 8 })
		o:De("Metal"):Torno(Em(1.5 * s, -0.1, 0, 0, 0, -90 * s), { { 0, 0 }, { 0.66, 0 }, { 0.66, 0.24 }, { 0.46, 0.4 }, { 0.4, 0.56 }, { 0, 0.58 } }, 16, cor("#FF8A2B"))
		o:Prego(vec(1.16 * s, -1.05, -1.17), -Z, 0.11)
	end
	o:De("Neon"):Tubo(Malha.Suave({ vec(-0.4, -0.3, -1.24), vec(0, -0.42, -1.24), vec(0.4, -0.3, -1.24) }, 4), 0.055, cor("#4DE8FF"), { Lados = 6, Fecha = true })
	for i = -2, 2 do
		o:De("Metal"):Caixa(Em(i * 0.22, -0.98, -1.15), 0.12, 0.34, 0.1, cor("#7C8AA8"), 0.03)
	end
	o:De("Metal"):Torno(Em(0, 1.1, 0), { { 0.44, 0 }, { 0.4, 0.2 }, { 0.12, 0.28 }, { 0.12, 0.8 }, { 0, 0.8 } }, 14, cor("#7C8AA8"))
	o:De("Neon"):Bola(Em(0, 2.05, 0), 0.36, 0.36, 0.36, cor("#FF5A4C"), { U = 14, V = 9 })
end

T.ic_trofeu = function(o)
	local ouro = cor("#FFC93A")
	o:De("Foil"):Torno(Em(0, 0, 0), { { 0, -1.3 }, { 0.7, -1.28 }, { 0.3, -1 }, { 0.24, -0.7 }, { 0.46, -0.5 }, { 0.3, -0.36 }, { 0.7, -0.1 }, { 1.12, 0.6 }, { 1.26, 1.5 }, { 1.4, 1.62 }, { 1.4, 1.84 }, { 1.2, 1.84 }, { 1.08, 1.5 }, { 0, 0.4 } }, 26, function(t, a)
		return tom(if t > 0.78 then cor("#C27F12") else ouro, 0.12 * sin(a * 2 * pi * 2) + (if t > 0.6 and t < 0.78 then 0.2 else 0))
	end)
	for _, s in { -1, 1 } do
		argola(o, "Foil", { vec(1.2 * s, 1.3, 0), vec(1.95 * s, 1.4, 0), vec(2 * s, 0.6, 0), vec(1.4 * s, 0, 0), vec(0.86 * s, 0.1, 0) }, 0.15, tom(ouro, -0.06))
	end
	o:De("Marble"):Caixa(Em(0, -1.6, 0), 1.9, 0.6, 1.5, cor("#3A3560"), 0.1)
	o:De("Marble"):Caixa(Em(0, -1.96, 0), 2.3, 0.3, 1.8, cor("#2A2648"), 0.08)
	o:De("Foil"):Caixa(Em(0, -1.6, -0.76), 1.1, 0.3, 0.06, ouro, 0.03)
	estrela(o, LISO, frente(0, 0.82, -1.12), 0.6, 0.16, cor("#FFFFFF"))
end

T.ic_cadeado = function(o)
	local c = cor("#FFC52E")
	o:De("Foil"):Caixa(Em(0, -0.7, 0), 2.9, 2.4, 1.3, c, 0.34, tom(c, 0.16))
	o:De("Foil"):Caixa(Em(0, -0.7, -0.6), 2.2, 1.7, 0.2, tom(c, -0.1), 0.12)
	argola(o, "Metal", { vec(-0.86, 0.3, 0), vec(-0.9, 1.2, 0), vec(-0.5, 1.95, 0), vec(0, 2.14, 0), vec(0.5, 1.95, 0), vec(0.9, 1.2, 0), vec(0.86, 0.3, 0) }, 0.27, cor("#C2CDE2"), 10)
	o:De(LISO):Torno(disco(0, -0.5, -0.68), { { 0.34, 0 }, { 0.32, 0.06 }, { 0, 0.06 } }, 16, cor("#3A2810"))
	o:De(LISO):Recorte(frente(0, -0.98, -0.71), { { -0.3, -0.42 }, { 0.3, -0.42 }, { 0.14, 0.42 }, { -0.14, 0.42 } }, 0.08, cor("#3A2810"))
	for _, x in { -1.16, 1.16 } do
		for _, y in { -1.62, 0.22 } do
			o:Prego(vec(x, y, -0.65), -Z, 0.13)
		end
	end
end

return T
