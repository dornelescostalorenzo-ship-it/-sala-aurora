--!native
--!nonstrict
--[[
	FORMA: um corpo macio definido por seções ao longo de um eixo (do focinho ao rabo, do ombro ao pé...).
	Cada seção é { x, y, z, meia largura, altura para cima, altura para baixo, quadratura }.
	Quadratura 2 = elipse, 3 ou 4 = mais para caixa.

	Sobre a forma vão as COBERTURAS: pele lisa, mosaico, pelo, escamas, penas ou lã.
	s corre de 0 a 1 ao longo do eixo; f dá a volta: 0 = em cima, 0.25 = lado +X, 0.5 = embaixo, 0.75 = lado -X
	(quando o eixo aponta para +Z).
]]
local Malha = require(script.Parent)
local Tinta = require(script.Parent.Tinta)

local Forma = {}
Forma.__index = Forma

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, sqrt, abs, max, min, floor = math.sin, math.cos, math.pi, math.sqrt, math.abs, math.max, math.min, math.floor
local tom, varia = Tinta.Tom, Tinta.Varia
local VOLTA = 24

local function catmull(a: number, b: number, c: number, d: number, t: number): number
	local t2 = t * t
	return 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (3 * b - a - 3 * c + d) * t2 * t)
end

--[[ o: Cima (direção de "em cima", padrão +Y), Capa0/Capa1 (quanto a ponta arredonda, em raios), Fino (amostras por trecho) ]]
function Forma.Nova(est: { { number } }, o)
	o = o or {}
	local n = #est
	local fino = o.Fino or 6
	local C, RX, RT, RB, E = {}, {}, {}, {}, {}
	local function add(c: vector, rx: number, rt: number, rb: number, e: number)
		local k = #C + 1
		C[k], RX[k], RT[k], RB[k], E[k] = c, max(rx, 0), max(rt, 0), max(rb, 0), e
	end
	for i = 1, n - 1 do
		local a, b, c, d = est[max(i - 1, 1)], est[i], est[i + 1], est[min(i + 2, n)]
		for k = (if i == 1 then 0 else 1), fino do
			local t = k / fino
			local function v(j: number): number
				return catmull(a[j], b[j], c[j], d[j], t)
			end
			local e0, e1 = b[7] or 2, c[7] or 2
			add(vec(v(1), v(2), v(3)), v(4), v(5), v(6), e0 + (e1 - e0) * t)
		end
	end
	-- pontas arredondadas
	local function capa(i: number, viz: number, k: number)
		local r = (RX[i] * 2 + RT[i] + RB[i]) / 4
		if r < 0.02 or k <= 0 then
			return nil
		end
		local dir = unit(C[i] - C[viz])
		local lista = {}
		for j = 1, 5 do
			local a = j / 5 * pi / 2
			local q = cos(a)
			table.insert(lista, { C[i] + dir * (sin(a) * r * k), RX[i] * q, RT[i] * q, RB[i] * q, E[i] })
		end
		return lista
	end
	local c0, c1 = capa(1, 2, o.Capa0 or 0.7), capa(#C, #C - 1, o.Capa1 or 0.7)
	if c0 then
		for _, l in c0 do
			table.insert(C, 1, l[1])
			table.insert(RX, 1, l[2])
			table.insert(RT, 1, l[3])
			table.insert(RB, 1, l[4])
			table.insert(E, 1, l[5])
		end
	end
	if c1 then
		for _, l in c1 do
			add(l[1], l[2], l[3], l[4], l[5])
		end
	end
	local T, U, L = Malha.Trilho(C, o.Cima)
	local m = #C
	local self = setmetatable({ C = C, RX = RX, RT = RT, RB = RB, E = E, T = T, U = U, L = L, M = m }, Forma)
	-- comprimento do perfil e da volta
	local S = { 0 }
	for i = 2, m do
		local dr = ((RX[i] - RX[i - 1]) * 2 + RT[i] - RT[i - 1] + RB[i] - RB[i - 1]) / 4
		S[i] = S[i - 1] + sqrt(mag(C[i] - C[i - 1]) ^ 2 + dr * dr)
	end
	self.S, self.Comp = S, S[m]
	local V, A = {}, {}
	for i = 1, m do
		local arco = { 0 }
		local ant = self:Secao(i, 0)
		for j = 1, VOLTA do
			local p = self:Secao(i, j / VOLTA)
			arco[j + 1] = arco[j] + mag(p - ant)
			ant = p
		end
		V[i], A[i] = arco[VOLTA + 1], arco
	end
	self.V, self.A = V, A
	return self
end

local function contorno(f: number, rx: number, rt: number, rb: number, e: number): (number, number)
	local a = f * 2 * pi
	local x, y = sin(a), cos(a)
	if e ~= 2 then
		local k = (abs(x) ^ e + abs(y) ^ e) ^ (-1 / e)
		x, y = x * k, y * k
	end
	return x * rx, y * (if y > 0 then rt else rb)
end
function Forma:Secao(i: number, f: number): vector
	local x, y = contorno(f, self.RX[i], self.RT[i], self.RB[i], self.E[i])
	return self.C[i] + self.L[i] * x + self.U[i] * y
end
-- linha (fracionária) onde o perfil mede s
function Forma:Linha(s: number): (number, number)
	local S = self.S
	local alvo = math.clamp(s, 0, 1) * self.Comp
	local lo, hi = 1, self.M
	while hi - lo > 1 do
		local m = (lo + hi) // 2
		if S[m] <= alvo then
			lo = m
		else
			hi = m
		end
	end
	local d = S[hi] - S[lo]
	return lo, if d > 1e-9 then (alvo - S[lo]) / d else 0
end
function Forma:Ponto(s: number, f: number): vector
	local i, t = self:Linha(s)
	local j = min(i + 1, self.M)
	local u = 1 - t
	local x, y = contorno(f, self.RX[i] * u + self.RX[j] * t, self.RT[i] * u + self.RT[j] * t, self.RB[i] * u + self.RB[j] * t, self.E[i] * u + self.E[j] * t)
	return self.C[i] * u + self.C[j] * t + (self.L[i] * u + self.L[j] * t) * x + (self.U[i] * u + self.U[j] * t) * y
end
-- ponto, normal para fora, tangente ao longo do eixo (s cresce) e tangente em volta (f cresce)
function Forma:Pele(s: number, f: number): (vector, vector, vector, vector)
	local e = 0.012
	local s0, s1 = max(s - e, 0.0005), min(s + e, 0.9995)
	local p = self:Ponto(s, f)
	local ds = self:Ponto(s1, f) - self:Ponto(s0, f)
	local df = self:Ponto(s, f + 0.01) - self:Ponto(s, f - 0.01)
	local n = cross(ds, df)
	if mag(n) < 1e-9 then
		local i = self:Linha(s)
		local d = self.T[i] * (if s < 0.5 then -1 else 1)
		local a = Malha.Reto(d)
		return p, d, a, cross(d, a)
	end
	n = unit(n)
	return p, n, if mag(ds) > 1e-7 then unit(ds) else Malha.Reto(n), unit(df)
end
function Forma:Volta(s: number): number
	local i, t = self:Linha(s)
	local j = min(i + 1, self.M)
	return self.V[i] * (1 - t) + self.V[j] * t
end
-- converte fração de comprimento da volta em f (assim os ladrilhos ficam do mesmo tamanho até num corpo achatado)
function Forma:Arco(s: number, u: number): number
	local i, t = self:Linha(s)
	if t > 0.5 and i < self.M then
		i += 1
	end
	local a, total = self.A[i], self.V[i]
	if total < 1e-6 then
		return u % 1
	end
	local alvo = (u % 1) * total
	local lo, hi = 1, VOLTA + 1
	while hi - lo > 1 do
		local m = (lo + hi) // 2
		if a[m] <= alvo then
			lo = m
		else
			hi = m
		end
	end
	local d = a[hi] - a[lo]
	return (lo - 1 + (if d > 1e-9 then (alvo - a[lo]) / d else 0)) / VOLTA
end

-- COBERTURAS ----------------------------------------------------------------------------------------------------
-- cor pode ser uma cor ou função(p, n, s, f) → cor [, cor da ponta]; devolver nil deixa o lugar vazio

-- pele lisa e contínua (o que aparece nas frestas, ou o corpo de bichos lisos)
function Forma:Lisa(M, nS: number, nF: number, cor, encolhe: number?, o)
	o = o or {}
	local fn = type(cor) == "function"
	local k = encolhe or 0
	local s0, s1 = o.De or 0, o.Ate or 1
	local vi, ni, ci = {}, {}, {}
	for i = 0, nS do
		Malha.Pausa()
		local s = s0 + (s1 - s0) * i / nS
		for j = 0, nF - 1 do
			local f = j / nF
			local p, n = self:Pele(s, f)
			local q = i * nF + j
			vi[q] = M:Vertice(p - n * k)
			ni[q] = M:Normal(n)
			ci[q] = M:Cor(if fn then cor(p, n, s, f) else cor)
		end
	end
	for i = 0, nS - 1 do
		for j = 0, nF - 1 do
			local a, b = i * nF + j, i * nF + (j + 1) % nF
			local c, d = b + nF, a + nF
			if o.Facetas then
				M:Quad(M.P[vi[b]], M.P[vi[a]], M.P[vi[d]], M.P[vi[c]], Tinta.Abrir(M.C[ci[a]]), Tinta.Abrir(M.C[ci[d]]))
			else
				M:Face(vi[b], vi[a], vi[d], ni[b], ni[a], ni[d], ci[b], ci[a], ci[d])
				M:Face(vi[b], vi[d], vi[c], ni[b], ni[d], ni[c], ci[b], ci[d], ci[c])
			end
		end
	end
end

--[[ MOSAICO: fileiras de ladrilhos de comprimento sorteado, cada um no seu tom.
	o: Var (variação de tom), Alt (altura), Folga, SoTopo, Longo (proporção média), De, Ate, Salto (chance de ladrilho saltado) ]]
function Forma:Mosaico(M, passo: number, cor, rnd, o)
	o = o or {}
	local fn = type(cor) == "function"
	local s0, s1 = o.De or 0.015, o.Ate or 0.985
	local nl = max(2, floor(self.Comp * (s1 - s0) / passo + 0.5))
	local ds = (s1 - s0) / nl
	local var, alt, folga = o.Var or 0.09, o.Alt or passo * 0.1, o.Folga or 0.07
	local longo = o.Longo or 1.5
	for k = 0, nl - 1 do
		Malha.Pausa()
		local a, b = s0 + k * ds, s0 + (k + 1) * ds
		local sm = (a + b) / 2
		local volta = self:Volta(sm)
		if volta < passo * 1.6 then
			-- ponta: tampa em leque
			local pts = {}
			for j = 0, 5 do
				pts[j + 1] = self:Ponto(if sm < 0.5 then b else a, (if sm < 0.5 then j else 5 - j) / 6)
			end
			local centro, n = self:Pele(if sm < 0.5 then a else b, 0)
			local c = if fn then cor(centro, n, sm, 0) else cor
			if c then
				M:Leque(pts, varia(c, rnd(), rnd(), var), nil, centro)
			end
			continue
		end
		-- reparte a volta em pedaços de tamanho sorteado
		local cortes, total = { 0 }, 0
		while total < volta do
			total += passo * longo * rnd(0.55, 1.55)
			table.insert(cortes, total)
		end
		local giro = rnd()
		for j = 1, #cortes - 1 do
			local u0, u1 = cortes[j] / total + giro, cortes[j + 1] / total + giro
			local f0, f1 = self:Arco(sm, u0), self:Arco(sm, u1)
			if f1 < f0 then
				f1 += 1
			end
			local fm = (f0 + f1) / 2
			local c
			if fn then
				local p, n = self:Pele(sm, fm)
				c = cor(p, n, sm, fm % 1)
				if not c then
					continue
				end
			else
				c = cor
			end
			c = varia(c, rnd(), rnd(), var)
			local h = alt * rnd(0.35, 1.25)
			if rnd() < (o.Salto or 0.08) then
				h += alt * 1.3
				c = tom(c, 0.07)
			end
			if o.Relevo then
				h += o.Relevo(self:Ponto(sm, fm), sm, fm % 1)
			end
			M:Ladrilho(self:Ponto(a, f1), self:Ponto(a, f0), self:Ponto(b, f0), self:Ponto(b, f1), h, folga, c, o.SoTopo)
		end
	end
end

--[[ PELO: lascas em camadas, da ponta do s para o começo.
	o: Comp e Larg (múltiplos do passo, ou função(p, n, s, f)), Cai (peso da gravidade), Ergue (quanto abre), Var, Alt, De, Ate,
	Bagunca (giro sorteado), Simples, Ramo(p, n, s, f) → direção própria ]]
function Forma:Pelo(M, passo: number, cor, rnd, o)
	o = o or {}
	local fn = type(cor) == "function"
	local s0, s1 = o.De or 0.02, o.Ate or 0.97
	local nl = max(2, floor(self.Comp * (s1 - s0) / passo + 0.5))
	local comp, larg = o.Comp or 2.3, o.Larg or 1.15
	local fC, fL = type(comp) == "function", type(larg) == "function"
	local cai, ergue, bag, var = o.Cai or 0.45, o.Ergue or 0.2, o.Bagunca or 0.24, o.Var or 0.13
	for k = 0, nl - 1 do
		Malha.Pausa()
		local s = s0 + (s1 - s0) * (k + 0.5) / nl
		local volta = self:Volta(s)
		local m = floor(volta / passo + 0.5)
		if m < 3 then
			m = 3
		end
		for j = 0, m - 1 do
			local ss = s + (rnd() - 0.5) * 0.7 * (s1 - s0) / nl
			local f = self:Arco(s, (j + (k % 2) * 0.5 + (rnd() - 0.5) * 0.5) / m)
			local p, n, t = self:Pele(ss, f)
			local c, c2
			if fn then
				c, c2 = cor(p, n, ss, f)
				if not c then
					continue
				end
			else
				c = cor
			end
			local dir = t
			if o.Ramo then
				dir = o.Ramo(p, n, ss, f, t)
			end
			local desce = vec(0, -1, 0)
			desce = desce - n * dot(desce, n)
			dir = dir - n * dot(dir, n) + desce * cai
			dir = dir + cross(n, dir) * ((rnd() - 0.5) * 2 * bag)
			if mag(dir) < 1e-4 then
				continue
			end
			dir = unit(dir)
			local e = ergue * rnd(0.6, 1.4)
			local fr, no = dir * cos(e) + n * sin(e), n * cos(e) - dir * sin(e)
			local cl = (o.Base or passo) * (if fC then comp(p, n, ss, f) else comp) * rnd(0.8, 1.25)
			local lw = passo * (if fL then larg(p, n, ss, f) else larg) * rnd(0.8, 1.2)
			c = varia(c, rnd(), rnd(), var)
			local ponta = if c2 then varia(c2, rnd(), rnd(), var) else tom(c, 0.13)
			M:Lasca(p, fr, no, cl, lw, passo * (o.Alt or 0.3), -cl * (o.Curva or 0.14) * rnd(0.5, 1.3), tom(c, -0.17), ponta, o.Simples)
		end
	end
end

--[[ ESCAMAS: fileiras desencontradas. o: Comp, Larg, Alt, Ergue, Var, De, Ate, Pontuda, Borda (quanto a borda clareia; negativo escurece) ]]
function Forma:Escamas(M, passo: number, cor, rnd, o)
	o = o or {}
	local fn = type(cor) == "function"
	local s0, s1 = o.De or 0.02, o.Ate or 0.97
	local ritmo = passo * (o.Ritmo or 0.62)
	local nl = max(2, floor(self.Comp * (s1 - s0) / ritmo + 0.5))
	local var, borda = o.Var or 0.09, o.Borda or 0.16
	local ergue = o.Ergue or 0.16
	for k = 0, nl - 1 do
		Malha.Pausa()
		local s = s0 + (s1 - s0) * (k + 0.5) / nl
		local volta = self:Volta(s)
		local m = max(3, floor(volta / passo + 0.5))
		local larg = volta / m
		for j = 0, m - 1 do
			local f = self:Arco(s, (j + (k % 2) * 0.5) / m)
			local p, n, t = self:Pele(s, f)
			local c, c2
			if fn then
				c, c2 = cor(p, n, s, f)
				if not c then
					continue
				end
			else
				c = cor
			end
			c = varia(c, rnd(), rnd(), var)
			local e = ergue * rnd(0.75, 1.3)
			local fr, no = t * cos(e) + n * sin(e), n * cos(e) - t * sin(e)
			local cl = ritmo * (o.Comp or 1.95) * min(1, larg / passo * 1.3)
			M:Escama(p, fr, no, cl, larg * (o.Larg or 1.12), passo * (o.Alt or 0.12), c, c2 or tom(c, borda), o.Pontuda)
		end
	end
end

--[[ PLUMAS: penas curtas de cobertura, mais arredondadas que o pelo ]]
function Forma:Plumas(M, passo: number, cor, rnd, o)
	o = o or {}
	local c = table.clone(o)
	c.Comp = o.Comp or 2.1
	c.Larg = o.Larg or 1.35
	c.Alt = o.Alt or 0.16
	c.Ergue = o.Ergue or 0.14
	c.Ritmo = o.Ritmo or 0.7
	c.Borda = o.Borda or 0.2
	self:Escamas(M, passo, cor, rnd, c)
end

-- LÃ: cachos de pedrinhas arredondadas
function Forma:La(M, passo: number, cor, rnd, o)
	o = o or {}
	local fn = type(cor) == "function"
	local s0, s1 = o.De or 0.03, o.Ate or 0.97
	local nl = max(2, floor(self.Comp * (s1 - s0) / passo + 0.5))
	for k = 0, nl - 1 do
		Malha.Pausa()
		local s = s0 + (s1 - s0) * (k + 0.5) / nl
		local m = max(3, floor(self:Volta(s) / passo + 0.5))
		for j = 0, m - 1 do
			local f = self:Arco(s, (j + (k % 2) * 0.5 + (rnd() - 0.5) * 0.4) / m)
			local p, n = self:Pele(s + (rnd() - 0.5) * 0.02, f)
			local c = if fn then cor(p, n, s, f) else cor
			if not c then
				continue
			end
			c = varia(c, rnd(), rnd(), o.Var or 0.05)
			local r = passo * rnd(0.55, 0.85) * (o.Tam or 1)
			local alto, baixo = tom(c, 0.12), tom(c, -0.2)
			local giro = rnd() * 6
			local q = Malha.Apoiar(p + n * r * 0.25, n, vec(sin(giro), 0.2, cos(giro)))
			M:Pedra(q, r, r * 0.85, r, function(_, ny, _)
				return if ny > 0.35 then alto elseif ny < -0.25 then baixo else c
			end, 0.1, rnd, o.Fino)
		end
	end
end

return Forma
