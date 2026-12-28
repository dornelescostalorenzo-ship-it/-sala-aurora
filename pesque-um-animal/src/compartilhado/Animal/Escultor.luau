--!native
--!nonstrict
--[[
	ESCULTOR: a mesa de trabalho onde cada animal é modelado. Guarda uma malha por junta (cabeça, cauda, asa...)
	e por material, e traz as partes que todo bicho usa: olhos, dentes, patas, chifres, barbatanas e asas.

	Convenções: o animal olha para -Z, +Y é para cima, o lado direito dele é +X.
	Q é o nível de detalhe: 3 = revelação e bestiário, 2 = perto, 1 = longe, 0 = bem longe.
]]
local Malha = require(script.Parent.Parent.Malha)
local Forma = require(script.Parent.Parent.Malha.Forma)
local Tinta = Malha.Tinta

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, abs, max, min, floor, rad = math.sin, math.cos, math.pi, math.abs, math.max, math.min, math.floor, math.rad
local tom, varia, cor = Tinta.Tom, Tinta.Varia, Tinta.De
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)
local PRETO, BRANCO = cor("#17121F"), cor("#FFFFFF")

local Escultor = {}
Escultor.__index = Escultor

function Escultor.Novo(d, q: number, semente: number)
	local raiz = { Nome = "", Malhas = {}, Quadro = { vec(0, 0, 0), X, Y, Z } }
	return setmetatable({
		D = d,
		Q = q,
		rnd = Malha.Sorteio(semente),
		Juntas = { raiz },
		Junta = raiz,
		Fx = {},
		K = 0.8, -- tamanho dos acessórios de cabeça
		Porte = 4,
		Dorso = vec(0, 1, 0),
	}, Escultor)
end

-- malha da junta atual naquele material
function Escultor:M(material: string?)
	material = material or "SmoothPlastic"
	local j = self.Junta
	local m = j.Malhas[material]
	if not m then
		m = Malha.Nova()
		j.Malhas[material] = m
	end
	return m
end

-- abre uma junta que se mexe (Cabeca, Cauda, AsaD...) e modela dentro dela
function Escultor:Abrir(nome: string, quadro, modelar)
	if type(quadro) == "vector" then
		quadro = { quadro, X, Y, Z }
	end
	local j = { Nome = nome, Pai = self.Junta, Quadro = quadro, Malhas = {}, Astro = self.Junta.Astro or nome == "Orbita" }
	table.insert(self.Juntas, j)
	local antes = self.Junta
	self.Junta = j
	modelar(self)
	self.Junta = antes
	return j
end

-- tamanho de ladrilho conforme o nível de detalhe
function Escultor:P(passo: number): number
	return passo * (if self.Q >= 3 then 1 elseif self.Q == 2 then 1.55 else 2.4)
end
function Escultor:N(n: number, minimo: number?): number
	return max(minimo or 3, floor(n * (if self.Q >= 3 then 1 elseif self.Q == 2 then 0.62 elseif self.Q == 1 then 0.42 else 0.3) + 0.5))
end

-- COBERTURA --------------------------------------------------------------------------------------------------
-- corFn(p, n, s, f) → cor [, cor da ponta]. tipo: mosaico, pelo, escamas, plumas, la, lisa
function Escultor:Cobrir(forma, tipo: string, passo: number, corFn, o)
	o = o or {}
	local q = self.Q
	local fn = if type(corFn) == "function"
		then corFn
		else (function()
			local c = cor(corFn)
			return function()
				return c
			end
		end)()
	local mat = o.Mat or (if tipo == "pelo" or tipo == "la" then "Fabric" else "SmoothPlastic")
	local M = self:M(mat)
	local fundo = o.Fundo and cor(o.Fundo)
	local function base(p, n, s, f)
		return fundo or tom(fn(p, n, s, f) or o.Buraco or PRETO, -0.3)
	end
	local aneis = math.clamp(floor(forma.Comp / (passo * 3.2)), 5, 26) -- corpo comprido (serpente) precisa de mais anéis
	if q <= 0 then
		forma:Lisa(M, max(5, floor(aneis * 0.7)), 6, function(p, n, s, f)
			return fn(p, n, s, f) or fundo or o.Buraco or PRETO
		end, 0, { Facetas = true })
		return
	elseif q == 1 then
		local rnd = self.rnd
		forma:Lisa(M, max(8, aneis), 10, function(p, n, s, f)
			return varia(fn(p, n, s, f) or fundo or o.Buraco or PRETO, rnd(), rnd(), 0.12)
		end, 0, { Facetas = true })
		return
	end
	local encolhe = passo * (if tipo == "la" then 0.25 elseif tipo == "pelo" then 0.12 else 0.06)
	if tipo ~= "lisa" and not o.SemFundo then
		forma:Lisa(if o.MatFundo then self:M(o.MatFundo) else M, if q >= 3 then 18 else 11, if q >= 3 then 16 else 11, base, encolhe)
	end
	local op = table.clone(o)
	op.Simples = q < 3
	op.SoTopo = q < 3
	op.Base = passo * (if q >= 3 then 1 else 1.12) -- o comprimento do pelo não muda com o detalhe, só a largura
	local ps = self:P(passo)
	if tipo == "mosaico" then
		forma:Mosaico(M, ps, fn, self.rnd, op)
	elseif tipo == "pelo" then
		forma:Pelo(M, ps, fn, self.rnd, op)
	elseif tipo == "escamas" then
		forma:Escamas(M, ps, fn, self.rnd, op)
	elseif tipo == "plumas" then
		forma:Plumas(M, ps, fn, self.rnd, op)
	elseif tipo == "la" then
		forma:La(M, ps, fn, self.rnd, op)
	else
		forma:Lisa(M, if q >= 3 then 26 else 14, if q >= 3 then 24 else 14, fn, 0)
	end
end

-- OLHO: globo, íris com raios, pupila, dois brilhos e pálpebras grossas ----------------------------------------------
--[[ c = centro, d = para onde olha, r = raio.
	o: Iris, Pele (cor da pálpebra), Alto (abertura da pálpebra de cima em graus), Baixo, Inclina (graus; positivo = bravo),
	Pupila ("redonda", "fenda", "barra"), Lado (1 = olho direito), Brilho (olho de luz), Tam (abertura da íris em graus), Esclera ]]
function Escultor:Olho(c: vector, d: vector, r: number, o)
	o = o or {}
	local q = self.Q
	local M = self:M(if q >= 1 then "Glass0" else nil)
	d = unit(d)
	local x = unit(cross(d, Y)) -- direita de quem está atrás do olho
	local u = cross(x, d)
	local lado = o.Lado or 1
	local iris = cor(o.Iris or "#5A3416")
	local pele = cor(o.Pele or self.D.cara or self.D.c1)
	local function S(th: number, ph: number, k: number): vector
		return c + (d * cos(th) + (x * cos(ph) + u * sin(ph)) * sin(th)) * (r * k)
	end
	-- calota com cor por anel e por fatia
	local function calota(m, t0: number, t1: number, aneis: number, fatias: number, k: number, fc, forma)
		local vi, ni, ci = {}, {}, {}
		for i = 0, aneis do
			for j = 0, fatias - 1 do
				local ph = j / fatias * 2 * pi
				local th = t0 + (t1 - t0) * i / aneis
				if forma then
					th *= forma(ph)
				end
				local p = S(th, ph, k)
				local w = i * fatias + j
				vi[w], ni[w] = m:Vertice(p), m:Normal(unit(p - c))
				ci[w] = m:Cor(fc(i / aneis, ph, j))
			end
		end
		for i = 0, aneis - 1 do
			for j = 0, fatias - 1 do
				local a, b = i * fatias + j, i * fatias + (j + 1) % fatias
				local cc, dd = b + fatias, a + fatias
				if i > 0 or t0 > 0.001 then
					m:Face(vi[a], vi[b], vi[dd], ni[a], ni[b], ni[dd], ci[a], ci[b], ci[dd])
				end
				m:Face(vi[b], vi[cc], vi[dd], ni[b], ni[cc], ni[dd], ci[b], ci[cc], ci[dd])
			end
		end
	end
	local fat = if q >= 3 then 28 elseif q == 2 then 16 else 8
	if o.Brilho then
		-- olho de luz: órbita escura e brasa acesa
		calota(M, 0, 1.9, if q >= 3 then 6 else 3, fat, 1, function(t)
			return tom(PRETO, 0.02 + t * 0.06)
		end)
		local N = self:M("Neon")
		local luz = cor(o.Iris or "#FFFFFF")
		calota(N, 0, rad(o.Tam or 34), if q >= 3 then 3 else 1, fat, 1.03, function(t)
			return if t < 0.45 then tom(luz, 0.65) else luz
		end, function(ph)
			return 1 - 0.35 * abs(sin(ph)) -- amendoado
		end)
	else
		local branco = cor(o.Esclera or "#FFFDF6")
		calota(M, 0, 1.95, if q >= 3 then 9 else 4, fat, 1, function(t, ph)
			return tom(branco, -0.22 * max(0, sin(ph)) * t - 0.1 * t)
		end)
		local ti = rad(o.Tam or 40)
		local tp = ti * (o.TamPupila or 0.56)
		calota(M, 0, ti, if q >= 3 then 6 else 2, fat, 1.014, function(t, ph, j)
			local k = if t > 0.86 then -0.62 elseif t > 0.7 then -0.22 else 0.1
			k += -sin(ph) * 0.2 + (if j % 2 == 0 then 0.05 else -0.05)
			return tom(iris, k)
		end)
		local fp
		if o.Pupila == "fenda" then
			fp = function(ph)
				return 1 / math.sqrt((cos(ph) / 0.4) ^ 2 + (sin(ph) / 1.35) ^ 2)
			end
		elseif o.Pupila == "barra" then
			fp = function(ph)
				return 1 / math.sqrt((cos(ph) / 1.25) ^ 2 + (sin(ph) / 0.55) ^ 2)
			end
		end
		calota(M, 0, tp, if q >= 3 then 2 else 1, fat, 1.026, function()
			return PRETO
		end, fp)
		if q >= 1 then
			-- brilhos
			local function brilho(th, ph, raio, cb)
				local p = S(rad(th), rad(ph), 1.045)
				local n = unit(p - c)
				local a = Malha.Reto(n)
				local b = cross(n, a)
				local pts = {}
				for j = 0, (if q >= 3 then 11 else 5) do
					local an = j / (if q >= 3 then 12 else 6) * 2 * pi
					pts[j + 1] = p + (a * cos(an) + b * sin(an)) * (r * raio)
				end
				M:Leque(pts, cb)
			end
			brilho(19, 90 - 38 * lado, 0.2, BRANCO)
			brilho(24, 270 - 42 * lado, 0.1, tom(BRANCO, -0.06))
		end
	end
	if q < 1 or o.SemPalpebra then
		return
	end
	-- pálpebras: casca grossa que gira em volta do eixo dos cantos do olho
	local P = self:M(o.MatPele)
	local inc = rad(o.Inclina or 0) * lado
	local R, Ri = 1.13, 0.99
	local cols, lins = if q >= 3 then 14 elseif q == 2 then 8 else 5, if q >= 3 then 5 else 2
	local function L(a: number, b: number, k: number): vector
		return c + (x * sin(b) + (d * cos(a) + u * sin(a)) * cos(b)) * (r * k)
	end
	local function palpebra(sentido: number, abre: number, incl: number, cp: vector)
		-- borda: mais aberta no meio, fechando nos cantos
		local function borda(b: number): number
			local t = b / 1.45
			return sentido * (abre * (1 - t * t * 0.75)) + incl * sin(b)
		end
		local fim = sentido * 2.2
		local cEscura = tom(cp, -0.5)
		for i = 0, cols - 1 do
			local b0, b1 = -1.45 + 2.9 * i / cols, -1.45 + 2.9 * (i + 1) / cols
			local e0, e1 = borda(b0), borda(b1)
			for k = 0, lins - 1 do
				local t0, t1 = k / lins, (k + 1) / lins
				local p1, p2 = L(e0 + (fim - e0) * t0, b0, R), L(e1 + (fim - e1) * t0, b1, R)
				local p3, p4 = L(e1 + (fim - e1) * t1, b1, R), L(e0 + (fim - e0) * t1, b0, R)
				local cc = tom(cp, (if k == 0 then 0.1 else 0) - 0.05 * k + ((i + k) % 2) * 0.03)
				if sentido > 0 then
					P:Quad(p2, p1, p4, p3, cc)
				else
					P:Quad(p1, p2, p3, p4, cc)
				end
			end
			-- beirada escura, como um lápis de olho
			local a1, a2 = L(e0, b0, R), L(e1, b1, R)
			local i1, i2 = L(e0, b0, Ri), L(e1, b1, Ri)
			if sentido > 0 then
				P:Quad(i2, i1, a1, a2, cEscura)
			else
				P:Quad(i1, i2, a2, a1, cEscura)
			end
		end
	end
	palpebra(1, rad(o.Alto or 46), -inc, tom(pele, -0.08))
	palpebra(-1, rad(o.Baixo or 48), -inc * 0.3, tom(pele, -0.02))
end

-- os dois olhos. gira = quantos graus cada um aponta para fora; olha = graus para cima
function Escultor:Olhos(px: number, py: number, pz: number, r: number, o)
	o = table.clone(o or {})
	local d = self.D
	o.Iris = o.Iris or d.iris
	local est = o.Estilo or d.olhar or "normal"
	if est == "bravo" then
		o.Alto = o.Alto or 26
		o.Inclina = o.Inclina or 26
		o.Baixo = o.Baixo or 40
	elseif est == "sono" then
		o.Alto = o.Alto or 9
		o.Inclina = o.Inclina or -6
	elseif est == "brilho" and mag(cor(o.Iris or "#FFFFFF")) < 0.4 then
		-- olhão negro de alienígena
		o.Esclera, o.Tam, o.TamPupila = o.Iris, 82, 0.9
		o.Alto = o.Alto or 44
		o.Inclina = o.Inclina or 14
	elseif est == "brilho" then
		o.Brilho = true
		o.Alto = o.Alto or 34
		o.Inclina = o.Inclina or 20
	end
	local g, h = rad(o.Gira or 24), rad(o.Olha or 2)
	for _, l in { 1, -1 } do
		o.Lado = l
		self:Olho(vec(px * l, py, pz), vec(sin(g) * l * cos(h), sin(h), -cos(g) * cos(h)), r, o)
	end
end

-- olhos encaixados na superfície de uma cabeça: s ao longo do eixo, f em volta (0.25 = lado direito)
-- o.Salta = quanto o globo sai da pele (0 a 1); o.Frente = quanto ele olha para frente em vez de para o lado (0 a 1)
function Escultor:OlhosEm(forma, s: number, f: number, r: number, o)
	o = table.clone(o or {})
	local p, n = forma:Pele(s, f)
	if p.x < 0 then -- eixo que corre para a frente: f dá a volta pelo outro lado
		p, n = vec(-p.x, p.y, p.z), vec(-n.x, n.y, n.z)
	end
	local d = unit(n * (1 - (o.Frente or 0.45)) + vec(0, 0.04, -1) * (o.Frente or 0.45))
	local c = p + n * (r * ((o.Salta or 0.35) - 0.35))
	self.Rosto = {
		Junta = self.Junta, X = abs(c.x), Y = c.y, Z = c.z, R = r, D = d, Forma = forma,
		-- por onde passa a tira de um tapa-olho: por cima da cabeça e por baixo da orelha
		Tiras = { { { s - 0.02, f - 0.05 }, { s + 0.05, f * 0.4 }, { s + 0.12, -f * 0.7 }, { s + 0.24, -f * 1.6 } }, { { s + 0.03, f + 0.05 }, { s + 0.12, f + 0.07 }, { s + 0.26, f + 0.1 } } },
	}
	local g = math.deg(math.atan2(d.x, -d.z))
	o.Gira = g
	o.Olha = math.deg(math.asin(d.y))
	self:Olhos(abs(c.x), c.y, c.z, r, o)
	return c, d
end

-- DENTES em fila sobre uma curva. p(t) → posição, dir(t) → para onde crescem
function Escultor:Dentes(n: number, p, dir, r: number, h: number, c, varH)
	if self.Q < 1 then
		return
	end
	n = self:N(n, 4)
	local M = self:M()
	c = cor(c or "#FFF8E6")
	for i = 1, n do
		local t = (i - 0.5) / n
		local k = if varH then varH(t) else 1
		M:Cone(p(t), dir(t), r, h * k * self.rnd(0.85, 1.15), tom(c, -0.12), BRANCO, if self.Q >= 3 then 6 else 4)
	end
end

-- CHIFRE, presa, tentáculo ou tromba em gomos sobre uma curva de Bézier ----------------------------------------------
-- o: Lados, Expo (curva do afinamento), Achata, Abre, Cor2, Ponta (cor da ponta), Cima, Mat
function Escultor:Gomos(p0, p1, p2, p3, n: number, r0: number, r1: number, c1, c2, o)
	o = o or {}
	n = self:N(n, 4)
	c1 = cor(c1)
	c2 = if c2 then cor(c2) else tom(c1, -0.14)
	local rnd = self.rnd
	local ponta = o.Ponta and cor(o.Ponta)
	local expo = o.Expo or 1
	self:M(o.Mat):Tubo(Malha.Bezier(p0, p1, p2, p3, n), function(t)
		return r0 + (r1 - r0) * t ^ expo
	end, function(t, _, i)
		local c = if i % 2 == 0 then c1 else c2
		if ponta and t > 0.6 then
			c = c + (ponta - c) * min(1, (t - 0.6) / 0.35)
		end
		return varia(c, rnd(), rnd(), o.Var or 0.05)
	end, { Gomos = true, Lados = if self.Q >= 3 then o.Lados or 10 elseif self.Q == 2 then 7 else 5, Achata = o.Achata, Abre = o.Abre or 1.1, Cima = o.Cima, Bico = o.Bico or r1 * 0.9 })
end

-- BARBATANA com raios: base(t) e ponta(t) dão as duas bordas (t de 0 a 1) ---------------------------------------------
-- o: Raios (quantos), Grosso, Curva(t) (deslocamento lateral), Recorte (0 a 1), Faixas, CorRaio
function Escultor:Barbatana(base, ponta, c1, c2, o)
	o = o or {}
	c1, c2 = cor(c1), cor(c2)
	local q = self.Q
	local n = max(3, self:N(o.Raios or 9))
	local div = if q >= 3 then 5 elseif q == 2 then 3 else 1
	local M = self:M(o.Mat)
	local g = o.Grosso or 0.07
	local rec = o.Recorte or 0.14
	local cr = if o.CorRaio then cor(o.CorRaio) else tom(c1, -0.22)
	-- lado da lâmina
	local b0, b1, p0 = base(0), base(1), ponta(0.5)
	local nl = cross(b1 - b0, p0 - b0)
	if mag(nl) < 1e-6 then
		nl = X
	end
	nl = unit(nl)
	if o.Vira then
		nl = -nl
	end
	local passos = if q >= 2 then n * 2 else n
	local function P(i: number, k: number): vector
		local t = i / passos
		local a, b = base(t), ponta(t)
		local w = k / div
		if i % 2 == 1 and q >= 2 and w > 0.5 then
			w -= rec * (w - 0.5) * 2
		end
		local p = a + (b - a) * w
		if o.Curva then
			p += nl * o.Curva(t, w)
		end
		return p
	end
	local rnd = self.rnd
	for i = 0, passos - 1 do
		for k = 0, div - 1 do
			local w0, w1 = k / div, (k + 1) / div
			local ca = c1 + (c2 - c1) * w0
			local cb = c1 + (c2 - c1) * w1
			if o.Faixas and k % 2 == 1 then
				ca, cb = tom(ca, -0.12), tom(cb, -0.12)
			end
			local v = rnd(-0.05, 0.05)
			ca, cb = tom(ca, v), tom(cb, v)
			local h0, h1 = g * (1 - w0) + 0.012, g * (1 - w1) + 0.012
			local A, B, C, D = P(i, k), P(i + 1, k), P(i + 1, k + 1), P(i, k + 1)
			M:Quad(A + nl * h0, B + nl * h0, C + nl * h1, D + nl * h1, ca, cb)
			M:Quad(B - nl * h0, A - nl * h0, D - nl * h1, C - nl * h1, tom(ca, -0.08), tom(cb, -0.08))
			if k == div - 1 then
				local bo = tom(c2, 0.2)
				M:Quad(C - nl * h1, D - nl * h1, D + nl * h1, C + nl * h1, bo)
			end
		end
	end
	-- raios salientes
	if q >= 2 then
		for i = 0, passos, 2 do
			local pts = {}
			for k = 0, div do
				pts[k + 1] = P(i, k)
			end
			pts[div + 1] = pts[div + 1] + (pts[div + 1] - pts[div]) * 0.12
			M:Tubo(pts, function(t)
				return g * 1.5 * (1 - t * 0.75) + 0.01
			end, function(t)
				return tom(cr + (c2 - cr) * t * 0.6, 0.06)
			end, { Lados = if q >= 3 then 6 else 4, Bico = g })
		end
	else
		-- fecha as pontas
		for _, i in { 0, passos } do
			M:Quad(P(i, 0) + nl * g, P(i, 0) - nl * g, P(i, div) - nl * 0.012, P(i, div) + nl * 0.012, c1, c2)
		end
	end
end

-- ASA de penas em camadas, aberta no plano dado -------------------------------------------------------------------------
--[[ quadro: origem no ombro; +X = para a ponta da asa, +Y = face de cima, +Z = para trás.
	o: Comp (envergadura), N (primárias), Cores {coberta, meio, ponta}, Ponta, Curva ]]
function Escultor:Asa(quadro, o)
	local M = self:M(o.Mat)
	local q = self.Q
	local comp = o.Comp
	local rnd = self.rnd
	local c1, c2, c3 = cor(o.Cores[1]), cor(o.Cores[2]), cor(o.Cores[3])
	local por = Malha.Por
	local function dir(a: number, sobe: number): vector
		return quadro[2] * cos(a) * cos(sobe) + quadro[4] * sin(a) * cos(sobe) + quadro[3] * sin(sobe)
	end
	local up = quadro[3]
	-- braço
	local ombro, punho, ponta = por(quadro, 0, 0, 0), por(quadro, comp * 0.42, comp * 0.1, -comp * 0.06), por(quadro, comp * 0.72, comp * 0.06, comp * 0.02)
	local braco = Malha.Suave({ ombro, punho, ponta }, if q >= 3 then 5 else 2)
	M:Tubo(braco, function(t)
		return comp * (0.075 - 0.045 * t)
	end, function(t)
		return tom(c1, 0.05 - t * 0.1)
	end, { Lados = if q >= 3 then 8 else 5 })
	local function noBraco(t: number): vector
		local i = t * (#braco - 1) + 1
		local a = floor(i)
		local b = min(a + 1, #braco)
		return braco[a] + (braco[b] - braco[a]) * (i - a)
	end
	local seg = if q >= 3 then 6 elseif q == 2 then 4 else 2
	-- camadas: remiges longas, médias e cobertas
	local camadas = {
		{ N = o.N or 13, T0 = 0.28, T1 = 1, A0 = 92, A1 = 8, L0 = 0.44, L1 = 0.74, W = 0.13, Alt = -0.02, Ca = c2, Cb = c3, Ponta = o.Ponta },
		{ N = floor((o.N or 13) * 0.85), T0 = 0.06, T1 = 0.92, A0 = 96, A1 = 26, L0 = 0.3, L1 = 0.42, W = 0.12, Alt = 0.015, Ca = c1, Cb = c2 },
		{ N = floor((o.N or 13) * 0.95), T0 = 0, T1 = 0.96, A0 = 98, A1 = 34, L0 = 0.18, L1 = 0.24, W = 0.1, Alt = 0.045, Ca = tom(c1, 0.12), Cb = c1 },
	}
	if q == 1 then
		camadas[2].N, camadas[3] = 5, nil
	elseif q <= 0 then
		camadas = { camadas[1] }
	end
	for k, cam in camadas do
		local n = self:N(cam.N, 4)
		for i = 0, n - 1 do
			local t = i / (n - 1)
			local a = rad(cam.A0 + (cam.A1 - cam.A0) * t ^ 1.15 + rnd(-2, 2))
			local L = comp * (cam.L0 + (cam.L1 - cam.L0) * sin(t * pi * 0.62)) * rnd(0.95, 1.05)
			local p = noBraco(cam.T0 + (cam.T1 - cam.T0) * t) + up * (comp * (cam.Alt + (i % 2) * 0.006))
			local f = dir(a, rad(-3 - k * 2))
			local no = unit(up - f * dot(up, f))
			M:Pena(p, f, no, L, comp * cam.W * (if q >= 2 then 1 else 1.7), -L * (o.Curva or 0.12), tom(cam.Ca, rnd(-0.06, 0.06)), tom(cam.Cb, rnd(-0.06, 0.06)), seg, cam.Ponta and cor(cam.Ponta))
		end
	end
end

-- PERNA: coxa, canela e pé, com a cobertura do corpo. p = quadril, pe = chão -------------------------------------------------
--[[ o: Raio (da coxa), Canela (raio), Pe ("casco", "pata", "dedos", "unhas"), CorPe, Tipo, Passo, Cor (função), Joelho (desloca em Z),
	Pelo (opções) ]]
function Escultor:Perna(p: vector, chao: vector, o)
	local r, rc = o.Raio, o.Canela
	local h = p.y - chao.y
	local jz = o.Joelho or 0
	local meio = vec((p.x + chao.x) / 2, chao.y + h * 0.48, (p.z + chao.z) / 2 + jz)
	local alto = o.AltoPe or r * 0.55
	local tornoz = vec(chao.x, chao.y + alto * 0.7, chao.z + jz * 0.2)
	local rp = o.RaioPe or rc * 1.15
	local forma = Forma.Nova({
		{ p.x, p.y + r * 0.35, p.z, r * 0.7, r * 0.8, r * 0.8 },
		{ p.x, p.y - h * 0.12, p.z, r, r * 1.12, r * 1.1 },
		{ meio.x, meio.y + h * 0.08, meio.z, rc * 1.22, rc * 1.3, rc * 1.3 },
		{ meio.x, meio.y - h * 0.12, meio.z, rc, rc * 1.02, rc * 1.02 },
		{ tornoz.x, tornoz.y, tornoz.z, rc * 0.98, rc, rc },
	}, { Cima = -Z, Capa0 = 0.4, Capa1 = 0.2 })
	local op = table.clone(o.Pelo or {})
	local passo = o.Passo or 0.3
	if (o.Tipo or "") == "pelo" then
		-- o pelo não atravessa o chão
		local compr = op.Comp or 2.2
		op.Comp = function(q)
			return min(compr, max(0.5, (q.y - chao.y - alto * 0.55) / passo))
		end
	end
	self:Cobrir(forma, o.Tipo or "mosaico", passo, o.Cor, op)
	local M = self:M()
	local cp = cor(o.CorPe or "#4A3A30")
	local q = self.Q
	if o.Pe == "casco" then
		local lados = if q >= 3 then 14 elseif q == 2 then 9 else 6
		M:Torno({ chao, X, Y, Z }, { { 0.001, 0 }, { rp * 1.22, 0 }, { rp * 1.2, alto * 0.24 }, { rp * 1.04, alto * 0.86 }, { rp * 0.94, alto * 0.98 }, { 0.001, alto } }, lados, function(t, a)
			local c = tom(cp, (floor(a * lados) % 2) * 0.06 - 0.03 + t * 0.1)
			return if t < 0.25 then tom(cp, -0.25) else c
		end, { Achata = 0.94 })
		if q >= 2 then
			-- fenda do casco e anel
			M:Caixa({ chao + vec(0, alto * 0.45, -rp * 1.13), X, Y, Z }, rp * 0.14, alto * 0.86, rp * 0.2, tom(cp, -0.45), 0.004)
			M:Toro({ chao + Y * alto, X, Y, Z }, rp * 0.92, rp * 0.13, lados, if q >= 3 then 6 else 4, tom(cp, 0.18))
		end
		return
	end
	-- pata: almofada e dedos
	local lados = if q >= 3 then 16 elseif q == 2 then 10 else 6
	M:Bola({ chao + Y * alto * 0.5, X, Y, Z }, rp * 1.12, alto * 0.62, rp * 1.2, function(_, ny)
		return tom(cp, if ny < -0.3 then -0.25 else ny * 0.12)
	end, { U = lados, V = if q >= 3 then 8 else 5 })
	if q >= 1 then
		local nd = o.Dedos or 4
		local unha = cor(o.CorUnha or "#FFF3DC")
		for i = 1, nd do
			local a = rad(((i - (nd + 1) / 2) / nd) * (o.Leque or 116))
			local dx, dz = sin(a), -cos(a)
			local td = rp * (o.TamDedo or 0.42)
			local pd = chao + vec(dx * rp * 1.08, alto * 0.34, dz * rp * 1.16)
			if o.Pe == "unhas" then
				-- unhas largas de elefante
				M:Caixa(Malha.Apoiar(pd + vec(dx, 0, dz) * td * 0.1, unit(Y + vec(dx, 0, dz) * 0.25), vec(dx, 0, dz)), td * 1.15, alto * 0.62, td * 0.7, unha, td * 0.2)
			else
				M:Bola({ pd, unit(vec(-dz, 0, dx)), Y, unit(vec(-dx, 0, -dz)) }, td * 0.62, alto * 0.4, td * 0.95, tom(cp, 0.1), { U = if q >= 3 then 10 else 6, V = if q >= 3 then 6 else 4 })
				if o.Garras ~= false then
					M:Cone(pd + vec(dx, 0.1, dz) * td * 0.6, vec(dx, -0.12, dz), td * 0.26, td * (o.TamGarra or 0.8), unha, tom(unha, 0.2), if q >= 3 then 6 else 4, vec(0, -td * 0.24, 0))
				end
			end
		end
	end
end

-- estações em unidades de k (para desenhar cabeças de qualquer tamanho com os mesmos números)
function Escultor.Escalar(k: number, est: { { number } }): { { number } }
	local r = table.create(#est)
	for i, q in est do
		r[i] = { q[1] * k, q[2] * k, q[3] * k, q[4] * k, q[5] * k, q[6] * k, q[7] }
	end
	return r
end

-- RISCO sobre a pele (boca, rugas, costuras): pts = { {s, f}, ... } -----------------------------------------------------
function Escultor:Risco(forma, pts, raio: number, c, o)
	if self.Q < 1 then
		return
	end
	o = o or {}
	local lista = {}
	for i, q in pts do
		local p, n = forma:Pele(q[1], q[2])
		lista[i] = p + n * (o.Sobe or raio * 0.15)
	end
	c = cor(c)
	self:M(o.Mat):Tubo(Malha.Suave(lista, if self.Q >= 3 then 4 else 2), function(t)
		return raio * (0.3 + 0.7 * sin(pi * t) ^ 0.6)
	end, c, { Lados = if self.Q >= 3 then 6 else 4 })
end

-- ORELHA: concha com parte de dentro em outra cor ---------------------------------------------------------------------
-- dir = para onde cresce, frente = para onde abre. o: Perfil(t) (meia largura), Concha, Curva (ponta vai para a frente), Tufo (cor)
Escultor.PERFIL = {
	folha = function(t)
		return sin(pi * min(1, t * 0.88 + 0.12)) ^ 0.75
	end,
	ponta = function(t)
		return (1 - t) ^ 0.85 * (0.86 + 0.5 * t)
	end,
	redonda = function(t)
		return math.sqrt(max(0, 1 - (t * 1.02 - 0.32) ^ 2 / 0.49)) * 0.98
	end,
	coelho = function(t)
		return if t < 0.62 then 0.52 + 0.48 * sin(t / 0.62 * pi / 2) else math.sqrt(max(0, 1 - ((t - 0.62) / 0.385) ^ 2))
	end,
	larga = function(t)
		return sin(pi * min(1, t * 0.8 + 0.2)) ^ 0.5
	end,
}
function Escultor:Orelha(p: vector, dir: vector, frente: vector, comp: number, larg: number, cFora, cDentro, o)
	o = o or {}
	local M = self:M(o.Mat)
	local q = self.Q
	local nt, nw = if q >= 3 then 9 elseif q == 2 then 5 else 3, if q >= 3 then 8 elseif q == 2 then 4 else 2
	dir = unit(dir)
	frente = unit(frente - dir * dot(frente, dir))
	local lado = cross(dir, frente)
	cFora, cDentro = cor(cFora), cor(cDentro)
	local perfil = o.Perfil or Escultor.PERFIL.folha
	local concha, curva, esp = o.Concha or 0.36, o.Curva or 0, (o.Esp or 0.09) * larg
	local rnd = self.rnd
	local function P(t: number, w: number, e: number): vector
		local lt = larg / 2 * perfil(t)
		return p + dir * (comp * t) + lado * (lt * w) + frente * (-concha * larg * (1 - w * w) * perfil(t) * 0.55 + curva * comp * t * t + e * (1 - 0.65 * abs(w) ^ 3))
	end
	for i = 0, nt - 1 do
		local t0, t1 = i / nt, (i + 1) / nt
		for j = 0, nw - 1 do
			local w0, w1 = -1 + 2 * j / nw, -1 + 2 * (j + 1) / nw
			local wm, tm = abs(w0 + w1) / 2, (t0 + t1) / 2
			local dentro = wm < 0.74 and tm < 0.86
			local cf = if dentro then tom(cDentro, -0.16 * (1 - wm) + rnd(-0.05, 0.05)) else tom(cFora, 0.08 + rnd(-0.04, 0.04))
			M:Quad(P(t0, w0, esp), P(t0, w1, esp), P(t1, w1, esp), P(t1, w0, esp), cf)
			M:Quad(P(t0, w1, -esp), P(t0, w0, -esp), P(t1, w0, -esp), P(t1, w1, -esp), tom(cFora, rnd(-0.09, 0.05)))
		end
		for _, w in { -1, 1 } do
			local a, b, c, d = P(t0, w, esp), P(t0, w, -esp), P(t1, w, -esp), P(t1, w, esp)
			if w > 0 then
				M:Quad(a, b, c, d, tom(cFora, 0.14))
			else
				M:Quad(b, a, d, c, tom(cFora, 0.14))
			end
		end
	end
	if o.Tufo and q >= 2 then
		-- pelos claros saindo de dentro da orelha
		local T = self:M("Fabric")
		local ct = cor(o.Tufo)
		for i = 1, self:N(9) do
			local w = rnd(-0.62, 0.62)
			local f = unit(dir * rnd(0.7, 1) + lado * w * 0.7 + frente * 0.25)
			T:Lasca(P(rnd(0.02, 0.2), w, esp), f, unit(frente - f * dot(frente, f)), comp * rnd(0.35, 0.62), larg * 0.16, larg * 0.05, comp * 0.05, tom(ct, -0.12), ct)
		end
	end
end

-- CAUDA DE PEIXE com escamas e leque de raios. Abre a junta "Cauda" em p; o corpo segue por +Z ---------------------------------
--[[ o: Comp, Raio (na base), Cor (função ou cor), C1, C2 (leque), Leque (tamanho), Sobe (quanto a ponta levanta), Deitada (como golfinho),
	Tipo, Passo, Garfo (0 a 1), Achata (altura / largura) ]]
function Escultor:CaudaPeixe(p: vector, o)
	self:Abrir("Cauda", p, function()
		local L, r = o.Comp, o.Raio
		local sobe = o.Sobe or 0.12
		local ach = o.Achata or 1.12
		local forma = Forma.Nova({
			{ 0, 0, -r * 0.5, r * 0.98, r * ach, r * ach },
			{ 0, 0.02 * L, L * 0.2, r * 0.82, r * 0.88 * ach, r * 0.88 * ach },
			{ 0, sobe * L * 0.4, L * 0.55, r * 0.5, r * 0.56 * ach, r * 0.56 * ach },
			{ 0, sobe * L, L * 0.95, r * 0.24, r * 0.32 * ach, r * 0.32 * ach },
		}, { Capa0 = 0.1, Capa1 = 0.5 })
		self:Cobrir(forma, o.Tipo or "escamas", o.Passo or r * 0.34, o.Cor, o.Op)
		self:Caudal(vec(0, sobe * L, L * 0.92), unit(vec(0, sobe * 0.9, 1)), o.H0 or r * 0.62, o.LequeComp or (o.Leque or 1) * r * 2.7, o.LequeAlt or (o.Leque or 1) * r * 3.3, o.C1, o.C2, { Garfo = o.Garfo, Deitada = o.Deitada, Raios = o.Raios, Mat = o.MatLeque })
		if o.Extra then
			o.Extra(forma)
		end
	end)
end
-- só o leque: dir = para trás, h0 = altura na base, comp, alt
function Escultor:Caudal(p: vector, dir: vector, h0: number, comp: number, alt: number, c1, c2, o)
	o = o or {}
	local garfo = o.Garfo or 0.42
	local eixo = if o.Deitada then X else unit(Y - dir * dir.y)
	local lat = cross(eixo, dir)
	self:Barbatana(function(t)
		return p + eixo * ((0.5 - t) * h0)
	end, function(t)
		local w = 1 - 2 * t
		local a = abs(w)
		return p + dir * (comp * (1 - garfo * (1 - a ^ 1.25)) * (if a > 0.86 then 1 - (a - 0.86) * 0.9 else 1)) + eixo * (w * alt * 0.5)
	end, c1, c2, { Raios = o.Raios or 12, Grosso = o.Grosso or h0 * 0.12, Recorte = 0.1, Mat = o.Mat, Curva = function(t, w)
		return sin(t * pi * 3) * w * w * comp * 0.03
	end })
	if self.Q >= 3 then
		-- escamas cobrindo a raiz do leque
		local M = self:M(o.Mat)
		local c = cor(c1)
		for _, l in { 1, -1 } do
			for i = 0, 2 do
				for j = -2 + i % 2, 2, 2 do
					local q = p + dir * (h0 * (0.05 + i * 0.32)) + eixo * (j * h0 * (0.2 + i * 0.06)) + lat * (l * h0 * (0.17 - i * 0.03))
					M:Escama(q, unit(dir + eixo * (j * 0.12)), lat * l, h0 * 0.62, h0 * 0.44, h0 * 0.07, tom(c, self.rnd(-0.08, 0.06)), tom(c, 0.14))
				end
			end
		end
	end
end

-- NADADEIRA lateral: nasce em p, cresce para dir e varre para tras; vai dentro da junta que estiver aberta ---------------------
function Escultor:Nadadeira(p: vector, dir: vector, tras: vector, comp: number, larg: number, c1, c2, o)
	o = o or {}
	dir, tras = unit(dir), unit(tras)
	self:Barbatana(function(t)
		return p + tras * ((t - 0.35) * larg * 0.6)
	end, function(t)
		local a = t * 1.35
		return p + dir * (comp * cos(a * 0.86) * (1 - 0.1 * t)) + tras * (larg * (sin(a) * 1.05 - 0.05))
	end, c1, c2, { Raios = o.Raios or 8, Grosso = o.Grosso or larg * 0.05, Recorte = o.Recorte or 0.12, Mat = o.Mat, Curva = o.Curva })
end

-- GOELA: fundo da boca aberta de uma forma que começa sem tampa (Capa0 = 0), com lábio grosso
function Escultor:Goela(forma, funda: number, cFundo, cLabio, raio: number)
	local M = self:M()
	local n = if self.Q >= 3 then 24 elseif self.Q == 2 then 14 else 8
	cFundo, cLabio = cor(cFundo), cor(cLabio)
	local meio = vec(0, 0, 0)
	for j = 0, n - 1 do
		meio += forma:Ponto(0, j / n) / n
	end
	local eixo = forma.T[1]
	for k = 0, 2 do
		local e0, e1 = 1 - k * 0.24, 1 - (k + 1) * 0.24
		local z0, z1 = funda * sin(k / 3 * pi / 2), funda * sin((k + 1) / 3 * pi / 2)
		for j = 0, n - 1 do
			local a, b = forma:Ponto(0, j / n) - meio, forma:Ponto(0, (j + 1) / n) - meio
			local c0, c1 = tom(cFundo, -0.2 * k), tom(cFundo, -0.2 * (k + 1))
			M:Quad(meio + a * e0 + eixo * z0, meio + b * e0 + eixo * z0, meio + b * e1 + eixo * z1, meio + a * e1 + eixo * z1, c0, c1)
			if k == 2 then
				M:Tri(meio + a * e1 + eixo * z1, meio + b * e1 + eixo * z1, meio + eixo * funda, c1)
			end
		end
	end
	if raio > 0 then
		local pts = {}
		for j = 0, n do
			pts[j + 1] = forma:Ponto(0, j / n)
		end
		M:Tubo(pts, raio, function(_, a, i)
			return tom(cLabio, (i % 2) * 0.05)
		end, { Lados = if self.Q >= 3 then 8 else 5, Fecha = false, Cima = eixo })
	end
	return meio
end

-- BIGODES finos
function Escultor:Bigodes(px: number, py: number, pz: number, comp: number, c, n: number?)
	if self.Q < 2 then
		return
	end
	local M = self:M()
	c = cor(c or "#FFFFFF")
	for _, l in { 1, -1 } do
		for i = 1, n or 3 do
			local a = (i - ((n or 3) + 1) / 2) * 0.26
			local d = unit(vec(l, a, -0.22))
			local pts = Malha.Bezier(vec(px * l, py + a * 0.3, pz), vec(px * l, py + a * 0.3, pz) + d * comp * 0.4, vec(px * l, py + a * 0.3, pz) + d * comp * 0.75, vec(px * l, py + a * 0.3 - comp * 0.12, pz) + d * comp, 5)
			M:Tubo(pts, function(t)
				return comp * 0.017 * (1 - t * 0.7)
			end, c, { Lados = 3 })
		end
	end
end

-- MECHA: um punhado de lascas saindo do mesmo lugar (topetes, pontas de cauda, barbas) ------------------------------------
-- dir = direção média, abre = quanto espalha, cores = lista de cores
function Escultor:Mecha(p: vector, dir: vector, n: number, comp: number, larg: number, cores, o)
	o = o or {}
	local M, rnd = self:M(o.Mat or "Fabric"), self.rnd
	dir = unit(dir)
	local x = Malha.Reto(dir)
	local y = cross(dir, x)
	local abre, raio = o.Abre or 0.5, o.Raio or larg * 0.5
	n = self:N(n, 3)
	local lista = {}
	for i, c in cores do
		lista[i] = cor(c)
	end
	for i = 1, n do
		local a = i * 2.39996 + rnd(-0.3, 0.3)
		local r = math.sqrt((i - 0.5) / n)
		local fora = x * cos(a) + y * sin(a)
		local f = unit(dir + fora * (abre * r) + (o.Cai or vec(0, 0, 0)) * r)
		local no = unit(fora - f * dot(fora, f) + (o.Costas or vec(0, 0, 0)) * 0.01)
		local c = varia(lista[(i - 1) % #lista + 1], rnd(), rnd(), 0.12)
		local L = comp * rnd(0.78, 1.15) * (1 - 0.18 * r)
		M:Lasca(p + fora * (raio * r), f, no, L, larg * rnd(0.8, 1.2) * (if self.Q >= 3 then 1 else 1.4), larg * 0.24, -L * (o.Curva or 0.16), tom(c, -0.16), tom(c, 0.13), self.Q < 3)
	end
end

Escultor.Cor, Escultor.Tom, Escultor.Varia = cor, tom, varia
Escultor.Malha, Escultor.Forma = Malha, Forma
return Escultor
