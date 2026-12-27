--!native
--!nonstrict
-- Aves: do pintinho ao quetzal. Corpo em plumas, asas em camadas, bicos, cristas e caudas em leque.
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

-- BICOS ---------------------------------------------------------------------------------------------------------------------------------
-- p = onde nasce, k = escala
local function bico(e, d, p: vector, k: number)
	local c = cor(d.bico or "#FFA62B")
	local M = e:M()
	local tipo = d.bicoTipo
	local function parte(est, corFn, o)
		local r = {}
		for i, q in est do
			r[i] = { 0, p.y + q[1] * k, p.z + q[2] * k, q[3] * k, q[4] * k, q[5] * k, q[6] or 2.2 }
		end
		local f = Forma.Nova(r, { Capa0 = 0.4, Capa1 = 0.1 })
		f:Lisa(M, e:N(12, 5), e:N(14, 6), corFn, 0, { Facetas = e.Q < 2 })
		return f
	end
	local function degrade(base, ponta)
		return function(q, n)
			local t = suave(p.z - 0.2 * k, p.z - 0.95 * k, q.z)
			return tom(mist(base, ponta, t), n.y * 0.09 + (if floor(q.z / k * 9) % 2 == 0 then 0.03 else -0.02))
		end
	end
	if tipo == "gancho" then
		-- arara, papagaio, grifo: bico curvo e forte
		parte({ { -0.62, -0.62, 0.05, 0.09, 0.05 }, { -0.36, -0.74, 0.12, 0.13, 0.11 }, { -0.06, -0.6, 0.2, 0.22, 0.17 }, { 0.1, -0.3, 0.27, 0.3, 0.2 }, { 0.1, 0.05, 0.3, 0.3, 0.24 } }, degrade(c, tom(c, -0.3)))
		parte({ { -0.34, -0.42, 0.1, 0.05, 0.08 }, { -0.3, -0.18, 0.17, 0.08, 0.13 }, { -0.22, 0.06, 0.2, 0.1, 0.14 } }, function(_, n)
			return tom(c, -0.42 + n.y * 0.08)
		end)
		for _, l in { 1, -1 } do
			M:Bola({ vec(0.2 * k * l, p.y + 0.16 * k, p.z - 0.26 * k), X, Y, Z }, 0.05 * k, 0.045 * k, 0.06 * k, tom(c, -0.65), { U = 8, V = 5 })
		end
	elseif tipo == "longo" then
		-- albatroz: comprido, com a ponta virada
		local ponta = cor(d.pontaBico or "#FF8A5C")
		parte({ { -0.24, -1.42, 0.05, 0.05, 0.08 }, { -0.08, -1.36, 0.1, 0.1, 0.08 }, { -0.03, -1.05, 0.12, 0.1, 0.06 }, { 0, -0.6, 0.15, 0.13, 0.07 }, { 0.02, -0.15, 0.2, 0.2, 0.1 }, { 0.02, 0.08, 0.22, 0.22, 0.12 } }, function(q, n)
			return tom(if q.z < p.z - 1.0 * k then ponta else c, n.y * 0.08)
		end)
		parte({ { -0.14, -1.2, 0.06, 0.03, 0.05 }, { -0.13, -0.7, 0.11, 0.05, 0.07 }, { -0.14, 0.05, 0.17, 0.07, 0.1 } }, function(_, n)
			return tom(c, -0.16 + n.y * 0.08)
		end)
	elseif tipo == "coruja" then
		parte({ { -0.42, -0.26, 0.04, 0.06, 0.03 }, { -0.2, -0.32, 0.1, 0.12, 0.08 }, { 0.04, -0.2, 0.14, 0.18, 0.13 }, { 0.14, 0.04, 0.14, 0.16, 0.16 } }, degrade(c, tom(c, -0.35)))
	else
		-- bico curto de galinha, aberto num meio sorriso
		parte({ { -0.13, -0.62, 0.05, 0.05, 0.03 }, { -0.02, -0.5, 0.13, 0.12, 0.05 }, { 0.05, -0.22, 0.23, 0.2, 0.08 }, { 0.06, 0.06, 0.28, 0.25, 0.1 } }, degrade(c, tom(c, 0.15)))
		parte({ { -0.2, -0.44, 0.05, 0.03, 0.04 }, { -0.16, -0.2, 0.16, 0.05, 0.1 }, { -0.12, 0.06, 0.22, 0.08, 0.13 } }, function(_, n)
			return tom(c, -0.2 + n.y * 0.08)
		end)
		for _, l in { 1, -1 } do
			M:Bola({ vec(0.13 * k * l, p.y + 0.14 * k, p.z - 0.3 * k), X, Y, Z }, 0.03 * k, 0.025 * k, 0.045 * k, tom(c, -0.6), { U = 8, V = 5 })
		end
	end
end

-- crista de galinha: gomos carnudos
local function crista(e, base, n: number, k: number, c)
	for i = 0, n - 1 do
		local t = i / (n - 1)
		local p, tg = base(t)
		local h = k * (0.42 + 0.34 * sin((t * 0.85 + 0.12) * pi))
		e:M("Leather"):Tubo({ p - Y * 0.12 * k, p + vec(0, h * 0.5, 0) + tg * 0.05 * k, p + vec(0, h * 0.88, 0) + tg * 0.14 * k, p + vec(0, h, 0) + tg * 0.2 * k }, function(u)
			return k * (0.1 + 0.06 * sin(u * pi))
		end, function(u, a, j)
			return tom(c, u * 0.18 + ((floor(a * 9) + j) % 2) * 0.06 - 0.04)
		end, { Lados = e:N(10, 5), Achata = 0.62, Bico = 0.07 * k, Cima = Z })
	end
end

-- pés de três dedos com garras
local function pes(e, d, x: number, y: number, z: number, chao: number, k: number)
	local c = cor(d.pes or d.bico or "#FFA62B")
	local M = e:M("Leather")
	for i, l in { 1, -1 } do
		e:Abrir(if l == 1 then "PataDF" else "PataEF", vec(x * l, y, z), function()
			local h = y - chao
			local tornozelo = vec(0, -h + 0.13 * k, 0.05)
			if h > 0.25 then
				M = e:M("Leather")
				M:Tubo(Malha.Suave({ vec(0, 0.15, 0.05), vec(0.02 * l, -h * 0.45, 0.16 * k), tornozelo }, 4), function(t)
					return 0.1 * k * (1.15 - 0.35 * t)
				end, function(t, a, j)
					return tom(c, (j % 2) * 0.1 - 0.05)
				end, { Gomos = true, Lados = e:N(8, 4), Abre = 1.08 })
			end
			for _, a in { -34, 0, 34, 180 } do
				local s = rad(a)
				local comp = if a == 180 then 0.34 else 0.62
				local f = vec(sin(s), 0, -cos(s))
				local p1 = tornozelo + f * 0.05 * k
				local p2 = vec(0, -h + 0.07 * k, 0.05) + f * comp * 0.55 * k
				local p3 = vec(0, -h + 0.05 * k, 0.05) + f * comp * k
				M:Tubo(Malha.Suave({ p1, p2, p3 }, e:N(4, 2)), function(t)
					return k * (0.088 - 0.03 * t)
				end, function(t, _, j)
					return tom(c, (j % 2) * 0.12 - 0.04)
				end, { Gomos = true, Lados = e:N(8, 4), Abre = 1.1 })
				if e.Q >= 1 then
					M:Cone(p3 - f * 0.02, unit(f - Y * 0.15), 0.055 * k, 0.2 * k, cor("#4A3A30"), cor("#8A7A6A"), 6, vec(0, -0.04 * k, 0))
				end
			end
		end)
	end
end

local T = {}

function T.ave(e, d)
	local c1, c2, c3 = cor(d.c1), cor(d.c2), cor(d.c3)
	local empe = d.empe
	local filhote = d.asaCurta and not empe
	local grifo = d.cab ~= nil
	local pes0 = d.pescoco or 0
	local rnd = e.rnd
	local seed = string.byte(d.c1, 3) * 0.7
	-- CORPO
	local est
	if empe then
		est = { { 0, 1.2, -0.02, 0.6, 0.6, 0.62 }, { 0, 0.72, 0.02, 0.9, 0.84, 0.92 }, { 0, 0, 0.05, 1.14, 0.98, 1.14 }, { 0, -0.72, 0.08, 1.06, 0.95, 1.02 }, { 0, -1.22, 0.12, 0.7, 0.7, 0.66 } }
	elseif filhote then
		est = { { 0, 0.34, -0.95, 0.66, 0.62, 0.66 }, { 0, 0.1, -0.5, 1.0, 0.92, 0.98 }, { 0, 0, 0.1, 1.1, 0.96, 1.02 }, { 0, 0.12, 0.72, 0.8, 0.72, 0.76 }, { 0, 0.32, 1.12, 0.32, 0.3, 0.32 } }
	else
		est = { { 0, 0.48, -1.05, 0.52, 0.52, 0.6 }, { 0, 0.16, -0.7, 0.86, 0.82, 0.92 }, { 0, 0, 0, 1.02, 0.86, 1.02 }, { 0, 0.1, 0.72, 0.8, 0.66, 0.78 }, { 0, 0.3, 1.36, 0.42, 0.36, 0.38 } }
	end
	local corpo = Forma.Nova(est, { Capa0 = 0.4, Capa1 = 0.6, Cima = if empe then Z else Y })
	e.Corpo = corpo
	local peito = cor(d.peito or d.c2)
	local function pinta(p, n, s, f)
		local g = ruido(p.x * 1.5 + seed, p.y * 1.5, p.z * 1.5)
		local k = if empe then suave(0.02, -0.4, n.z + g * 0.3) else suave(0, -0.6, n.y + n.z * 0.35 + g * 0.35)
		local c = mist(c1, peito, k)
		if not empe and n.y > 0.35 then
			c = mist(c, tom(c1, -0.18), suave(0.35, 1, n.y + g * 0.5) * 0.5)
		end
		if d.asa2 and k < 0.4 and g > 0.3 then
			c = mist(c, cor(d.asa2), 0.35)
		end
		return c
	end
	local passoP = if filhote then 0.2 else 0.23
	if filhote then
		e:Cobrir(corpo, "pelo", passoP, pinta, { Comp = 1.8, Larg = 1.2, Cai = 0.15, Ergue = 0.2, Alt = 0.28, Var = 0.08, Bagunca = 0.3 })
	else
		e:Cobrir(corpo, "plumas", passoP, pinta, { Mat = "Fabric", Pontuda = d.pescoco ~= nil or d.lequeT ~= nil })
	end
	-- PESCOÇO E CABEÇA
	local base = if empe then vec(0, 1.32, -0.02) elseif filhote then vec(0, 0.62, -0.95) else vec(0, 0.62 + pes0 * 0.35, -1.08)
	local k = (if empe then 0.98 elseif filhote then 1.02 else 0.84) * (if d.olhosGrandes then 1.12 else 1)
	local cab = cor(d.cab or d.c1)
	local face = d.face and cor(d.face)
	e:Abrir("Cabeca", base, function()
		local alto = pes0 * 1.15 + (if empe then 0 else 0.42)
		local cc = vec(0, alto + 0.25 * k, if empe then -0.05 else -0.1 - pes0 * 0.18)
		if not empe then
			local pesc = Forma.Nova({ { 0, -0.35, 0.3, 0.6, 0.62, 0.62 }, { 0, alto * 0.35, 0.05, 0.48, 0.5, 0.5 }, { 0, cc.y - 0.1, cc.z + 0.05, 0.42, 0.44, 0.44 } }, { Cima = Z, Capa0 = 0.2, Capa1 = 0.2 })
			e:Cobrir(pesc, if filhote then "pelo" else "plumas", 0.19, function(p, n)
				return if grifo then cab else mist(c1, if d.topete and d.leque then cor(d.topete) else tom(c1, 0.1), suave(0, alto, p.y) * 0.5)
			end, if filhote then { Comp = 1.8, Larg = 1.2, Ergue = 0.2, Alt = 0.28 } else { Mat = "Fabric", De = 0.05, Ate = 1 })
		end
		local r = 0.72 * k
		local cr = Forma.Nova({ { 0, cc.y - 0.06 * k, cc.z - 0.62 * k, 0.4 * k, 0.36 * k, 0.36 * k }, { 0, cc.y, cc.z - 0.38 * k, 0.62 * k, 0.58 * k, 0.56 * k }, { 0, cc.y + 0.05 * k, cc.z, 0.72 * k, 0.7 * k, 0.66 * k }, { 0, cc.y, cc.z + 0.4 * k, 0.56 * k, 0.54 * k, 0.56 * k } })
		local function pele(p, n, s, f)
			if face then
				-- máscara clara em volta dos olhos
				local dx, dy = abs(p.x) - 0.36 * k, p.y - cc.y
				if s < 0.52 and dx * dx * 1.2 + dy * dy < (0.4 * k) ^ 2 then
					return face
				end
			end
			if empe and not d.olhosGrandes then
				return if s < 0.42 and n.y < 0.45 and abs(p.x) > 0.12 * k then (face or c2) else cab
			end
			return mist(cab, tom(cab, 0.12), suave(-0.2, -0.8, n.y))
		end
		if filhote then
			e:Cobrir(cr, "pelo", 0.17 * k, pele, { Comp = 1.7, Larg = 1.15, Cai = 0.05, Ergue = 0.18, Alt = 0.26, Var = 0.07, Bagunca = 0.3 })
		else
			e:Cobrir(cr, "plumas", 0.155 * k, pele, { Mat = "Fabric", Comp = 1.9 })
		end
		if d.olhosGrandes then
			-- discos do rosto da coruja: anéis de peninhas em volta de cada olho
			for _, l in { 1, -1 } do
				local c = vec(0.33 * k * l, cc.y + 0.06 * k, cc.z - 0.66 * k)
				local n = unit(vec(0.28 * l, 0.03, -1))
				local x = unit(cross(n, Y))
				local y = cross(x, n)
				for an = 3, 1, -1 do
					local m = e:N(20 + an * 2, 8)
					for i = 0, m - 1 do
						local a = (i + an * 0.5) / m * 2 * pi
						local f = x * cos(a) + y * sin(a)
						e:M("Fabric"):Escama(c + f * (0.13 + an * 0.055) * k + n * (0.02 * (3 - an)) * k, unit(f + n * 0.18), n, 0.2 * k, 0.13 * k, 0.03 * k, tom(face or c2, -0.05 * an), if an == 3 then tom(c1, -0.2) else tom(face or c2, 0.1))
					end
				end
				e:Olho(c + n * 0.02 * k, n, 0.27 * k, { Iris = d.iris or "#E69A00", Pele = tom(c1, -0.2), Tam = 62, TamPupila = 0.52, Alto = 52, Baixo = 58, Lado = l, Inclina = 8 })
				if l == 1 then
					e.Rosto = { Junta = e.Junta, X = c.x, Y = c.y, Z = c.z, R = 0.27 * k, D = n }
				end
			end
		else
			e:OlhosEm(cr, 0.36, 0.2, (if filhote then 0.21 elseif empe then 0.19 else 0.185) * k, { Frente = 0.42, Salta = 0.5, Pele = if face then tom(face, -0.12) else tom(cab, -0.16), Tam = 56, Iris = d.iris or "#2A2028" })
		end
		bico(e, d, vec(0, cc.y - 0.1 * k, cc.z - 0.62 * k), k * (if d.bicoTipo == "gancho" then 0.98 else 0.9))
		if d.orelhas then
			for _, l in { 1, -1 } do
				e:Mecha(vec(0.4 * l * k, cc.y + 0.52 * k, cc.z - 0.18 * k), vec(0.55 * l, 1, 0.1), 9, 0.62 * k, 0.22 * k, { d.orelhas, d.c1 }, { Abre = 0.22, Raio = 0.1 * k })
			end
		end
		local topo = cc.y + 0.68 * k
		if d.crista then
			local vm = cor(d.crista)
			crista(e, function(t)
				return vec(0, topo - 0.1 * k - abs(t - 0.45) * 0.2 * k, cc.z + (-0.42 + t * 0.85) * k), Z
			end, 6, 1.05 * k, vm)
			for _, l in { 1, -1 } do -- barbela
				local p = vec(0.12 * l * k, cc.y - 0.42 * k, cc.z - 0.66 * k)
				e:M("Leather"):Tubo({ p + Y * 0.08 * k, p - Y * 0.14 * k, p - Y * 0.34 * k }, function(t)
					return k * (0.06 + 0.07 * sin(t * pi * 0.85))
				end, function(_, a, j)
					return tom(vm, ((floor(a * 9) + j) % 2) * 0.08 - 0.05)
				end, { Lados = e:N(10, 5), Achata = 0.6, Bico = 0.05 * k, Cima = Z })
			end
		elseif d.topete then
			if d.leque then
				-- coroa de hastes com contas (pavão, fênix, quetzal)
				for i = -3, 3 do
					local f = unit(vec(i * 0.17, 1, 0.12 + abs(i) * 0.05))
					local p = vec(i * 0.045 * k, topo - 0.1 * k, cc.z + 0.05 * k)
					local L = (0.72 - abs(i) * 0.05) * k
					e:M():Tubo({ p, p + f * L * 0.5 + Z * 0.02, p + f * L }, 0.022 * k, tom(cor(d.topete), -0.25), { Lados = 5 })
					e:M("Fabric"):Pena(p + f * L * 0.72, f, unit(-Z - f * dot(-Z, f)), 0.36 * k, 0.19 * k, 0.04 * k, cor(d.topete), tom(cor(d.topete), 0.3), if e.Q >= 3 then 6 else 3)
					e:M():Bola({ p + f * (L + 0.1 * k) - Z * 0.03 * k, X, Y, Z }, 0.05 * k, 0.065 * k, 0.035 * k, c3, { U = 10, V = 6 })
				end
			else
				e:Mecha(vec(0, topo - 0.12 * k, cc.z + 0.05 * k), vec(0, 0.75, 1), 15, 0.95 * k, 0.24 * k, { d.topete, tom(cor(d.topete), -0.12) }, { Abre = 0.42, Raio = 0.2 * k, Curva = -0.2 })
			end
		elseif filhote then
			e:Mecha(vec(0, topo - 0.06 * k, cc.z), vec(0, 1, 0.15), 7, 0.42 * k, 0.13 * k, { d.c1, d.c3 }, { Abre = 0.5, Raio = 0.07 * k })
		end
		e.Cabeca = { Junta = e.Junta, Topo = vec(0, topo, cc.z + 0.04 * k), R = 0.62 * k, Centro = cc - Z * 0.12 * k, Raio = 0.98 * k }
	end)
	-- ASAS
	local fechada = d.asaFechada or (d.Extra and (table.find(d.Extra, "asas") or table.find(d.Extra, "boia"))) or d.olhosGrandes or d.crista
	local a1, a2 = cor(d.asa or tom(c1, -0.08)), cor(d.asa2 or d.c3 or d.c2)
	for _, l in { 1, -1 } do
		if d.asaCurta then
			-- asinha de pinguim ou de pinto
			e:Abrir(if l == 1 then "AsaD" else "AsaE", if empe then vec(0.98 * l, 0.62, 0) else vec(0.96 * l, 0.14, 0), function()
				if empe then
					local f = Forma.Nova({ { 0, 0.1, 0, 0.16, 0.34, 0.34 }, { 0.26 * l, -0.4, 0.02, 0.13, 0.42, 0.4 }, { 0.5 * l, -1.0, 0.05, 0.1, 0.34, 0.32 }, { 0.62 * l, -1.42, 0.08, 0.05, 0.16, 0.16 } }, { Cima = Z, Capa0 = 0.4 })
					e:Cobrir(f, "plumas", 0.16, function(_, n)
						return if n.x * l < -0.2 then c2 else tom(c1, 0.04)
					end, { Mat = "Fabric" })
				else
					for cam = 0, 1 do
						for i = 0, e:N(5, 3) do
							local t = i / e:N(5, 3)
							local ff = unit(vec(0.42 * l, -0.5 + t * 0.62, 0.9 - t * 0.2))
							local n = unit(vec(l, 0.45, -0.1) - ff * dot(vec(l, 0.45, -0.1), ff))
							e:M("Fabric"):Pena(vec(0.04 * l, 0.12 - t * 0.12 + cam * 0.05, -0.28 + t * 0.12), ff, n, (0.82 - cam * 0.24) * (0.8 + 0.2 * sin(t * pi)), 0.32, -0.08, tom(a1, cam * 0.1), tom(a1, 0.12), if e.Q >= 3 then 5 else 3)
						end
					end
				end
			end)
		elseif fechada then
			-- asa recolhida: fileiras de penas ao longo do corpo
			e:Abrir(if l == 1 then "AsaD" else "AsaE", if empe then vec(0.92 * l, 0.68, 0.1) else vec(0.74 * l, 0.36, -0.52), function()
				local M = e:M("Fabric")
				local para = if empe then vec(0.1 * l, -1, 0.28) else vec(0.1 * l, -0.12, 1)
				local desce = if empe then vec(0.02 * l, 0, 1) else vec(0.16 * l, -1, 0)
				local filas = { { 6, 1.75, 0.42, 0 }, { 7, 1.15, 0.34, 0.06 }, { 8, 0.7, 0.28, 0.12 }, { 7, 0.42, 0.24, 0.17 } }
				for i, fila in filas do
					if e.Q < 2 and i % 2 == 0 then
						continue
					end
					local n = e:N(fila[1], 4)
					for j = 0, n - 1 do
						local t = j / (n - 1)
						local f = unit(para + desce * ((0.5 - t) * -0.2))
						local no = unit(vec(l, 0.18, 0) - f * dot(vec(l, 0.18, 0), f))
						local c = if i == 1 then mist(a1, a2, 0.55 + 0.45 * (1 - t)) elseif i == 2 then mist(a1, a2, 0.25) else tom(a1, (i - 2) * 0.07)
						M:Pena(desce * (t * 0.95 - 0.1) + no * (fila[4] + 0.12 * sin(t * pi)) - f * 0.1, f, no, fila[2] * (0.72 + 0.28 * sin((0.25 + t * 0.6) * pi)), fila[3] * (if e.Q >= 2 then 1 else 1.5), -0.1 * fila[2], tom(c, rnd(-0.08, 0.02)), tom(c, 0.1), if e.Q >= 3 then 7 else 3, if i == 1 then tom(a2, 0.25) else nil)
					end
				end
			end)
		else
			e:Abrir(if l == 1 then "AsaD" else "AsaE", if empe then vec(0.95 * l, 0.62, 0.12) else vec(0.76 * l, 0.42, -0.4), function()
				local fora = unit(vec(0.95 * l, 0.6, 0.28))
				local tr = vec(0.42 * l, -0.85, 0.72)
				local tras = unit(tr - fora * dot(tr, fora))
				local cima = cross(tras, fora)
				if cima.z > 0 then
					cima = -cima
				end
				local t = d.asaTam or (if empe then 0.82 else 1)
				e:Asa({ vec(0, 0, 0), fora, cima, tras }, { Comp = 2.75 * t, N = 13, Cores = { a1, mist(a1, a2, 0.3), a2 }, Ponta = if d.c3 == "#3A4454" then "#3A4454" else tom(a2, 0.2), Mat = "Fabric", Curva = 0.1 })
			end)
		end
	end
	-- CAUDA
	local rabo = if empe then vec(0, -0.95, 0.72) else vec(0, 0.34, 1.32)
	if d.leque then
		-- roda de pavão: penas compridas com olho na ponta
		e:Abrir("Cauda", rabo, function()
			local q1, q2, q3 = cor(d.leque), cor(d.leque2 or d.leque), cor(d.leque3 or d.c3)
			local tam = d.lequeT or 3.6
			local fogo = d.c1 == "#FF5A24"
			for cam = 0, if e.Q >= 1 then 2 else 0 do
				local n = e:N(19 - cam * 4, 7)
				local L = tam * (1 - cam * 0.23)
				for i = 0, n - 1 do
					local a = (i / (n - 1) - 0.5) * 2 * rad(98 - cam * 8)
					local f = unit(vec(sin(a), cos(a) * 0.96 + 0.05, 0.3 - cam * 0.02))
					local no = unit(vec(0, 0.28, -1) - f * dot(vec(0, 0.28, -1), f))
					local p = f * 0.18 - Z * (0.1 * cam)
					local c = if (i + cam) % 2 == 0 then q1 else q2
					e:M("Fabric"):Pena(p, f, no, L, L * 0.2, L * 0.1, tom(c, -0.12), c, if e.Q >= 3 then 8 else 4, tom(q2, 0.15))
					-- olho da pena: três gotas
					if e.Q >= 1 then
						local x = cross(f, no)
						local cen = p + f * L * 0.845 + no * (L * 0.1 * 0.72 + 0.045)
						for g, w in { 0.074, 0.05, 0.027 } do
							local pts = {}
							local m = e:N(14, 6)
							for j = 0, m - 1 do
								local b = j / m * 2 * pi
								pts[j + 1] = cen + no * (0.018 * g) + (x * -(sin(b)) * w + f * (cos(b) * w * 1.3 - (g - 1) * 0.008)) * L
							end
							e:M(if fogo and g == 3 then "Neon" else nil):Leque(pts, if g == 1 then c3 elseif g == 2 then q3 else (if fogo then cor("#FFF2B0") else tom(q1, 0.45)), nil, cen + no * (0.018 * g + 0.012))
						end
					end
				end
			end
		end)
	elseif d.cauda == "peixe" then
		local cc = cor(d.caudaCor or d.c3)
		e:CaudaPeixe(if empe then vec(0, -0.95, 0.5) else vec(0, 0.2, 1.05), {
			Comp = 1.35, Raio = 0.48, Sobe = 0.12, Garfo = 0.45, Passo = 0.21, LequeComp = 1.15, LequeAlt = 1.75,
			Cor = function(_, _, s)
				return mist(c1, cc, suave(0.02, 0.4, s)), tom(cc, 0.3)
			end,
			C1 = tom(cc, -0.12), C2 = tom(cc, 0.28),
		})
	elseif not filhote then
		e:Abrir("Cauda", rabo, function()
			local n = e:N(9, 5)
			for cam = 0, if e.Q >= 1 then 1 else 0 do
				for i = 0, n - 1 do
					local a = (i / (n - 1) - 0.5) * 1.15
					local f = unit(vec(sin(a), 0.16 + cam * 0.1 - (if empe then 0.6 else 0), cos(a)))
					local no = unit(Y - f * f.y)
					e:M("Fabric"):Pena(vec(sin(a) * 0.12, cam * 0.07, -0.15), f, no, (if empe then 0.7 else 1.35) - cam * 0.4, 0.34, 0.06, if cam == 0 then a1 else c1, if cam == 0 then a2 else tom(c1, 0.1), if e.Q >= 3 then 6 else 3)
				end
			end
		end)
	else
		e:Abrir("Cauda", vec(0, 0.42, 1.05), function()
			e:Mecha(vec(0, 0, 0), vec(0, 0.7, 1), 12, 0.6, 0.24, { d.c1, d.c3 }, { Abre = 0.5, Raio = 0.12 })
		end)
	end
	-- PÉS
	if not d.semPes or empe then
		if empe then
			pes(e, d, 0.46, -1.4, -0.3, -1.72, 1.02)
		else
			pes(e, d, 0.42, -0.82, 0.05, -1.75, 1)
		end
	end
	e.Dorso = if empe then vec(0, 0.7, 0.75) else vec(0, 0.85, 0)
	e.LarguraDorso = 0.55
	e.EscalaAsa = 0.95
	e.Gola = if empe then { vec(0, 1.12, 0), 0.72, 0 } else { vec(0, 0.62, -0.95), 0.6, -20 }
	e.BoiaR = if filhote then 1.42 else 1.36
	e.BoiaY = -0.42
	e.BoiaZ = 0.05
end

return T
