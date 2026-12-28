--!native
--!nonstrict
--[[
	MALHA: uma pilha de triângulos com cor em cada canto. É daqui que saem todos os modelos do jogo.
	Cada forma abaixo (lasca de pelo, escama, pena, ladrilho, gomo de chifre, cristal...) só acrescenta
	triângulos; quem transforma o resultado em MeshPart é a Fabrica.

	Os vértices ficam em sentido anti-horário vistos de fora. Vetores são do tipo nativo "vector",
	que no Roblox é o próprio Vector3.
]]
local Tinta = require(script.Tinta)

local Malha = {}
Malha.__index = Malha
Malha.Tinta = Tinta
-- chamada de tempos em tempos no meio do trabalho pesado; a Fabrica troca por uma que devolve o quadro ao jogo
Malha.Pausa = function() end

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, sqrt, abs, max, min, floor = math.sin, math.cos, math.pi, math.sqrt, math.abs, math.max, math.min, math.floor
local chave, tom = Tinta.Chave, Tinta.Tom
local X0, Y0, Z0 = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)

local function reto(a: vector, evita: vector?): vector
	-- um vetor unitário perpendicular a "a"
	local b = cross(a, evita or Y0)
	if mag(b) < 1e-3 then
		b = cross(a, X0)
	end
	return unit(b)
end
Malha.Reto = reto

function Malha.Nova()
	return setmetatable({
		P = {}, -- vértices
		N = {}, -- normais
		C = {}, -- cores (chave de 18 bits)
		_c = {}, -- chave → índice
		T = {}, -- 9 índices por triângulo: 3 vértices, 3 normais, 3 cores
		nP = 0,
		nN = 0,
		nC = 0,
		nT = 0,
	}, Malha)
end

function Malha:Vertice(p: vector): number
	local n = self.nP + 1
	self.nP = n
	self.P[n] = p
	return n
end
function Malha:Normal(v: vector): number
	local n = self.nN + 1
	self.nN = n
	self.N[n] = v
	return n
end
function Malha:Cor(c: vector): number
	local k = chave(c)
	local i = self._c[k]
	if not i then
		i = self.nC + 1
		self.nC = i
		self.C[i] = k
		self._c[k] = i
	end
	return i
end
function Malha:Face(a: number, b: number, c: number, na: number, nb: number, nc: number, ca: number, cb: number, cc: number)
	local t, n = self.T, self.nT * 9
	t[n + 1], t[n + 2], t[n + 3] = a, b, c
	t[n + 4], t[n + 5], t[n + 6] = na, nb, nc
	t[n + 7], t[n + 8], t[n + 9] = ca, cb, cc
	self.nT += 1
end

-- triângulo e quadrilátero chapados -------------------------------------------------------------------------
function Malha:Tri(a: vector, b: vector, c: vector, ca: vector, cb: vector?, cc: vector?)
	local n = cross(b - a, c - a)
	local m = mag(n)
	if m < 1e-9 then
		return
	end
	local ni = self:Normal(n / m)
	local k1 = self:Cor(ca)
	self:Face(self:Vertice(a), self:Vertice(b), self:Vertice(c), ni, ni, ni, k1, if cb then self:Cor(cb) else k1, if cc then self:Cor(cc) else k1)
end
-- a, b, c, d em volta; ca pinta a e b, cc pinta c e d
function Malha:Quad(a: vector, b: vector, c: vector, d: vector, ca: vector, cc: vector?)
	local n = cross(c - a, d - b)
	local m = mag(n)
	if m < 1e-9 then
		return
	end
	local ni = self:Normal(n / m)
	local k1 = self:Cor(ca)
	local k2 = if cc then self:Cor(cc) else k1
	local ia, ib, ic, id = self:Vertice(a), self:Vertice(b), self:Vertice(c), self:Vertice(d)
	self:Face(ia, ib, ic, ni, ni, ni, k1, k1, k2)
	self:Face(ia, ic, id, ni, ni, ni, k1, k2, k2)
end
-- polígono convexo em leque
function Malha:Leque(pts: { vector }, cor: vector, corCentro: vector?, centro: vector?)
	local n = #pts
	if centro then
		local cc = corCentro or cor
		for i = 1, n do
			self:Tri(centro, pts[i], pts[i % n + 1], cc, cor, cor)
		end
		return
	end
	for i = 2, n - 1 do
		self:Tri(pts[1], pts[i], pts[i + 1], cor)
	end
end

-- QUADRO: origem e três eixos (o "CFrame" daqui) ----------------------------------------------------------------
export type Quadro = { vector }
function Malha.Quadro(cf): Quadro
	local x, y, z, a, b, c, d, e, f, g, h, i = cf:GetComponents()
	return { vec(x, y, z), vec(a, d, g), vec(b, e, h), vec(c, f, i) }
end
-- quadro com +Y em "cima" e -Z olhando o máximo possível para "frente"
function Malha.Apoiar(p: vector, cima: vector, frente: vector?): Quadro
	local y = unit(cima)
	local x = cross(frente or -Z0, y)
	if mag(x) < 1e-3 then
		x = cross(X0, y)
		if mag(x) < 1e-3 then
			x = cross(Z0, y)
		end
	end
	x = unit(x)
	return { p, x, y, cross(x, y) }
end
-- quadro na posição p com giros em graus (primeiro Y, depois X, depois Z: a mesma ordem do resto do jogo)
function Malha.Girado(p: vector, rx: number?, ry: number?, rz: number?): Quadro
	local a, b, c = math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0)
	local sa, ca, sb, cb, sc, cc = sin(a), cos(a), sin(b), cos(b), sin(c), cos(c)
	return {
		p,
		vec(cb * cc + sb * sa * sc, ca * sc, -sb * cc + cb * sa * sc),
		vec(-cb * sc + sb * sa * cc, ca * cc, sb * sc + cb * sa * cc),
		vec(sb * ca, -sa, cb * ca),
	}
end
local function por(q: Quadro, x: number, y: number, z: number): vector
	return q[1] + q[2] * x + q[3] * y + q[4] * z
end
Malha.Por = por
function Malha.Dentro(q: Quadro, r: Quadro): Quadro
	local function dir(v: vector)
		return q[2] * v.x + q[3] * v.y + q[4] * v.z
	end
	return { q[1] + dir(r[1]), dir(r[2]), dir(r[3]), dir(r[4]) }
end

-- CAIXA com quinas chanfradas ------------------------------------------------------------------------------------
-- cor pode ser uma cor ou função(face) com face = "X+", "X-", "Y+", "Y-", "Z+", "Z-"
function Malha:Caixa(q: Quadro, sx: number, sy: number, sz: number, cor: vector, chanfro: number?, corTopo: vector?)
	local hx, hy, hz = sx / 2, sy / 2, sz / 2
	local c = min(chanfro or min(sx, sy, sz) * 0.14, hx * 0.98, hy * 0.98, hz * 0.98)
	local ox, X, Y, Z = q[1], q[2], q[3], q[4]
	local ct = corTopo or cor
	local cb = tom(cor, -0.16)
	if c < 1e-4 then
		local v = {}
		for i = 0, 7 do
			v[i] = ox + X * (if i % 2 == 0 then -hx else hx) + Y * (if i // 2 % 2 == 0 then -hy else hy) + Z * (if i // 4 == 0 then -hz else hz)
		end
		self:Quad(v[4], v[5], v[7], v[6], cb, cor)
		self:Quad(v[1], v[0], v[2], v[3], cb, cor)
		self:Quad(v[0], v[4], v[6], v[2], cb, cor)
		self:Quad(v[5], v[1], v[3], v[7], cb, cor)
		self:Quad(v[6], v[7], v[3], v[2], ct)
		self:Quad(v[0], v[1], v[5], v[4], cb)
		return
	end
	local ix, iy, iz = hx - c, hy - c, hz - c
	local function P(x, y, z)
		return ox + X * x + Y * y + Z * z
	end
	local claro = tom(ct, 0.14)
	-- faces
	self:Quad(P(-ix, -iy, hz), P(ix, -iy, hz), P(ix, iy, hz), P(-ix, iy, hz), tom(cor, -0.06), cor)
	self:Quad(P(ix, -iy, -hz), P(-ix, -iy, -hz), P(-ix, iy, -hz), P(ix, iy, -hz), tom(cor, -0.06), cor)
	self:Quad(P(hx, -iy, iz), P(hx, -iy, -iz), P(hx, iy, -iz), P(hx, iy, iz), tom(cor, -0.06), cor)
	self:Quad(P(-hx, -iy, -iz), P(-hx, -iy, iz), P(-hx, iy, iz), P(-hx, iy, -iz), tom(cor, -0.06), cor)
	self:Quad(P(-ix, hy, iz), P(ix, hy, iz), P(ix, hy, -iz), P(-ix, hy, -iz), ct)
	self:Quad(P(-ix, -hy, -iz), P(ix, -hy, -iz), P(ix, -hy, iz), P(-ix, -hy, iz), cb)
	-- arestas de cima (pegam luz), de baixo e em pé
	self:Quad(P(-ix, iy, hz), P(ix, iy, hz), P(ix, hy, iz), P(-ix, hy, iz), claro)
	self:Quad(P(ix, iy, -hz), P(-ix, iy, -hz), P(-ix, hy, -iz), P(ix, hy, -iz), claro)
	self:Quad(P(hx, iy, iz), P(hx, iy, -iz), P(ix, hy, -iz), P(ix, hy, iz), claro)
	self:Quad(P(-hx, iy, -iz), P(-hx, iy, iz), P(-ix, hy, iz), P(-ix, hy, -iz), claro)
	self:Quad(P(-ix, -hy, iz), P(ix, -hy, iz), P(ix, -iy, hz), P(-ix, -iy, hz), cb)
	self:Quad(P(ix, -hy, -iz), P(-ix, -hy, -iz), P(-ix, -iy, -hz), P(ix, -iy, -hz), cb)
	self:Quad(P(ix, -hy, iz), P(ix, -hy, -iz), P(hx, -iy, -iz), P(hx, -iy, iz), cb)
	self:Quad(P(-ix, -hy, -iz), P(-ix, -hy, iz), P(-hx, -iy, iz), P(-hx, -iy, -iz), cb)
	self:Quad(P(ix, -iy, hz), P(hx, -iy, iz), P(hx, iy, iz), P(ix, iy, hz), cor)
	self:Quad(P(-hx, -iy, iz), P(-ix, -iy, hz), P(-ix, iy, hz), P(-hx, iy, iz), cor)
	self:Quad(P(hx, -iy, -iz), P(ix, -iy, -hz), P(ix, iy, -hz), P(hx, iy, -iz), cor)
	self:Quad(P(-ix, -iy, -hz), P(-hx, -iy, -iz), P(-hx, iy, -iz), P(-ix, iy, -hz), cor)
	-- quinas
	for _, a in { 1, -1 } do
		for _, b in { 1, -1 } do
			for _, d in { 1, -1 } do
				local p1, p2, p3 = P(a * hx, b * iy, d * iz), P(a * ix, b * hy, d * iz), P(a * ix, b * iy, d * hz)
				if a * b * d > 0 then
					self:Tri(p1, p2, p3, if b > 0 then claro else cb)
				else
					self:Tri(p1, p3, p2, if b > 0 then claro else cb)
				end
			end
		end
	end
end

-- ELIPSOIDE liso. o: U, V (divisões), De, Ate (graus de latitude, -90 embaixo a 90 em cima), Cor(nx, ny, nz) opcional --------
function Malha:Bola(q: Quadro, rx: number, ry: number, rz: number, cor, o)
	o = o or {}
	local nu, nv = o.U or 16, o.V or 10
	local la0, la1 = math.rad(o.De or -90), math.rad(o.Ate or 90)
	local lo0, lo1 = math.rad(o.Lo0 or 0), math.rad(o.Lo1 or 360)
	local X, Y, Z = q[2], q[3], q[4]
	local fn = type(cor) == "function"
	local fixa = if fn then 0 else self:Cor(cor)
	local ip, nn, ic = {}, {}, {}
	for j = 0, nv do
		local la = la0 + (la1 - la0) * j / nv
		local cl, sl = cos(la), sin(la)
		for i = 0, nu do
			local lo = lo0 + (lo1 - lo0) * i / nu
			local x, y, z = cl * sin(lo), sl, cl * cos(lo)
			local k = j * (nu + 1) + i
			ip[k] = self:Vertice(q[1] + X * (x * rx) + Y * (y * ry) + Z * (z * rz))
			nn[k] = self:Normal(unit(X * (x / rx) + Y * (y / ry) + Z * (z / rz)))
			ic[k] = if fn then self:Cor(cor(x, y, z)) else fixa
		end
	end
	for j = 0, nv - 1 do
		for i = 0, nu - 1 do
			local a = j * (nu + 1) + i
			local b, c, d = a + 1, a + nu + 2, a + nu + 1
			if not (j == 0 and la0 < -1.57) then
				self:Face(ip[a], ip[b], ip[c], nn[a], nn[b], nn[c], ic[a], ic[b], ic[c])
			end
			if not (j == nv - 1 and la1 > 1.57) then
				self:Face(ip[a], ip[c], ip[d], nn[a], nn[c], nn[d], ic[a], ic[c], ic[d])
			end
		end
	end
end

-- pedra lapidada: icosaedro (20 faces) ou subdividido (80), com as pontas tremidas
local OURO = (1 + sqrt(5)) / 2
local ICO_V = {}
for _, p in { { -1, OURO, 0 }, { 1, OURO, 0 }, { -1, -OURO, 0 }, { 1, -OURO, 0 }, { 0, -1, OURO }, { 0, 1, OURO }, { 0, -1, -OURO }, { 0, 1, -OURO }, { OURO, 0, -1 }, { OURO, 0, 1 }, { -OURO, 0, -1 }, { -OURO, 0, 1 } } do
	table.insert(ICO_V, unit(vec(p[1], p[2], p[3])))
end
local ICO_F = { 1, 12, 6, 1, 6, 2, 1, 2, 8, 1, 8, 11, 1, 11, 12, 2, 6, 10, 6, 12, 5, 12, 11, 3, 11, 8, 7, 8, 2, 9, 4, 10, 5, 4, 5, 3, 4, 3, 7, 4, 7, 9, 4, 9, 10, 5, 10, 6, 3, 5, 12, 7, 3, 11, 9, 7, 8, 10, 9, 2 }
local ICO2_V, ICO2_F = table.clone(ICO_V), {}
do
	local meio = {}
	local function m(a: number, b: number): number
		local k = min(a, b) * 100 + max(a, b)
		if not meio[k] then
			table.insert(ICO2_V, unit(ICO_V[a] + ICO_V[b]))
			meio[k] = #ICO2_V
		end
		return meio[k]
	end
	for i = 1, #ICO_F, 3 do
		local a, b, c = ICO_F[i], ICO_F[i + 1], ICO_F[i + 2]
		local ab, bc, ca = m(a, b), m(b, c), m(c, a)
		for _, t in { a, ab, ca, b, bc, ab, c, ca, bc, ab, bc, ca } do
			table.insert(ICO2_F, t)
		end
	end
end
-- cor(nx, ny, nz) ou cor fixa; treme = quanto cada ponta sai do lugar (0 a 0.4); rnd() de 0 a 1
function Malha:Pedra(q: Quadro, rx: number, ry: number, rz: number, cor, treme: number?, rnd, fino: boolean?)
	local V, F = if fino then ICO2_V else ICO_V, if fino then ICO2_F else ICO_F
	local X, Y, Z = q[2], q[3], q[4]
	local pts = table.create(#V)
	for i, v in V do
		local k = if treme and treme > 0 then 1 + (rnd() - 0.5) * 2 * treme else 1
		pts[i] = q[1] + X * (v.x * rx * k) + Y * (v.y * ry * k) + Z * (v.z * rz * k)
	end
	local fn = type(cor) == "function"
	for i = 1, #F, 3 do
		local a, b, c = pts[F[i]], pts[F[i + 1]], pts[F[i + 2]]
		if fn then
			local n = cross(b - a, c - a)
			local m = mag(n)
			if m > 1e-9 then
				self:Tri(a, b, c, cor(n.x / m, n.y / m, n.z / m))
			end
		else
			self:Tri(a, b, c, cor)
		end
	end
end

-- LASCA: folha dobrada e pontuda, a unidade de todo pelo ------------------------------------------------------------
-- p = raiz na pele, f = para onde aponta, n = para fora
function Malha:Lasca(p: vector, f: vector, n: vector, comp: number, larg: number, alt: number, curva: number, c0: vector, c1: vector, simples: boolean?)
	local lado = cross(f, n)
	local w = larg / 2
	local A = p - f * (comp * 0.1) - n * (alt * 0.4)
	local meio = p + f * (comp * 0.36) + n * (curva * 0.3)
	local B, C = meio + lado * w, meio - lado * w
	local M = meio + n * alt
	local T = p + f * comp + n * curva
	local cm = c0 + (c1 - c0) * 0.45
	self:Tri(A, B, M, c0, cm, cm)
	self:Tri(C, A, M, cm, c0, cm)
	self:Tri(B, T, M, cm, c1, cm)
	self:Tri(T, C, M, c1, cm, cm)
	if not simples then
		local s = tom(c0, -0.3)
		self:Tri(A, C, T, s)
		self:Tri(A, T, B, s)
	end
end

-- ESCAMA: concha arredondada com o meio alto e a borda em outro tom ----------------------------------------------------
function Malha:Escama(p: vector, f: vector, n: vector, comp: number, larg: number, alt: number, c0: vector, c1: vector, pontuda: boolean?)
	local lado = cross(f, n)
	local w = larg / 2
	local M = p + f * (comp * 0.42) + n * alt
	local function P(x: number, z: number, y: number?)
		return p + f * (comp * x) + lado * (w * z) + n * (y or 0)
	end
	local A, B = P(0, -0.7, -alt * 0.6), P(0, 0.7, -alt * 0.6)
	local R, L = P(0.52, 1), P(0.52, -1)
	if pontuda then
		local F = P(1.06, 0)
		self:Tri(M, A, B, c0)
		self:Tri(M, B, R, c0, c0, c1)
		self:Tri(M, R, F, c0, c1, c1)
		self:Tri(M, F, L, c0, c1, c1)
		self:Tri(M, L, A, c0, c1, c0)
		return
	end
	local FR, F, FL = P(0.86, 0.62), P(1, 0), P(0.86, -0.62)
	self:Tri(M, B, R, c0, c0, c1)
	self:Tri(M, R, FR, c0, c1, c1)
	self:Tri(M, FR, F, c0, c1, c1)
	self:Tri(M, F, FL, c0, c1, c1)
	self:Tri(M, FL, L, c0, c1, c1)
	self:Tri(M, L, A, c0, c1, c0)
end

-- PENA comprida, dos dois lados, com nervura no meio, barbas em degraus e ponta colorida -------------------------------------
-- f = direção, n = face de cima, curva = quanto a ponta cai (-) ou sobe (+), s = divisões
function Malha:Pena(p: vector, f: vector, n: vector, comp: number, larg: number, curva: number, c0: vector, c1: vector, s: number?, ponta: vector?, esp: number?)
	local lado = cross(f, n)
	s = s or 5
	esp = esp or larg * 0.07
	local ant0, antE, antD
	local topoCor = ponta or c1
	for i = 0, s :: number do
		local t = i / (s :: number)
		local w = larg / 2 * (if t < 0.12 then 0.25 + t * 5 else 0.85 + 0.15 * sin(t * pi)) * (if t > 0.72 then sqrt(max(0, 1 - ((t - 0.72) / 0.28) ^ 2)) else 1)
		local c = p + f * (comp * t) + n * (curva * t * t)
		local e, d = c - lado * w, c + lado * w
		if ant0 then
			local tm = (i - 0.5) / (s :: number)
			local cor = if tm > 0.74 then topoCor else c0 + (c1 - c0) * tm
			cor = if i % 2 == 0 then tom(cor, -0.05) else cor
			local claro = tom(cor, 0.12)
			local sobe = n * (esp :: number)
			-- cima (duas águas em volta da nervura) e baixo
			self:Quad(ant0 + sobe, c + sobe, e, antE, claro, cor)
			self:Quad(antD, d, c + sobe, ant0 + sobe, cor, claro)
			local s2 = tom(cor, -0.2)
			self:Quad(antE, e, c - sobe * 0.6, ant0 - sobe * 0.6, s2)
			self:Quad(ant0 - sobe * 0.6, c - sobe * 0.6, d, antD, s2)
		end
		ant0, antE, antD = c, e, d
	end
end

-- LADRILHO sobre quatro cantos da pele (anti-horário visto de fora), com beirada inclinada -------------------------------------
function Malha:Ladrilho(a: vector, b: vector, c: vector, d: vector, alt: number, folga: number, cor: vector, soTopo: boolean?)
	local n = cross(c - a, d - b)
	local m = mag(n)
	if m < 1e-9 then
		return
	end
	n /= m
	local meio = (a + b + c + d) / 4
	local k = 1 - folga
	local s = n * alt
	local a2, b2, c2, d2 = meio + (a - meio) * k + s, meio + (b - meio) * k + s, meio + (c - meio) * k + s, meio + (d - meio) * k + s
	self:Quad(a2, b2, c2, d2, cor)
	if soTopo then
		return
	end
	local fundo = n * (-alt * 0.35 - 0.02)
	local e = 1 - folga * 0.25
	local a1, b1, c1, d1 = meio + (a - meio) * e + fundo, meio + (b - meio) * e + fundo, meio + (c - meio) * e + fundo, meio + (d - meio) * e + fundo
	local s1 = tom(cor, -0.2)
	self:Quad(a1, b1, b2, a2, s1)
	self:Quad(b1, c1, c2, b2, s1)
	self:Quad(c1, d1, d2, c2, s1)
	self:Quad(d1, a1, a2, d2, s1)
end

-- CURVA: pontos de Bézier cúbica
function Malha.Bezier(p0: vector, p1: vector, p2: vector, p3: vector, n: number): { vector }
	local r = table.create(n + 1)
	for i = 0, n do
		local t = i / n
		local u = 1 - t
		r[i + 1] = p0 * (u * u * u) + p1 * (3 * u * u * t) + p2 * (3 * u * t * t) + p3 * (t * t * t)
	end
	return r
end
-- curva suave que passa por todos os pontos dados
function Malha.Suave(pts: { vector }, porTrecho: number): { vector }
	local n = #pts
	local r = { pts[1] }
	for i = 1, n - 1 do
		local a, b, c, d = pts[max(i - 1, 1)], pts[i], pts[i + 1], pts[min(i + 2, n)]
		for k = 1, porTrecho do
			local t = k / porTrecho
			local t2, t3 = t * t, t * t * t
			table.insert(r, (b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t2 + (b * 3 - a - c * 3 + d) * t3) * 0.5)
		end
	end
	return r
end
-- eixos transportados ao longo da curva, sem torcer
local function trilho(pts: { vector }, cima: vector?): ({ vector }, { vector }, { vector })
	local n = #pts
	local T, U, L = table.create(n), table.create(n), table.create(n)
	for i = 1, n do
		local d = pts[min(i + 1, n)] - pts[max(i - 1, 1)]
		T[i] = if mag(d) > 1e-6 then unit(d) else (T[i - 1] or Z0)
	end
	local u = cima or Y0
	for i = 1, n do
		u = u - T[i] * dot(u, T[i])
		if mag(u) < 1e-3 then
			u = reto(T[i])
		end
		u = unit(u)
		U[i] = u
		L[i] = cross(u, T[i])
	end
	return T, U, L
end
Malha.Trilho = trilho

--[[ TUBO ao longo de uma curva. raio(t) ou lista de raios; cor(t, a, i) ou cor fixa.
	o: Lados, Cima, Achata (largura / altura), Liso (normais suaves), Gomos (cada trecho sai um degrau, como chifre ou tromba),
	Fecha (tampas), Torce (voltas) ]]
function Malha:Tubo(pts: { vector }, raio, cor, o)
	o = o or {}
	local n = #pts
	local lados = o.Lados or 8
	local T, U, L = trilho(pts, o.Cima)
	local achata = o.Achata or 1
	local fnR, fnC = type(raio) == "function", type(cor) == "function"
	local function R(i: number): number
		return if fnR then raio((i - 1) / (n - 1)) else (raio :: any)[i] or raio
	end
	if type(raio) == "number" then
		local r0 = raio
		R = function()
			return r0
		end
	end
	local function anel(i: number, k: number)
		local r = R(i) * k
		local giro = (o.Torce or 0) * 2 * pi * (i - 1) / (n - 1)
		local a = table.create(lados)
		for j = 1, lados do
			local an = (j - 1) / lados * 2 * pi + giro
			a[j] = pts[i] + L[i] * (sin(an) * r * achata) + U[i] * (cos(an) * r)
		end
		return a
	end
	if o.Gomos then
		-- cada gomo é um tronco de cone que começa mais largo do que o anterior terminou
		local abre = o.Abre or 1.1
		for i = 1, n - 1 do
			local t = (i - 0.5) / (n - 1)
			local base = if fnC then cor(t, 0, i) else (if i % 2 == 0 and o.Cor2 then o.Cor2 else cor)
			local a, b = anel(i, abre), anel(i + 1, 0.97)
			local antes = anel(i, 0.94)
			local claro, escuro = tom(base, 0.1), tom(base, -0.2)
			for j = 1, lados do
				local k = j % lados + 1
				self:Quad(a[k], a[j], b[j], b[k], if j % 2 == 0 then claro else base, base)
				self:Quad(antes[k], antes[j], a[j], a[k], escuro)
			end
		end
	else
		local ip, nn, ic = {}, {}, {}
		for i = 1, n do
			local a = anel(i, 1)
			local t = (i - 1) / (n - 1)
			for j = 1, lados do
				ip[(i - 1) * lados + j] = a[j]
				nn[(i - 1) * lados + j] = unit(a[j] - pts[i] + T[i] * 1e-4)
				ic[(i - 1) * lados + j] = if fnC then cor(t, (j - 1) / lados, i) else cor
			end
		end
		if o.Liso then
			local vi, ni, ci = {}, {}, {}
			for k = 1, n * lados do
				vi[k], ni[k], ci[k] = self:Vertice(ip[k]), self:Normal(nn[k]), self:Cor(ic[k])
			end
			for i = 1, n - 1 do
				for j = 1, lados do
					local a, b = (i - 1) * lados + j, (i - 1) * lados + j % lados + 1
					local c, d = b + lados, a + lados
					self:Face(vi[b], vi[a], vi[d], ni[b], ni[a], ni[d], ci[b], ci[a], ci[d])
					self:Face(vi[b], vi[d], vi[c], ni[b], ni[d], ni[c], ci[b], ci[d], ci[c])
				end
			end
		else
			for i = 1, n - 1 do
				for j = 1, lados do
					local a, b = (i - 1) * lados + j, (i - 1) * lados + j % lados + 1
					local c, d = b + lados, a + lados
					self:Quad(ip[b], ip[a], ip[d], ip[c], ic[a], ic[d])
				end
			end
		end
	end
	if o.Fecha ~= false then
		local a, b = anel(1, if o.Gomos then (o.Abre or 1.1) else 1), anel(n, if o.Gomos then 0.97 else 1)
		local c0 = if fnC then cor(0, 0, 1) else cor
		local c1 = if fnC then cor(1, 0, n) else cor
		if R(1) > 1e-3 then
			for j = 1, lados do
				self:Tri(pts[1] - T[1] * (o.Bico0 or 0), a[j], a[j % lados + 1], c0)
			end
		end
		if R(n) > 1e-3 then
			for j = 1, lados do
				self:Tri(pts[n] + T[n] * (o.Bico or 0), b[j % lados + 1], b[j], c1)
			end
		end
	end
end

-- cone simples (dentes, garras, espinhos)
function Malha:Cone(p: vector, dir: vector, r: number, h: number, c0: vector, c1: vector?, lados: number?, curva: vector?)
	lados = lados or 6
	dir = unit(dir)
	local x = reto(dir)
	local y = cross(dir, x)
	local ponta = p + dir * h + (curva or vec(0, 0, 0))
	local meio = p + dir * (h * 0.5) + (curva or vec(0, 0, 0)) * 0.22
	c1 = c1 or c0
	local cm = (c0 + (c1 :: vector)) / 2
	for j = 1, lados :: number do
		local a0, a1 = (j - 1) / (lados :: number) * 2 * pi, j / (lados :: number) * 2 * pi
		local d0, d1 = x * cos(a0) + y * sin(a0), x * cos(a1) + y * sin(a1)
		self:Quad(p + d0 * r, p + d1 * r, meio + d1 * r * 0.62, meio + d0 * r * 0.62, c0, cm)
		self:Tri(meio + d0 * r * 0.62, meio + d1 * r * 0.62, ponta, cm, cm, c1)
	end
end

-- TORNO: gira um perfil { {raio, altura}, ... } de baixo para cima em volta do Y do quadro. cor(t, a) ou fixa -----------------
function Malha:Torno(q: Quadro, perfil: { { number } }, lados: number, cor, o)
	o = o or {}
	local fn = type(cor) == "function"
	local n = #perfil
	local treme = o.Treme
	local function P(i: number, j: number): vector
		local a = j / lados * 2 * pi + (o.Giro or 0)
		local r = perfil[i][1]
		if treme then
			r *= treme(i, j % lados)
		end
		return por(q, sin(a) * r * (o.Achata or 1), perfil[i][2], cos(a) * r)
	end
	for i = 1, n - 1 do
		local c0 = if perfil[i][3] then perfil[i][3] :: any else nil
		for j = 0, lados - 1 do
			local ca, cb
			if fn then
				ca, cb = cor((i - 1) / (n - 1), j / lados, i, j), cor(i / (n - 1), j / lados, i + 1, j)
			else
				ca = c0 or cor
				cb = c0 or cor
			end
			local a, b, c, d = P(i, j), P(i, j + 1), P(i + 1, j + 1), P(i + 1, j)
			if perfil[i][1] < 1e-4 then
				self:Tri(a, c, d, ca, cb, cb)
			elseif perfil[i + 1][1] < 1e-4 then
				self:Tri(a, b, c, ca, ca, cb)
			else
				self:Quad(a, b, c, d, ca, cb)
			end
		end
	end
end

-- TORO (boias, argolas, halos). cor(volta, tubo) ou fixa
function Malha:Toro(q: Quadro, R: number, r: number, nR: number, nr: number, cor, o)
	o = o or {}
	local fn = type(cor) == "function"
	local ate = o.Ate or 1
	local ip, nn, ic = {}, {}, {}
	for i = 0, nR do
		local a = i / nR * 2 * pi * ate
		local dx, dz = sin(a), cos(a)
		for j = 0, nr do
			local b = j / nr * 2 * pi
			local k = i * (nr + 1) + j
			local ry = r * (o.Alto or 1)
			ip[k] = self:Vertice(por(q, dx * (R + r * cos(b)), ry * sin(b), dz * (R + r * cos(b))))
			nn[k] = self:Normal(unit(q[2] * (dx * cos(b)) + q[3] * sin(b) + q[4] * (dz * cos(b))))
			ic[k] = self:Cor(if fn then cor(i / nR, j / nr) else cor)
		end
	end
	for i = 0, nR - 1 do
		for j = 0, nr - 1 do
			local a = i * (nr + 1) + j
			local b, d = a + nr + 1, a + 1
			local c = b + 1
			local pinta = if fn then self:Cor(cor((i + 0.5) / nR, (j + 0.5) / nr)) else ic[a]
			if o.Suave == false then
				pinta = pinta
			end
			self:Face(ip[a], ip[b], ip[c], nn[a], nn[b], nn[c], pinta, pinta, pinta)
			self:Face(ip[a], ip[c], ip[d], nn[a], nn[c], nn[d], pinta, pinta, pinta)
		end
	end
end

-- CRISTAL: prisma facetado que afina, com ponta. Cada face num tom -----------------------------------------------------------
function Malha:Cristal(p: vector, dir: vector, r: number, h: number, cor: vector, lados: number?, rnd)
	lados = lados or 6
	dir = unit(dir)
	local x = reto(dir)
	local y = cross(dir, x)
	local claro = tom(cor, 0.45)
	local desvio = if rnd then rnd() * pi else 0
	local ponta = p + dir * h + (if rnd then x * ((rnd() - 0.5) * r * 0.8) else vec(0, 0, 0))
	local ombro = 0.68 + (if rnd then rnd() * 0.12 else 0)
	for j = 1, lados :: number do
		local a0, a1 = (j - 1) / (lados :: number) * 2 * pi + desvio, j / (lados :: number) * 2 * pi + desvio
		local d0, d1 = x * cos(a0) + y * sin(a0), x * cos(a1) + y * sin(a1)
		local k = ((j * 7) % 5) / 5
		local c0, c1 = tom(cor, -0.22 + k * 0.2), tom(cor, 0.02 + k * 0.28)
		self:Quad(p + d0 * r * 0.72, p + d1 * r * 0.72, p + dir * (h * ombro) + d1 * r, p + dir * (h * ombro) + d0 * r, c0, c1)
		self:Tri(p + dir * (h * ombro) + d0 * r, p + dir * (h * ombro) + d1 * r, ponta, c1, c1, claro)
	end
end

-- PLACA RECORTADA: contorno 2D (anti-horário no plano XY do quadro) com espessura em Z e beirada chanfrada ------------------------
local function cruz2(ax: number, ay: number, bx: number, by: number, cx: number, cy: number): number
	return (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
end
local function triangular(pts: { { number } }): { number }
	-- orelhas: serve para qualquer contorno sem furos
	local n = #pts
	local idx, r = table.create(n), {}
	for i = 1, n do
		idx[i] = i
	end
	local guarda = 0
	while #idx > 3 and guarda < 4000 do
		guarda += 1
		local achou = false
		for i = 1, #idx do
			local a, b, c = idx[(i - 2) % #idx + 1], idx[i], idx[i % #idx + 1]
			local A, B, C = pts[a], pts[b], pts[c]
			if cruz2(A[1], A[2], B[1], B[2], C[1], C[2]) > 1e-9 then
				local livre = true
				for _, k in idx do
					if k ~= a and k ~= b and k ~= c then
						local P = pts[k]
						if cruz2(A[1], A[2], B[1], B[2], P[1], P[2]) >= 0 and cruz2(B[1], B[2], C[1], C[2], P[1], P[2]) >= 0 and cruz2(C[1], C[2], A[1], A[2], P[1], P[2]) >= 0 then
							livre = false
							break
						end
					end
				end
				if livre then
					table.insert(r, a)
					table.insert(r, b)
					table.insert(r, c)
					table.remove(idx, i)
					achou = true
					break
				end
			end
		end
		if not achou then
			break
		end
	end
	if #idx >= 3 then
		for i = 2, #idx - 1 do
			table.insert(r, idx[1])
			table.insert(r, idx[i])
			table.insert(r, idx[i + 1])
		end
	end
	return r
end
function Malha:Recorte(q: Quadro, pts: { { number } }, esp: number, cor: vector, o)
	o = o or {}
	local n = #pts
	local lado = o.Lado or tom(cor, -0.24)
	local fundo = o.Fundo or tom(cor, -0.12)
	local h = esp / 2
	local ch = o.Chanfro or 0
	local dentro = pts
	if ch > 0 then
		-- encolhe o contorno ao longo das bissetrizes
		dentro = table.create(n)
		for i = 1, n do
			local a, b, c = pts[(i - 2) % n + 1], pts[i], pts[i % n + 1]
			local e1x, e1y, e2x, e2y = b[1] - a[1], b[2] - a[2], c[1] - b[1], c[2] - b[2]
			local l1, l2 = max(sqrt(e1x * e1x + e1y * e1y), 1e-6), max(sqrt(e2x * e2x + e2y * e2y), 1e-6)
			local nx, ny = -(e1y / l1 + e2y / l2), e1x / l1 + e2x / l2
			local l = max(sqrt(nx * nx + ny * ny), 0.35)
			dentro[i] = { b[1] + nx / l * ch, b[2] + ny / l * ch }
		end
	end
	local tr = triangular(dentro)
	local function P(p, z: number): vector
		return por(q, p[1], p[2], z)
	end
	for i = 1, #tr, 3 do
		local a, b, c = dentro[tr[i]], dentro[tr[i + 1]], dentro[tr[i + 2]]
		self:Tri(P(a, h), P(b, h), P(c, h), cor)
		if not o.SemFundo then
			self:Tri(P(a, -h), P(c, -h), P(b, -h), fundo)
		end
	end
	local claro = tom(cor, 0.16)
	for i = 1, n do
		local j = i % n + 1
		if ch > 0 then
			self:Quad(P(pts[i], h - ch), P(pts[j], h - ch), P(dentro[j], h), P(dentro[i], h), claro)
			self:Quad(P(pts[i], -h + ch), P(pts[j], -h + ch), P(pts[j], h - ch), P(pts[i], h - ch), lado)
			if not o.SemFundo then
				self:Quad(P(dentro[i], -h), P(dentro[j], -h), P(pts[j], -h + ch), P(pts[i], -h + ch), lado)
			end
		else
			self:Quad(P(pts[i], -h), P(pts[j], -h), P(pts[j], h), P(pts[i], h), lado)
		end
	end
end

-- contornos prontos
function Malha.Estrela(pontas: number, r1: number, r2: number, giro: number?): { { number } }
	local r = {}
	for i = 0, pontas * 2 - 1 do
		local a = i / pontas * pi + (giro or pi / 2)
		local k = if i % 2 == 0 then r1 else r2
		table.insert(r, { cos(a) * k, sin(a) * k })
	end
	return r
end
function Malha.Poligono(lados: number, rx: number, ry: number?, giro: number?): { { number } }
	local r = {}
	for i = 0, lados - 1 do
		local a = i / lados * 2 * pi + (giro or 0)
		table.insert(r, { cos(a) * rx, sin(a) * (ry or rx) })
	end
	return r
end
function Malha.Engrenagem(dentes: number, r1: number, r2: number): { { number } }
	local r = {}
	for i = 0, dentes - 1 do
		local a = i / dentes * 2 * pi
		local p = 2 * pi / dentes
		for _, d in { { 0, r2 }, { 0.22, r2 }, { 0.3, r1 }, { 0.72, r1 }, { 0.8, r2 } } do
			table.insert(r, { cos(a + d[1] * p) * d[2], sin(a + d[1] * p) * d[2] })
		end
	end
	return r
end

--[[ TALHA: bloco de oito cantos livres com as arestas chanfradas (pedra lavrada, tábua torta, telha, aduela de arco).
	c = cantos na ordem dos eixos: ---, +--, -+-, ++-, --+, +-+, -++, +++ (x, y, z).
	o: Topo (cor de cima), Sem = { ["Z-"] = true... } faces que ninguém vê, Claro (quanto a aresta clareia) ]]
function Malha:Talha(c: { vector }, ch: number, cor: vector, o)
	o = o or {}
	local sem = o.Sem or {}
	local c1, c2, c3, c4, c5, c6, c7, c8 = c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8]
	local function P(u: number, v: number, w: number): vector
		local a, b = c1 + (c2 - c1) * u, c3 + (c4 - c3) * u
		local d, e = c5 + (c6 - c5) * u, c7 + (c8 - c7) * u
		local f, g = a + (b - a) * v, d + (e - d) * v
		return f + (g - f) * w
	end
	local a = min(ch / max(mag(c2 - c1), 1e-4), 0.46)
	local b = min(ch / max(mag(c3 - c1), 1e-4), 0.46)
	local d = min(ch / max(mag(c5 - c1), 1e-4), 0.46)
	local A, B, D = 1 - a, 1 - b, 1 - d
	local topo = o.Topo or cor
	local claro, fundo = tom(topo, o.Claro or 0.16), tom(cor, -0.2)
	local lado, meio = tom(cor, -0.07), tom(cor, 0.07)
	local zm, zM, xm, xM, ym, yM = not sem["Z-"], not sem["Z+"], not sem["X-"], not sem["X+"], not sem["Y-"], not sem["Y+"]
	if zM then
		self:Quad(P(a, b, 1), P(A, b, 1), P(A, B, 1), P(a, B, 1), lado, cor)
	end
	if zm then
		self:Quad(P(A, b, 0), P(a, b, 0), P(a, B, 0), P(A, B, 0), lado, cor)
	end
	if xM then
		self:Quad(P(1, b, D), P(1, b, d), P(1, B, d), P(1, B, D), lado, cor)
	end
	if xm then
		self:Quad(P(0, b, d), P(0, b, D), P(0, B, D), P(0, B, d), lado, cor)
	end
	if yM then
		self:Quad(P(a, 1, D), P(A, 1, D), P(A, 1, d), P(a, 1, d), topo)
	end
	if ym then
		self:Quad(P(a, 0, d), P(A, 0, d), P(A, 0, D), P(a, 0, D), fundo)
	end
	if yM and zM then
		self:Quad(P(a, B, 1), P(A, B, 1), P(A, 1, D), P(a, 1, D), claro)
	end
	if yM and zm then
		self:Quad(P(A, B, 0), P(a, B, 0), P(a, 1, d), P(A, 1, d), claro)
	end
	if yM and xM then
		self:Quad(P(1, B, D), P(1, B, d), P(A, 1, d), P(A, 1, D), claro)
	end
	if yM and xm then
		self:Quad(P(0, B, d), P(0, B, D), P(a, 1, D), P(a, 1, d), claro)
	end
	if ym and zM then
		self:Quad(P(a, 0, D), P(A, 0, D), P(A, b, 1), P(a, b, 1), fundo)
	end
	if ym and zm then
		self:Quad(P(A, 0, d), P(a, 0, d), P(a, b, 0), P(A, b, 0), fundo)
	end
	if ym and xM then
		self:Quad(P(A, 0, D), P(A, 0, d), P(1, b, d), P(1, b, D), fundo)
	end
	if ym and xm then
		self:Quad(P(a, 0, d), P(a, 0, D), P(0, b, D), P(0, b, d), fundo)
	end
	if xM and zM then
		self:Quad(P(A, b, 1), P(1, b, D), P(1, B, D), P(A, B, 1), meio)
	end
	if xm and zM then
		self:Quad(P(0, b, D), P(a, b, 1), P(a, B, 1), P(0, B, D), meio)
	end
	if xM and zm then
		self:Quad(P(1, b, d), P(A, b, 0), P(A, B, 0), P(1, B, d), meio)
	end
	if xm and zm then
		self:Quad(P(a, b, 0), P(0, b, d), P(0, B, d), P(a, B, 0), meio)
	end
	for u = 0, 1 do
		for v = 0, 1 do
			for w = 0, 1 do
				if (if u == 1 then xM else xm) and (if v == 1 then yM else ym) and (if w == 1 then zM else zm) then
					local iu, iv, iw = if u == 1 then A else a, if v == 1 then B else b, if w == 1 then D else d
					local p1, p2, p3 = P(u, iv, iw), P(iu, v, iw), P(iu, iv, w)
					if (u + v + w) % 2 == 1 then
						self:Tri(p1, p2, p3, if v == 1 then claro else fundo)
					else
						self:Tri(p1, p3, p2, if v == 1 then claro else fundo)
					end
				end
			end
		end
	end
end
-- os oito cantos de uma caixa no quadro q, tremidos. treme em studs; rnd() de 0 a 1
function Malha.Cantos(q: Quadro, sx: number, sy: number, sz: number, treme: number?, rnd): { vector }
	local r = table.create(8)
	for w = -1, 1, 2 do
		for v = -1, 1, 2 do
			for u = -1, 1, 2 do
				local x, y, z = u * sx / 2, v * sy / 2, w * sz / 2
				if treme then
					x += (rnd() - 0.5) * 2 * treme
					y += (rnd() - 0.5) * 2 * treme
					z += (rnd() - 0.5) * 2 * treme
				end
				table.insert(r, por(q, x, y, z))
			end
		end
	end
	return r
end

-- MEDIDAS E ACABAMENTO ---------------------------------------------------------------------------------------------------------
function Malha:Medir(): (vector, vector)
	local a, b = vec(1e9, 1e9, 1e9), vec(-1e9, -1e9, -1e9)
	for _, p in self.P do
		a, b = vector.min(a, p), vector.max(b, p)
	end
	return a, b
end

-- junta outra malha dentro desta (mesmo espaço)
function Malha:Somar(o)
	local dp, dn = self.nP, self.nN
	table.move(o.P, 1, o.nP, dp + 1, self.P)
	table.move(o.N, 1, o.nN, dn + 1, self.N)
	self.nP += o.nP
	self.nN += o.nN
	local mapa = {}
	for i, k in o.C do
		local j = self._c[k]
		if not j then
			j = self.nC + 1
			self.nC = j
			self.C[j] = k
			self._c[k] = j
		end
		mapa[i] = j
	end
	local t, base = self.T, self.nT * 9
	for i = 1, o.nT * 9, 9 do
		local s = o.T
		t[base + i], t[base + i + 1], t[base + i + 2] = s[i] + dp, s[i + 1] + dp, s[i + 2] + dp
		t[base + i + 3], t[base + i + 4], t[base + i + 5] = s[i + 3] + dn, s[i + 4] + dn, s[i + 5] + dn
		t[base + i + 6], t[base + i + 7], t[base + i + 8] = mapa[s[i + 6]], mapa[s[i + 7]], mapa[s[i + 8]]
	end
	self.nT += o.nT
end

-- cola outra malha num quadro, com escala; tinta multiplica as cores (para as partes modeladas quase brancas)
function Malha:Colar(o, q: Quadro, k: number, tinta: vector?)
	local dp, dn = self.nP, self.nN
	local e, x, y, z = q[1], q[2], q[3], q[4]
	local P, N = self.P, self.N
	for i, p in o.P do
		P[dp + i] = e + (x * p.x + y * p.y + z * p.z) * k
	end
	for i, n in o.N do
		N[dn + i] = x * n.x + y * n.y + z * n.z
	end
	self.nP += o.nP
	self.nN += o.nN
	local mapa = {}
	for i, c in o.C do
		mapa[i] = self:Cor(if tinta then Tinta.Abrir(c) * tinta else Tinta.Abrir(c))
	end
	local t, base, s = self.T, self.nT * 9, o.T
	for i = 1, o.nT * 9, 9 do
		t[base + i], t[base + i + 1], t[base + i + 2] = s[i] + dp, s[i + 1] + dp, s[i + 2] + dp
		t[base + i + 3], t[base + i + 4], t[base + i + 5] = s[i + 3] + dn, s[i + 4] + dn, s[i + 5] + dn
		t[base + i + 6], t[base + i + 7], t[base + i + 8] = mapa[s[i + 6]], mapa[s[i + 7]], mapa[s[i + 8]]
	end
	self.nT += o.nT
end

-- sorteio próprio: o mesmo desenho aqui, no Studio e no celular
function Malha.Sorteio(semente: number)
	local s = semente % 2147483646 + 1
	return function(a: number?, b: number?): number
		s = (s * 16807) % 2147483647
		local r = (s - 1) / 2147483646
		if a then
			return a + ((b :: number) - a) * r
		end
		return r
	end
end

return Malha
