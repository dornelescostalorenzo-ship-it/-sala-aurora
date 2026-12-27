--!native
--!nonstrict
--[[
	OBRA: a bancada do cenário. Cada objeto do mapa (árvore, cerca, celeiro, coral...) é uma Obra: um punhado de
	malhas, uma por material, montadas com as peças daqui: copa de folhas, tronco com casca, tábua com veio,
	telha, pedra lavrada, corda torcida, capim, pano.

	Q é o detalhe: 2 = perto (PC), 1 = longe ou celular. +Y é para cima; a frente dos objetos é -Z.
]]
local Malha = require(script.Parent.Parent.Malha)
local Tinta = Malha.Tinta

local vec, cross, dot, mag, unit = vector.create, vector.cross, vector.dot, vector.magnitude, vector.normalize
local sin, cos, pi, max, min, floor, abs = math.sin, math.cos, math.pi, math.max, math.min, math.floor, math.abs
local tom, varia, cor, mistura = Tinta.Tom, Tinta.Varia, Tinta.De, Tinta.Mistura
local por, dentro, girado = Malha.Por, Malha.Dentro, Malha.Girado
local X, Y, Z, NADA = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1), vec(0, 0, 0)

local Obra = {}
Obra.__index = Obra

function Obra.Nova(semente: number, q: number, cores)
	return setmetatable({ M = {}, R = Malha.Sorteio(semente * 7919 + 13), Q = q, C = cores or {} }, Obra)
end
-- malha de um material
function Obra:De(nome: string)
	local m = self.M[nome]
	if not m then
		m = Malha.Nova()
		self.M[nome] = m
	end
	return m
end
-- cor número i da paleta do objeto, ou a padrão
function Obra:Cor(i: number, padrao: string): vector
	return cor(self.C[i] or padrao)
end
-- quantidade que acompanha o detalhe
function Obra:N(perto: number, longe: number): number
	return if self.Q >= 2 then perto else longe
end

-- põe outro objeto do catálogo aqui dentro: quadro, escala e op { V, C, P, T (cor das partes tingidas), Q, Sem (materiais) }
function Obra:Usar(tipo: string, q, k: number?, op)
	op = op or {}
	local o = Obra.Nova(floor(self.R() * 1e6), op.Q or self.Q, op.C)
	o.V, o.P = op.V or 1, op.P or {}
	Obra.Tipos[tipo](o, o.V)
	for nome, m in o.M do
		local tinta = nil
		if string.sub(nome, 1, 2) == "T_" then
			nome = string.sub(nome, 3)
			tinta = cor(op.T or "#2FA0F5")
		end
		if not (op.Sem and op.Sem[nome]) then
			self:De(nome):Colar(m, q, k or 1, tinta)
		end
	end
end

-- quadro em (x, y, z) girado em graus
local function em(x: number, y: number, z: number, rx: number?, ry: number?, rz: number?)
	return girado(vec(x, y, z), rx, ry, rz)
end
Obra.Em = em
Obra.Base = em(0, 0, 0)
-- quadro r dentro de q, com a mesma escrita
function Obra.No(q, x: number, y: number, z: number, rx: number?, ry: number?, rz: number?)
	return dentro(q, girado(vec(x, y, z), rx, ry, rz))
end
local no = Obra.No

-- direções bem espalhadas numa esfera; i de 1 a n
local function espiral(i: number, n: number, deslize: number): vector
	local y = 1 - (i - 0.5) / n * 2
	local r = math.sqrt(max(0, 1 - y * y))
	local a = i * 2.399963 + deslize
	return vec(sin(a) * r, y, cos(a) * r)
end
Obra.Espiral = espiral

--------------------------------------------------------------------------------------------------- plantas
--[[ Copa: folhas em camadas em volta de um miolo escuro, caindo como telhas. As de cima pegam sol.
	c0 = sombra, c1 = luz. o: Queda (0 a 1), Aberta (quanto levanta), De (só acima desta altura), Escama ]]
function Obra:Copa(mat: string, c: vector, rx: number, ry: number, rz: number, n: number, comp: number, larg: number, c0: vector, c1: vector, o)
	o = o or {}
	local m, R = self:De(mat), self.R
	local giro = R() * 6
	local de = o.De or -0.86
	m:Pedra({ c, X, Y, Z }, rx * 0.84, ry * 0.84, rz * 0.84, function(_, ny)
		return tom(c0, -0.16 + ny * 0.12)
	end, 0.1, R, n > 40)
	for i = 1, n do
		local d = espiral(i, n, giro)
		if d.y >= de then
			local k = 0.88 + R() * 0.16
			local p = c + vec(d.x * rx, d.y * ry, d.z * rz) * k
			local nn = unit(vec(d.x / rx, d.y / ry, d.z / rz))
			local baixo = vec(R() - 0.5, -0.9, R() - 0.5)
			local f = baixo - nn * dot(baixo, nn)
			f = if mag(f) < 0.12 then unit(cross(nn, X + Z * 0.3)) else unit(f)
			-- vira um pouco para o lado
			local lado = cross(f, nn)
			f = unit(f + lado * ((R() - 0.5) * 0.9))
			local s = 0.8 + R() * 0.45
			local luz = max(0, min(1, 0.5 + d.y * 0.42 + (R() - 0.5) * 0.36))
			local a, b = mistura(c0, c1, luz * 0.75), mistura(c0, c1, min(1, luz + 0.3))
			if o.Escama then
				m:Escama(p, f, nn, comp * s, larg * s, larg * 0.22, a, b, o.Escama == "pontuda")
			else
				m:Lasca(p, f, nn, comp * s, larg * s, larg * 0.2, comp * (o.Aberta or 0.16) * (0.6 + R() * 0.8), a, b, true)
			end
		end
	end
end

-- Tronco com casca em gomos: o contorno vai e volta e a cor acompanha. raio(t); o: Lados, Funda, Raiz (alarga embaixo)
function Obra:Tronco(mat: string, pts: { vector }, raio, base: vector, o)
	o = o or {}
	local m, R = self:De(mat), self.R
	local lados = o.Lados or self:N(12, 8)
	local funda = o.Funda or 0.13
	local _, U, L = Malha.Trilho(pts, o.Cima or Z)
	local n = #pts
	local antes, tintas, primeiro
	local rug = {}
	for j = 1, lados do
		rug[j] = 1 + (if j % 2 == 0 then funda else -funda) + (R() - 0.5) * 0.1
	end
	for i = 1, n do
		local t = (i - 1) / (n - 1)
		local r = raio(t)
		local anel, cs = table.create(lados), table.create(lados)
		for j = 1, lados do
			local a = (j - 1) / lados * 2 * pi + (o.Torce or 0.5) * t
			local k = rug[j] * (1 + (R() - 0.5) * 0.08)
			if o.Raiz then
				k *= 1 + o.Raiz * (1 - t) ^ 5 * (0.6 + 0.8 * max(0, sin(j / lados * 2 * pi * 2.5)))
			end
			anel[j] = pts[i] + L[i] * (sin(a) * r * k) + U[i] * (cos(a) * r * k)
			cs[j] = varia(tom(base, (if j % 2 == 0 then 0.1 else -0.16) + (R() - 0.5) * 0.08), R(), R(), 0.06)
		end
		if antes then
			for j = 1, lados do
				local k = j % lados + 1
				m:Quad(antes[k], antes[j], anel[j], anel[k], tintas[j], cs[j])
			end
		end
		antes, tintas = anel, cs
		primeiro = primeiro or anel
	end
	-- corte claro com os anéis da madeira
	local function tampa(fora, c, vira)
		local claro = o.Miolo or tom(base, 0.42)
		local aneis = { 1, 0.86, 0.6, 0.34 }
		for i = 1, #aneis do
			local a, b = aneis[i], aneis[i + 1]
			local ca = if i == 1 then tom(base, 0.02) elseif i % 2 == 0 then claro else tom(claro, -0.16)
			for j = 1, lados do
				local k = j % lados + 1
				local A, B = c + (fora[j] - c) * a, c + (fora[k] - c) * a
				if b then
					local D, E = c + (fora[j] - c) * b, c + (fora[k] - c) * b
					if vira then
						m:Quad(B, A, D, E, ca, ca)
					else
						m:Quad(A, B, E, D, ca, ca)
					end
				elseif vira then
					m:Tri(B, A, c, ca)
				else
					m:Tri(A, B, c, ca)
				end
			end
		end
	end
	if o.Tampa ~= false then
		tampa(antes, pts[n], false)
	end
	if o.Fundo then
		tampa(primeiro, pts[1], true)
	end
end

-- raízes que saem do pé e somem no chão
function Obra:Raizes(mat: string, p: vector, r: number, comp: number, n: number, base: vector)
	local m, R = self:De(mat), self.R
	local g = R() * 6
	for i = 1, n do
		local a = g + i / n * 2 * pi + (R() - 0.5) * 0.4
		local d = vec(sin(a), 0, cos(a))
		local s = comp * (0.75 + R() * 0.5)
		local pts = Malha.Bezier(p + d * (r * 0.4) + Y * (r * 0.95), p + d * (r * 1.15) + Y * (r * 0.62), p + d * (r + s * 0.6) + Y * (r * 0.2), p + d * (r + s) - Y * (r * 0.2), self:N(4, 2))
		m:Tubo(pts, function(t)
			return r * (0.42 - 0.3 * t)
		end, function(t, x)
			return tom(base, -0.1 + (if x > 0.5 then -0.08 else 0.06))
		end, { Lados = 5, Fecha = false })
	end
end

-- touceira de capim: lâminas curvas de três faces
function Obra:Capim(mat: string, p: vector, raio: number, alt: number, larg: number, n: number, c0: vector, c1: vector, cima: vector?)
	local m, R = self:De(mat), self.R
	local q = Malha.Apoiar(p, cima or Y)
	for i = 1, n do
		local a = R() * 2 * pi
		local d = math.sqrt(R()) * raio
		local b = por(q, sin(a) * d, -0.05 * alt, cos(a) * d)
		local fora = q[2] * sin(a) + q[4] * cos(a)
		local s = 0.65 + R() * 0.6
		local lado = unit(cross(fora, q[3]) + fora * (R() - 0.5) * 0.8)
		local w = larg * (0.8 + R() * 0.4) / 2
		local h = alt * s
		local curva = fora * (h * (0.2 + 0.5 * d / max(raio, 0.01)))
		local meio = b + q[3] * (h * 0.55) + curva * 0.28
		local topo = b + q[3] * h + curva
		local costa = fora * -w
		local ca = varia(c0, R(), R(), 0.14)
		local cb = varia(c1, R(), R(), 0.14)
		local cm = mistura(ca, cb, 0.5)
		local e0, d0, t0 = b - lado * w, b + lado * w, b + costa
		local e1, d1, t1 = meio - lado * (w * 0.72), meio + lado * (w * 0.72), meio + costa * 0.72
		m:Quad(d0, e0, e1, d1, ca, cm)
		m:Quad(e0, t0, t1, e1, ca, cm)
		m:Quad(t0, d0, d1, t1, ca, cm)
		m:Tri(d1, e1, topo, cm, cm, cb)
		m:Tri(e1, t1, topo, cm, cm, cb)
		m:Tri(t1, d1, topo, cm, cm, cb)
	end
end

-- flor de pétalas em volta de um miolo em bolinhas. f = para onde a flor olha
function Obra:Flor(p: vector, f: vector, raio: number, petalas: number, c: vector, miolo: vector, camadas: number?)
	local m, R = self:De("SmoothPlastic"), self.R
	local q = Malha.Apoiar(p, f)
	for k = 1, camadas or 1 do
		local r = raio * (1 - (k - 1) * 0.28)
		for i = 1, petalas do
			local a = (i + (k - 1) * 0.5) / petalas * 2 * pi + R() * 0.1
			local d = q[2] * sin(a) + q[4] * cos(a)
			m:Escama(p + q[3] * (0.04 * k * raio) + d * (raio * 0.12), unit(d + q[3] * (0.12 + k * 0.2)), unit(q[3] - d * 0.2), r, r * 2.4 / petalas + r * 0.16, r * 0.1, tom(c, -0.12), tom(c, 0.12 + (i % 2) * 0.1))
		end
	end
	m:Bola({ p + q[3] * (raio * 0.06), q[2], q[3], q[4] }, raio * 0.3, raio * 0.22, raio * 0.3, function(_, y)
		return tom(miolo, -0.2 + y * 0.3)
	end, { U = 7, V = 3, De = 0 })
end

--------------------------------------------------------------------------------------------------- madeira
--[[ Tábua: comprimento em Y, largura em X, espessura em Z (frente = +Z). Pontas tortas, veios e nós.
	o: Treme, Veios (quantos), Pregos, Sem (faces escondidas), No (nó da madeira) ]]
function Obra:Tabua(mat: string, q, sx: number, sy: number, sz: number, base: vector, o)
	o = o or {}
	local m, R = self:De(mat), self.R
	local c = varia(base, R(), R(), o.Varia or 0.1)
	local t = o.Treme or min(sx, sz) * 0.09
	local cantos = Malha.Cantos(q, sx, sy, sz, t, R)
	m:Talha(cantos, o.Chanfro or min(sx, sz) * 0.16, c, { Sem = o.Sem, Claro = 0.2 })
	if self.Q >= 2 and (o.Veios or 2) > 0 then
		-- veios: riscos finos e tortos na frente
		local e = tom(c, -0.3)
		for i = 1, o.Veios or 2 do
			local x = (i / ((o.Veios or 2) + 1) - 0.5) * sx * 0.86 + (R() - 0.5) * sx * 0.1
			local a, b = -0.46 + R() * 0.25, 0.46 - R() * 0.25
			local w = sx * 0.028
			local z = sz / 2 + 0.012
			local meio = (a + b) / 2
			local des = (R() - 0.5) * sx * 0.12
			local p1, p2, p3 = por(q, x, a * sy, z), por(q, x + des, meio * sy, z), por(q, x, b * sy, z)
			local l = q[2] * w
			m:Tri(p1, p2 + l, p2 - l, e)
			m:Tri(p2 - l, p2 + l, p3, e)
		end
	end
	if o.Pregos then
		local w = min(sx * 0.28, 0.6)
		for _, y in { -0.5 + o.Pregos / sy, 0.5 - o.Pregos / sy } do
			for _, s in if sx > 0.9 then { -1, 1 } else { 0 } do
				self:Prego(por(q, s * (sx / 2 - w), y * sy, sz / 2), q[4], o.Cabeca or min(0.16, sx * 0.1))
			end
		end
	end
end
function Obra:Prego(p: vector, n: vector, r: number)
	local m = self:De("Metal")
	local q = Malha.Apoiar(p, n)
	local ant
	for i = 0, 5 do
		local a, b = i / 5 * 2 * pi, 0
		local v = por(q, sin(a) * r, b, cos(a) * r)
		if ant then
			m:Tri(p + q[3] * (r * 0.55), ant, v, cor("#6A7080"), cor("#2E323C"), cor("#2E323C"))
		end
		ant = v
	end
end
-- viga entre dois pontos, com o lado de cima em "cima"
function Obra:Viga(mat: string, a: vector, b: vector, larg: number, alt: number, base: vector, o)
	local f = b - a
	-- Apoiar põe o comprimento em Y; o lado dos veios (+Z) fica virado para "cima"
	self:Tabua(mat, Malha.Apoiar((a + b) / 2, f, -((o and o.Cima) or Y)), larg, mag(f), alt, base, o)
end

-- corda torcida de duas cores
function Obra:Corda(mat: string, pts: { vector }, r: number, c0: vector, c1: vector?, voltas: number?)
	self:De(mat):Tubo(pts, r, function(_, a)
		return if floor(a * 6 + 0.5) % 2 == 0 then c0 else (c1 or tom(c0, -0.22))
	end, { Lados = 6, Torce = voltas or (#pts * 0.35) })
end

--------------------------------------------------------------------------------------------------- telhado e parede
--[[ Água de telhado coberta de telhas. q: X ao longo da cumeeira, Y subindo a água, Z para fora; origem no canto de baixo à
	esquerda. As fileiras de cima cobrem as de baixo. o: Folga, Treme, Redonda ]]
function Obra:Telhas(mat: string, q, larg: number, sobe: number, colunas: number, linhas: number, c0: vector, c1: vector, o)
	o = o or {}
	local m, R = self:De(mat), self.R
	local w, h = larg / colunas, sobe / linhas
	local esp = o.Esp or min(w, h) * 0.22
	for j = 0, linhas - 1 do
		for i = -1, colunas - 1 do
			local x0 = (i + (if j % 2 == 0 then 0 else 0.5)) * w
			local x1 = x0 + w * (1 - (o.Folga or 0.05))
			x0, x1 = max(x0, 0), min(x1, larg)
			if x1 - x0 > w * 0.2 then
				local y0 = j * h - h * 0.16 + (R() - 0.5) * h * 0.14
				local y1 = (j + 1) * h + h * 0.14
				local z = esp * (0.9 + R() * 0.5)
				local c = varia(if R() < 0.5 then c0 else mistura(c0, c1, 0.4 + R() * 0.6), R(), R(), 0.12)
				local a, b, d, e = por(q, x0, y0, z), por(q, x1, y0, z * (0.9 + R() * 0.2)), por(q, x1, y1, esp * 0.12), por(q, x0, y1, esp * 0.12)
				local claro = tom(c, 0.12)
				if o.Redonda then
					local bico = por(q, (x0 + x1) / 2, y0 - h * 0.24, z)
					m:Tri(a, bico, b, claro)
					m:Quad(a, b, d, e, claro, tom(c, -0.12))
					local f0, f1, f2 = por(q, x0, y0, 0), por(q, (x0 + x1) / 2, y0 - h * 0.24, 0), por(q, x1, y0, 0)
					m:Quad(f0, f1, bico, a, tom(c, -0.3))
					m:Quad(f1, f2, b, bico, tom(c, -0.3))
				else
					m:Quad(a, b, d, e, claro, tom(c, -0.12))
					m:Quad(por(q, x0, y0, 0), por(q, x1, y0, 0), b, a, tom(c, -0.3))
				end
				m:Quad(por(q, x0, y1, 0), por(q, x0, y0, 0), a, e, tom(c, -0.22))
				m:Quad(por(q, x1, y0, 0), por(q, x1, y1, 0), d, b, tom(c, -0.22))
			end
		end
	end
end

--[[ Parede de pedras lavradas. q: X para a direita, Y para cima, Z para fora; origem no canto de baixo à esquerda.
	Fileiras de alturas diferentes e pedras de larguras diferentes. o: Fora (quanto salta), Treme, Larg {min, max}, Alt {min, max},
	Buraco(x0, x1, y0, y1) = true para pular ]]
function Obra:Alvenaria(mat: string, q, larg: number, alt: number, c0: vector, c1: vector, o)
	o = o or {}
	local m, R = self:De(mat), self.R
	local fora = o.Fora or 0.5
	local la, lb = o.Alt and o.Alt[1] or 2, o.Alt and o.Alt[2] or 3.4
	local wa, wb = o.Larg and o.Larg[1] or 3, o.Larg and o.Larg[2] or 6
	local folga = o.Folga or 0.12
	local y = 0
	local linha = 0
	while y < alt - 0.05 do
		local h = la + R() * (lb - la)
		if alt - y - h < la * 0.7 then
			h = alt - y
		end
		linha += 1
		local x = -(R() * wa * 0.5)
		while x < larg - 0.05 do
			local w = wa + R() * (wb - wa)
			local x0, x1 = max(x, 0), min(x + w, larg)
			if larg - x1 < wa * 0.4 then
				x1 = larg
			end
			if x1 - x0 > 0.4 and not (o.Buraco and o.Buraco(x0, x1, y, y + h)) then
				local z = fora * (0.35 + R() * 0.9)
				local faixa = if o.Faixas then (if linha % 2 == 0 then 0.5 else 0) else R()
				local c = varia(mistura(c0, c1, min(1, faixa + (R() - 0.5) * 0.3)), R(), R(), o.Varia or 0.1)
				local t = o.Treme or 0.22
				local cantos = {}
				for s = 0, 7 do
					local u, v, ww = s % 2, s // 2 % 2, s // 4
					local px = (if u == 0 then x0 + folga else x1 - folga) + (R() - 0.5) * t * 1.4
					local py = (if v == 0 then y + folga else y + h - folga) + (R() - 0.5) * t * 1.4
					local pz = if ww == 0 then -0.4 else z + (R() - 0.5) * t * 2.4 + (if v == 0 then t * 0.5 else -t * 0.3)
					cantos[s + 1] = por(q, px, py, pz)
				end
				m:Talha(cantos, o.Chanfro or min(h, w) * 0.13, c, { Sem = { ["Z-"] = true }, Topo = o.Topo and tom(c, o.Topo) or tom(c, 0.08) })
			end
			x = if x1 >= larg then larg else x + w
		end
		y += h
	end
end

-- pedra solta com facetas e, se quiser, musgo no topo
function Obra:Rocha(mat: string, p: vector, rx: number, ry: number, rz: number, c: vector, musgo: vector?, treme: number?)
	local R = self.R
	local q = girado(p, (R() - 0.5) * 20, R() * 360, (R() - 0.5) * 20)
	local fino = self.Q >= 2
	self:De(mat):Pedra(q, rx, ry, rz, function(_, ny, nz)
		if musgo and ny > 0.72 then
			return varia(musgo :: vector, R(), R(), 0.14)
		end
		return varia(tom(c, ny * 0.2 - 0.1 + nz * 0.04), R(), R(), 0.09)
	end, treme or 0.16, R, fino)
end

-- arestas em volta de um retângulo (moldura de janela, quadro): barras com o comprimento certo. q no centro, Z para fora
function Obra:Moldura(mat: string, q, larg: number, alt: number, esp: number, prof: number, base: vector, o)
	o = o or {}
	for _, s in { -1, 1 } do
		self:Tabua(mat, no(q, s * (larg / 2 + esp / 2 - 0.02), 0, 0), esp, alt + esp * 2, prof, base, { Veios = 0, Sem = { ["Z-"] = true } })
		self:Tabua(mat, no(q, 0, s * (alt / 2 + esp / 2 - 0.02), 0.03, 0, 0, 90), esp, larg + esp * 2.4, prof, base, { Veios = 0, Sem = { ["Z-"] = true } })
	end
	for _, x in o.Travessas or {} do
		self:Tabua(mat, no(q, x, 0, -prof * 0.1), esp * 0.7, alt, prof * 0.7, base, { Veios = 0, Sem = { ["Z-"] = true } })
	end
	for _, y in o.Longarinas or {} do
		self:Tabua(mat, no(q, 0, y, -prof * 0.12, 0, 0, 90), esp * 0.7, larg, prof * 0.7, base, { Veios = 0, Sem = { ["Z-"] = true } })
	end
end

--[[ Toldo de pano listrado: cai da parede para a frente com barriga e termina em ondas de bandeirola.
	q: X para a direita, Y para cima, Z para a frente; origem na borda de cima, no meio. ]]
function Obra:Toldo(mat: string, q, larg: number, prof: number, cai: number, listras: number, c0: vector, c1: vector, o)
	o = o or {}
	local m = self:De(mat)
	local passos = self:N(6, 3)
	local w = larg / listras
	local esp = o.Esp or 0.12
	for i = 0, listras - 1 do
		local c = if i % 2 == 0 then c0 else c1
		local sub = self:N(3, 2)
		for k = 0, sub - 1 do
			local xa, xb = -larg / 2 + (i + k / sub) * w, -larg / 2 + (i + (k + 1) / sub) * w
			local ba, bb = sin(k / sub * pi), sin((k + 1) / sub * pi)
			local antA, antB
			for j = 0, passos do
				local t = j / passos
				local y, z = -cai * (t + 0.16 * sin(t * pi)), prof * t
				local inc = 0.24 * t
				local A = por(q, xa, y + ba * inc, z)
				local B = por(q, xb, y + bb * inc, z)
				if antA then
					local s = tom(c, -0.05 + 0.1 * (k % 2) - t * 0.05)
					m:Quad(A, B, antB, antA, s, tom(c, 0.06))
					local baixo = q[3] * -esp
					m:Quad(antA + baixo, antB + baixo, B + baixo, A + baixo, tom(c, -0.34))
				end
				antA, antB = A, B
			end
		end
		-- bandeirola da beirada
		local x0, x1 = -larg / 2 + i * w, -larg / 2 + (i + 1) * w
		local h = o.Barra or 1.5
		local n = self:N(6, 3)
		local topoY, topoZ = -cai, prof
		for k = 0, n - 1 do
			local u0, u1 = k / n, (k + 1) / n
			local d0, d1 = h * (0.45 + 0.55 * sin(u0 * pi)), h * (0.45 + 0.55 * sin(u1 * pi))
			local z0, z1 = topoZ + 0.1 + sin(u0 * pi) * 0.12, topoZ + 0.1 + sin(u1 * pi) * 0.12
			local a, b = por(q, x0 + u0 * w, topoY + 0.1, topoZ), por(q, x0 + u1 * w, topoY + 0.1, topoZ)
			local e, f = por(q, x0 + u0 * w, topoY - d0, z0), por(q, x0 + u1 * w, topoY - d1, z1)
			m:Quad(e, f, b, a, tom(c, -0.12), tom(c, 0.05))
			local tras = q[4] * -esp
			m:Quad(f + tras, e + tras, a + tras, b + tras, tom(c, -0.3))
			m:Quad(e + tras, f + tras, f, e, tom(c, -0.2))
		end
	end
end

-- tridente: haste, três dentes com farpa e joia. q aponta para +Y
function Obra:Tridente(q, k: number, c: vector?, joia: vector?)
	local o = self
	local ouro = c or cor("#FFC93A")
	local f = o:De("Foil")
	f:Torno(q, { { 0.34 * k, 0 }, { 0.6 * k, 0.16 * k }, { 0.4 * k, 0.5 * k }, { 0.7 * k, 0.8 * k }, { 0.42 * k, 1.1 * k }, { 0, 1.2 * k } }, o:N(14, 9), ouro)
	for i = -1, 1 do
		local alto = if i == 0 then 4.6 else 3.7
		local pts = if i == 0 then { por(q, 0, 0.8 * k, 0), por(q, 0, 2.4 * k, 0), por(q, 0, alto * k, 0) } else Malha.Suave({ por(q, 0, 0.8 * k, 0), por(q, i * 1.3 * k, 1 * k, 0), por(q, i * 1.75 * k, 2 * k, 0), por(q, i * 1.55 * k, alto * k, 0) }, 4)
		f:Tubo(pts, function(t)
			return (0.26 - 0.06 * t) * k
		end, tom(ouro, 0.05), { Lados = o:N(8, 6) })
		f:Recorte(no(q, if i == 0 then 0 else i * 1.55 * k, alto * k, 0, 0, 0, 0), { { 0, 1.15 * k }, { -0.5 * k, 0.05 * k }, { -0.62 * k, -0.3 * k }, { -0.22 * k, -0.05 * k }, { 0.22 * k, -0.05 * k }, { 0.62 * k, -0.3 * k }, { 0.5 * k, 0.05 * k } }, 0.26 * k, tom(ouro, 0.18), { Chanfro = 0.08 * k })
	end
	for _, s in { -1, 1 } do
		o:De("Glass0"):Cristal(por(q, 0, 0.8 * k, 0.4 * k * s), q[4] * s, 0.3 * k, 0.4 * k, joia or cor("#2FE0D0"), 6)
		f:Lasca(por(q, 0.5 * k * s, 0.5 * k, 0), unit(q[2] * s + q[3] * 0.4), q[4], 1.5 * k, 0.5 * k, 0.16 * k, 0.4 * k, ouro, tom(ouro, 0.3))
	end
end
return Obra
