--!native
--!nonstrict
--[[
	As doze varas de pescar em malha (vara_<id>). Eixo da vara em +Y, cabo na origem, molinete para -Z; a ponta é eixo(1).
	Paleta: cabo, haste, detalhe (vem de Varas.luau).
]]
local Malha = require(script.Parent.Parent.Malha)
local Obra = require(script.Parent.Obra)
local Tinta = Malha.Tinta

local vec, cross, unit, mag = vector.create, vector.cross, vector.normalize, vector.magnitude
local sin, cos, pi, max, min, floor, abs = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs
local tom, varia, cor, mistura = Tinta.Tom, Tinta.Varia, Tinta.De, Tinta.Mistura
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local No, Em, por = Obra.No, Obra.Em, Malha.Por

local T = {}
local BRANCO = "#FFFFFF"

-- a mesma curva da vara de blocos (ConstrutorVara)
local function eixo(t: number)
	return vec(0, 0.75 + 7.95 * t, -0.42 * max(t, 0) ^ 2.6)
end
local function rumo(t: number)
	t = max(0.02, min(0.98, t))
	return unit(eixo(t + 0.02) - eixo(t - 0.02))
end
local function pontos(n: number, de: number?, ate: number?, torto)
	local a, b = de or 0, ate or 1
	local r = {}
	for i = 0, n do
		local t = a + (b - a) * i / n
		r[i + 1] = eixo(t) + (if torto and i > 0 and i < n then vec(sin(i * 2.3), 0, cos(i * 1.7)) * torto else vec(0, 0, 0))
	end
	return r
end
-- quadro em volta da haste na altura t: +Y segue a vara
local function anel(t: number)
	return Malha.Apoiar(eixo(t), rumo(t), -Z)
end
local function haste(o, mat, r0, r1, pinta, op)
	op = op or {}
	local n = op.N or o:N(18, 9)
	o:De(mat):Tubo(pontos(n, op.De, op.Ate, op.Torto), function(t)
		return (r0 + (r1 - r0) * t) * (if op.Onda then 1 + op.Onda * sin(t * n * 1.9) else 1)
	end, pinta, { Lados = op.Lados or o:N(10, 6), Fecha = true, Torce = op.Torce, Liso = op.Liso })
end
-- fio enrolado na haste
local function espiral(o, mat, de, ate, raio, fio, voltas, c, c1, fase)
	local n = o:N(max(20, floor(voltas * 12)), max(12, floor(voltas * 7)))
	local pts = {}
	for i = 0, n do
		local t = i / n
		local a = t * voltas * 2 * pi + (fase or 0)
		local r = if type(raio) == "function" then raio(t) else raio
		pts[i + 1] = por(anel(de + (ate - de) * t), sin(a) * r, 0, cos(a) * r)
	end
	if c1 then
		o:Corda(mat, pts, fio, c, c1, n * 0.5)
	else
		o:De(mat):Tubo(pts, fio, c, { Lados = o:N(6, 4), Fecha = true })
	end
end
-- cabo com punho enrolado em couro, anéis de metal e pomo
local function cabo(o, c, metal, pomo, op)
	op = op or {}
	local n = o:N(20, 12)
	o:De(op.Mat or "Leather"):Torno(Em(0, 0, 0), { { 0, -1.12 }, { 0.26, -1.1 }, { 0.33, -0.86 }, { 0.29, -0.3 }, { 0.33, 0.2 }, { 0.3, 0.7 }, { 0, 0.72 } }, n, function(t, a)
		return tom(c, 0.06 * sin(a * 2 * pi * 3))
	end)
	for i = 0, 6 do -- voltas da tira
		o:De(op.Mat or "Leather"):Toro(Em(0, -0.86 + i * 0.21, 0, 7, i * 50, 0), 0.31, 0.055, n, 5, tom(c, if i % 2 == 0 then 0.16 else -0.14), { Alto = 1.5 })
	end
	local m = o:De(op.Metal or "Foil")
	m:Torno(Em(0, 0, 0), { { 0.32, 0.6 }, { 0.44, 0.64 }, { 0.44, 0.74 }, { 0.36, 0.8 }, { 0.4, 0.92 }, { 0.3, 1.06 }, { 0.24, 1.08 } }, n, metal)
	m:Torno(Em(0, 0, 0), { { 0.28, -1.2 }, { 0.42, -1.16 }, { 0.42, -1.02 }, { 0.32, -0.96 } }, n, metal)
	if pomo ~= false then
		local g = o:De(op.Pomo or "Glass0")
		g:Cristal(vec(0, -1.44, 0), Y, 0.34, 0.34, pomo or metal, 6)
		g:Cristal(vec(0, -1.44, 0), -Y, 0.34, 0.4, pomo or metal, 6)
	end
end
-- molinete completo: pé, discos vazados, carretel com linha, manivela
local function molinete(o, c, miolo, mani, d, op)
	op = op or {}
	local r = (d or 1.2) / 2
	local q = Em(0, 0.62, -0.78, 0, 0, 90)
	local mat = op.Mat or "Metal"
	local m = o:De(mat)
	local n = o:N(26, 14)
	-- pé preso no cabo
	m:Caixa(Em(0, 0.62, -0.38), 0.2, 0.9, 0.12, mani, 0.04)
	m:Caixa(Em(0, 0.62, -0.5), 0.16, 0.36, 0.3, mani, 0.04)
	for _, s in { -1, 1 } do
		local f = if s > 0 then q else No(q, 0, 0, 0, 180, 0, 0)
		m:Torno(f, { { r * 0.86, 0.24 }, { r, 0.26 }, { r * 1.03, 0.33 }, { r, 0.4 }, { r * 0.84, 0.41 }, { r * 0.8, 0.34 } }, n, c)
		for i = 0, 5 do -- raios
			local e = No(f, 0, 0.36, 0, 0, i * 60, 0)
			m:Caixa(No(e, 0, 0, r * 0.52), r * 0.15, 0.06, r * 0.72, tom(c, -0.12), 0.015)
		end
		m:Torno(f, { { r * 0.3, 0.3 }, { r * 0.32, 0.42 }, { r * 0.2, 0.5 }, { 0, 0.5 } }, o:N(14, 8), tom(c, 0.2))
	end
	-- linha enrolada
	o:De("Fabric"):Torno(q, (function()
		local p = {}
		for i = 0, 8 do
			p[i + 1] = { r * (0.7 + (if i % 2 == 0 then 0.03 else 0)), -0.25 + i / 8 * 0.5 }
		end
		return p
	end)(), n, function(t)
		return tom(miolo, if floor(t * 8 + 0.5) % 2 == 0 then 0.1 else -0.12)
	end)
	-- manivela
	local a = por(q, 0, -0.5, 0)
	local b = a + vec(0.12, 0.24, -0.16)
	local k = a + vec(0.16, 0.5, -0.34)
	m:Tubo({ a, a + vec(0.08, 0.02, 0), b, k }, 0.05, mani, { Lados = 6, Fecha = true })
	o:De(op.Cabo or "SmoothPlastic"):Torno(Malha.Apoiar(k, X), { { 0.05, 0 }, { 0.11, 0.05 }, { 0.14, 0.18 }, { 0.12, 0.32 }, { 0, 0.36 } }, o:N(12, 7), op.Botao or cor("#F2F6FC"))
end
-- anéis por onde a linha passa
local function guias(o, c, ...)
	for _, t in { ... } do
		local q = anel(t)
		local r = 0.24 - t * 0.1
		local w = 0.26 - t * 0.13
		o:De("Metal"):Toro(No(q, 0, 0, -(w + r)), r, 0.035, o:N(16, 10), 5, c)
		for _, s in { -1, 1 } do
			o:De("Metal"):Tubo({ por(q, 0, s * 0.26, -w * 0.7), por(q, 0, s * 0.03, -w - 0.06) }, 0.03, c, { Lados = 4 })
			o:De("Fabric"):Torno(No(q, 0, s * 0.26, 0), { { w * 0.8, -0.09 }, { w * 0.95, -0.05 }, { w * 0.95, 0.05 }, { w * 0.8, 0.09 } }, o:N(12, 7), tom(c, -0.2))
		end
	end
end
local function folha(o, p, d, comp, larg, c)
	o:De("Fabric"):Lasca(p, unit(d), unit(cross(cross(d, Y + X * 0.1), d) + Y * 0.01), comp, larg, larg * 0.12, comp * 0.16, tom(c, -0.12), tom(c, 0.22))
end
local function estrela(o, mat, q, r, esp, c)
	o:De(mat):Recorte(q, Malha.Estrela(5, r, r * 0.46), esp, c, { Chanfro = esp * 0.34 })
end

T.vara_graveto = function(o)
	local c, h, d = o:Cor(1, "#6E4A2C"), o:Cor(2, "#8C623A"), o:Cor(3, "#EBE1CD")
	local pts = pontos(10, 0, 1, 0.1)
	table.insert(pts, 1, vec(0.03, -1.2, 0))
	table.insert(pts, 2, vec(-0.03, -0.3, 0.02))
	o:Tronco("Wood", pts, function(t)
		return 0.34 - 0.24 * t
	end, h, { Lados = o:N(10, 7), Funda = 0.12, Torce = 1.6, Fundo = true })
	for _, g in { { 3.5, 1, 1.5, 0.16 }, { 5.3, -1, 1.2, 0.12 }, { 6.9, 1, 0.8, 0.09 } } do -- galhinhos
		local a = vec(0, g[1], 0)
		local b = a + vec(g[2] * g[3] * 0.62, g[3] * 0.72, 0.1)
		o:De("Wood"):Tubo({ a, (a + b) / 2 + vec(g[2] * 0.08, -0.05, 0.05), b }, function(t)
			return g[4] * (1 - 0.65 * t)
		end, tom(h, -0.1), { Lados = 6, Bico = 0.1 })
		for i = 1, 4 do
			folha(o, a + (b - a) * (0.35 + i * 0.17), vec(g[2] * (0.6 + sin(i * 2)), 0.5 + cos(i * 1.4) * 0.6, sin(i * 3)), 0.55, 0.3, cor(if i % 2 == 0 then "#5BC443" else "#86E05A"))
		end
	end
	espiral(o, "Fabric", -0.12, 0.02, 0.38, 0.055, 6, d, tom(d, -0.3)) -- barbante no punho
	espiral(o, "Fabric", -0.02, 0.0, 0.42, 0.055, 1.6, d, tom(d, -0.3), 1)
	-- novelo no lugar do molinete, preso com um laço
	for i = 0, o:N(7, 4) do
		o:De("Fabric"):Toro(Em(0, 0.55, -0.66, i * 26, i * 51, i * 37), 0.3, 0.07, o:N(16, 10), 5, if i % 2 == 0 then d else tom(d, -0.16))
	end
	o:De("Fabric"):Tubo(Malha.Suave({ vec(0.1, 0.5, -0.9), vec(0.5, 0.2, -0.8), vec(0.55, -0.4, -0.6), vec(0.35, -0.9, -0.5) }, 4), 0.04, d, { Lados = 5 })
	o:Usar("cogumelo", Em(-0.32, 1.7, 0.02, 0, 0, 34), 0.12)
	-- joaninha
	local j = Em(0.12, 2.6, -0.28, -70, 0, 20)
	o:De("SmoothPlastic"):Bola(j, 0.15, 0.1, 0.19, function(x, y, z)
		return if z < -0.55 then cor("#1B1720") elseif abs(x) < 0.12 or (abs(abs(x) - 0.5) < 0.2 and abs(z - 0.2) < 0.25) then cor("#1B1720") else cor("#E8362C")
	end, { U = o:N(14, 8), V = o:N(9, 6) })
end

T.vara_bambu = function(o)
	local c, h, d = o:Cor(1, "#789632"), o:Cor(2, "#C4CE68"), o:Cor(3, "#5A7832")
	cabo(o, cor("#F2E3C0"), d, h, { Mat = "Fabric", Metal = "Wood", Pomo = "SmoothPlastic" })
	local gomos = 8
	for i = 0, gomos - 1 do
		local a, b = i / gomos, (i + 1) / gomos
		local r0, r1 = 0.27 - a * 0.15, 0.27 - b * 0.15
		local n = 4
		o:De("SmoothPlastic"):Tubo(pontos(n, a, b), function(t)
			return (r0 + (r1 - r0) * t) * (0.92 + 0.12 * (2 * t - 1) ^ 4)
		end, function(t, k)
			return tom(mistura(h, c, 0.25 * (1 - t)), 0.08 * sin(k * 2 * pi * 2 + i))
		end, { Lados = o:N(12, 7) })
		local q = anel(b)
		o:De("SmoothPlastic"):Torno(q, { { r1 * 0.98, -0.07 }, { r1 * 1.22, -0.02 }, { r1 * 1.22, 0.03 }, { r1, 0.09 } }, o:N(12, 7), d)
		if i % 2 == 1 and i < 7 then -- raminho no nó
			local s = if i % 4 == 1 then 1 else -1
			local p = eixo(b)
			local e = p + vec(s * 0.6, 0.5, 0.1)
			o:De("Wood"):Tubo({ p, e }, function(t)
				return 0.06 - 0.03 * t
			end, d, { Lados = 5 })
			for k = 0, 4 do
				folha(o, p + (e - p) * (0.5 + k * 0.12), vec(s * (0.9 - k * 0.12), 0.35 * sin(k * 2.1), cos(k * 1.9) * 0.6), 0.9, 0.24, cor(if k % 2 == 0 then "#4FAE36" else "#8BDD4F"))
			end
		end
	end
	guias(o, cor("#B0703A"), 0.3, 0.55, 0.8)
	molinete(o, cor("#B0703A"), cor("#F2E3C0"), c, 1.15, { Mat = "Wood", Cabo = "Wood", Botao = cor("#8A5430") })
end

T.vara_fazendeiro = function(o)
	local c, h, d = o:Cor(1, "#C83C32"), o:Cor(2, "#AA7846"), o:Cor(3, "#FAD250")
	cabo(o, c, d, d, { Pomo = "Foil" })
	haste(o, "Wood", 0.27, 0.1, function(t, a)
		return tom(h, (if floor(a * 10) % 2 == 0 then 0.08 else -0.12) + 0.05 * sin(t * 40))
	end, { Onda = 0.05 })
	guias(o, d, 0.22, 0.46, 0.7, 0.9)
	molinete(o, d, c, cor("#8A5430"), 1.3, { Mat = "Foil", Cabo = "Wood", Botao = c })
	-- ramo de trigo com laço de fita
	local p0 = vec(0.3, 1.3, 0.16)
	for i = -2, 2 do
		local topo = p0 + vec(0.12 + i * 0.22, 1.5 - abs(i) * 0.16, 0.05 * i)
		o:De("Fabric"):Tubo({ p0, (p0 + topo) / 2 + vec(0, 0.1, 0), topo }, 0.035, cor("#D9A63A"), { Lados = 4 })
		for k = 0, o:N(8, 5) do
			local s = if k % 2 == 0 then 1 else -1
			o:De("Fabric"):Escama(topo + Y * (k * 0.085 - 0.1), unit(vec(s * 0.6, 1, (k % 3 - 1) * 0.3)), Z, 0.26, 0.13, 0.05, cor("#E8B53C"), cor("#FFE58A"), true)
		end
	end
	for _, s in { -1, 1 } do
		o:De("Fabric"):Lasca(p0 + vec(0, 0.14, 0.12), unit(vec(s, 0.35, 0.3)), Z, 0.56, 0.32, 0.08, 0.14, c, tom(c, 0.25))
		o:De("Fabric"):Lasca(p0 + vec(0, 0.14, 0.12), unit(vec(s * 0.4, -1, 0.2)), Z, 0.62, 0.2, 0.04, 0.1, tom(c, -0.1), c)
	end
	o:De("Fabric"):Bola({ p0 + vec(0, 0.14, 0.16), X, Y, Z }, 0.12, 0.12, 0.1, tom(c, -0.08), { U = 8, V = 6 })
	-- fita vermelha e girassol na haste
	espiral(o, "Fabric", 0.34, 0.42, 0.24, 0.06, 4, c, cor(BRANCO))
	o:Flor(vec(0, 4.75, -0.24), -Z, 0.42, 14, cor("#FFC92E"), cor("#7A4A22"), 2)
end

T.vara_fibra = function(o)
	local c, h, d = o:Cor(1, "#282C36"), o:Cor(2, "#3CAAF0"), o:Cor(3, "#EBF0FA")
	cabo(o, c, h, h, { Mat = "Rubber", Metal = "Metal", Pomo = "Neon" })
	haste(o, "Foil", 0.27, 0.09, function(t, a)
		local k = (floor(t * 40) + floor(a * 6)) % 2
		return if (t > 0.18 and t < 0.24) or (t > 0.48 and t < 0.53) or (t > 0.75 and t < 0.79) then d elseif t < 0.5 then (if k == 0 then h else tom(h, -0.18)) else (if k == 0 then c else tom(c, 0.14))
	end, { Lados = 6, N = o:N(40, 16) })
	espiral(o, "Neon", 0.02, 0.96, function(t)
		return 0.29 - 0.18 * t
	end, 0.022, 5, cor("#8FE6FF"))
	guias(o, d, 0.2, 0.36, 0.54, 0.72, 0.88)
	molinete(o, d, h, c, 1.4, { Botao = h })
	o:De("Neon"):Toro(Em(0.42, 0.62, -0.78, 0, 0, 90), 0.62, 0.03, o:N(28, 14), 4, cor("#8FE6FF"))
	-- raio dos dois lados
	for _, s in { -1, 1 } do
		o:De("Neon"):Recorte(Em(0.3 * s, 2.5, 0, 0, 90 * s, 0), { { -0.06, 0.95 }, { -0.42, -0.12 }, { -0.08, -0.06 }, { -0.24, -0.95 }, { 0.42, 0.22 }, { 0.08, 0.16 }, { 0.36, 0.95 } }, 0.1, cor("#FFE34D"), { Chanfro = 0.03 })
	end
	-- aletas
	for i = 0, 2 do
		for _, s in { -1, 1 } do
			o:De("Metal"):Recorte(Em(0.3 * s, 1.3 + i * 0.34, 0.1, 0, if s > 0 then 0 else 180, 0), { { 0, -0.1 }, { 0.5 - i * 0.1, 0.16 }, { 0.42 - i * 0.1, 0.3 }, { 0, 0.18 } }, 0.07, if i % 2 == 0 then h else d, { Chanfro = 0.02 })
		end
	end
end

local function ramoCoral(o, p, d, comp, r, c, polipo, nivel)
	local R = o.R
	local b = p + d * comp + vec(R() - 0.5, 0.25, R() - 0.5) * comp * 0.4
	o:De("Sandstone"):Tubo({ p, (p + b) / 2 + vec(R() - 0.5, R() - 0.5, R() - 0.5) * comp * 0.24, b }, function(t)
		return r * (1 - 0.35 * t) * (1 + 0.16 * sin(t * 13))
	end, function(t, a)
		return tom(c, 0.24 * t + (if floor(a * 6) % 2 == 0 then 0.04 else -0.1))
	end, { Lados = o:N(7, 5), Fecha = true })
	if nivel <= 0 then
		o:De("SmoothPlastic"):Bola({ b, X, Y, Z }, r * 1.05, r * 1.05, r * 1.05, polipo, { U = o:N(9, 6), V = o:N(7, 5) })
		for i = 0, 4 do
			local a = i / 5 * 2 * pi
			o:De("SmoothPlastic"):Cone(b + d * r * 0.7, unit(d + vec(sin(a), 0.2, cos(a)) * 0.9), r * 0.3, r * 1.3, polipo, tom(polipo, 0.5), 4)
		end
		return
	end
	for i = 1, 2 do
		local s = if i == 1 then 1 else -1
		ramoCoral(o, b, unit(d + vec(s * 0.7, 0.45, (R() - 0.5) * 0.9)), comp * 0.68, r * 0.7, c, polipo, nivel - 1)
	end
end
T.vara_coral = function(o)
	local c, h, d = o:Cor(1, "#FF8C78"), o:Cor(2, "#FF608C"), o:Cor(3, "#78F0DC")
	cabo(o, c, d, d)
	haste(o, "Sandstone", 0.3, 0.11, function(t, a)
		return tom(h, 0.16 * sin(t * 26 + a * 6) + 0.1 * t)
	end, { Torto = 0.06, Onda = 0.1 })
	for i, g in { { 0.16, 1, 0.75 }, { 0.3, -1, 0.7 }, { 0.46, 1, 0.58 }, { 0.62, -1, 0.5 }, { 0.78, 1, 0.38 } } do
		ramoCoral(o, eixo(g[1]), unit(vec(g[2], 0.7, sin(i * 2) * 0.5)), g[3], 0.17 * g[3] + 0.02, if i % 2 == 0 then tom(h, 0.14) else h, if i % 2 == 0 then cor("#FFE07A") else d, o:N(2, 1))
	end
	molinete(o, d, cor("#FFF0E0"), c, 1.25, { Mat = "Foil", Botao = cor("#FFE07A") })
	o:Usar("estrela", Em(0, 0.15, 0.36, 90, 0, 0), 0.34)
	for i = 0, 5 do -- pérolas em volta do anel
		local a = i / 6 * 2 * pi
		o:De("Glass0"):Bola(Em(sin(a) * 0.42, 0.98, cos(a) * 0.42), 0.09, 0.09, 0.09, cor("#FFF6FA"), { U = 8, V = 6 })
	end
	o:Usar("concha", Em(0.3, 1.55, 0.18, 60, 40, 0), 0.36, { V = 2 })
end

T.vara_capitao = function(o)
	local c, h, d = o:Cor(1, "#502E1E"), o:Cor(2, "#784C2C"), o:Cor(3, "#FFCC46")
	cabo(o, c, d, false)
	-- gancho no pomo
	o:De("Foil"):Tubo(Malha.Suave({ vec(0, -1.1, 0), vec(0, -1.6, 0), vec(0.34, -1.95, 0), vec(0.6, -1.6, 0), vec(0.46, -1.3, 0) }, 5), function(t)
		return 0.12 - 0.07 * t
	end, d, { Lados = o:N(8, 5), Bico = 0.1 })
	haste(o, "Wood", 0.29, 0.11, function(_, a)
		return tom(h, if floor(a * 10) % 2 == 0 then 0.08 else -0.14)
	end, { Onda = 0.04 })
	for _, t in { 0.1, 0.42, 0.7 } do
		espiral(o, "Fabric", t, t + 0.055, 0.3 - t * 0.17, 0.05, 4, cor("#E6CF9A"), cor("#B8965A"))
	end
	-- leme no lugar do molinete
	molinete(o, d, cor("#E6CF9A"), c, 1.15, { Mat = "Foil", Cabo = "Wood", Botao = h })
	for _, s in { -0.42, 0.42 } do
		local q = Em(s, 0.62, -0.78, 0, 0, 90)
		o:De("Wood"):Toro(q, 0.68, 0.08, o:N(26, 14), 6, h)
		for i = 0, 7 do
			local e = No(q, 0, 0, 0, 0, i * 45, 0)
			o:De("Wood"):Torno(No(e, 0, 0, 0.1, 90, 0, 0), { { 0.05, 0 }, { 0.05, 0.6 }, { 0.09, 0.72 }, { 0.05, 0.8 }, { 0.09, 0.92 }, { 0, 1 } }, o:N(8, 5), tom(h, 0.1))
		end
	end
	-- bandeira pirata tremulando
	local nx, ny = o:N(12, 6), o:N(7, 4)
	local preto = cor("#24212E")
	local function P(i, j)
		local u, v = i / nx, j / ny
		return vec(0.24 * sin(u * 6 + v * 1.4) * u, 6.05 + v * 1.35 - 0.12 * u, 0.16 + u * 1.75)
	end
	for i = 0, nx - 1 do
		if i / nx < 0.86 or true then
			for j = 0, ny - 1 do
				if not (i >= nx - 2 and (j + i) % 3 == 0) then -- barra rasgada
					local cc = tom(preto, 0.1 * sin(i * 0.9))
					o:De("Fabric"):Quad(P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1), cc)
					o:De("Fabric"):Quad(P(i, j + 1), P(i + 1, j + 1), P(i + 1, j), P(i, j), cc)
				end
			end
		end
	end
	for _, s in { -1, 1 } do -- caveira dos dois lados
		local q = Em(0.2 * s + 0.02, 6.8, 0.92, 0, 90 * s, 0)
		o:De("SmoothPlastic"):Bola(q, 0.3, 0.28, 0.1, cor(BRANCO), { U = 14, V = 8 })
		o:De("SmoothPlastic"):Caixa(No(q, 0, -0.28, 0.02), 0.26, 0.2, 0.12, cor("#EDE6DA"), 0.03)
		for _, x in { -0.11, 0.11 } do
			o:De("SmoothPlastic"):Bola(No(q, x, 0, 0.08), 0.075, 0.09, 0.04, preto, { U = 8, V = 5 })
		end
		for _, g in { -38, 38 } do
			o:De("SmoothPlastic"):Caixa(No(q, 0, -0.42, -0.02, 0, 0, g), 0.9, 0.1, 0.06, cor("#EDE6DA"), 0.03)
		end
	end
	-- âncora na corrente
	local a0 = eixo(0.5)
	for i = 0, 3 do
		o:De("Metal"):Toro({ a0 + vec(0.34 + i * 0.13, -0.05 - i * 0.18, 0), X, Y, Z }, 0.1, 0.03, 10, 4, d, { Alto = 1 })
	end
	local q = Em(0.86, 3.25, 0)
	o:De("Foil"):Tubo({ por(q, 0, 0.62, 0), por(q, 0, -0.72, 0) }, 0.08, d, { Lados = 7 })
	o:De("Foil"):Toro(No(q, 0, 0.72, 0, 90, 0, 0), 0.12, 0.04, 12, 5, d)
	o:De("Wood"):Tubo({ por(q, -0.38, 0.4, 0), por(q, 0.38, 0.4, 0) }, 0.07, c, { Lados = 6, Fecha = true })
	o:De("Foil"):Tubo(Malha.Suave({ por(q, -0.62, -0.16, 0), por(q, -0.44, -0.6, 0), por(q, 0, -0.78, 0), por(q, 0.44, -0.6, 0), por(q, 0.62, -0.16, 0) }, 4), 0.09, d, { Lados = 7 })
	for _, s in { -1, 1 } do
		o:De("Foil"):Cone(por(q, 0.62 * s, -0.2, 0), unit(vec(0.25 * s, 1, 0)), 0.18, 0.32, d, tom(d, 0.3), 5)
	end
	guias(o, d, 0.34, 0.6, 0.86)
end

T.vara_glacial = function(o)
	local c, h, d = o:Cor(1, "#466EAA"), o:Cor(2, "#AAE8FF"), o:Cor(3, "#FFFFFF")
	local R = o.R
	cabo(o, c, h, cor("#5CD6FF"))
	for i = 1, o:N(34, 14) do -- gola de pelo
		local a = i * 2.4
		local dd = vec(sin(a), 0, cos(a))
		o:De("Fabric"):Lasca(vec(0, 1.02 + (i % 3) * 0.08, 0) + dd * 0.24, unit(dd + Y * (0.2 + R() * 0.7)), unit(Y - dd * 0.4), 0.42, 0.16, 0.06, -0.14, tom(d, -0.1), d, true)
	end
	haste(o, "Ice", 0.26, 0.09, function(t, a)
		return if (floor(a * 6) + floor(t * 9)) % 3 == 0 then d else mistura(h, cor("#6FC4F5"), 0.4 * abs(sin(t * 12)))
	end, { Lados = 6 })
	for i, g in { { 0.14, 1, 1.3 }, { 0.12, -1, 1.1 }, { 0.17, 0, 1 }, { 0.36, 1, 0.9 }, { 0.48, -1, 0.8 }, { 0.62, 1, 0.62 }, { 0.76, -1, 0.5 } } do
		local p = eixo(g[1])
		for k = 0, o:N(2, 1) do
			local dd = unit(vec(g[2] * 0.62 + (R() - 0.5) * 0.3, 1 - k * 0.24, (if g[2] == 0 then 0.8 else 0) + (R() - 0.5) * 0.8))
			o:De("Glass0.15"):Cristal(p + dd * 0.06, dd, 0.19 * g[3] ^ 0.6 * (1 - k * 0.2), g[3] * (1 - k * 0.26), if (i + k) % 2 == 0 then h else cor("#7FD4FF"), 6, R)
		end
	end
	molinete(o, cor("#8FE3FF"), d, c, 1.3, { Mat = "Ice", Cabo = "Glass0", Botao = cor("#5CD6FF") })
	-- floco na ponta
	local q = Em(0, 8.75, -0.42)
	for i = 0, 5 do
		local e = No(q, 0, 0, 0, 0, 0, i * 60)
		o:De("Neon"):Caixa(No(e, 0, 0.5, 0), 0.1, 0.96, 0.1, cor("#C9F4FF"), 0.02)
		for _, y in { 0.46, 0.72 } do
			for _, s in { -1, 1 } do
				o:De("Neon"):Caixa(No(No(e, 0, y, 0, 0, 0, 48 * s), 0, 0.15, 0), 0.07, 0.34 - (y - 0.46) * 0.4, 0.08, d, 0.015)
			end
		end
		o:De("Glass0"):Cristal(por(e, 0, 0.94, 0), e[3], 0.09, 0.28, h, 6)
	end
	o:De("Glass0"):Recorte(q, Malha.Poligono(6, 0.24), 0.2, cor("#5CD6FF"), { Chanfro = 0.05 })
	for i = 0, 6 do -- pingentes no molinete
		o:De("Glass0.15"):Cone(vec(-0.36 + i * 0.12, 0.05, -0.9 + 0.06 * sin(i * 3)), -Y, 0.05, 0.2 + 0.2 * abs(sin(i * 2)), h, d, 5)
	end
end

T.vara_magma = function(o)
	local c, h, d = o:Cor(1, "#2C2022"), o:Cor(2, "#FF681E"), o:Cor(3, "#FFD646")
	local R = o.R
	cabo(o, c, cor("#5A3A40"), h, { Mat = "Basalt", Metal = "Basalt", Pomo = "Neon" })
	haste(o, "Neon", 0.24, 0.09, function(t)
		return if sin(t * 30) > 0 then h else d
	end)
	-- placas de rocha em volta, com a lava nas frestas
	local filas, lados = o:N(15, 9), 5
	for j = 0, filas - 1 do
		local t0, t1 = j / filas, (j + 0.93) / filas
		local r0, r1 = 0.36 - 0.2 * t0, 0.36 - 0.2 * t1
		local q0, q1 = anel(t0), anel(t1)
		for i = 0, lados - 1 do
			local a0 = (i + 0.5 * (j % 2)) / lados * 2 * pi
			local a1 = a0 + 2 * pi / lados
			local k = 0.94 + R() * 0.16
			local function P(q, r, a)
				return por(q, sin(a) * r * k, 0, cos(a) * r * k)
			end
			o:De("Basalt"):Ladrilho(P(q0, r0, a0), P(q0, r0, a1), P(q1, r1, a1), P(q1, r1, a0), 0.05, 0.1, varia(cor(if (i + j) % 2 == 0 then "#4A3238" else "#35242A"), R(), R(), 0.12))
		end
	end
	for i, g in { { 0.16, 1, 0.8 }, { 0.3, -1, 0.8 }, { 0.46, 1, 0.62 }, { 0.62, -1, 0.5 } } do -- chifres em brasa
		local p = eixo(g[1])
		o:De("Basalt"):Tubo(Malha.Suave({ p, p + vec(g[2] * 0.55, 0.12, 0) * g[3] / 0.7, p + vec(g[2] * 0.8, 0.7, 0) * g[3] / 0.7 }, 4), function(t)
			return 0.17 * g[3] * (1 - 0.7 * t)
		end, function(t)
			return if t > 0.72 then h else cor("#4A3238")
		end, { Lados = 6, Bico = 0.3 })
		o:De("Neon"):Cone(p + vec(g[2] * 0.78, 0.66, 0) * g[3] / 0.7, unit(vec(g[2] * 0.1, 1, 0)), 0.07, 0.24, h, d, 5)
		if i == 1 then
			o:De("Neon"):Cristal(vec(0, 1.5, 0.3), unit(vec(0, 0.6, 0.8)), 0.12, 0.5, d, 5)
		end
	end
	molinete(o, cor("#5A3A40"), h, d, 1.35, { Mat = "Basalt", Cabo = "Neon", Botao = d })
	for i = 1, o:N(9, 6) do -- fogo na ponta
		local a = i * 2.4
		local r = if i == 1 then 0 else 0.15
		o:De("Neon"):Cone(vec(sin(a) * r, 8.45, -0.42 + cos(a) * r), unit(vec(sin(a) * 0.2, 1, cos(a) * 0.2)), if i == 1 then 0.24 else 0.13, if i == 1 then 1.5 else 0.7 + R() * 0.4, if i % 2 == 0 then h else cor("#FF9A2E"), d, 6, vec(R() - 0.5, 0, R() - 0.5) * 0.4)
	end
	o:De("Basalt"):Torno(Em(0, 8.3, -0.4), { { 0.1, 0 }, { 0.32, 0.14 }, { 0.38, 0.3 }, { 0.26, 0.28 } }, 7, cor("#4A3238"))
end

T.vara_abissal = function(o)
	local c, h, d = o:Cor(1, "#120E22"), o:Cor(2, "#462C96"), o:Cor(3, "#50FFE6")
	cabo(o, tom(c, 0.1), h, d, { Metal = "Metal", Pomo = "Neon" })
	haste(o, "Leather", 0.27, 0.09, function(t, a)
		return if (floor(t * 16) + floor(a * 5)) % 4 == 0 then tom(h, 0.22) else tom(h, -0.1 - 0.2 * t)
	end, { Torto = 0.05, Onda = 0.06 })
	-- dois tentáculos com ventosas
	for k = 0, 1 do
		local fase = k * pi
		local n = o:N(44, 22)
		local pts = {}
		for i = 0, n do
			local t = i / n
			local a = t * 2 * pi * 3 + fase
			pts[i + 1] = por(anel(0.02 + t * 0.62), sin(a) * (0.36 - 0.18 * t), 0, cos(a) * (0.36 - 0.18 * t))
		end
		o:De("Leather"):Tubo(pts, function(t)
			return 0.12 - 0.085 * t
		end, function(t, a)
			return if a > 0.4 and a < 0.6 then tom(h, 0.4) else tom(cor("#6A3FC0"), -0.1 * t)
		end, { Lados = o:N(8, 5), Bico = 0.1 })
		for i = 3, n - 4, o:N(2, 3) do
			local t = i / n
			local a = t * 2 * pi * 3 + fase
			local q = anel(0.02 + t * 0.62)
			local fora = q[2] * sin(a) + q[4] * cos(a)
			o:De("Neon"):Torno(Malha.Apoiar(pts[i + 1] + fora * (0.11 - 0.08 * t), fora), { { 0.055 - 0.03 * t, 0 }, { 0.05 - 0.03 * t, 0.025 }, { 0, 0.01 } }, 6, d)
		end
	end
	-- cabeça de peixe-diabo abraçando o molinete
	molinete(o, tom(h, 0.2), d, tom(c, 0.2), 1, { Botao = d })
	local q = Em(0, 0.68, -0.86)
	o:De("Leather"):Bola(No(q, 0, 0.12, -0.05), 0.62, 0.52, 0.62, function(x, y, z)
		return tom(h, 0.12 * y + 0.06 * sin(x * 9) * sin(z * 8))
	end, { U = o:N(22, 12), V = o:N(14, 8), De = -10, Ate = 90 })
	o:De("Leather"):Bola(No(q, 0, -0.1, -0.1, 14, 0, 0), 0.6, 0.4, 0.66, function(_, y)
		return tom(h, -0.16 + 0.1 * y)
	end, { U = o:N(22, 12), V = o:N(10, 6), De = -90, Ate = -6 })
	for i = 0, o:N(12, 7) do -- dentes
		local a = (i / o:N(12, 7) - 0.5) * 2.5
		o:De("SmoothPlastic"):Cone(por(q, sin(a) * 0.54, 0.02, -0.05 - cos(a) * 0.58), -Y, 0.05, 0.2 + 0.08 * (i % 2), cor("#F4F0DC"), cor(BRANCO), 5)
		o:De("SmoothPlastic"):Cone(por(q, sin(a + 0.1) * 0.52, -0.16, -0.12 - cos(a + 0.1) * 0.6), Y, 0.05, 0.22 + 0.1 * ((i + 1) % 2), cor("#F4F0DC"), cor(BRANCO), 5)
	end
	for _, s in { -1, 1 } do
		o:De("Neon"):Bola(No(q, 0.34 * s, 0.42, -0.36), 0.15, 0.15, 0.12, d, { U = 10, V = 7 })
		o:De("SmoothPlastic"):Bola(No(q, 0.36 * s, 0.43, -0.45), 0.06, 0.09, 0.05, cor("#0B0816"), { U = 7, V = 5 })
		o:De("Leather"):Recorte(No(q, 0.58 * s, 0, 0.1, 0, if s > 0 then -30 else 210, 0), { { 0, -0.2 }, { 0.42, -0.34 }, { 0.6, -0.06 }, { 0.5, 0.14 }, { 0.56, 0.34 }, { 0, 0.2 } }, 0.07, tom(h, 0.24), { Chanfro = 0.02 })
	end
	-- olhos que nascem na haste
	for i, t in { 0.3, 0.46, 0.62, 0.76 } do
		local e = anel(t)
		local s = if i % 2 == 0 then -1 else 1
		local r = 0.24 - i * 0.026
		local p = No(e, 0.16 * s, 0, -0.1, 0, if s > 0 then 60 else -60, 0)
		o:De("Leather"):Bola(p, r * 1.16, r * 1.1, r, tom(h, 0.1), { U = 12, V = 8 })
		o:De("SmoothPlastic"):Bola(No(p, 0, 0, -r * 0.3), r * 0.95, r * 0.9, r * 0.9, cor("#F6FFFC"), { U = 12, V = 8 })
		o:De("Neon"):Bola(No(p, 0, 0, -r * 0.86), r * 0.5, r * 0.55, r * 0.38, if i % 2 == 0 then cor("#FF5CA8") else d, { U = 10, V = 6 })
		o:De("SmoothPlastic"):Bola(No(p, 0, 0, -r * 1.14), r * 0.16, r * 0.44, r * 0.16, cor("#0B0816"), { U = 7, V = 6 })
	end
	-- isca luminosa
	o:De("Leather"):Tubo(Malha.Suave({ eixo(0.8), vec(0.7, 8.1, -0.4), vec(1.25, 8, -0.4), vec(1.25, 7.3, -0.4) }, 5), function(t)
		return 0.09 - 0.04 * t
	end, h, { Lados = 6 })
	o:De("Neon"):Bola(Em(1.25, 7, -0.4), 0.3, 0.36, 0.3, d, { U = o:N(16, 9), V = o:N(11, 7) })
	for i = 0, 4 do
		local a = i / 5 * 2 * pi
		o:De("Leather"):Lasca(vec(1.25, 7.36, -0.4), unit(vec(sin(a), -0.7, cos(a))), unit(vec(sin(a), 0.7, cos(a))), 0.42, 0.24, 0.06, -0.1, h, tom(h, 0.4))
	end
end

T.vara_tridente = function(o)
	local c, h, d = o:Cor(1, "#1E7878"), o:Cor(2, "#FFD25A"), o:Cor(3, "#5AFFD2")
	cabo(o, c, h, d)
	haste(o, "Foil", 0.26, 0.16, function(t, a)
		return tom(h, if floor(a * 8) % 2 == 0 then 0.1 else -0.08)
	end, { Ate = 0.82, Lados = 8 })
	for k = 0, 1 do -- filigrana em espiral
		espiral(o, "Glass0", 0.06, 0.74, function(t)
			return 0.28 - 0.08 * t
		end, 0.04, 5, if k == 0 then d else c, nil, k * pi)
	end
	for _, t in { 0.28, 0.54, 0.78 } do
		o:De("Foil"):Torno(anel(t), { { 0.22, -0.16 }, { 0.36, -0.08 }, { 0.3, 0 }, { 0.36, 0.08 }, { 0.2, 0.16 } }, o:N(14, 8), tom(h, 0.14))
		for i = 0, 3 do
			local q = No(anel(t), 0, 0, 0, 0, i * 90, 0)
			o:De("Glass0"):Cristal(por(q, 0, 0, 0.28), q[4], 0.09, 0.14, d, 6)
		end
	end
	o:Tridente(anel(0.8), 0.5, h, d)
	molinete(o, h, d, c, 1.35, { Mat = "Foil", Cabo = "Glass0", Botao = d })
	-- asas de Hermes em penas
	for _, s in { -1, 1 } do
		for i = 0, o:N(8, 5) do
			local g = math.rad(-8 + i * 13)
			local dd = unit(vec(s * cos(g), sin(g) + 0.18, 0.28))
			o:De("SmoothPlastic"):Pena(vec(s * 0.24, 1.25 + i * 0.05, 0.08), dd, unit(vec(-s * sin(g) * 0.2, 0, 1)), 1.35 - i * 0.09, 0.32, 0.12, cor("#EFFFFB"), cor(BRANCO), o:N(6, 4), tom(d, 0.2))
		end
	end
	espiral(o, "Foil", 0.0, 0.05, 0.34, 0.05, 3, h)
end

T.vara_estelar = function(o)
	local c, h, d = o:Cor(1, "#261456"), o:Cor(2, "#BE6EFF"), o:Cor(3, "#FFF0A0")
	cabo(o, c, d, h, { Pomo = "Neon" })
	-- trança de três fitas de luz
	for k = 0, 2 do
		espiral(o, "Neon", 0.02, 0.97, function(t)
			return 0.2 - 0.13 * t
		end, 0.085, 4, ({ h, cor("#6A8CFF"), cor("#FF7AD8") })[k + 1], nil, k / 3 * 2 * pi)
	end
	haste(o, "Glass0", 0.16, 0.06, c)
	for i = 0, 3 do
		local q = anel(0.2 + i * 0.2)
		o:De("Foil"):Torno(q, { { 0.2 - i * 0.02, -0.1 }, { 0.34 - i * 0.04, 0 }, { 0.2 - i * 0.02, 0.1 } }, o:N(12, 7), d)
	end
	molinete(o, tom(c, 0.2), h, d, 1.3, { Mat = "Foil", Cabo = "Neon", Botao = d })
	o:De("Neon"):Toro(Em(0.42, 0.62, -0.78, 0, 0, 90), 0.56, 0.035, o:N(26, 14), 4, h)
	estrela(o, "Neon", Em(0, 1.65, 0.34, 0, 0, 0), 0.6, 0.22, d)
	-- órbitas com planetinhas
	for i, g in { { 0.42, 1.05, 22 }, { 0.62, 0.85, -30 }, { 0.8, 0.6, 14 } } do
		local q = No(anel(g[1]), 0, 0, 0, g[3], 0, g[3])
		o:De("Neon"):Toro(q, g[2], 0.025, o:N(36, 18), 4, if i % 2 == 0 then d else cor("#8FF0FF"))
		o:Usar("planeta", No(q, g[2] * 0.8, 0, g[2] * 0.6), 0.42 - i * 0.06, { V = i % 3 + 1, Q = 1, C = ({ { "#FF8A4C", "#FFE27A" }, { "#5C9BFF", "#A8F0FF" }, { "#7DFF9A", "#FFFFFF" } })[i] })
	end
	-- grande estrela na ponta e poeira
	estrela(o, "Neon", Em(0, 8.95, -0.42), 0.82, 0.3, d)
	estrela(o, "Neon", Em(0, 8.95, -0.42, 0, 90, 0), 0.6, 0.2, cor(BRANCO))
	for i = 1, o:N(22, 9) do
		local t = i / 22
		local a = i * 2.4
		local q = anel(0.15 + 0.8 * t)
		o:De("Neon"):Pedra(No(q, sin(a) * (0.55 + 0.2 * sin(i)), 0, cos(a) * (0.55 + 0.2 * sin(i))), 0.035 + 0.03 * (i % 3), 0.05, 0.04, if i % 2 == 0 then d else cor("#FFC8F4"), 0.2, o.R)
	end
end

T.vara_criador = function(o)
	local c, h, d = o:Cor(1, "#FFFFFF"), o:Cor(2, "#FFECAA"), o:Cor(3, "#FF78DC")
	local ouro = cor("#FFC93A")
	cabo(o, c, ouro, d)
	haste(o, "Marble", 0.27, 0.11, function(t, a)
		return tom(c, -0.04 - 0.05 * sin(a * 2 * pi * 3 + t * 9))
	end)
	for k = 0, 1 do -- ramos de ouro cruzados
		espiral(o, "Foil", 0.04, 0.92, function(t)
			return 0.3 - 0.16 * t
		end, 0.04, if k == 0 then 5 else -5, ouro, nil, k * pi)
	end
	for i = 1, o:N(20, 9) do -- folhinhas de louro
		local t = 0.08 + i / 20 * 0.8
		local a = i * 2.4
		local q = anel(t)
		local dd = q[2] * sin(a) + q[4] * cos(a)
		o:De("Foil"):Escama(q[1] + dd * (0.28 - 0.16 * t), unit(q[3] + dd * 0.8), dd, 0.34, 0.15, 0.05, ouro, tom(ouro, 0.35), true)
	end
	guias(o, ouro, 0.42, 0.66, 0.86)
	molinete(o, ouro, c, d, 1.4, { Mat = "Foil", Cabo = "Glass0", Botao = d })
	-- asas grandes, três camadas de penas
	for _, s in { -1, 1 } do
		for camada = 0, 2 do
			local n = o:N(9, 6) - camada
			for i = 0, n do
				local g = math.rad(-22 + i / n * 108)
				local comp = ({ 2.3, 1.55, 0.95 })[camada + 1] * (1 - 0.32 * abs(i / n - 0.45))
				local dd = unit(vec(s * cos(g), sin(g), 0.16))
				o:De("SmoothPlastic"):Pena(vec(s * 0.22, 1.5 + i * 0.05, 0.14 - camada * 0.07), dd, vec(0, 0, -1), comp, 0.42 - camada * 0.06, 0.16, cor(if camada == 1 then "#FFE3F6" else "#FFFFFF"), cor(BRANCO), o:N(6, 4), if camada == 0 then tom(d, 0.45) else tom(ouro, 0.45))
			end
		end
	end
	o:De("Glass0"):Cristal(vec(0, 1.7, 0.2), unit(vec(0, 0.02, 1)), 0.34, 0.34, d, 8)
	-- auréola com raios e coração de cristal
	local q = Em(0, 9.45, -0.42, 12, 0, 0)
	o:De("Neon"):Toro(q, 0.78, 0.07, o:N(36, 18), 6, cor("#FFE98A"))
	for i = 0, 11 do
		local e = No(q, 0, 0, 0, 0, i * 30, 0)
		o:De("Foil"):Cone(por(e, 0, 0, 0.84), e[4], 0.07, if i % 2 == 0 then 0.4 else 0.24, ouro, tom(ouro, 0.4), 4)
	end
	o:De("Glass0"):Cristal(vec(0, 8.78, -0.42), Y, 0.3, 0.52, d, 8)
	o:De("Glass0"):Cristal(vec(0, 8.78, -0.42), -Y, 0.3, 0.3, d, 8)
	o:De("Foil"):Torno(Em(0, 8.6, -0.42), { { 0.12, -0.2 }, { 0.36, 0.02 }, { 0.3, 0.1 }, { 0.34, 0.22 }, { 0.3, 0.2 } }, o:N(14, 8), ouro)
end

return T
