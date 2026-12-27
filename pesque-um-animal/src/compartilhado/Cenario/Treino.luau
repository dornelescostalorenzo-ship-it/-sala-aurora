--!native
--!nonstrict
--[[
	Locais de treino em malha: treino1 a treino10 são os enfeites em volta do tapete e carga1 a carga10 o que se levanta.
	Centro do tapete na origem, chão em y = 0, -Z aponta para o letreiro e +Z para a avenida.
	Nas cargas a origem fica nas mãos de quem levanta.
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
local OURO, ACO, FERRO = "#FFC93A", "#C9D3E2", "#3B4152"

-- FERRAMENTAS -------------------------------------------------------------------------------------------------------------
-- pontos de uma volta em torno de um eixo
local function volta(c, eixo, r, n, ate)
	local q = Malha.Apoiar(c, eixo)
	local pts = {}
	for i = 0, n do
		local a = i / n * 2 * pi * (ate or 1)
		pts[i + 1] = por(q, sin(a) * r, 0, cos(a) * r)
	end
	return pts
end
-- tora com casca e os dois cortes à vista
local function tora(o, a, b, r, c)
	local d = b - a
	o:Tronco("Wood", { a, a + d * 0.25, a + d * 0.5, a + d * 0.75, b }, function(t)
		return r * (1 + 0.04 * sin(t * 11))
	end, cor(c), { Fundo = true, Lados = o:N(18, 10), Funda = 0.06, Torce = 0.25, Miolo = cor("#F2C98E") })
	local u = unit(d)
	for i = 1, o:N(4, 1) do -- nós da madeira
		local ang = o.R() * 6
		local l = unit(cross(u, Y + X * 0.01)) * cos(ang) + Y * sin(ang)
		o:De("Wood"):Torno(Malha.Apoiar(a + d * (0.15 + o.R() * 0.7) + l * (r * 0.95), l), { { r * 0.24, 0 }, { r * 0.2, r * 0.1 }, { r * 0.08, r * 0.12 }, { 0, r * 0.04 } }, 7, function(t)
			return if t > 0.6 then cor("#C99258") else tom(cor(c), -0.12)
		end)
	end
end
-- cabo comprido de madeira torneada
local function cabo(o, a, b, r, c)
	local d = b - a
	o:De("Wood"):Tubo({ a, a + d * 0.3, a + d * 0.7, b }, function(t)
		return r * (1 + 0.1 * sin(t * 7 + 1))
	end, function(_, x)
		return tom(cor(c), if floor(x * 8) % 2 == 0 then 0.08 else -0.1)
	end, { Lados = 8, Fecha = true })
end
local function palha(o, q, sx, sz, n, c)
	local m, R = o:De("Fabric"), o.R
	for _ = 1, n do
		local a = R() * 6.28
		m:Lasca(por(q, (R() - 0.5) * sx, R() * 0.3, (R() - 0.5) * sz), unit(vec(sin(a), 0.1 + R() * 0.7, cos(a))), Y, 0.9 + R() * 0.9, 0.14, 0.08, 0.16, varia(cor(c), R(), R(), 0.14), tom(cor(c), 0.35), true)
	end
end
-- chama de várias línguas
local function chama(o, p, k, c0, c1)
	local m, R = o:De("Neon"), o.R
	for i = 1, o:N(8, 5) do
		local a = i * 2.4
		local r = (if i == 1 then 0 else 0.32) * k
		local h = k * (if i == 1 then 1.9 else 0.9 + R() * 0.6)
		m:Cone(p + vec(sin(a) * r, 0, cos(a) * r), Y, k * (if i == 1 then 0.42 else 0.26), h, if i % 2 == 0 then cor(c0) else cor(c1), cor(c1), 6, vec(R() - 0.5, 0, R() - 0.5) * k * 0.5)
	end
end

----------------------------------------------------------------------------------------------------------- 1. fardo de feno
T.treino1 = function(o)
	local R = o.R
	for i, f in { { -6.1, 0, -7.6, 8 }, { -6, 0, -3.9, -6 }, { -6, 2.7, -5.8, 4 }, { 6, 0, -8, 82 } } do
		o:Usar("feno", Em(f[1], f[2], f[3], 0, f[4], 0), 1, { V = i })
	end
	-- forcado espetado
	local q = Em(6, 2.2, -7.8, -10, 20, 10)
	cabo(o, por(q, 0, 0, 0), por(q, 0, 5.4, 0), 0.2, "#B5753F")
	local aco = cor(ACO)
	o:De("Metal"):Torno(No(q, 0, 5.1, 0), { { 0.26, 0 }, { 0.3, 0.1 }, { 0.22, 0.8 }, { 0, 0.86 } }, 8, aco)
	for i = -1, 1 do
		o:De("Metal"):Tubo(Malha.Suave({ por(q, 0, 5.8, 0), por(q, i * 0.7, 6, 0), por(q, i * 0.95, 6.8, 0.1), por(q, i * 0.95, 8, 0.28) }, 4), function(t)
			return 0.12 - 0.09 * t
		end, aco, { Lados = 6, Bico = 0.2 })
	end
	-- latão de leite com tampa e alças
	local l = Em(6.7, 0, -3.2)
	o:De("Metal"):Torno(l, { { 0, 0 }, { 1, 0 }, { 1.08, 0.14 }, { 1.08, 0.3 }, { 1.02, 0.36 }, { 1.02, 1.95 }, { 1.08, 2 }, { 1.08, 2.14 }, { 0.98, 2.24 }, { 0.62, 2.8 }, { 0.6, 3.1 }, { 0.78, 3.18 }, { 0.78, 3.4 }, { 0.6, 3.52 }, { 0.2, 3.6 }, { 0.2, 3.78 }, { 0, 3.82 } }, o:N(22, 12), function(t, a)
		return tom(aco, 0.12 * sin(a * 2 * pi * 2) - 0.05 + (if t > 0.72 then 0.1 else 0))
	end)
	for _, s in { -1, 1 } do
		o:De("Metal"):Tubo(Malha.Suave({ por(l, s * 0.62, 2.95, 0), por(l, s * 1.25, 2.9, 0), por(l, s * 1.3, 2.3, 0), por(l, s * 1, 2.05, 0) }, 3), 0.09, tom(aco, -0.1), { Lados = 6 })
	end
	o:De("Fabric"):Torno(No(l, 0, 1, 0), { { 1.04, 0 }, { 1.06, 0.05 }, { 1.06, 0.55 }, { 1.04, 0.6 } }, o:N(22, 12), cor("#4C8DFF"))
	-- feixe de trigo
	local p = vec(6.4, 0, 0.6)
	for i = 1, o:N(26, 12) do
		local a = i * 2.4
		local r = 0.12 + 0.42 * math.sqrt(i / 26)
		local d = vec(sin(a), 0, cos(a))
		local topo = p + d * (r * 2.1) + Y * (3 + R() * 0.5)
		o:De("Fabric"):Tubo({ p + d * r * 1.3, p + d * (r * 0.8) + Y * 1.4, topo }, 0.05, cor("#D9A63A"), { Lados = 3, Liso = false })
		for k = 0, o:N(7, 3) do
			local b = k * 2.1 + i
			local f = unit(d * 0.35 + Y + vec(sin(b), 0, cos(b)) * 0.55)
			o:De("Fabric"):Escama(topo + Y * (k * 0.12), f, unit(cross(cross(f, Y), f) + vec(sin(b), 0.01, cos(b))), 0.34, 0.16, 0.07, cor("#E8B53C"), cor("#FFE58A"), true)
		end
	end
	o:Corda("Fabric", volta(p + Y * 1.4, Y, 0.55, 14), 0.12, cor("#C8503F"), cor("#8E2F26"), 5)
	-- carrinho de mão cheio de palha
	local c = Em(-6.4, 0, 0.8, 0, 24, 0)
	local verde = cor("#3FA85A")
	local function canto(x, y, z)
		return por(c, x, y, z)
	end
	local fundo, boca = 1.1, 2.5
	local A = { canto(-0.7, fundo, -1), canto(0.7, fundo, -1), canto(0.7, fundo, 0.9), canto(-0.7, fundo, 0.9) }
	local B = { canto(-1.15, boca, -1.9), canto(1.15, boca, -1.9), canto(1.15, boca, 1.2), canto(-1.15, boca, 1.2) }
	local chapa = o:De("Metal")
	for i = 1, 4 do
		local j = i % 4 + 1
		chapa:Quad(A[j], A[i], B[i], B[j], verde, tom(verde, 0.12))
		chapa:Quad(A[i], A[j], B[j], B[i], tom(verde, -0.3))
	end
	chapa:Quad(A[1], A[2], A[3], A[4], tom(verde, -0.25))
	chapa:Tubo({ B[1], B[2], B[3], B[4], B[1] }, 0.09, tom(verde, 0.2), { Lados = 6 })
	palha(o, No(c, 0, 2.2, -0.3), 1.9, 2.4, o:N(60, 22), "#EDBE45")
	for _, s in { -1, 1 } do
		cabo(o, canto(s * 0.42, 0.75, -2.1), canto(s * 0.85, 1.6, 3.6), 0.12, "#B5753F")
		o:De("Metal"):Tubo({ canto(s * 0.7, 1.2, 1), canto(s * 0.85, 0, 1.5) }, 0.09, cor(FERRO), { Lados = 5 })
		o:De("Rubber"):Tubo({ canto(s * 0.83, 1.55, 3.1), canto(s * 0.86, 1.62, 3.75) }, 0.17, cor("#E8433A"), { Lados = 8, Fecha = true })
	end
	local w = No(c, 0, 0.8, -2.2, 0, 0, 90)
	o:De("Rubber"):Toro(w, 0.62, 0.2, o:N(20, 12), 7, cor("#2E323E"))
	o:De("Metal"):Torno(No(w, 0, -0.14, 0), { { 0.5, 0 }, { 0.5, 0.28 }, { 0.16, 0.36 }, { 0, 0.36 } }, 10, cor("#FFD34D"))
	palha(o, Em(3.4, 0, -8.6), 6, 1.6, o:N(26, 8), "#EDBE45")
end
T.carga1 = function(o)
	o:Usar("feno", Em(0, 0, 0), 1.24, { V = 3 })
end

----------------------------------------------------------------------------------------------------------- 2. abóboras
local function abobora(o, q, k, rosto)
	local n, gomos = o:N(40, 24), if o.Q >= 2 then 10 else 8
	local perfil = {}
	local V = o:N(13, 8)
	for i = 0, V do
		local a = (i / V - 0.5) * pi
		local r = cos(a) * 1.6
		perfil[i + 1] = { r * k, (sin(a) * 1.24 - 0.42 * math.exp(-(r / 0.62) ^ 2) * (if a > 0 then 1 else -0.6)) * k }
	end
	local c = cor("#FF8B1E")
	o:De("SmoothPlastic"):Torno(q, perfil, n, function(t, a)
		local g = abs(cos(a * gomos * pi))
		return tom(c, (g - 0.62) * 0.42 + (t - 0.5) * 0.12)
	end, { Treme = function(_, j)
		return 0.9 + 0.13 * abs(cos(j / n * gomos * pi)) ^ 0.7
	end })
	-- cabinho torto, folha e gavinha
	o:De("Wood"):Tubo(Malha.Suave({ por(q, 0, 0.8 * k, 0), por(q, 0.05 * k, 1.35 * k, 0), por(q, 0.36 * k, 1.75 * k, 0.1 * k) }, 3), function(t)
		return (0.3 - 0.13 * t) * k
	end, function(_, a)
		return tom(cor("#5E9A34"), if floor(a * 8) % 2 == 0 then 0.12 else -0.14)
	end, { Lados = 8, Fecha = true })
	o:De("Fabric"):Lasca(por(q, 0.2 * k, 1.16 * k, 0.1 * k), unit(q[2] + q[4] * 0.5), q[3], 1.5 * k, 0.95 * k, 0.12 * k, -0.2 * k, cor("#4DAE34"), cor("#8BDD4F"))
	local gav = {}
	for i = 0, o:N(16, 8) do
		local t = i / o:N(16, 8)
		gav[i + 1] = por(q, (-0.2 - t * 1) * k, (1.2 - t * 0.3 + 0.16 * sin(t * 15)) * k, (0.3 + 0.18 * cos(t * 15)) * k)
	end
	o:De("Fabric"):Tubo(gav, 0.04 * k, cor("#7ACB46"), { Lados = 4 })
	if rosto then
		-- carinha recortada: aro escuro e luz de vela dentro, acompanhando a curva da casca
		local function P(x, y, f)
			local z = math.sqrt(max(0.02, 1 - (x / 1.6) ^ 2 - (y / 1.3) ^ 2)) * 1.6
			return por(q, x * k * f, y * k * f, z * k * f)
		end
		for _, e in { { "SmoothPlastic", cor("#8A3B0A"), 1.012, 0.09 }, { "Neon", cor("#FFD94A"), 1.03, 0 } } do
			local m, tinta, f, mais = o:De(e[1]), e[2], e[3], e[4]
			for _, s in { -1, 1 } do
				local a, b, c1 = { (0.24 - mais) * s, 0.14 - mais }, { (0.88 + mais) * s, 0.2 - mais }, { (0.62 + mais * 0.4) * s, 0.7 + mais * 1.4 }
				local g = { (a[1] + b[1] + c1[1]) / 3, (a[2] + b[2] + c1[2]) / 3 }
				for _, l in { { a, b }, { b, c1 }, { c1, a } } do
					local p, r = l[1], l[2]
					if s < 0 then
						p, r = r, p
					end
					m:Tri(P(g[1], g[2], f), P(p[1], p[2], f), P(r[1], r[2], f), tinta)
				end
			end
			local nb = o:N(16, 8)
			for i = 0, nb - 1 do
				local function borda(u)
					local x = u * (1.02 + mais)
					local meio = -0.42 + 0.3 * u * u
					local dente = if floor((u + 1) * 4) % 2 == 0 then 0.17 else 0
					return x, meio + 0.13 + mais * 0.7 - (if floor((u + 1) * 4) % 4 == 1 then 0.13 else 0) * (if mais > 0 then 0 else 1), meio - 0.3 * (1 - u * u) - mais * 0.7 + dente * (if mais > 0 then 0 else 1)
				end
				local u0, u1 = i / nb * 2 - 1, (i + 1) / nb * 2 - 1
				local x0, a0, b0 = borda(u0 + 0.001)
				local x1, a1, b1 = borda(u1 - 0.001)
				m:Quad(P(x0, b0, f), P(x1, b1, f), P(x1, a1, f), P(x0, a0, f), tinta)
			end
		end
	end
end
T.treino2 = function(o)
	local R = o.R
	abobora(o, Em(-6.2, 1.5, -4.2, 0, 14, 0), 1.3, true)
	abobora(o, Em(-6.8, 1, -0.6, 0, 40, 6), 0.84)
	abobora(o, Em(6.5, 1.15, -3, 0, -24, 0), 0.96, true)
	abobora(o, Em(7.2, 0.7, -0.6, 0, 60, -8), 0.6)
	-- mesa de tábuas com toalha
	for i = 0, 3 do
		o:Tabua("WoodPlanks", Em(5.6, 2.52, -9.3 + i * 0.74, -90, 90, 0), 0.7, 6.2, 0.26, cor("#B9743C"), { Pregos = 0.4, Veios = 2 })
	end
	for _, s in { -1, 1 } do
		o:Viga("Wood", vec(5.6 + 2.5 * s, 0, -9.2), vec(5.6 + 2.2 * s, 2.4, -7.6), 0.34, 0.34, cor("#8A5430"))
		o:Viga("Wood", vec(5.6 + 2.5 * s, 0, -7.2), vec(5.6 + 2.2 * s, 2.4, -8.8), 0.34, 0.34, cor("#8A5430"))
	end
	o:Viga("Wood", vec(3.3, 1.2, -8.2), vec(7.9, 1.2, -8.2), 0.26, 0.26, cor("#8A5430"))
	local pano = o:De("Fabric")
	local n = o:N(18, 9)
	for i = 0, n - 1 do -- caminho de mesa xadrez, com a barra ondulada
		for j = 0, 4 do
			local function P(a, b)
				local x = 4.2 + a / n * 2.8
				local z = -9.75 + b / 5 * 3.2
				local y = 2.68 - (if b == 0 or b == 5 then 0.7 + 0.12 * sin(a * 2.2) else 0)
				return vec(x, y, if b == 5 then -7 + 0.06 * sin(a * 2) else if b == 0 then -9.68 else z)
			end
			pano:Quad(P(i, j), P(i, j + 1), P(i + 1, j + 1), P(i + 1, j), if (floor(i / 2) + j) % 2 == 0 then cor("#E8433A") else cor("#FFF1E0"))
		end
	end
	abobora(o, Em(3.9, 3.35, -8.2, 0, 12, 0), 0.6, true)
	abobora(o, Em(7.4, 3.25, -8.4, 0, -20, 0), 0.5)
	-- velas
	for i, q in { { 5.3, -8 }, { 6, -8.5 } } do
		local h = 0.5 + i * 0.28
		o:De("SmoothPlastic"):Torno(Em(q[1], 2.7, q[2]), { { 0.2, 0 }, { 0.22, 0.08 }, { 0.17, 0.16 }, { 0.17, h }, { 0.08, h + 0.02 }, { 0, h - 0.02 } }, 9, cor("#FFF3D6"))
		o:De("Neon"):Cone(vec(q[1], 2.72 + h, q[2]), Y, 0.09, 0.36, cor("#FFB02E"), cor("#FFF3A0"), 6)
	end
	o:Usar("espantalho", Em(-6, 0, -8.6, 0, 160, 0), 0.7)
	o:Usar("caixote", Em(6.9, 0, 2.2, 0, 20, 0), 0.5)
	abobora(o, Em(6.9, 2.3, 2.2, 0, 90, 0), 0.42)
	palha(o, Em(-5.6, 0, -6.6), 4, 5, o:N(24, 8), "#EDBE45")
	for i = 1, o:N(12, 5) do -- folhas secas
		local a = R() * 6.28
		o:De("Fabric"):Lasca(vec(-5 + R() * 11, 0.06, -9.6 + R() * 3), vec(sin(a), 0.1, cos(a)), Y, 0.55, 0.4, 0.06, 0.1, cor(if i % 2 == 0 then "#E8672A" else "#D8A02E"), cor("#FFC24A"))
	end
end
T.carga2 = function(o)
	cabo(o, vec(-5.4, 0, 0), vec(5.4, 0, 0), 0.3, "#D9A25C")
	for _, s in { -1, 1 } do
		o:Corda("Fabric", (function()
			local pts = {}
			for i = 0, 20 do
				local a = i / 20 * 2 * pi * 3
				pts[i + 1] = vec(s * (1.2 + i / 20 * 0.9), sin(a) * 0.38, cos(a) * 0.38)
			end
			return pts
		end)(), 0.12, cor("#E8433A"), cor("#B22C28"), 4)
		abobora(o, Em(4 * s, 0, 0, 0, 180, 0), 1.12, true)
	end
end

----------------------------------------------------------------------------------------------------------- 3. lenhador
local function machado(o, q, k)
	local a = Malha.Suave({ por(q, 0, 0, 0), por(q, 0.12 * k, 1.4 * k, 0), por(q, -0.04 * k, 3 * k, 0), por(q, 0.24 * k, 4.4 * k, 0) }, 4)
	o:De("Wood"):Tubo(a, function(t)
		return (0.2 + (if t > 0.92 then 0.06 else 0)) * k
	end, function(_, x)
		return tom(cor("#D9A25C"), if floor(x * 8) % 2 == 0 then 0.06 else -0.1)
	end, { Lados = 8, Achata = 0.7, Fecha = true })
	o:De("Metal"):Recorte(No(q, 0, 0.35 * k, 0), { { 0.36 * k, -0.42 * k }, { 0.5 * k, 0 }, { 0.36 * k, 0.42 * k }, { -0.34 * k, 0.36 * k }, { -1 * k, 0.72 * k }, { -1.34 * k, 0.84 * k }, { -1.46 * k, 0.3 * k }, { -1.46 * k, -0.4 * k }, { -1.3 * k, -0.94 * k }, { -0.94 * k, -0.72 * k }, { -0.34 * k, -0.36 * k } }, 0.44 * k, cor("#E8433A"), { Chanfro = 0.12 * k, Lado = cor("#EEF3FA"), Fundo = cor("#E8433A") })
end
T.treino3 = function(o)
	local R = o.R
	for i, q in { { -6.2, 1.25, -8.3 }, { -6.2, 1.25, -5.7 }, { -6.2, 3.4, -7 } } do
		tora(o, vec(q[1] - 2.6 - R() * 0.4, q[2], q[3]), vec(q[1] + 2.6 + R() * 0.3, q[2], q[3] + (R() - 0.5) * 0.4), 1.24, if i == 2 then "#8F5A32" else "#9A6236")
	end
	for _, x in { -7.6, -4.8 } do -- estacas que seguram a pilha
		o:Viga("Wood", vec(x, 0, -4.3), vec(x, 3.6, -4.3), 0.4, 0.4, cor("#B9743C"))
		o:Corda("Fabric", { vec(x, 2.9, -4.3), vec(x, 4.7, -6.2), vec(x, 4.75, -7.8), vec(x, 2.6, -9.6), vec(x, 0.1, -9.8) }, 0.1, cor("#E6CF9A"), cor("#B8965A"))
	end
	-- toco com raízes e o machado cravado
	local t = vec(6, 0, -6.6)
	o:Raizes("Wood", t, 1.7, 1.3, 7, cor("#8F5A32"))
	o:Tronco("Wood", { t - Y * 0.2, t + Y * 0.8, t + Y * 1.5, t + Y * 2.2 }, function(k)
		return 1.95 - 0.2 * k
	end, cor("#9A6236"), { Lados = o:N(20, 12), Raiz = 0.4, Miolo = cor("#F2C98E") })
	machado(o, Em(6.3, 2.35, -6.6, 0, 20, -32), 1.02)
	-- serrote encostado
	local dentes = { { 0, 0 } }
	for i = 0, 17 do
		table.insert(dentes, { 0.18 + i * 0.2, if i % 2 == 0 then -0.14 else 0.02 })
	end
	table.insert(dentes, { 3.8, 0 })
	table.insert(dentes, { 3.8, 0.42 })
	table.insert(dentes, { 0, 0.95 })
	local s = Em(4.4, 0.4, -4.4, 0, 30, 58)
	o:De("Metal"):Recorte(s, dentes, 0.07, cor("#DCE4EF"))
	o:De("Wood"):Recorte(No(s, -0.3, 0.44, 0), { { -0.75, -0.6 }, { 0.42, -0.55 }, { 0.42, 0.6 }, { -0.4, 0.75 }, { -0.8, 0.4 }, { -0.55, 0 } }, 0.3, cor("#C98A4C"), { Chanfro = 0.07 })
	o:Usar("pinheiro", Em(7.1, 0, -1.6), 0.28, { V = 2 })
	for i, q in { { -6.4, -2.4, 0.44 }, { -7.3, -1.2, 0.34 }, { -5.6, -1.4, 0.24 } } do
		o:Usar("cogumelo", Em(q[1], 0, q[2], 0, i * 80, 0), q[3], { V = i % 2 + 1 })
	end
	for i = 1, o:N(24, 9) do -- cavacos
		local a, d = R() * 6.28, 1.9 + R() * 1.6
		o:De("Wood"):Caixa(Em(6 + sin(a) * d, 0.14 + R() * 0.06, -6.6 + cos(a) * d, R() * 30, R() * 360, R() * 40), 0.5 + R() * 0.5, 0.12, 0.26, varia(cor("#FFD9A0"), R(), R(), 0.12), 0.02)
	end
	o:Usar("barril", Em(-7, 0, 1.2), 0.56)
	o:Capim("Grass", vec(4.4, 0, -7.8), 0.6, 1.1, 0.2, o:N(12, 5), cor("#3F9A2C"), cor("#9BEA55"))
end
T.carga3 = function(o)
	local R = o.R
	tora(o, vec(-5.6, 1.2, 0), vec(5.6, 1.2, 0), 1.42, "#9A6236")
	for _, g in { { 2.6, 0.5, -26 }, { -3.2, -0.4, 22 } } do -- galhos com folhas
		local p = vec(g[1], 2.2, g[2])
		local f = unit(vec(sin(math.rad(-g[3])), 1, g[2] * 0.5))
		o:De("Wood"):Tubo({ p, p + f * 0.8, p + f * 1.7 }, function(t)
			return 0.36 - 0.18 * t
		end, cor("#8F5A32"), { Lados = 7, Fecha = true })
		o:Copa("Fabric", p + f * 2, 0.95, 0.7, 0.95, o:N(34, 14), 0.75, 0.55, cor("#2F8A3A"), cor("#8BE05A"))
	end
	for _, x in { -1.6, 1.6 } do
		o:Corda("Fabric", volta(vec(x, 1.2, 0), X, 1.52, o:N(18, 10)), 0.15, cor("#E6CF9A"), cor("#B8965A"), 6)
	end
	for i = 1, o:N(16, 6) do -- musgo
		local a = (R() - 0.5) * 1.6
		o:De("Grass"):Lasca(vec((R() - 0.5) * 9, 1.2 + cos(a) * 1.4, sin(a) * 1.4), unit(vec(R() - 0.5, -0.2, sin(a))), unit(vec(0, cos(a), sin(a))), 0.8, 0.5, 0.14, 0.05, cor("#4DAA2C"), cor("#A4EC5E"), true)
	end
	o:Usar("cogumelo", Em(-0.2, 2.5, 0.2, 0, 0, 6), 0.26)
	o:Usar("cogumelo", Em(0.6, 2.45, -0.3, -10, 0, -8), 0.18, { V = 2 })
end

----------------------------------------------------------------------------------------------------------- 4. moinho
local function saco(o, q, k, aberto)
	local R = o.R
	local n = o:N(18, 11)
	local fase = R() * 6
	local perfil = { { 0, 0 }, { 0.95, 0 }, { 1.2, 0.2 }, { 1.3, 0.75 }, { 1.24, 1.35 }, { 1.02, 1.9 }, { 0.6, 2.24 }, { 0.42, 2.38 }, { 0.5, 2.52 }, { 0.86, 2.84 }, { 0.7, 2.86 }, { 0, 2.6 } }
	if aberto then
		perfil = { { 0, 0 }, { 0.95, 0 }, { 1.2, 0.2 }, { 1.3, 0.75 }, { 1.26, 1.35 }, { 1.2, 1.8 }, { 1.34, 1.95 }, { 1.36, 2.2 }, { 1.18, 2.24 }, { 1.12, 1.9 } }
	end
	for _, p in perfil do
		p[1] *= k
		p[2] *= k
	end
	local c = cor("#F3E2BC")
	o:De("Fabric"):Torno(q, perfil, n, function(t, a)
		return tom(c, 0.08 * sin(a * 2 * pi * 5 + fase) - 0.06 + t * 0.06)
	end, { Treme = function(i, j)
		return 1 + 0.05 * sin(j / n * 2 * pi * 3 + fase + i) + (if i >= 9 and not aberto then 0.14 * sin(j / n * 2 * pi * 6) else 0)
	end, Achata = 1.08 })
	if aberto then
		o:De("SmoothPlastic"):Pedra(No(q, 0, 1.75 * k, 0), 1.1 * k, 0.5 * k, 1.1 * k, function(_, y)
			return tom(cor("#FFFFFF"), y * 0.1 - 0.1)
		end, 0.06, R, true)
	else
		local pts = {}
		for i = 0, 12 do
			local a = i / 12 * 2 * pi
			pts[i + 1] = por(q, sin(a) * 0.5 * k, 2.38 * k, cos(a) * 0.46 * k)
		end
		o:Corda("Fabric", pts, 0.09 * k, cor("#C8503F"), cor("#8E2F26"), 5)
	end
	-- espiga de trigo pintada na frente
	for i = 0, 6 do
		local lado = if i % 2 == 0 then -1 else 1
		local y = 0.55 + i * 0.12
		o:De("Fabric"):Escama(por(q, lado * 0.06 * k, y * k, 1.26 * k), unit(q[3] + q[2] * (lado * 0.9)), q[4], 0.34 * k, 0.18 * k, 0.05 * k, cor("#D8922A"), cor("#F0B53C"), true)
	end
end
local function mo(o, q, r, alt)
	local n = o:N(44, 24)
	local c = cor("#B4BCCB")
	o:De("Slate"):Torno(q, { { r * 0.22, 0 }, { r * 0.95, 0 }, { r, alt * 0.12 }, { r, alt * 0.88 }, { r * 0.95, alt }, { r * 0.86, alt }, { r * 0.84, alt * 0.94 }, { r * 0.3, alt * 0.94 }, { r * 0.28, alt }, { r * 0.22, alt } }, n, function(t, a)
		return varia(tom(c, 0.05 * sin(a * 2 * pi * 9)), o.R(), o.R(), 0.07)
	end, { Treme = function(i, j)
		return 1 + (if i >= 3 and i <= 5 then 0.012 * sin(j * 2.3) else 0)
	end })
	for i = 0, 15 do -- sulcos que moem
		local a = i / 16 * 360
		local e = No(q, 0, alt * 0.945, 0, 0, a, 0)
		o:De("Slate"):Caixa(No(e, r * 0.1, 0, r * 0.57, 0, 12, 0), r * 0.05, alt * 0.06, r * 0.5, tom(c, -0.35), 0)
		if o.Q >= 2 then
			o:De("Slate"):Caixa(No(e, r * 0.22, 0, r * 0.66, 0, 12, 0), r * 0.035, alt * 0.05, r * 0.3, tom(c, -0.3), 0)
		end
	end
	o:De("Metal"):Torno(q, { { r * 1.005, alt * 0.36 }, { r * 1.03, alt * 0.38 }, { r * 1.03, alt * 0.62 }, { r * 1.005, alt * 0.64 } }, n, cor(FERRO))
	for i = 0, 11 do
		local a = i / 12 * 2 * pi
		o:Prego(por(q, sin(a) * r * 1.03, alt * 0.5, cos(a) * r * 1.03), q[2] * sin(a) + q[4] * cos(a), r * 0.035)
	end
end
T.treino4 = function(o)
	local R = o.R
	o:Usar("moinho", Em(-6, 0, -7.4, 0, 180, 0), 0.27)
	o:Usar("helice", Em(-6, 32 * 0.27, -7.4 + 7 * 0.27, 0, 180, 12), 0.25, { Q = 1 })
	for i, q in { { 5.4, 0, -8.2 }, { 7.5, 0, -6 }, { 4.8, 0, -5.4 }, { 6.1, 2.35, -7 } } do
		saco(o, Em(q[1], q[2], q[3], if i == 4 then 14 else 0, i * 50 - 60, if i == 4 then 10 else 0), 0.98)
	end
	saco(o, Em(6.8, 0, -2.4, 0, -20, 0), 0.9, true)
	-- pá de medir espetada na farinha
	cabo(o, vec(7, 2.1, -2.2), vec(7.5, 3.3, -1.6), 0.1, "#B5753F")
	-- farinha derramada
	for i = 1, o:N(16, 7) do
		local a, d = R() * 6.28, R() * 1.7
		local s = 0.3 + R() * 0.7
		o:De("SmoothPlastic"):Pedra(Em(5.4 + sin(a) * d, 0.05, -2.2 + cos(a) * d * 0.7, 0, R() * 360, 0), s, 0.14 + s * 0.14, s * 0.8, tom(cor("#FFFFFF"), -0.03 * (i % 3)), 0.15, R)
	end
	mo(o, Em(-6.6, 0.1, -2.4, 0, 0, 0), 1.9, 0.8)
	mo(o, Em(-7.9, 2, 0.6, 0, 20, -72), 1.7, 0.6)
	-- trigo solto
	for i = 1, o:N(12, 5) do
		local a = R() * 6.28
		o:De("Fabric"):Escama(vec(-6 + (R() - 0.5) * 4, 0.95 + R() * 0.05, -2.4 + (R() - 0.5) * 2), vec(sin(a), 0, cos(a)), Y, 0.4, 0.18, 0.1, cor("#D8922A"), cor("#FFD968"), true)
	end
end
T.carga4 = function(o)
	mo(o, Em(0, 0, 0), 4.7, 2)
	-- cubo de madeira e ferragem em cruz
	o:Tronco("Wood", { vec(0, -0.2, 0), vec(0, 1.2, 0), vec(0, 2.5, 0) }, function()
		return 1.02
	end, cor("#8A5430"), { Lados = o:N(14, 9), Funda = 0.05, Fundo = true, Miolo = cor("#E9B87A") })
	for i = 0, 3 do
		o:De("Metal"):Caixa(No(Em(0, 2.02, 0, 0, i * 90 + 20, 0), 0, 0, 1.9), 0.42, 0.18, 2, cor(FERRO), 0.05)
		local e = No(Em(0, 2.1, 0, 0, i * 90 + 20, 0), 0, 0, 2.6)
		o:Prego(e[1], Y, 0.16)
	end
	for i = 1, o:N(18, 6) do
		local a, d = o.R() * 6.28, 2 + o.R() * 1.8
		o:De("SmoothPlastic"):Pedra(Em(sin(a) * d, 1.92, cos(a) * d, 0, i * 40, 0), 0.24, 0.1, 0.2, cor("#FFFFFF"), 0.2, o.R)
	end
end

----------------------------------------------------------------------------------------------------------- 5. garagem do trator
local function pneu(o, q, d, larg, c)
	local r = d / 2
	local n = o:N(28, 16)
	local pneuC = cor("#2C303C")
	o:De("Rubber"):Torno(No(q, 0, -larg / 2, 0), { { r * 0.6, 0.08 * larg }, { r * 0.7, 0 }, { r * 0.86, 0.02 * larg }, { r * 0.95, 0.14 * larg }, { r * 0.95, 0.86 * larg }, { r * 0.86, 0.98 * larg }, { r * 0.7, larg }, { r * 0.6, 0.92 * larg } }, n, function(t)
		return if t < 0.2 or t > 0.8 then tom(pneuC, 0.08) else pneuC
	end)
	local g = o:N(16, 10)
	for i = 0, g - 1 do -- garras em V
		local a = i / g * 360
		for _, s in { -1, 1 } do
			o:De("Rubber"):Caixa(No(No(q, 0, 0, 0, 0, a + (if s > 0 then 180 / g else 0), 0), 0, s * larg * 0.24, r * 0.97, s * 24, 0, 0), d * 0.075, larg * 0.54, d * 0.07, tom(pneuC, 0.1), d * 0.012)
		end
	end
	local aro = cor(c)
	for _, s in { -1, 1 } do
		local f = if s > 0 then q else No(q, 0, 0, 0, 180, 0, 0)
		o:De("Metal"):Torno(f, { { r * 0.64, larg * 0.36 }, { r * 0.66, larg * 0.46 }, { r * 0.58, larg * 0.47 }, { r * 0.52, larg * 0.3 }, { r * 0.26, larg * 0.34 }, { r * 0.24, larg * 0.52 }, { r * 0.14, larg * 0.58 }, { 0, larg * 0.58 } }, o:N(20, 12), function(t)
			return if t > 0.75 then cor("#F2F6FC") elseif t > 0.4 and t < 0.6 then tom(aro, -0.14) else aro
		end)
		for i = 0, 5 do
			local a = i / 6 * 2 * pi
			o:Prego(por(f, sin(a) * r * 0.38, larg * 0.33, cos(a) * r * 0.38), f[3], d * 0.024)
		end
	end
end
T.treino5 = function(o)
	for i = 0, 2 do
		pneu(o, Em(-6 + i * 0.12, 0.72 + i * 1.36, -7 - i * 0.1, 0, i * 30, 0), 4.4, 1.34, if i % 2 == 0 then "#FFD34D" else "#FF8F1F")
	end
	pneu(o, Em(-7.4, 1.7, -2.6, 0, 70, 78), 3.5, 1.1, "#FFD34D")
	-- bomba de combustível antiga
	local b = Em(6.3, 0, -7.6)
	local verm = cor("#F0402F")
	o:De("Metal"):Caixa(No(b, 0, 0.25, 0), 3.3, 0.5, 2.6, cor(FERRO), 0.1)
	o:De("SmoothPlastic"):Caixa(No(b, 0, 2.9, 0), 2.8, 4.9, 2, verm, 0.32)
	o:De("SmoothPlastic"):Caixa(No(b, 0, 5.6, 0), 3, 0.5, 2.2, cor("#FFFFFF"), 0.12)
	o:De("Metal"):Caixa(No(b, 0, 4.1, 0.98), 2, 1.5, 0.16, cor("#F2F6FC"), 0.06)
	o:De("SmoothPlastic"):Caixa(No(b, 0, 4.2, 1.05), 1.7, 0.95, 0.12, cor("#1B2236"), 0.03)
	for i = 0, 3 do -- mostrador
		o:De("Neon"):Caixa(No(b, -0.6 + i * 0.4, 4.2, 1.13), 0.26, 0.5, 0.04, cor("#5CFF7A"), 0)
	end
	o:De("Metal"):Caixa(No(b, 0, 2, 1), 2, 1.6, 0.1, tom(verm, 0.2), 0.05)
	for i = 0, 4 do
		o:De("Metal"):Caixa(No(b, 0, 1.5 + i * 0.25, 1.07), 1.5, 0.09, 0.06, tom(verm, -0.35), 0)
	end
	o:De("SmoothPlastic"):Torno(No(b, 0, 6.9, 0, 90, 0, 0), { { 0, -0.3 }, { 0.8, -0.3 }, { 1.05, -0.14 }, { 1.05, 0.14 }, { 0.8, 0.3 }, { 0, 0.3 } }, o:N(24, 14), cor("#FFD34D"))
	o:De("SmoothPlastic"):Recorte(No(b, 0, 6.85, 0.33), { { 0, -0.55 }, { 0.36, -0.42 }, { 0.46, -0.08 }, { 0.28, 0.3 }, { 0, 0.72 }, { -0.28, 0.3 }, { -0.46, -0.08 }, { -0.36, -0.42 } }, 0.1, verm)
	o:De("Rubber"):Tubo(Malha.Suave({ por(b, -1.4, 4.4, 0.2), por(b, -2.2, 3.4, 0.4), por(b, -2.1, 1.2, 0.9), por(b, -1.7, 1, 1.2), por(b, -1.62, 2.6, 0.9), por(b, -1.5, 3, 0.7) }, 5), 0.13, cor("#2C303C"), { Lados = 7 })
	o:De("Metal"):Tubo({ por(b, -1.5, 3, 0.7), por(b, -1.6, 3.5, 0.6), por(b, -1.75, 3.9, 0.2) }, 0.17, cor(ACO), { Lados = 7, Fecha = true })
	-- caixa de ferramentas aberta
	local q = Em(-5.4, 0, 1, 0, 14, 0)
	local azul = cor("#3D7BE0")
	o:De("Metal"):Caixa(No(q, 0, 0.6, 0), 2.9, 1.2, 1.5, azul, 0.08)
	o:De("Metal"):Caixa(No(q, 0, 1.24, 0), 2.7, 0.1, 1.3, tom(azul, -0.5), 0)
	o:De("Metal"):Caixa(No(q, 0, 1.75, -0.95, -62, 0, 0), 2.9, 0.12, 1.2, tom(azul, 0.12), 0.04)
	o:De("Metal"):Tubo(Malha.Suave({ por(q, -0.9, 1.2, 0.76), por(q, -0.8, 1.5, 0.9), por(q, 0.8, 1.5, 0.9), por(q, 0.9, 1.2, 0.76) }, 3), 0.09, cor(ACO), { Lados = 6 })
	for i = 0, 2 do -- chaves de boca
		local e = No(q, -0.8 + i * 0.75, 1.3, 0.1, 12 - i * 14, i * 20, 10 - i * 14)
		o:De("Metal"):Recorte(No(e, 0, 0.5, 0), { { -0.1, -0.6 }, { 0.1, -0.6 }, { 0.12, 0.36 }, { 0.34, 0.6 }, { 0.32, 0.96 }, { 0.12, 0.8 }, { -0.12, 0.8 }, { -0.32, 0.96 }, { -0.34, 0.6 }, { -0.12, 0.36 } }, 0.12, cor(ACO), { Chanfro = 0.03 })
	end
	-- cones
	for _, p in { { 6.9, -3.2, 0 }, { 7.3, -0.8, 0 } } do
		local c = Em(p[1], 0, p[2], 0, p[2] * 30, 0)
		o:De("Rubber"):Caixa(No(c, 0, 0.16, 0), 1.9, 0.3, 1.9, cor("#FF6A1F"), 0.12)
		o:De("SmoothPlastic"):Torno(c, { { 0.72, 0.3 }, { 0.6, 0.8, cor("#FF6A1F") }, { 0.5, 1.2, cor("#FFFFFF") }, { 0.4, 1.6, cor("#FF6A1F") }, { 0.3, 2, cor("#FFFFFF") }, { 0.2, 2.5, cor("#FF6A1F") }, { 0.12, 2.6, cor("#FF6A1F") }, { 0, 2.5, cor("#7A2A08") } }, o:N(18, 10), cor("#FF6A1F"))
	end
	-- tambor de óleo pingando
	local t = Em(7, 0, 1.8)
	o:De("Metal"):Torno(t, { { 0, 0 }, { 0.94, 0 }, { 1, 0.08 }, { 0.92, 0.16 }, { 0.92, 0.9 }, { 1, 0.98 }, { 0.92, 1.06 }, { 0.92, 1.8 }, { 1, 1.88 }, { 0.92, 1.96 }, { 0.92, 2.7 }, { 1, 2.8 }, { 0.9, 2.86 }, { 0.86, 2.78 }, { 0, 2.78 } }, o:N(24, 12), function(k)
		return if k > 0.32 and k < 0.6 then cor("#FFFFFF") else cor("#3FA85A")
	end)
	o:De("Glass0"):Torno(Em(5.8, 0.02, 2), { { 0.9, 0 }, { 0.84, 0.06 }, { 0, 0.08 } }, 14, cor("#20242E"), { Achata = 1.5, Treme = function(_, j)
		return 1 + 0.2 * sin(j * 1.9)
	end })
end
T.carga5 = function(o)
	o:Usar("trator", Em(0, 0, 0.2), 0.66)
end

----------------------------------------------------------------------------------------------------------- 6. academia de aço
local function anilha(o, q, r, esp, c)
	c = cor(c)
	local h = esp / 2
	local function lado(f)
		o:De("Rubber"):Torno(f, { { r, 0 }, { r, h * 0.7 }, { r * 0.95, h }, { r * 0.8, h }, { r * 0.76, h * 0.72 }, { r * 0.42, h * 0.72 }, { r * 0.4, h * 1.06 }, { r * 0.3, h * 1.06 } }, o:N(32, 16), function(t)
			return if t > 0.5 and t < 0.75 then tom(c, -0.2) elseif t > 0.25 and t < 0.45 then tom(c, 0.12) else c
		end)
		o:De("Foil"):Torno(f, { { r * 0.3, h * 1.06 }, { r * 0.28, h * 1.2 }, { r * 0.12, h * 1.2 }, { r * 0.12, h * 0.4 } }, o:N(18, 10), cor("#EEF3FA"))
		if o.Q >= 2 then
			for i = 0, 5 do -- letras em relevo, em volta
				o:De("Rubber"):Caixa(No(No(f, 0, h * 0.76, 0, 0, i * 60, 0), 0, 0, r * 0.6), r * 0.24, h * 0.16, r * 0.1, cor("#FFFFFF"), 0)
			end
		end
	end
	lado(q)
	lado(No(q, 0, 0, 0, 180, 0, 0))
end
local function barra(o, a, b, r)
	o:De("Foil"):Tubo({ a, a + (b - a) * 0.5, b }, r, cor("#E4ECF7"), { Lados = o:N(12, 8), Fecha = true })
end
T.treino6 = function(o)
	local esc, neon = cor("#39415A"), cor("#38C8FF")
	-- rack com barras
	for _, s in { -1, 1 } do
		o:De("Metal"):Caixa(Em(4 * s, 3.8, -8.4), 0.8, 7.6, 0.8, esc, 0.1)
		o:De("Metal"):Caixa(Em(4 * s, 0.3, -8), 1, 0.6, 3.6, esc, 0.12)
		o:Viga("Metal", vec(4 * s, 3.2, -8.3), vec(4 * s, 0.6, -6.5), 0.36, 0.36, tom(esc, 0.1), { Veios = 0 })
		o:De("Neon"):Caixa(Em(4 * s, 3.8, -7.97), 0.2, 6.8, 0.06, neon, 0)
		if o.Q >= 2 then
			for i = 0, 12 do
				o:De("Metal"):Torno(Em(4 * s + 0.41 * s, 0.9 + i * 0.52, -8.4, 0, 0, -90 * s), { { 0.12, 0 }, { 0.12, 0.02 }, { 0, 0.02 } }, 8, cor("#12151F"))
			end
		end
	end
	o:De("Metal"):Caixa(Em(0, 7.5, -8.4), 8.8, 0.8, 0.8, esc, 0.1)
	o:De("Neon"):Caixa(Em(0, 7.5, -7.97), 6, 0.2, 0.06, neon, 0)
	for i = 0, 2 do
		local y = 1.9 + i * 1.95
		barra(o, vec(-5.2, y, -7.7), vec(5.2, y, -7.7), 0.15)
		for _, s in { -1, 1 } do
			o:De("Metal"):Caixa(Em(4 * s, y - 0.2, -7.8), 0.5, 0.24, 0.8, tom(esc, 0.2), 0.05)
			anilha(o, Em(4.75 * s, y, -7.7, 0, 0, 90), 1.2 - i * 0.14, 0.46, ({ "#FF3B30", "#3F8CFF", "#48D94A" })[i + 1])
			anilha(o, Em(5.02 * s, y, -7.7, 0, 0, 90), 0.8 - i * 0.1, 0.3, ({ "#FFC928", "#FFFFFF", "#FF8F1F" })[i + 1])
		end
	end
	-- estante de halteres
	for _, d in { { 0.9, 7.4 }, { 2.1, 7.7 } } do
		o:De("Metal"):Caixa(Em(d[2], d[1], -3.4, 0, 0, 14), 1.9, 0.24, 6.2, tom(esc, 0.12), 0.05)
		for i = 0, 2 do
			local z, c = -5.4 + i * 2, ({ "#FF3B30", "#FFC928", "#48D94A" })[i + 1]
			local e = Em(d[2], d[1] + 0.68, z, 0, 0, 14)
			barra(o, por(e, -0.7, 0, 0), por(e, 0.7, 0, 0), 0.14)
			for _, s in { -1, 1 } do
				o:De("Rubber"):Torno(No(e, s * 0.66, 0, 0, 0, 0, -90 * s), { { 0, -0.22 }, { 0.4, -0.22 }, { 0.56, -0.08 }, { 0.56, 0.22 }, { 0.4, 0.36 }, { 0, 0.36 } }, 6, function(t)
					return if t > 0.7 then tom(cor(c), 0.2) else cor(c)
				end)
			end
		end
	end
	for _, z in { -6.4, -0.4 } do
		o:De("Metal"):Caixa(Em(7.8, 1.3, z), 1.8, 2.6, 0.3, esc, 0.08)
	end
	-- saco de pancada na corrente
	o:De("Metal"):Caixa(Em(-7, 0.2, -4.6), 2.2, 0.4, 2.2, esc, 0.1)
	o:De("Metal"):Tubo(Malha.Suave({ vec(-7, 0.3, -4.6), vec(-7, 6, -4.6), vec(-6.9, 8.6, -4.6), vec(-6.2, 9.2, -4.6), vec(-4.9, 9.2, -4.6) }, 4), 0.28, esc, { Lados = 8, Fecha = true })
	for i = 0, 4 do
		o:De("Metal"):Toro(Em(-5, 8.95 - i * 0.34, -4.6, 90, i * 90, 0), 0.17, 0.05, 10, 5, cor(ACO))
	end
	local couro = cor("#E8362C")
	o:De("Leather"):Torno(Em(-5, 3.1, -4.6), { { 0, 0 }, { 0.8, 0.02 }, { 1.04, 0.3 }, { 1.08, 2 }, { 1.06, 3.9 }, { 0.84, 4.2 }, { 0.3, 4.4 }, { 0, 4.42 } }, o:N(24, 12), couro)
	for _, y in { 3.7, 5.4, 6.8 } do
		o:De("Leather"):Torno(Em(-5, y, -4.6), { { 1.06, 0 }, { 1.12, 0.04 }, { 1.12, 0.36 }, { 1.06, 0.4 } }, o:N(24, 12), cor("#FFFFFF"))
	end
	-- banco e kettlebells
	o:De("Leather"):Caixa(Em(-6.8, 1.5, 0.2), 1.6, 0.5, 4, cor("#2B2F3A"), 0.16)
	for _, z in { -1.3, 1.6 } do
		o:De("Metal"):Caixa(Em(-6.8, 0.65, z), 0.4, 1.3, 0.4, esc, 0.06)
		o:De("Metal"):Caixa(Em(-6.8, 0.15, z), 1.8, 0.3, 0.5, esc, 0.08)
	end
	for i, k in { { 5.6, 0.4, "#FF8F1F" }, { 6.5, 1.5, "#B45AFF" } } do
		local r = 0.62 - i * 0.06
		o:De("Metal"):Bola(Em(k[1], r * 0.92, k[2]), r, r * 0.94, r, cor(k[3]), { U = o:N(18, 10), V = o:N(12, 7) })
		o:De("Metal"):Tubo(Malha.Suave({ vec(k[1] - r * 0.55, r * 1.5, k[2]), vec(k[1] - r * 0.62, r * 2.2, k[2]), vec(k[1], r * 2.65, k[2]), vec(k[1] + r * 0.62, r * 2.2, k[2]), vec(k[1] + r * 0.55, r * 1.5, k[2]) }, 3), 0.12, tom(cor(k[3]), -0.12), { Lados = 7 })
	end
	-- garrafa
	o:De("Glass0.2"):Torno(Em(-5.4, 0, 1.8), { { 0, 0 }, { 0.42, 0 }, { 0.46, 0.1 }, { 0.46, 0.9 }, { 0.38, 1 }, { 0.46, 1.1 }, { 0.42, 1.5 }, { 0.26, 1.7 } }, 14, cor("#48D94A"))
	o:De("SmoothPlastic"):Torno(Em(-5.4, 1.68, 1.8), { { 0.3, 0 }, { 0.3, 0.3 }, { 0.14, 0.36 }, { 0.14, 0.54 }, { 0, 0.56 } }, 12, cor("#2B2F3A"))
end
T.carga6 = function(o)
	barra(o, vec(-5.7, 0, 0), vec(5.7, 0, 0), 0.22)
	for _, s in { -1, 1 } do
		anilha(o, Em(3.1 * s, 0, 0, 0, 0, 90), 2.5, 0.66, "#FF3B30")
		anilha(o, Em(3.82 * s, 0, 0, 0, 0, 90), 2.2, 0.62, "#3F8CFF")
		anilha(o, Em(4.46 * s, 0, 0, 0, 0, 90), 1.75, 0.54, "#FFC928")
		o:De("Metal"):Torno(Em(5 * s, 0, 0, 0, 0, -90 * s), { { 0.24, -0.2 }, { 0.46, -0.2 }, { 0.46, 0.16 }, { 0.3, 0.3 }, { 0.24, 0.3 } }, 12, cor(FERRO))
		o:De("Metal"):Caixa(Em(5 * s, 0.6, 0, 0, 0, 20 * s), 0.12, 0.6, 0.16, cor("#FFC928"), 0.03)
		for i = 0, o:N(9, 4) do -- recartilha
			o:De("Metal"):Toro(Em(s * (0.8 + i * 0.16), 0, 0, 0, 0, 90), 0.22, 0.03, 10, 4, cor("#8E99AF"))
		end
	end
end

----------------------------------------------------------------------------------------------------------- 7. dojo da maré
local function lanterna(o, p, k)
	local q = { p, X, Y, Z }
	local n = o:N(18, 10)
	local perfil = {}
	for i = 0, 8 do
		local a = (i / 8 - 0.5) * pi * 0.86
		perfil[i + 1] = { (cos(a) * 0.72 + (if i % 2 == 0 then 0.03 else -0.03)) * k, sin(a) * 0.95 * k }
	end
	o:De("Neon"):Torno(q, perfil, n, function(t)
		return if floor(t * 8 + 0.5) % 2 == 0 then cor("#FFC65A") else cor("#FF8F3A")
	end)
	for _, s in { -1, 1 } do
		o:De("Wood"):Torno({ p + Y * (s * 0.88 * k), X, Y, Z }, { { 0, -0.12 * k }, { 0.36 * k, -0.12 * k }, { 0.4 * k, 0 }, { 0.36 * k, 0.12 * k }, { 0, 0.12 * k } }, 10, cor("#2B2530"))
	end
	o:De("Fabric"):Tubo({ p - Y * k, p - Y * (1.7 * k) }, 0.12 * k, cor("#E8433A"), { Lados = 6 })
	o:De("Metal"):Tubo({ p + Y * k, p + Y * (1.6 * k) }, 0.05 * k, cor("#2B2530"), { Lados = 5 })
end
T.treino7 = function(o)
	local R = o.R
	local verm, preto = cor("#EE3E2C"), cor("#2A2633")
	-- portal de duas vigas curvas
	for _, s in { -1, 1 } do
		o:De("Wood"):Torno(Em(5.2 * s, 0, -8.2, 0, 0, 2.4 * s), { { 0.84, 0 }, { 0.8, 1.2 }, { 0.76, 5 }, { 0.7, 9.8 } }, o:N(18, 10), function(t, a)
			return tom(verm, 0.08 * sin(a * 2 * pi * 4) - 0.04)
		end)
		o:De("Slate"):Torno(Em(5.2 * s, 0, -8.2), { { 1.5, 0 }, { 1.4, 0.4 }, { 1.1, 0.8 }, { 1.06, 1.5 }, { 0.8, 1.6 } }, o:N(18, 10), preto)
		o:De("Metal"):Torno(Em(5.05 * s, 9.1, -8.2), { { 0.76, 0 }, { 0.9, 0.06 }, { 0.9, 0.44 }, { 0.76, 0.5 } }, o:N(18, 10), cor(OURO))
		lanterna(o, vec(3.6 * s, 6.6, -8.1), 0.9)
	end
	local function viga(y, larg, alt, prof, c, meio, ergue)
		local n = o:N(14, 8)
		for i = 0, n - 1 do
			local u0, u1 = i / n * 2 - 1, (i + 1) / n * 2 - 1
			local function P(u, a, b)
				return vec(u * larg, y + ergue * abs(u) ^ 2.6 + a * alt / 2, -8.2 + b * prof / 2 * (1 + 0.12 * abs(u)))
			end
			local m = o:De("Wood")
			local c1 = varia(c, R(), R(), 0.05)
			m:Quad(P(u0, 1, 1), P(u1, 1, 1), P(u1, 1, -1), P(u0, 1, -1), tom(c1, 0.16))
			m:Quad(P(u0, -1, 1), P(u1, -1, 1), P(u1, 1, 1), P(u0, 1, 1), c1)
			m:Quad(P(u1, -1, -1), P(u0, -1, -1), P(u0, 1, -1), P(u1, 1, -1), c1)
			m:Quad(P(u0, -1, -1), P(u1, -1, -1), P(u1, -1, 1), P(u0, -1, 1), tom(c1, -0.25))
			if i == 0 then
				m:Quad(P(u0, -1, -1), P(u0, -1, 1), P(u0, 1, 1), P(u0, 1, -1), tom(c1, 0.1))
			elseif i == n - 1 then
				m:Quad(P(u1, -1, 1), P(u1, -1, -1), P(u1, 1, -1), P(u1, 1, 1), tom(c1, 0.1))
			end
		end
		return meio
	end
	viga(10.1, 7.4, 0.9, 1.5, verm, 0, 0.7)
	viga(10.85, 8.2, 0.66, 2.3, preto, 0, 0.95)
	viga(8.2, 6.4, 0.74, 0.9, verm, 0, 0)
	o:De("Wood"):Caixa(Em(0, 9.2, -8), 1.7, 1.6, 0.5, preto, 0.1)
	o:De("Foil"):Caixa(Em(0, 9.2, -7.76), 1.4, 1.3, 0.1, cor(OURO), 0.05)
	-- onda no brasão
	for i = 0, 2 do
		o:De("SmoothPlastic"):Toro(Em(-0.3 + i * 0.3, 9.05 + (i % 2) * 0.2, -7.7, 90, 0, 0), 0.24, 0.06, 12, 5, cor("#2A95EA"), { Ate = 0.6 })
	end
	-- corda sagrada com papéis dobrados
	local pts = Malha.Bezier(vec(-5, 8, -7.5), vec(-2.4, 6.6, -7.3), vec(2.4, 6.6, -7.3), vec(5, 8, -7.5), o:N(18, 10))
	o:Corda("Fabric", pts, 0.3, cor("#EBD49B"), cor("#BE9A5C"), 12)
	for i = 1, 4 do
		local p = pts[floor(i / 5 * #pts) + 1] - Y * 0.25
		o:De("Fabric"):Recorte({ p, X, Y, Z }, { { -0.1, -0.5 }, { 0.3, -0.5 }, { 0.05, -0.95 }, { 0.45, -0.95 }, { 0.2, -1.5 }, { 0.6, -1.5 }, { 0.75, -0.8 }, { 0.42, -0.72 }, { 0.62, -0.3 }, { 0.26, -0.2 }, { 0.3, 0.1 }, { -0.1, 0.1 } }, 0.05, cor("#FFFFFF"))
	end
	-- fontes de pedra com bica de bambu
	for _, s in { -1, 1 } do
		local c = Em(6.7 * s, 0, -3)
		local cinza = cor("#9AA3B4")
		o:De("Slate"):Torno(c, { { 1.5, 0 }, { 1.36, 0.3 }, { 1.2, 0.5 }, { 1.7, 0.8 }, { 1.95, 1.2 }, { 1.95, 1.44 }, { 1.66, 1.5 }, { 1.6, 1.2 } }, o:N(16, 9), function(t)
			return varia(tom(cinza, t * 0.12 - 0.06), R(), R(), 0.1)
		end, { Treme = function(i, j)
			return 1 + 0.05 * sin(j * 2.7 + i)
		end })
		o:De("Glass0.2"):Torno(No(c, 0, 1.3, 0), { { 1.64, 0 }, { 1.1, 0.06 }, { 0.5, 0 }, { 0, 0.05 } }, o:N(18, 10), function(t, a)
			return tom(cor("#3FC8FF"), 0.18 * sin(a * 2 * pi * 4 + t * 6))
		end)
		for i = 1, 5 do
			o:Rocha("Slate", vec(6.7 * s + sin(i * 1.3) * 2.1, 0.15, -3 + cos(i * 1.3) * 2.1), 0.4, 0.3, 0.36, cor("#8D95A6"), if i % 2 == 0 then cor("#6FC44A") else nil)
		end
		local bambu = cor("#8CC152")
		local a0 = vec(8.3 * s, 0, -4.2)
		o:De("SmoothPlastic"):Tubo({ a0, a0 + Y * 1.2, a0 + Y * 2.4, a0 + Y * 3.4 }, 0.2, bambu, { Lados = 9, Fecha = true })
		o:De("SmoothPlastic"):Tubo({ a0 + Y * 2.9, a0 + Y * 2.8 + vec(-0.9 * s, 0, 0.7), a0 + Y * 2.55 + vec(-1.6 * s, 0, 1.2) }, 0.14, tom(bambu, 0.1), { Lados = 8 })
		for i = 1, 3 do
			o:De("SmoothPlastic"):Torno({ a0 + Y * (i * 0.95), X, Y, Z }, { { 0.2, -0.05 }, { 0.26, 0 }, { 0.2, 0.05 } }, 9, tom(bambu, -0.2))
		end
		local b = a0 + Y * 2.5 + vec(-1.6 * s, 0, 1.2)
		o:De("Glass0.2"):Tubo(Malha.Suave({ b, b + vec(-0.2 * s, -0.3, 0.1), b + vec(-0.28 * s, -1.2, 0.15) }, 3), function(t)
			return 0.1 + 0.05 * t
		end, cor("#7FE0FF"), { Lados = 6 })
	end
	o:Usar("arvore", Em(-7.6, 0, 1, 0, 40, 0), 0.36, { C = { "#FF9FC8", "#F585B4" }, V = 2 })
	for i = 1, o:N(22, 8) do -- pétalas no chão
		local a, d = R() * 6.28, 1 + R() * 3
		o:De("Fabric"):Escama(vec(-6.6 + sin(a) * d, 0.08, 0.6 + cos(a) * d), vec(cos(a * 3), 0, sin(a * 3)), Y, 0.34, 0.24, 0.05, cor("#FFB8D8"), cor("#FFE0EE"))
	end
	-- suporte com espada de treino e gongo
	local g = Em(7.4, 0, 1.4, 0, -60, 0)
	for _, s in { -1, 1 } do
		o:Viga("Wood", por(g, 1.4 * s, 0, 0), por(g, 1.4 * s, 3.8, 0), 0.3, 0.3, verm)
		o:De("Wood"):Caixa(No(g, 1.4 * s, 0.12, 0), 0.5, 0.24, 1.6, preto, 0.06)
	end
	o:Viga("Wood", por(g, -2, 3.7, 0), por(g, 2, 3.7, 0), 0.34, 0.34, preto)
	o:De("Foil"):Torno(No(g, 0, 2.1, 0, 90, 0, 0), { { 0, -0.12 }, { 1.05, -0.12 }, { 1.12, 0.06 }, { 1, 0.14 }, { 0.42, 0.1 }, { 0.36, 0.24 }, { 0, 0.28 } }, o:N(24, 14), cor(OURO))
	for _, s in { -1, 1 } do
		o:Corda("Fabric", { por(g, 0.6 * s, 3.55, 0), por(g, 0.6 * s, 3, 0) }, 0.06, cor("#E8433A"))
	end
end
-- a grande onda: sobe e se fecha em garras de espuma, com dois peixes confusos dentro
T.carga7 = function(o)
	local R = o.R
	local dorso = Malha.Suave({ vec(5.4, 0, 0), vec(3.9, 0.8, 0), vec(2.7, 2.2, 0), vec(2.2, 4, 0), vec(1.5, 5.8, 0), vec(0.1, 7, 0), vec(-1.6, 7.2, 0), vec(-3.1, 6.4, 0), vec(-3.9, 5, 0) }, 3)
	local ventre = Malha.Suave({ vec(-5.4, 0, 0), vec(-3.6, 0.5, 0), vec(-1.7, 1.2, 0), vec(-0.5, 2.6, 0), vec(-0.2, 4.1, 0), vec(-0.8, 5.3, 0), vec(-1.9, 5.8, 0), vec(-3, 5.5, 0), vec(-3.9, 5, 0) }, 3)
	local n = #dorso
	local nz = o:N(9, 5)
	local azuis = { cor("#1458B8"), cor("#1F7FD6"), cor("#38A6F2"), cor("#7AD0FF"), cor("#D6F4FF") }
	local function corte(lista, i, j)
		local w = j / nz * 2 - 1
		local p = lista[i]
		local t = (i - 1) / (n - 1)
		return p + vec(0.35 * sin(j * 1.7 + i * 0.5), 0.22 * sin(j * 2.3 + i * 0.35), w * (2.5 - 0.5 * t + 0.25 * sin(i * 0.6)))
	end
	local m = o:De("Glass0")
	for i = 1, n - 1 do
		local t = i / n
		for j = 0, nz - 1 do
			local faixa = azuis[(floor(j * 0.8 + sin(i * 0.4) * 1.2 + 10) % 3) + 1]
			m:Quad(corte(dorso, i, j), corte(dorso, i + 1, j), corte(dorso, i + 1, j + 1), corte(dorso, i, j + 1), varia(tom(faixa, -0.05), R(), R(), 0.08), varia(mistura(faixa, azuis[4], t * 0.5), R(), R(), 0.08))
			local dentroC = if (j + floor(i / 2)) % 3 == 0 then azuis[5] else azuis[3]
			m:Quad(corte(ventre, i, j + 1), corte(ventre, i + 1, j + 1), corte(ventre, i + 1, j), corte(ventre, i, j), varia(dentroC, R(), R(), 0.06), varia(mistura(dentroC, azuis[5], t * 0.6), R(), R(), 0.06))
		end
		-- os dois lados
		m:Quad(corte(ventre, i, 0), corte(ventre, i + 1, 0), corte(dorso, i + 1, 0), corte(dorso, i, 0), azuis[2], azuis[3])
		m:Quad(corte(dorso, i, nz), corte(dorso, i + 1, nz), corte(ventre, i + 1, nz), corte(ventre, i, nz), azuis[2], azuis[3])
	end
	m:Quad(corte(dorso, 1, 0), corte(dorso, 1, nz), corte(ventre, 1, nz), corte(ventre, 1, 0), azuis[1])
	local esp = o:De("SmoothPlastic")
	local branco = cor("#FFFFFF")
	-- crista: bolhas e garras viradas para baixo
	for i = floor(n * 0.52), n do
		local t = (i / n - 0.52) / 0.48
		for k = 1, o:N(5, 3) do
			local j = R() * nz
			local p = corte(dorso, i, j)
			local r = 0.2 + 0.36 * t * (0.6 + R() * 0.7)
			esp:Bola({ p, X, Y, Z }, r, r * 0.9, r, function(_, ny)
				return tom(branco, -0.12 + 0.12 * ny)
			end, { U = o:N(8, 6), V = o:N(6, 4) })
			if k <= 2 and t > 0.25 then
				esp:Lasca(p, unit(vec(-0.9 - t, -0.5 - t, (R() - 0.5) * 1.4)), unit(vec(-0.5, 1, 0)), 1 + R() * 0.8, 0.5, 0.26, -0.5, branco, tom(cor("#CDEFFF"), 0))
			end
		end
	end
	for i = 1, o:N(22, 10) do -- espuma do pé
		local a = i * 0.8
		local r = 0.3 + R() * 0.42
		esp:Bola(Em((if i % 2 == 0 then -5 else 5) + (R() - 0.5) * 1.6, 0.2 + R() * 0.3, sin(a) * 2.4), r * 1.2, r, r, function(_, ny)
			return tom(branco, -0.14 + 0.14 * ny)
		end, { U = 8, V = 5 })
	end
	for i = 1, o:N(16, 7) do -- respingos
		o:De("Glass0"):Bola(Em(-3.6 + (R() - 0.5) * 3, 2.4 + R() * 4.6, (R() - 0.5) * 5), 0.12 + R() * 0.12, 0.2, 0.14, azuis[4 + i % 2], { U = 6, V = 5 })
	end
	for _, q in { Em(1.2, 3.4, 2.35, 0, 0, 24), Em(0.8, 4.6, -2.2, 0, 180, 16) } do
		o:De("SmoothPlastic"):Bola(q, 1, 0.62, 0.42, function(x, ny)
			return if abs(x - 0.25) < 0.16 then cor("#FFFFFF") else tom(cor("#FF8F1F"), 0.14 * ny)
		end, { U = o:N(16, 9), V = o:N(10, 6) })
		o:De("SmoothPlastic"):Recorte(No(q, -1.1, 0, 0), { { 0.3, -0.14 }, { 0.3, 0.14 }, { -0.4, 0.62 }, { -0.24, 0 }, { -0.4, -0.62 } }, 0.14, cor("#FFB547"))
		o:De("SmoothPlastic"):Recorte(No(q, 0, 0.6, 0), { { -0.5, -0.1 }, { 0.4, -0.1 }, { -0.3, 0.42 } }, 0.12, cor("#FFB547"))
		for _, s in { -1, 1 } do
			o:De("SmoothPlastic"):Bola(No(q, 0.56, 0.16, 0.3 * s), 0.2, 0.2, 0.12, branco, { U = 9, V = 6 })
			o:De("SmoothPlastic"):Bola(No(q, 0.6, 0.16, 0.4 * s), 0.11, 0.12, 0.06, cor("#17121F"), { U = 7, V = 5 })
		end
	end
end

----------------------------------------------------------------------------------------------------------- 8. forja do vulcão
-- bola de magma: placas de crosta com a lava aparecendo nas juntas
local function magma(o, q, r)
	local R = o.R
	o:De("Neon"):Bola(q, r * 0.97, r * 0.97, r * 0.97, function(_, y)
		return if sin(y * 9) > 0.2 then cor("#FFC02E") else cor("#FF7A1F")
	end, { U = o:N(16, 10), V = o:N(10, 6) })
	local U, V = o:N(11, 8), o:N(7, 5)
	local g = {}
	for i = 0, U do
		g[i] = {}
		for j = 0, V do
			local k = i % U
			local la = (j / V - 0.5) * pi + (if j > 0 and j < V then 0.16 * sin(k * 2.7 + j * 1.9) else 0)
			local lo = (k + 0.5 * (j % 2)) / U * 2 * pi + 0.2 * sin(k * 1.7 + j * 3.1)
			local rr = r * (1 + 0.06 * sin(k * 3.3 + j * 2.1))
			g[i][j] = por(q, cos(la) * sin(lo) * rr, sin(la) * rr, cos(la) * cos(lo) * rr)
		end
	end
	for i = 0, U - 1 do
		for j = 0, V - 1 do
			local c = varia(cor(if (i + j) % 3 == 0 then "#5A3A40" else "#40282F"), R(), R(), 0.12)
			o:De("Basalt"):Ladrilho(g[i][j], g[i + 1][j], g[i + 1][j + 1], g[i][j + 1], r * 0.1, 0.17, c)
		end
	end
	for i = 1, o:N(7, 4) do -- espinhos de rocha
		local d = Obra.Espiral(i, 7, 0.9)
		local dir = q[2] * d.x + q[3] * d.y + q[4] * d.z
		o:De("Basalt"):Cone(q[1] + dir * (r * 0.96), dir, r * 0.24, r * 0.5, cor("#40282F"), cor("#7A4A48"), 5, vec(R() - 0.5, R() - 0.5, R() - 0.5) * r * 0.2)
	end
end
T.treino8 = function(o)
	local R = o.R
	o:Usar("pocalava", Em(-6, 0.12, -6.6), 0.3)
	for i = 0, 12 do
		local a = i / 13 * 2 * pi
		local s = 0.75 + R() * 0.5
		o:Rocha("Basalt", vec(-6 + sin(a) * 3.1, 0.35, -6.6 + cos(a) * 3.1), s, s * (0.9 + R() * 0.7), s, cor(if i % 2 == 0 then "#4A3238" else "#3A262C"), nil, 0.2)
	end
	for i, a in { 0.5, 2.2, 4.4 } do
		o:De("Basalt"):Cristal(vec(-6 + sin(a) * 3.3, 0, -6.6 + cos(a) * 3.3), vec(sin(a) * 0.3, 1, cos(a) * 0.3), 0.55, 2.6 + i * 0.5, cor("#5A3A44"), 6, R)
	end
	-- fornalha de pedra: quatro paredes, boca acesa, coifa e chaminé
	local c0, c1 = cor("#7A4F50"), cor("#54363B")
	local lados = { { Em(3.5, 0, -5.8), 4.6 }, { Em(8.1, 0, -5.8, 0, 90, 0), 4 }, { Em(8.1, 0, -9.8, 0, 180, 0), 4.6 }, { Em(3.5, 0, -9.8, 0, -90, 0), 4 } }
	for i, l in lados do
		o:Alvenaria("Basalt", l[1], l[2], 6.2, c0, c1, { Fora = 0.3, Alt = { 0.8, 1.3 }, Larg = { 0.9, 1.7 }, Folga = 0.07, Buraco = if i == 1 then function(x0, x1, y0, y1)
			return x1 > 1.1 and x0 < 3.5 and y1 > 0.7 and y0 < 3.2
		end else nil })
	end
	o:De("Basalt"):Caixa(Em(5.8, 3.1, -7.9), 4.3, 6.2, 3.7, tom(c1, -0.4), 0)
	o:De("Basalt"):Torno(Em(5.8, 6.2, -7.8, 0, 45, 0), { { 3.5, 0 }, { 3.3, 0.5 }, { 1.7, 2.2 }, { 1.5, 5 }, { 1.95, 5.1 }, { 1.95, 5.7 }, { 1.3, 5.7 }, { 1.2, 5 } }, 4, function(t)
		return varia(tom(c1, 0.1 * sin(t * 14)), R(), R(), 0.12)
	end)
	o:De("Neon"):Caixa(Em(5.8, 1.9, -5.95), 2.3, 2.3, 0.3, cor("#FF7A1F"), 0)
	o:De("Neon"):Caixa(Em(5.8, 11.5, -7.8), 1.3, 0.2, 1.3, cor("#FF7A1F"), 0)
	chama(o, vec(5.8, 0.8, -5.6), 0.72, "#FF7A1F", "#FFE34D")
	for i = -2, 2 do -- grelha
		o:De("Metal"):Tubo({ vec(5.8 + i * 0.5, 0.6, -5.35), vec(5.8 + i * 0.5, 1.2, -5.35) }, 0.08, cor(FERRO), { Lados = 5 })
	end
	o:De("Metal"):Caixa(Em(5.8, 1.2, -5.35), 2.9, 0.14, 0.2, cor(FERRO), 0.03)
	o:De("Metal"):Caixa(Em(5.8, 3.55, -5.5), 3.5, 0.5, 0.5, cor("#8E99AF"), 0.08)
	for _, s in { -1, 1 } do
		o:Prego(vec(5.8 + s * 1.4, 3.55, -5.25), Z, 0.13)
	end
	-- bigorna no toco com a espada em brasa
	local b = Em(6.7, 0, -2, 0, 16, 0)
	o:Tronco("Wood", { por(b, 0, 0, 0), por(b, 0, 0.8, 0), por(b, 0, 1.5, 0) }, function(t)
		return 1.05 - 0.1 * t
	end, cor("#8A5430"), { Lados = o:N(14, 9), Miolo = cor("#E9B87A") })
	local aco = cor("#6E7A94")
	o:De("Metal"):Talha({ por(b, -0.9, 1.5, -0.6), por(b, 0.9, 1.5, -0.6), por(b, 0.9, 1.5, 0.6), por(b, -0.9, 1.5, 0.6), por(b, -0.5, 2.1, -0.4), por(b, 0.5, 2.1, -0.4), por(b, 0.5, 2.1, 0.4), por(b, -0.5, 2.1, 0.4) }, 0.06, aco)
	o:De("Metal"):Caixa(No(b, 0.1, 2.5, 0), 2.6, 0.84, 1.3, tom(aco, 0.1), 0.08)
	o:De("Metal"):Cone(por(b, -1.2, 2.62, 0), -b[2] + b[3] * 0.08, 0.42, 1.5, aco, tom(aco, 0.25), 9)
	local e = No(b, 0.3, 3.02, 0, 0, 78, 0)
	o:De("Neon"):Recorte(No(e, 0, 0, 0, -90, 0, 0), { { -0.24, -1.4 }, { 0.24, -1.4 }, { 0.3, 1.4 }, { 0, 2.2 }, { -0.3, 1.4 } }, 0.14, cor("#FF9A2E"), { Chanfro = 0.05 })
	o:De("Foil"):Caixa(No(e, 0, 0, 1.5), 1.5, 0.26, 0.26, cor(OURO), 0.06)
	o:De("Leather"):Tubo({ por(e, 0, 0, 1.6), por(e, 0, 0, 2.6) }, 0.14, cor("#7A3A2A"), { Lados = 7, Fecha = true })
	o:De("Foil"):Bola(No(e, 0, 0, 2.75), 0.24, 0.24, 0.24, cor(OURO), { U = 10, V = 7 })
	-- martelo encostado e balde de têmpera
	cabo(o, vec(4.9, 0.3, -2.9), vec(5.6, 2.6, -2.4), 0.13, "#B5753F")
	o:De("Metal"):Caixa(Em(5.65, 2.8, -2.36, 0, 30, -16), 1.5, 0.66, 0.66, cor("#8E99AF"), 0.12)
	o:Usar("barril", Em(7.2, 0, 1.2), 0.5, { C = { "#7A4A34", "#3A3540" } })
	-- lava rachando o chão
	for i, q in { { -6.8, -2, 20 }, { -5.8, -1, 70 }, { -7.2, 0.4, -10 }, { 6, -4.2, 40 }, { 4.6, 0.6, 100 } } do
		local e2 = Em(q[1], 0.05, q[2], -90, q[3], 0)
		local larg = 0.16 + (i % 2) * 0.05
		local pts = {}
		for k = 0, 5 do
			pts[k + 1] = { k * 0.5 - 1.2, 0.26 * sin(k * 2.2 + i) }
		end
		for k = 1, 5 do
			local a, c = pts[k], pts[k + 1]
			local w0, w1 = larg * (1 - abs(k - 3) / 4), larg * (1 - abs(k - 2) / 4)
			o:De("Neon"):Quad(por(e2, a[1], a[2] - w0, 0), por(e2, c[1], c[2] - w1, 0), por(e2, c[1], c[2] + w1, 0), por(e2, a[1], a[2] + w0, 0), cor(if k % 2 == 0 then "#FF7A1F" else "#FFB02E"))
		end
	end
end
T.carga8 = function(o)
	o:De("Metal"):Tubo({ vec(-5, 0, 0), vec(0, 0, 0), vec(5, 0, 0) }, 0.34, cor("#5A6480"), { Lados = 8 })
	for i = -3, 3 do
		o:De("Metal"):Torno(Em(i * 0.52, 0, 0, 0, 0, 90), { { 0.34, -0.1 }, { 0.46, -0.06 }, { 0.46, 0.06 }, { 0.34, 0.1 } }, 8, cor(if i % 2 == 0 then "#8E99AF" else "#3B4152"))
	end
	for _, s in { -1, 1 } do
		o:De("Metal"):Torno(Em(2.1 * s, 0, 0, 0, 0, -90 * s), { { 0.34, 0 }, { 0.9, 0.1 }, { 0.8, 0.4 }, { 0.34, 0.5 } }, 8, cor("#8E99AF"))
		magma(o, Em(4.3 * s, 0, 0, s * 20, s * 40, 14), 2.15)
		chama(o, vec(4.3 * s, 1.95, 0), 0.7, "#FF7A1F", "#FFD23F")
	end
end

----------------------------------------------------------------------------------------------------------- 9. templo de poseidon
-- concha aberta com pérola: leques de gomos
local function vieira(o, q, r, c0, c1)
	local nu, nv = o:N(28, 14), o:N(8, 5)
	local function P(i, j, fora)
		local u, v = i / nu * 2 - 1, j / nv
		local gomo = abs(sin(u * pi * 4.5))
		local a = u * 1.25
		local rr = r * v * (1 + 0.05 * gomo * v) * (1 - 0.1 * abs(u) ^ 3)
		return por(q, sin(a) * rr, cos(a) * rr, -(sin(v * pi * 0.62) * r * 0.34 * (1 - 0.35 * abs(u))) - gomo * 0.05 * r * v + (if fora then -0.05 * r else 0))
	end
	local m = o:De("SmoothPlastic")
	for i = 0, nu - 1 do
		for j = 0, nv - 1 do
			local c = mistura(c0, c1, j / nv)
			c = tom(c, 0.1 * abs(sin((i + 0.5) / nu * 2 * pi * 4.5)) - 0.06)
			m:Quad(P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1), c)
			m:Quad(P(i, j + 1, true), P(i + 1, j + 1, true), P(i + 1, j, true), P(i, j, true), tom(c1, -0.16))
		end
		m:Quad(P(i + 1, nv), P(i, nv), P(i, nv, true), P(i + 1, nv, true), tom(c1, 0.2))
	end
end
T.treino9 = function(o)
	local R = o.R
	local marf, ouro = cor("#FFF6E6"), cor(OURO)
	for i, q in { { -6.8, -8.2, 0.42 }, { 6.8, -8.2, 0.42 }, { -7.5, -2, 0.27 }, { 7.5, -2, 0.32 } } do
		o:Usar("coluna", Em(q[1], 0, q[2], 0, i * 70, 0), q[3], { Q = if i < 3 then nil else 1 })
		if i > 2 then
			-- braseiro de fogo do mar
			local y = 22 * q[3] + 0.2
			o:De("Foil"):Torno(Em(q[1], y, q[2]), { { 0.4, 0 }, { 0.5, 0.2 }, { 0.3, 0.4 }, { 1, 0.9 }, { 1.2, 1.3 }, { 1, 1.3 }, { 0.7, 1 } }, o:N(16, 10), ouro)
			chama(o, vec(q[1], y + 1, q[2]), 0.75, "#1FD6C8", "#B8FFF2")
		end
	end
	-- frontão com tridente
	local y = 10
	o:De("Marble"):Caixa(Em(0, y + 0.45, -8.2), 17.4, 0.9, 3, marf, 0.1)
	o:De("Foil"):Caixa(Em(0, y + 1.05, -8.2), 17.8, 0.3, 3.3, ouro, 0.08)
	for i = 0, o:N(18, 9) do
		local x = -8.2 + i / o:N(18, 9) * 16.4
		o:De("Marble"):Caixa(Em(x, y + 0.45, -6.66), 0.36, 0.7, 0.14, tom(marf, -0.08), 0.04)
	end
	o:De("Marble"):Recorte(Em(0, y + 1.2, -8.2), { { -8.4, 0 }, { 8.4, 0 }, { 0, 3.6 } }, 2.4, marf, { Chanfro = 0.1 })
	o:De("Foil"):Recorte(Em(0, y + 1.2, -6.98), { { -7, 0.3 }, { 7, 0.3 }, { 0, 3.2 } }, 0.1, cor("#23A7B8"))
	for _, s in { -1, 1 } do
		o:Viga("Foil", vec(8.7 * s, y + 1.3, -8.2), vec(0, y + 5, -8.2), 2.9, 0.34, ouro, { Veios = 0, Cima = Y })
		o:De("Foil"):Recorte(Em(8.4 * s, y + 1.9, -7.4), { { -0.5, -0.4 }, { 0.5, -0.4 }, { 0.75, 0.4 }, { 0, 1.2 }, { -0.75, 0.4 } }, 0.4, ouro, { Chanfro = 0.1 })
	end
	o:Tridente(Em(0, y + 1.5, -6.8), 0.46)
	-- concha com pérola no pedestal
	o:De("Marble"):Torno(Em(0, 0, -8), { { 3, 0 }, { 3, 0.4 }, { 2.7, 0.5 }, { 2.6, 0.9 }, { 2.8, 1 }, { 2.8, 1.3 }, { 0, 1.3 } }, o:N(28, 14), marf)
	o:De("Glass0.2"):Torno(Em(0, 1.3, -8), { { 2.6, 0 }, { 2, 0.1 }, { 1, 0.02 }, { 0, 0.08 } }, o:N(24, 12), cor("#3FD8F0"))
	vieira(o, Em(0, 1.6, -9.1, -8, 0, 0), 3.4, cor("#FFF3F7"), cor("#FF9CC4"))
	vieira(o, Em(0, 1.7, -9.1, 78, 0, 0), 3, cor("#FFF3F7"), cor("#FF9CC4"))
	o:De("Glass0"):Bola(Em(0, 2.7, -7.7), 0.95, 0.95, 0.95, function(x, ny)
		return mistura(cor("#E8DCF8"), cor("#FFFFFF"), 0.5 + ny * 0.5 + x * 0.1)
	end, { U = o:N(24, 14), V = o:N(16, 9) })
	-- ânfora, moedas e corais
	o:De("ClayRoofTiles"):Torno(Em(-5.6, 0, 0.6), { { 0, 0 }, { 0.5, 0 }, { 0.6, 0.2 }, { 1.05, 1.2 }, { 0.98, 2 }, { 0.5, 2.6 }, { 0.42, 3 }, { 0.66, 3.2 }, { 0.6, 3.3 }, { 0.36, 3.1 } }, o:N(20, 12), function(t)
		return if t > 0.3 and t < 0.5 then cor("#23407A") elseif t > 0.62 and t < 0.7 then cor("#FFF1D6") else cor("#D8703E")
	end)
	for _, s in { -1, 1 } do
		o:De("ClayRoofTiles"):Tubo(Malha.Suave({ vec(-5.6 + 0.42 * s, 2.95, 0.6), vec(-5.6 + 1.05 * s, 2.8, 0.6), vec(-5.6 + 0.92 * s, 1.95, 0.6) }, 4), 0.1, cor("#D8703E"), { Lados = 6 })
	end
	o:Usar("moedas", Em(-7.4, 0, 1.6), 0.9)
	o:Usar("moedas", Em(6, 0, 1), 1.1, { V = 2 })
	o:Usar("tubos", Em(7.6, 0, 1.2), 0.22)
	for i = 1, o:N(9, 4) do
		local a = R() * 6.28
		o:Usar("concha", Em((if i % 2 == 0 then -1 else 1) * (5.2 + R() * 2.4), 0.02, -5 + R() * 2.4, 0, a * 57, 0), 0.5, { V = i % 3 + 1, Q = 1 })
	end
end
T.carga9 = function(o)
	local ouro = cor(OURO)
	o:De("Foil"):Tubo({ vec(-5, 0, 0), vec(0, 0, 0), vec(5, 0, 0) }, 0.3, ouro, { Lados = o:N(12, 8) })
	for i = -4, 4 do
		o:De("Foil"):Torno(Em(i * 0.44, 0, 0, 0, 0, 90), { { 0.3, -0.12 }, { 0.44, -0.04 }, { 0.44, 0.04 }, { 0.3, 0.12 } }, o:N(12, 8), if i % 2 == 0 then cor("#1FA99A") else tom(ouro, 0.2))
	end
	for _, s in { -1, 1 } do
		-- serpente do mar enrolada na haste
		local pts = {}
		local n = o:N(34, 16)
		for i = 0, n do
			local t = i / n
			local a = t * 2 * pi * 2.6
			pts[i + 1] = vec(s * (2.3 + t * 2.5), cos(a) * (0.62 - 0.1 * t), sin(a) * (0.62 - 0.1 * t))
		end
		o:De("SmoothPlastic"):Tubo(pts, function(t)
			return 0.22 * sin(max(0.12, min(1, t * 1.15)) * pi) ^ 0.5
		end, function(t)
			return if floor(t * n) % 3 == 0 then cor("#7AF5DE") else cor("#1FB8A6")
		end, { Lados = o:N(8, 6) })
		o:Tridente(Em(4.8 * s, 0, 0, 0, 0, -90 * s), 0.98)
	end
end

----------------------------------------------------------------------------------------------------------- 10. câmara gravitacional
T.treino10 = function(o)
	local roxo, luz, ciano = cor("#2C2158"), cor("#B98CFF"), cor("#5CF0FF")
	local n = o:N(48, 24)
	-- plataforma em anéis
	for i, a in { { 7, 5.6, 0.34 }, { 5.2, 3.4, 0.28 }, { 3, 1.2, 0.34 } } do
		o:De("Metal"):Torno(Em(0, 0, 0), { { a[1], 0.05 }, { a[1], a[3] * 0.7 }, { a[1] - 0.12, a[3] }, { a[2] + 0.12, a[3] }, { a[2], a[3] * 0.7 }, { a[2], 0.05 } }, n, function(_, ang)
			return tom(roxo, if floor(ang * n / 3) % 2 == 0 then 0.1 else 0.02)
		end)
		o:De("Neon"):Torno(Em(0, 0, 0), { { a[2], 0.16 }, { a[2] - 0.4, 0.16 } }, n, if i % 2 == 0 then ciano else luz)
	end
	for i = 0, 11 do
		o:De("Neon"):Recorte(No(Em(0, 0.36, 0, 0, i * 30, 0), 0, 0, -6.3, -90, 0, 0), { { -0.16, -0.4 }, { 0.16, -0.4 }, { 0, 0.4 } }, 0.05, ciano, { SemFundo = true })
	end
	-- quatro garras que seguram o anel
	for i = 0, 3 do
		local q = Em(0, 0, 0, 0, 45 + i * 90, 0)
		o:De("Metal"):Torno(No(q, 0, 0, 9), { { 1.9, 0 }, { 1.9, 0.5 }, { 1.5, 0.9 }, { 1.3, 1.6 }, { 0.8, 1.9 } }, 6, tom(roxo, 0.14))
		local pts = Malha.Suave({ por(q, 0, 1.4, 9), por(q, 0, 4, 10), por(q, 0, 7.4, 10), por(q, 0, 10.4, 9.4) }, 5)
		o:De("Metal"):Tubo(pts, function(t)
			return 0.92 - 0.42 * t
		end, function(_, a)
			return tom(roxo, if floor(a * 6) % 2 == 0 then 0.16 else 0)
		end, { Lados = 6, Achata = 0.75, Cima = q[4], Fecha = true })
		for _, s in { -1, 1 } do
			local fio = {}
			for k, p in pts do
				fio[k] = p - q[4] * (0.62 - 0.2 * (k / #pts)) + q[2] * (s * 0.24)
			end
			o:De("Neon"):Tubo(fio, 0.09, if s > 0 then luz else ciano, { Lados = 5 })
		end
		for k = 1, 3 do
			local p = pts[k * 5]
			o:De("Foil"):Torno(Malha.Apoiar(p, pts[k * 5 + 1] - p), { { 0.9 - k * 0.1, -0.16 }, { 1.06 - k * 0.1, 0 }, { 0.9 - k * 0.1, 0.16 } }, 6, cor("#8E7CD8"))
		end
		o:De("Neon"):Cristal(por(q, 0, 11.2, 9.2), Y, 0.5, 1.5, ciano, 6)
		o:De("Neon"):Cristal(por(q, 0, 11.2, 9.2), -Y, 0.5, 0.8, ciano, 6)
	end
	-- anel de energia
	o:De("Metal"):Toro(Em(0, 11, 0), 8.8, 0.3, o:N(60, 30), 6, function(v)
		return tom(roxo, if floor(v * 24) % 2 == 0 then 0.3 else 0.1)
	end)
	o:De("Neon"):Toro(Em(0, 11, 0), 8.36, 0.12, o:N(60, 30), 5, ciano)
	o:De("Neon"):Toro(Em(0, 11.36, 0), 8.8, 0.09, o:N(60, 30), 5, luz)
	for i = 0, 11 do
		local e = No(Em(0, 11, 0, 0, i * 30, 0), 0, 0, 8.8)
		o:De("Foil"):Caixa(e, 0.7, 0.9, 0.9, cor("#8E7CD8"), 0.16)
	end
	-- asteroides presos no campo
	for i, q in { { -7.6, 4.2, -4, 2.2 }, { 7.8, 5.6, -3, 2.5 }, { -7, 7.8, 0.6, 1.7 }, { 7.4, 2.7, 0.4, 1.6 }, { -4.4, 9, -6, 1.3 } } do
		o:Usar("asteroide", Em(q[1], q[2], q[3], i * 30, i * 50, 0), q[4], { V = i })
	end
	-- painel de controle com holograma
	local p = Em(-6.4, 0, 3.4, 0, 130, 0)
	o:De("Metal"):Torno(p, { { 0.9, 0 }, { 0.7, 0.3 }, { 0.36, 0.6 }, { 0.36, 2.2 }, { 0.6, 2.4 } }, 8, tom(roxo, 0.2))
	o:De("Metal"):Caixa(No(p, 0, 2.7, 0, -26, 0, 0), 2.6, 0.3, 1.6, tom(roxo, 0.12), 0.08)
	for i = 0, 7 do
		o:De("Neon"):Caixa(No(No(p, 0, 2.7, 0, -26, 0, 0), -0.95 + (i % 4) * 0.62, 0.18, -0.3 + floor(i / 4) * 0.6), 0.4, 0.08, 0.36, cor(({ "#5CF0FF", "#FF5AD0", "#FFD84A", "#7DFF6A" })[i % 4 + 1]), 0.03)
	end
	o:De("Neon"):Toro(No(p, 0, 4.2, 0, 20, 0, 0), 0.8, 0.05, 24, 4, ciano)
	o:De("Glass0.45"):Bola(No(p, 0, 4.2, 0), 0.56, 0.56, 0.56, ciano, { U = 12, V = 8 })
end
T.carga10 = function(o)
	local ciano, luz = cor("#5CF0FF"), cor("#EDE6FF")
	o:De("Neon"):Tubo({ vec(-4, 0, 0), vec(4, 0, 0) }, 0.22, luz, { Lados = 8 })
	for _, k in { 0, pi } do -- duas fitas de energia trançadas
		local pts = {}
		local n = o:N(40, 20)
		for i = 0, n do
			local a = i / n * 2 * pi * 3 + k
			pts[i + 1] = vec(-3 + i / n * 6, sin(a) * 0.5, cos(a) * 0.5)
		end
		o:De("Neon"):Tubo(pts, 0.09, if k == 0 then ciano else cor("#B98CFF"), { Lados = 5 })
	end
	o:Usar("planeta", Em(-5, 0, 0, 0, 20, 0), 5.2, { V = 1, C = { "#FF7A4A", "#FFD98A" } })
	o:Usar("planeta", Em(5, 0, 0, 0, -30, 0), 4.4, { V = 3, C = { "#3F7BFF", "#A8F0FF" } })
	o:Usar("estrelinha", Em(0, 2.2, 0), 0.3)
end

return T
