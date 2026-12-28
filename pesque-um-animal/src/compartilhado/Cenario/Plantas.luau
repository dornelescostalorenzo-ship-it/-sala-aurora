--!native
--!nonstrict
-- Tudo que nasce do chão: árvores, pinheiros, coqueiros, moitas, flores, capim, cogumelos e a lavoura.
local Malha = require(script.Parent.Parent.Malha)
local Obra = require(script.Parent.Obra)
local Tinta = Malha.Tinta

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, max, min = math.sin, math.cos, math.pi, math.max, math.min
local tom, varia, cor, mistura = Tinta.Tom, Tinta.Varia, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local No, Em, Base = Obra.No, Obra.Em, Obra.Base

local T = {}

-- ÁRVORE: tronco torto com raízes, galhos e uma copa de vários tufos. Paleta: sombra, luz, casca, enfeite -----------
function T.arvore(o, v)
	local R = o.R
	local c0, c1 = o:Cor(1, "#2F8F2A"), o:Cor(2, "#8FE04A")
	local casca = o:Cor(3, "#8A5530")
	local gira = R() * 6
	local torto = vec(sin(gira), 0, cos(gira)) * (0.7 + R() * 0.7)
	local pts = Malha.Bezier(vec(0, -0.4, 0), vec(0, 3, 0) + torto * 0.7, vec(0, 5.4, 0) - torto * 0.5, vec(0, 8.6, 0) + torto * 0.3, o:N(7, 4))
	o:Raizes("Wood", vec(0, 0, 0), 1.1, 1.5, 5, casca)
	o:Tronco("Wood", pts, function(t)
		return 1.18 - 0.42 * t
	end, casca, { Raiz = 0.7 })
	-- galhos aparentes
	local tufos = { { 0, 12.4, 0, 4.7, 3.7, 4.7 } }
	local n = if v == 2 then 4 else 5
	for i = 1, n do
		local a = gira + i / n * 2 * pi + (R() - 0.5) * 0.5
		local d = vec(sin(a), 0, cos(a))
		local alto = 8.3 + R() * 1.7 + (if i % 2 == 0 then 1.1 else 0)
		local r = 3 + R() * 1
		local c = d * (3.5 + R() * 0.8) + Y * alto
		table.insert(tufos, { c.x, c.y, c.z, r, r * 0.8, r })
		local p0 = vec(0, 5.4 + R() * 1.4, 0) + torto * 0.1
		o:De("Wood"):Tubo(Malha.Bezier(p0, p0 + d * 1.4 + Y * 0.5, c - d * 0.9 - Y * 1.6, c - Y * 0.6, o:N(4, 2)), function(t)
			return 0.52 - 0.3 * t
		end, function(_, x)
			return tom(casca, if x > 0.5 then -0.18 else 0.02)
		end, { Lados = 6, Fecha = false })
	end
	if v == 3 then
		table.insert(tufos, { torto.x * 1.2, 15.2, torto.z * 1.2, 2.8, 2.3, 2.8 })
	else
		table.insert(tufos, { -torto.x * 0.8, 15, -torto.z * 0.8, 3.2, 2.5, 3.2 })
	end
	for i, f in tufos do
		local claro = (i % 3) * 0.05
		o:Copa("Grass", vec(f[1], f[2], f[3]), f[4], f[5], f[6], o:N(if i == 1 then 120 else 76, if i == 1 then 44 else 24), o:N(1.75, 2.7), o:N(1.15, 1.9), tom(c0, claro), tom(c1, claro))
	end
	-- frutas ou flores escondidas nas folhas
	local fruta = o.C[4] and cor(o.C[4])
	if fruta then
		local m = o:De("SmoothPlastic")
		for i = 1, o:N(16, 7) do
			local f = tufos[i % #tufos + 1]
			local d = Obra.Espiral(i, 17, gira * 3)
			local p = vec(f[1], f[2], f[3]) + vec(d.x * f[4], math.abs(d.y) * 0.4 * f[5] - 0.6, d.z * f[6]) * 1.04
			if o.C[5] == "flor" then
				o:Flor(p, unit(d + Y * 0.2), 0.62, 5, fruta :: vector, cor("#FFE27A"))
			else
				m:Bola(Em(p.x, p.y, p.z), 0.46, 0.46, 0.46, function(_, y, z)
					return tom(fruta :: vector, y * 0.16 - 0.04 - z * 0.05)
				end, { U = 8, V = 6 })
			end
		end
	end
end

-- PINHEIRO: saias de ramos caídos, uma sobre a outra. Paleta: sombra, luz, casca, neve ------------------------------------
function T.pinheiro(o, v)
	local R = o.R
	local c0, c1, casca = o:Cor(1, "#1F6B3A"), o:Cor(2, "#4FB85A"), o:Cor(3, "#6B4226")
	local neve = o.C[4] and cor(o.C[4])
	local m = o:De("Grass")
	o:Raizes("Wood", vec(0, 0, 0), 0.95, 1.1, 5, casca)
	o:Tronco("Wood", { vec(0, -0.4, 0), vec(0, 2.4, 0), vec(0, 6, 0) }, function(t)
		return 1.05 - 0.3 * t
	end, casca, { Raiz = 0.5, Tampa = false })
	local andares = if v == 2 then 7 else 6
	local alto = 20 - 3.4
	for i = 0, andares - 1 do
		local t = i / andares
		local y = 3.4 + alto * (t + 0.115)
		local r = 5.7 * (1 - t) ^ 0.86 + 0.5
		local h = alto / andares * 1.75
		-- miolo do andar
		m:Torno(Em(0, 0, 0), { { r * 0.76, y - h * 0.32 }, { r * 0.34, y + h * 0.34 }, { 0.0, y + h * 0.8 } }, 9, tom(c0, -0.12), { Giro = i })
		local n = math.floor(o:N(15, 9) * (1 - t * 0.45) + 0.5)
		for fila = 1, o:N(3, 2) do
			for k = 1, n do
				local a = (k + fila * 0.5) / n * 2 * pi + i * 0.7 + (R() - 0.5) * 0.18
				local d = vec(sin(a), 0, cos(a))
				local f = unit(d - Y * (0.62 + R() * 0.24))
				local nn = unit(d * 0.62 + Y)
				local s = (1 - (fila - 1) * 0.2) * (0.86 + R() * 0.28)
				local p = d * (r * 0.3) + Y * (y + h * (0.24 + (fila - 1) * 0.16))
				local comp = r * 0.94 * s
				local larg = r * 2 * pi / n * 0.56
				local luz = 0.25 + t * 0.4 + R() * 0.3
				local a0, a1 = mistura(c0, c1, luz * 0.5), mistura(c0, c1, min(1, luz + 0.25))
				if neve and (fila + k) % 3 ~= 0 then
					a1 = varia(neve, R(), R(), 0.05)
					a0 = mistura(a0, a1, 0.25)
				end
				m:Lasca(p, f, nn, comp, larg, larg * 0.26, -comp * 0.12, a0, a1, o.Q < 2 or fila > 1)
				if o.Q >= 2 and fila == 1 then
					-- raminhos dos lados da ponta
					local ponta = p + f * (comp * 0.6) - nn * (comp * 0.05)
					local lado = cross(f, nn)
					for _, q in { -1, 1 } do
						m:Lasca(ponta, unit(f + lado * q * 0.9), nn, comp * 0.36, larg * 0.42, larg * 0.14, -comp * 0.05, a0, a1, true)
					end
				end
			end
		end
	end
	-- ponteiro
	m:Cone(vec(0, 18.6, 0), Y, 0.62, 2.6, c1, neve or tom(c1, 0.2), 7)
end

-- COQUEIRO: tronco em anéis que se inclina para +Z e palmas com folíolos. Paleta: casca, sombra, luz ---------------------------
function T.palmeira(o, v)
	local R = o.R
	local casca, c0, c1 = o:Cor(1, "#B98048"), o:Cor(2, "#2F9A34"), o:Cor(3, "#8EE050")
	local pts = {}
	for i = 0, 6 do
		pts[i + 1] = vec(0, i * 3, i * i * 0.16)
	end
	local curva = Malha.Suave(pts, o:N(3, 2))
	o:De("Wood"):Tubo(curva, function(t)
		return (1.02 - 0.42 * t) * (1 + 0.5 * (1 - t) ^ 8)
	end, function(_, _, i)
		return varia(if i % 2 == 0 then casca else tom(casca, -0.14), R(), R(), 0.08)
	end, { Lados = o:N(10, 7), Gomos = true, Abre = 1.16 })
	local topo = curva[#curva]
	-- coroa de fibras
	o:Copa("Fabric", topo + Y * 0.1, 0.95, 0.9, 0.95, o:N(26, 12), 0.9, 0.5, tom(casca, -0.3), casca)
	local n = if v == 2 then 9 else 8
	local m = o:De("Grass")
	for i = 1, n do
		local a = i / n * 2 * pi + (R() - 0.5) * 0.3
		local d = vec(sin(a), 0, cos(a))
		local cai = 0.6 + R() * 0.8 + (if i % 2 == 0 then 0 else 0.7)
		local comp = 7.4 + R() * 1.2
		local p0 = topo + Y * 0.5
		local arco = Malha.Bezier(p0, p0 + d * (comp * 0.3) + Y * (2.2 - cai * 0.6), p0 + d * (comp * 0.74) + Y * (1.7 - cai * 1.1), p0 + d * comp - Y * (0.8 + cai * 1.7), o:N(12, 7))
		local TT, U = Malha.Trilho(arco, Y)
		m:Tubo(arco, function(t)
			return 0.2 * (1 - t * 0.85)
		end, tom(c1, 0.1), { Lados = 4, Fecha = false })
		for k = 2, #arco do
			local t = (k - 1) / (#arco - 1)
			local w = 2.5 * sin(min(1, 0.22 + t * 0.95) * pi) ^ 0.7 + 0.35
			local luz = 0.3 + R() * 0.5
			for _, s in { -1, 1 } do
				local lado = cross(TT[k], U[k]) * s
				local f = unit(lado + TT[k] * 0.75 - Y * (0.35 + R() * 0.2))
				local nn = unit(U[k] + lado * 0.35)
				nn = unit(nn - f * dot(nn, f))
				m:Lasca(arco[k], f, nn, w * (0.9 + R() * 0.2), o:N(0.6, 1.05), 0.12, -0.25, mistura(c0, c1, luz * 0.6), mistura(c0, c1, min(1, luz + 0.35)), false)
			end
		end
	end
	for i = 1, 4 do
		local a = i * 1.7
		o:De("Fabric"):Bola(Em(topo.x + sin(a) * 1.05, topo.y - 0.5, topo.z + cos(a) * 1.05), 0.72, 0.8, 0.72, function(x, y)
			return varia(tom(cor("#7A4A28"), y * 0.2), x * 0.5 + 0.5, R(), 0.1)
		end, { U = o:N(10, 6), V = o:N(7, 4) })
	end
end

-- MOITA. Paleta: sombra, luz, flor -----------------------------------------------------------------------------------------
function T.arbusto(o, v)
	local R = o.R
	local c0, c1 = o:Cor(1, "#2E8A2C"), o:Cor(2, "#84D94A")
	local bolas = { { 0, 1.35, 0, 1.9, 1.6, 1.7 }, { 1.6, 1.05, 0.5, 1.45, 1.25, 1.35 }, { -1.55, 0.95, -0.3, 1.4, 1.15, 1.35 }, { 0.3, 0.9, -1.1, 1.3, 1.05, 1.1 } }
	if v == 2 then
		bolas[1][2] = 1.9
		bolas[1][5] = 2
	end
	for i, b in bolas do
		o:Copa("Grass", vec(b[1], b[2], b[3]), b[4], b[5], b[6], o:N(if i == 1 then 60 else 38, if i == 1 then 20 else 12), o:N(1, 1.6), o:N(0.66, 1.1), c0, tom(c1, i * 0.02), { De = -0.4, Aberta = 0.24 })
	end
	local flor = o.C[3] and cor(o.C[3]) or (if v ~= 1 then nil else cor("#FF7AB8"))
	if flor and o.Q >= 2 then
		for i = 1, 7 do
			local b = bolas[i % 4 + 1]
			local d = unit(vec(sin(i * 2.4), 0.55 + R() * 0.5, cos(i * 2.4)))
			o:Flor(vec(b[1] + d.x * b[4] * 1.08, b[2] + d.y * b[5] * 1.08, b[3] + d.z * b[6] * 1.08), d, 0.4, 5, flor, cor("#FFE27A"))
		end
	end
end

-- FLOR DE CANTEIRO. Paleta: pétala, miolo -------------------------------------------------------------------------------------
function T.flor(o, v)
	local R = o.R
	local c, miolo = o:Cor(1, "#FFFFFF"), o:Cor(2, "#FFC92E")
	local m = o:De("Grass")
	local n = if v == 2 then 4 else 3
	for i = 1, n do
		local a = i / n * 2 * pi + 0.4
		local p = vec(sin(a), 0, cos(a)) * (0.42 + R() * 0.2)
		local h = 1.3 + R() * 0.9
		local topo = p * 1.5 + Y * h
		m:Tubo(Malha.Bezier(p, p + Y * h * 0.4, topo - Y * h * 0.3, topo, 3), 0.07, cor("#3E9A3A"), { Lados = 4, Fecha = false })
		m:Lasca(p + Y * h * 0.3, unit(vec(cos(a), 0.7, sin(a))), unit(vec(-cos(a), 1, -sin(a))), 0.7, 0.34, 0.05, -0.1, cor("#2E8A2C"), cor("#7FD648"), false)
		o:Flor(topo, unit(p * 0.6 + Y), 0.56 + R() * 0.12, if v == 2 then 8 else 6, varia(c, R(), R(), 0.08), miolo, if v == 2 then 2 else 1)
	end
	o:Capim("Grass", vec(0, 0, 0), 0.7, 0.8, 0.16, o:N(9, 4), cor("#3C9A30"), cor("#8FE04A"))
end

-- CAPIM solto pelo chão. Paleta: sombra, luz
function T.capim(o, v)
	local c0, c1 = o:Cor(1, "#4DB035"), o:Cor(2, "#A6EC5A")
	o:Capim("Grass", vec(0, 0, 0), if v == 2 then 1.5 else 0.9, if v == 3 then 2 else 1.4, 0.24, o:N(if v == 2 then 22 else 14, 7), c0, c1)
	if v == 3 then
		o:Flor(vec(0.3, 1.9, 0.1), unit(vec(0.2, 1, 0.1)), 0.42, 5, cor("#FFFFFF"), cor("#FFC92E"))
	end
end

-- COGUMELO: chapéu com pintas em relevo, lamelas e saia. Paleta: chapéu, pinta, pé, brilho ("sim" = neon) ---------------------
function T.cogumelo(o, v)
	local R = o.R
	local c, pinta, pe = o:Cor(1, "#F0403A"), o:Cor(2, "#FFFFFF"), o:Cor(3, "#FFF3DC")
	local lados = o:N(24, 12)
	local liso = o:De(if o.C[4] then "Neon" else "SmoothPlastic")
	local fosco = o:De("Fabric")
	fosco:Torno(Em(0, -0.2, 0), { { 1.15, 0 }, { 0.95, 0.5 }, { 0.68, 1.4 }, { 0.62, 2.4 }, { 0.78, 3.1 } }, o:N(14, 8), function(t, a)
		return tom(pe, -0.24 + t * 0.2 + 0.06 * sin(a * 40))
	end)
	-- saia
	fosco:Torno(Em(0, 1.7, 0), { { 0.64, 0.5 }, { 1.1, 0.1 }, { 1.24, -0.22 }, { 1.05, -0.06 }, { 0.62, 0.3 } }, o:N(16, 8), tom(pe, -0.06), {
		Treme = function(_, j)
			return 1 + (j % 2) * 0.12
		end,
	})
	local perfil = { { 0.7, 2.75 }, { 1.9, 2.55 }, { 2.62, 2.7 }, { 2.72, 3.05 }, { 2.5, 3.7 }, { 1.95, 4.35 }, { 1.2, 4.8 }, { 0.5, 5 }, { 0, 5.04 } }
	liso:Torno(Base, perfil, lados, function(t, a)
		return if t < 0.2 then tom(pe, -0.2) else tom(c, -0.22 + t * 0.4 + 0.02 * sin(a * 60))
	end)
	for i = 0, o:N(26, 12) - 1 do
		-- lamelas
		local a = i / o:N(26, 12) * 2 * pi
		local d, l = vec(sin(a), 0, cos(a)), vec(cos(a), 0, -sin(a)) * 0.05
		fosco:Quad(d * 0.74 + Y * 2.74 + l, d * 0.74 + Y * 2.74 - l, d * 2.5 + Y * 2.5 - l, d * 2.5 + Y * 2.5 + l, tom(pe, -0.32))
	end
	for i = 1, o:N(15, 8) do
		local t = (i - 0.5) / o:N(15, 8)
		local a = i * 2.4
		local ang = 0.12 + t * 1.22
		local r, y = sin(ang) * 2.68, 3 + cos(ang) * 2.04
		local d = vec(sin(a), 0, cos(a))
		local nn = unit(d * sin(ang) * 0.9 + Y * cos(ang) * 1.1)
		local q = Malha.Apoiar(d * r * 0.985 + Y * y, nn)
		local tam = (0.5 - t * 0.2) * (0.8 + R() * 0.4)
		o:De("Fabric"):Torno(q, { { tam, -0.12 }, { tam * 0.86, 0.1 }, { 0, 0.16 } }, 7, function(tt)
			return tom(pinta, -0.12 + tt * 0.12)
		end, { Giro = R() })
	end
	if v == 2 then
		-- filhotes
		for _, f in { { 2.1, 0.8, 0.42 }, { -1.7, 1.5, 0.34 } } do
			local q = Em(f[1], 0, f[2])
			fosco:Torno(q, { { 0.5 * f[3] * 2, 0 }, { 0.34 * f[3] * 2, 2.6 * f[3] } }, 8, pe)
			liso:Torno({ q[1] + Y * (2.3 * f[3]), X * f[3], Y * f[3], Z * f[3] }, { { 0.6, 0 }, { 2.5, 0 }, { 2.4, 0.8 }, { 1.6, 1.7 }, { 0, 2.2 } }, 12, function(t)
				return tom(c, -0.15 + t * 0.35)
			end)
		end
	end
	o:Capim("Grass", vec(0, 0, 0), 1.7, 0.9, 0.18, o:N(12, 5), cor("#3C9A30"), cor("#8FE04A"))
end

-- LAVOURA ----------------------------------------------------------------------------------------------------------------------
-- canteiro de terra revirada, 3.6 de largura por 38 de comprimento (Z)
function T.leira(o)
	local R = o.R
	local c = o:Cor(1, "#8C5529")
	local m = o:De("Ground")
	local nz, nx = o:N(34, 14), 5
	local ant
	for k = 0, nz do
		local fila = {}
		local z = -19 + k / nz * 38
		for i = 0, nx do
			local u = i / nx * 2 - 1
			local h = (1 - u * u) * 0.95 + (R() - 0.5) * 0.3
			fila[i] = vec(u * 1.9 + (R() - 0.5) * 0.2, if i == 0 or i == nx then -0.3 else h, z + (R() - 0.5) * 0.5)
		end
		if ant then
			for i = 0, nx - 1 do
				local s = varia(tom(c, (R() - 0.5) * 0.24), R(), R(), 0.1)
				m:Tri(ant[i], fila[i], fila[i + 1], s)
				m:Tri(ant[i], fila[i + 1], ant[i + 1], tom(s, -0.05))
			end
		end
		ant = fila
	end
	for i = 1, o:N(26, 8) do
		local s = 0.14 + R() * 0.2
		o:Rocha("Ground", vec((R() - 0.5) * 3.4, 0.62 + R() * 0.2, (R() - 0.5) * 37), s, s * 0.7, s, tom(c, (R() - 0.3) * 0.2), nil, 0.2)
	end
end

function T.milho(o, v)
	local R = o.R
	local c0, c1 = cor("#3F9A2E"), cor("#9BE052")
	local m = o:De("Grass")
	local h = 6.6 + v * 0.3
	m:Tubo({ vec(0, -0.2, 0), vec(0.05, h * 0.3, 0), vec(-0.08, h * 0.62, 0.05), vec(0, h, 0) }, function(t)
		return 0.34 - 0.18 * t
	end, function(t, _, i)
		return tom(c0, if i % 2 == 0 then 0.12 else 0)
	end, { Lados = 6, Gomos = true })
	for i = 1, o:N(7, 5) do
		local a = i * 2.5 + v
		local d = vec(sin(a), 0, cos(a))
		local y = 0.8 + i * 0.72
		m:Pena(d * 0.2 + Y * y, unit(d + Y * 1.1), unit(Y - d * 0.9), 2.9 + R() * 0.6, 0.62, -1.7, c0, c1, o:N(5, 3), nil, 0.1)
	end
	-- espiga com grãos
	local q = Obra.No(Em(0.35, h * 0.62, 0, 0, v * 90, 0), 0, 0, 0, 0, 0, -16)
	local graos = o:De("SmoothPlastic")
	local fil, col = o:N(9, 5), o:N(9, 6)
	for j = 0, fil - 1 do
		local t = (j + 0.5) / fil
		local r = 0.48 * sin(0.42 + t * 2.4) + 0.03
		for i = 0, col - 1 do
			local a = (i + (j % 2) * 0.5) / col * 2 * pi
			local d = q[2] * sin(a) + q[4] * cos(a)
			local p = q[1] + q[3] * (t * 2.2) + d * r
			local w, l = r * 2 * pi / col * 0.52, 2.2 / fil * 0.56
			local lado = cross(q[3], d)
			local g = varia(cor("#FFC92E"), R(), R(), 0.16)
			local pico = p + d * 0.13
			local A, B, C, D = p - lado * w - q[3] * l, p + lado * w - q[3] * l, p + lado * w + q[3] * l, p - lado * w + q[3] * l
			graos:Tri(B, A, pico, tom(g, -0.2), tom(g, -0.2), tom(g, 0.2))
			graos:Tri(C, B, pico, tom(g, -0.05), tom(g, -0.05), tom(g, 0.2))
			graos:Tri(D, C, pico, g, g, tom(g, 0.25))
			graos:Tri(A, D, pico, tom(g, -0.1), tom(g, -0.1), tom(g, 0.2))
		end
	end
	for i = 0, 3 do
		local a = i / 4 * 2 * pi + 0.4
		local d = q[2] * sin(a) + q[4] * cos(a)
		m:Pena(q[1] - q[3] * 0.2 + d * 0.2, unit(q[3] + d * 0.42), unit(d - q[3] * 0.42), 1.9, 0.75, 0.25, c0, c1, 4, nil, 0.08)
	end
	-- pendão
	for i = 1, o:N(7, 4) do
		local a = i * 2.4
		m:Lasca(vec(0, h - 0.1, 0), unit(vec(sin(a) * 0.5, 1, cos(a) * 0.5)), unit(vec(sin(a), -0.5, cos(a))), 1.3, 0.16, 0.06, 0.2, cor("#D9B45A"), cor("#F6E19A"), true)
	end
end

function T.abobora(o, v)
	local R = o.R
	local c = o:Cor(1, "#FF8A2B")
	local gomos = 9
	local lados = gomos * o:N(4, 2)
	local m = o:De("SmoothPlastic")
	local k = if v == 2 then 1.12 else 1
	m:Torno(Em(0, 0.1, 0, (R() - 0.5) * 10, R() * 40, 0), { { 0.3, 0.12 }, { 1.05, 0.02 }, { 1.52, 0.45 }, { 1.66, 1.05 * k }, { 1.5, 1.7 * k }, { 1, 2.15 * k }, { 0.42, 2.2 * k }, { 0.1, 2.02 * k } }, lados, function(t, a)
		local g = math.abs(sin(a * gomos * pi))
		return tom(mistura(cor("#D9560F"), c, 0.25 + 0.75 * g), t * 0.14 - 0.06)
	end, {
		Treme = function(_, j)
			return 0.86 + 0.16 * math.abs(sin(j / lados * gomos * pi)) ^ 0.6
		end,
	})
	local verde = cor("#4E8A2E")
	local g = o:De("Grass")
	g:Tubo(Malha.Bezier(vec(0, 1.95 * k, 0), vec(0, 2.6 * k, 0), vec(0.1, 2.9 * k, 0.1), vec(0.6, 3 * k, 0.2), 4), function(t)
		return 0.34 - 0.16 * t
	end, function(_, x)
		return tom(verde, if x > 0.5 then -0.15 else 0.1)
	end, { Lados = 5 })
	-- gavinha e folhas
	local pts = {}
	for i = 0, o:N(16, 8) do
		local t = i / o:N(16, 8)
		pts[i + 1] = vec(0.3 + t * 1.6 + 0.2 * sin(t * 14), 2.3 * k - t * 1.9 + 0.2 * cos(t * 14), 0.3 + t * 0.9)
	end
	g:Tubo(pts, 0.06, tom(verde, 0.2), { Lados = 4, Fecha = false })
	for i = 1, 3 do
		local a = i * 2.1 + v
		local d = vec(sin(a), 0, cos(a))
		g:Recorte(Malha.Apoiar(d * 1.75 + Y * 0.42, unit(d * 0.4 + Y), d), { { 0, -0.7 }, { 0.5, -0.4 }, { 0.95, -0.25 }, { 0.6, 0.15 }, { 0.72, 0.6 }, { 0.2, 0.55 }, { 0, 0.95 }, { -0.2, 0.55 }, { -0.72, 0.6 }, { -0.6, 0.15 }, { -0.95, -0.25 }, { -0.5, -0.4 } }, 0.1, cor("#5DB536"), { SemFundo = true })
		g:Lasca(d * 1.2 + Y * 0.3, unit(d + Y * 0.12), Y, 1.8, 1.4, 0.24, -0.15, cor("#3F9A2E"), cor("#8AD84A"), false)
	end
end

function T.cenoura(o, v)
	local R = o.R
	local c = cor("#FF7A1F")
	o:De("SmoothPlastic"):Torno(Em(0, 0, 0, 0, R() * 90, 0), { { 0.5, -0.4 }, { 0.8, 0.2 }, { 0.86, 0.62 }, { 0.72, 0.95 }, { 0.3, 1.06 }, { 0, 1 } }, o:N(14, 8), function(t, _, i)
		return tom(c, if i % 2 == 0 then -0.12 else 0.08 + t * 0.06)
	end)
	local m = o:De("Grass")
	for i = 1, o:N(9, 5) do
		local a = i * 2.4 + v
		local d = vec(sin(a), 0, cos(a))
		local h = 2.2 + R() * 1.1
		local p0 = Y * 0.9
		local arco = Malha.Bezier(p0, p0 + Y * h * 0.5 + d * 0.1, p0 + Y * h * 0.9 + d * 0.4, p0 + Y * h * 0.95 + d * 1.1, o:N(5, 3))
		m:Tubo(arco, 0.06, cor("#7FD04A"), { Lados = 3, Fecha = false })
		local TT, U = Malha.Trilho(arco, d)
		for k = 2, #arco do
			for _, s in { -1, 1 } do
				local lado = cross(TT[k], U[k]) * s
				m:Lasca(arco[k], unit(lado + TT[k] * 0.7), U[k], 0.62, 0.3, 0.05, 0.1, cor("#3F9A2E"), cor("#8FE052"), false)
			end
		end
	end
end

function T.girassol(o, v)
	local R = o.R
	local m = o:De("Grass")
	local h = 6.6 + (v % 3) * 0.5
	local f = unit(vec(0, 0.34, -1))
	local topo = vec(0, h, 0)
	m:Tubo(Malha.Bezier(vec(0, -0.2, 0), vec(0.2, h * 0.4, 0.1), vec(0, h * 0.9, 0.5), topo, o:N(6, 4)), 0.2, cor("#4E9A32"), { Lados = 6, Fecha = false })
	for i = 1, 4 do
		local a = i * 1.9 + v
		local d = vec(sin(a), 0, cos(a))
		m:Lasca(Y * (0.9 + i * 0.95), unit(d + Y * 0.35), unit(Y - d * 0.35), 2, 1.2, 0.18, -0.5, cor("#3F8F2C"), cor("#86D348"), false)
	end
	local q = Malha.Apoiar(topo, f)
	local pet = o:De("SmoothPlastic")
	for k = 1, 2 do
		local n = o:N(15, 10)
		for i = 1, n do
			local a = (i + k * 0.5) / n * 2 * pi
			local d = q[2] * sin(a) + q[4] * cos(a)
			pet:Escama(q[1] + d * 0.8 + q[3] * (0.1 + k * 0.05), unit(d + q[3] * (0.05 + k * 0.16)), unit(q[3] - d * 0.2), 1.35 - k * 0.12, 0.6, 0.1, cor("#F09A12"), cor(if k == 1 then "#FFC21E" else "#FFE04A"), true)
		end
	end
	-- sementes em espiral
	local s = o:De("Fabric")
	s:Torno(q, { { 0.95, -0.16 }, { 1.02, 0.1 }, { 0.8, 0.3 }, { 0, 0.36 } }, 14, cor("#5C3414"))
	for i = 1, o:N(46, 14) do
		local r = 0.9 * math.sqrt(i / o:N(46, 14))
		local a = i * 2.399963
		local p = q[1] + (q[2] * sin(a) + q[4] * cos(a)) * r + q[3] * (0.38 - r * r * 0.14)
		s:Cone(p - q[3] * 0.06, f, 0.1, 0.17, cor("#4A2A12"), cor(if r > 0.62 then "#E0A02E" else "#9A5C24"), 4)
	end
	m:Torno(q, { { 0, -0.36 }, { 0.6, -0.24 }, { 1, -0.08 } }, 10, cor("#4E9A32"))
	return R
end

-- ÁRVORE SECA. Paleta: casca, brasa (opcional, deixa as rachaduras acesas) --------------------------------------------------------
function T.seca(o, v)
	local R = o.R
	local casca, brasa = o:Cor(1, "#5A4636"), o.C[2] and cor(o.C[2])
	o:Raizes("Wood", vec(0, 0, 0), 1.2, 2, 6, casca)
	local topo = vec(0.8, 12.4, 0.3)
	o:Tronco("Wood", Malha.Bezier(vec(0, -0.4, 0), vec(0.7, 4, 0), vec(-0.6, 8, 0.4), topo, o:N(8, 4)), function(t)
		return 1.3 - 0.86 * t
	end, casca, { Raiz = 0.6, Funda = 0.2, Torce = 1.4 })
	local m = o:De("Wood")
	for i = 1, 5 do
		local a = i * 1.7 + v
		local d = vec(sin(a), 0, cos(a))
		local p = vec(0, 5 + i * 1.35, 0)
		local fim = p + d * (4 + R() * 2.4) + Y * (2.6 + R() * 1.8)
		local arco = Malha.Bezier(p, p + d * 2 + Y * 0.4, fim - Y * 2.2, fim, o:N(6, 3))
		m:Tubo(arco, function(t)
			return 0.52 - 0.46 * t
		end, function(_, x)
			return tom(casca, if x > 0.5 then -0.16 else 0.08)
		end, { Lados = 5, Fecha = false })
		for k = 2, #arco - 1 do
			local e = cross(arco[k + 1] - arco[k - 1], Y)
			e = unit(e) * (if k % 2 == 0 then 1 else -1)
			m:Cone(arco[k], unit(e + Y * 0.8 + d * 0.6), 0.2, 1.7 + R(), casca, tom(casca, 0.15), 4, d * 0.4)
		end
	end
	if brasa then
		local n = o:De("Neon")
		for i = 1, 9 do
			local a = i * 2.4
			local d = vec(sin(a), 0, cos(a))
			local y = 0.6 + i * 1.05
			local r = 1.42 - y * 0.055
			local lado = vec(cos(a), 0, -sin(a))
			local p = d * r + Y * y + vec(0.25 * sin(y * 0.5), 0, 0)
			n:Tri(p - Y * 0.9, p + lado * 0.16, p - lado * 0.16, brasa)
			n:Tri(p - lado * 0.16, p + lado * 0.16, p + Y * 0.8 + lado * 0.1, brasa)
		end
	end
end

return T
