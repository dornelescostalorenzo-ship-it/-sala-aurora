--!nonstrict
-- Monta cada vara de pescar. Os blocos daqui são a reserva; a malha (Cenario/Varas.luau) entra no lugar. Eixo da vara = +Y, cabo na origem, molinete para -Z.
-- O modelo tem PrimaryPart "Cabo" e um Attachment "Ponta" de onde sai a linha.
local Peca = require(script.Parent.Peca)
local Roupa = require(script.Parent.Roupa)
local Varas = require(script.Parent.Varas)

local V3, CF, ANG, rad, pi = Vector3.new, CFrame.new, CFrame.Angles, math.rad, math.pi
local NEON = Enum.Material.Neon
local PRETO, BRANCO = Color3.new(0, 0, 0), Color3.new(1, 1, 1)
local ConstrutorVara = {}

local function tom(cor, k: number): Color3
	local c = if type(cor) == "string" then Color3.fromHex(cor) else cor
	return if k >= 0 then c:Lerp(BRANCO, k) else c:Lerp(PRETO, -k)
end

local Ctx = {}
Ctx.__index = Ctx
function Ctx:peca(forma, tam, cf, cor, o)
	o = if o then table.clone(o) else {}
	o.Pai, o.Solda = self.Modelo, self.Raiz
	return Peca.Nova(forma, tam, self.Em * cf, cor, o)
end
function Ctx:b(x, y, z, sx, sy, sz, cor, rx, ry, rz, o)
	return self:peca("bloco", V3(sx, sy, sz), CF(x, y, z) * ANG(rad(rx or 0), rad(ry or 0), rad(rz or 0)), cor, o)
end
function Ctx:n(x, y, z, sx, sy, sz, cor, rx, ry, rz)
	return self:b(x, y, z, sx, sy, sz, cor, rx, ry, rz, { Mat = NEON })
end
function Ctx:em(cf, fn, ...)
	local antes = self.Em
	self.Em = antes * cf
	fn(self, ...)
	self.Em = antes
end
-- octógono em pé: quatro blocos girados
function Ctx:oito(cf, d, alt, cor, o)
	for i = 0, 3 do
		self:peca("bloco", V3(d, alt - i * 0.003, d * 0.4142), cf * ANG(0, i * pi / 4, 0), cor, o)
	end
end
function Ctx:barra(a: Vector3, b: Vector3, esp, cor, o)
	local d = b - a
	local cima = if math.abs(d.Unit.Y) > 0.95 then V3(1, 0, 0) else V3(0, 1, 0)
	return self:peca("bloco", V3(esp, esp, d.Magnitude), CFrame.lookAt((a + b) / 2, b, cima), cor, o)
end
-- gema: cubo de quina
function Ctx:gema(x, y, z, t, cor, neon)
	return self:b(x, y, z, t, t, t, cor, 45, 0, 45, if neon == false then nil else { Mat = NEON })
end
-- estrela de cinco pontas no plano XY
function Ctx:estrela(cf, r, esp, cor, o)
	for i = 0, 4 do
		local g = cf * ANG(0, 0, i / 5 * pi * 2)
		for _, s in { -1, 1 } do
			-- a ponta aponta para +Y; a base larga fica no centro
			self:peca("cunha", V3(esp, 0.36 * r, r), g * CFrame.fromMatrix(V3(0.18 * r * s, r / 2, 0), V3(0, 0, -s), V3(s, 0, 0), V3(0, -1, 0)), cor, o)
		end
	end
	self:peca("bloco", V3(0.6 * r, 0.6 * r, esp), cf, cor, o)
end

-- ponto do eixo da vara: reta no cabo e curvada para a frente na ponta
local function eixo(t: number): Vector3
	return V3(0, 0.75 + 7.95 * t, -0.42 * t ^ 2.6)
end
-- haste segmentada, afinando. cores alternam; torto = tremidinha de galho
function Ctx:haste(n, e0, e1, cores, o)
	o = o or {}
	local a = eixo(0)
	for i = 1, n do
		local b = eixo(i / n)
		if o.Torto and i < n then
			b += V3(math.sin(i * 2.3) * o.Torto, 0, math.cos(i * 1.7) * o.Torto)
		end
		local e = e0 + (e1 - e0) * (i - 0.5) / n
		self:peca("bloco", V3(e, e, (b - a).Magnitude * 1.03), CFrame.lookAt((a + b) / 2, b, V3(1, 0, 0)) * ANG(0, 0, if o.Quina then pi / 4 else 0), cores[(i - 1) % #cores + 1], o.Peca)
		a = b
	end
end
-- anéis por onde a linha passa
function Ctx:guias(cor, ...)
	for i, t in { ... } do
		local p = eixo(t)
		local e = 0.62 - t * 0.26
		self:b(p.X, p.Y, p.Z, e, 0.2, e, cor)
		self:b(p.X, p.Y, p.Z - 0.42 + t * 0.1, 0.3, 0.12, 0.5, cor)
	end
end
function Ctx:cabo(cor, faixa, pomo)
	self:oito(CF(0, -0.15, 0), 0.62, 1.9, cor)
	for i = 0, 2 do
		self:oito(CF(0, -0.75 + i * 0.5, 0), 0.7, 0.18, faixa)
	end
	self:oito(CF(0, 0.84, 0), 0.8, 0.26, faixa)
	self:gema(0, -1.3, 0, 0.6, pomo or faixa, false)
end
function Ctx:molinete(cor, miolo, manivela, d)
	d = d or 1.15
	local cf = CF(0, 0.62, -0.72) * ANG(0, 0, pi / 2)
	self:b(0, 0.62, -0.36, 0.34, 0.36, 0.5, manivela)
	self:oito(cf * CF(0, 0.26, 0), d, 0.16, cor)
	self:oito(cf * CF(0, -0.26, 0), d, 0.16, cor)
	self:oito(cf, d * 0.72, 0.42, miolo)
	self:oito(cf, d * 0.3, 0.86, tom(cor, 0.3))
	self:b(0.52, 0.86, -0.72, 0.14, 0.62, 0.18, manivela, 0, 0, 0)
	self:b(0.72, 1.12, -0.72, 0.42, 0.26, 0.26, BRANCO)
end

local ESTILO = {}
function ESTILO.graveto(c, v)
	c:haste(7, 0.5, 0.2, { v.Haste, tom(v.Haste, -0.14), tom(v.Haste, 0.1) }, { Torto = 0.12 })
	c:oito(CF(0, -0.2, 0), 0.56, 2, v.Cabo)
	for i = 0, 3 do -- barbante
		c:b(0, 0.2 + i * 0.2, 0, 0.7, 0.12, 0.7, v.Detalhe, 0, i * 20, 6)
	end
	c:b(0.1, 0.5, -0.5, 0.34, 0.8, 0.34, v.Detalhe, 0, 0, 14)
	c:barra(V3(0, 3.6, 0), V3(0.9, 4.7, 0.1), 0.22, v.Haste)
	c:barra(V3(0, 5.2, -0.05), V3(-0.7, 6, 0.1), 0.18, tom(v.Haste, -0.14))
	for i, q in { { 1.1, 5, 30 }, { 0.75, 4.95, -40 }, { -0.9, 6.25, 60 }, { -0.5, 6.35, -10 }, { 0.35, 2.4, 50 } } do
		c:b(q[1], q[2], 0.1, 0.34, 0.8, 0.12, if i % 2 == 0 then "#5BC443" else "#86E05A", i * 20 - 40, 0, q[3])
	end
	c:b(-0.36, 1.9, 0, 0.5, 0.22, 0.5, "#E8433A", 0, 0, 20)
	c:b(-0.42, 1.76, 0, 0.2, 0.26, 0.2, "#FFF6E0", 0, 0, 20)
end
function ESTILO.bambu(c, v)
	c:cabo(v.Cabo, "#F2E3C0", v.Detalhe)
	c:haste(7, 0.5, 0.24, { v.Haste, tom(v.Haste, 0.16) })
	for i = 0, 6 do
		local p, e = eixo(i / 7), 0.68 - i * 0.045
		c:b(p.X, p.Y, p.Z, e, 0.2, e, v.Detalhe)
		c:b(p.X, p.Y + 0.14, p.Z, e * 0.9, 0.1, e * 0.9, tom(v.Haste, 0.3))
	end
	for i, q in { { 0.55, 3.2, -40 }, { 0.75, 3, -80 }, { -0.5, 5.5, 45 }, { -0.7, 5.25, 85 }, { 0.4, 6.8, -50 } } do
		c:b(q[1], q[2], 0, 0.28, 1, 0.1, if i % 2 == 0 then "#4FAE36" else "#7ADB4C", 12, 0, q[3])
	end
	c:molinete(v.Detalhe, "#F2E3C0", v.Cabo)
end
function ESTILO.simples(c, v)
	if v.Id == "fibra" then
		c:cabo(v.Cabo, v.Haste, v.Haste)
		c:haste(8, 0.46, 0.18, { v.Haste, v.Haste, BRANCO, tom(v.Haste, -0.25) }, { Quina = true })
		c:guias("#DDE4EE", 0.24, 0.5, 0.74)
		c:molinete("#DDE4EE", v.Haste, v.Cabo, 1.3)
		for i, q in { { 0.34, 2.9, -28 }, { 0.34, 2.35, 28 }, { 0.34, 1.8, -28 } } do -- raio
			c:b(q[1], q[2], 0, 0.14, 0.72, 0.2, "#FFE34D", q[3], 0, 0)
		end
	else
		c:cabo(v.Cabo, v.Detalhe, v.Detalhe)
		c:haste(6, 0.5, 0.2, { v.Haste, tom(v.Haste, -0.12) })
		c:guias(v.Detalhe, 0.2, 0.44, 0.7)
		c:molinete(v.Detalhe, v.Cabo, "#8A5430", 1.25)
		for i = -1, 1 do -- raminho de trigo amarrado com fita
			c:barra(V3(0.36, 1.3, 0.2), V3(0.46 + i * 0.34, 2.7, 0.24), 0.1, "#E0A92E")
			for k = 0, 2 do
				c:b(0.46 + i * 0.36, 2.7 + k * 0.28, 0.24, 0.3 - k * 0.04, 0.26, 0.3 - k * 0.04, if k % 2 == 0 then "#FFE07A" else "#FFC93C", 0, 45)
			end
		end
		c:b(0.38, 1.5, 0.2, 0.5, 0.24, 0.34, v.Cabo, 0, 0, -8)
	end
end
function ESTILO.coral(c, v)
	c:cabo(v.Cabo, v.Detalhe, v.Detalhe)
	c:haste(7, 0.52, 0.2, { v.Haste, tom(v.Haste, 0.2) }, { Torto = 0.07 })
	for i, q in { { 1.9, 1 }, { 3, -1 }, { 4.3, 1 }, { 5.6, -1 }, { 6.9, 1 } } do
		local k, x = 1.1 - i * 0.12, q[2]
		c:barra(V3(0, q[1], 0), V3(0.75 * k * x, q[1] + 0.7 * k, 0.1), 0.26 * k, v.Haste)
		c:barra(V3(0.75 * k * x, q[1] + 0.7 * k, 0.1), V3(0.7 * k * x, q[1] + 1.5 * k, 0), 0.22 * k, tom(v.Haste, 0.2))
		c:barra(V3(0.75 * k * x, q[1] + 0.7 * k, 0.1), V3(1.35 * k * x, q[1] + 1.1 * k, 0.1), 0.2 * k, v.Haste)
		c:gema(0.7 * k * x, q[1] + 1.6 * k, 0, 0.34 * k, v.Detalhe)
		c:gema(1.4 * k * x, q[1] + 1.15 * k, 0.1, 0.3 * k, "#FFE07A")
	end
	c:molinete(v.Detalhe, "#FFF0E0", v.Cabo, 1.2)
	c:estrela(CF(0, 0.1, 0.44), 0.55, 0.2, "#FFB547")
end
function ESTILO.ancora(c, v)
	c:cabo(v.Cabo, v.Detalhe, v.Detalhe)
	c:haste(6, 0.54, 0.22, { v.Haste, tom(v.Haste, -0.16) })
	c:guias(v.Detalhe, 0.3, 0.52)
	-- leme de navio no lugar do molinete
	local cf = CF(0, 0.7, -0.74)
	c:em(cf * ANG(0, 0, pi / 2), function()
		c:oito(CF(), 1.5, 0.24, v.Detalhe)
		c:oito(CF(), 1.12, 0.3, v.Cabo)
		c:oito(CF(), 0.4, 0.5, v.Detalhe)
	end)
	for i = 0, 7 do
		c:em(cf * ANG(i * pi / 4, 0, 0), function()
			c:b(0, 0.92, 0, 0.2, 0.44, 0.2, v.Detalhe)
		end)
	end
	-- bandeira pirata e âncora
	c:b(0, 6.9, 0.9, 0.12, 1.3, 1.7, "#1D1B26")
	c:b(0, 6.75, 1.95, 0.12, 1.1, 0.5, "#1D1B26", 10)
	for _, s in { -0.08, 0.08 } do
		c:b(s, 7, 0.85, 0.1, 0.62, 0.7, BRANCO)
		c:b(s, 6.66, 0.85, 0.1, 0.2, 0.44, BRANCO)
		for _, z in { -0.17, 0.17 } do
			c:b(s * 1.4, 7.02, 0.85 + z, 0.1, 0.2, 0.18, "#1D1B26")
		end
	end
	c:barra(V3(0, 5, 0), V3(0.7, 4.7, 0), 0.12, v.Detalhe)
	c:em(CF(0.75, 3.7, 0), function()
		c:b(0, 0.2, 0, 0.24, 1.7, 0.24, v.Detalhe)
		c:b(0, 0.7, 0, 0.9, 0.22, 0.22, v.Detalhe)
		c:b(0, -0.66, 0, 1.1, 0.26, 0.26, v.Detalhe)
		for _, s in { -1, 1 } do
			c:b(0.6 * s, -0.42, 0, 0.26, 0.66, 0.26, v.Detalhe, 0, 0, -14 * s)
		end
	end)
end
function ESTILO.cristal(c, v)
	c:cabo(v.Cabo, v.Haste, "#5CD6FF")
	c:haste(6, 0.46, 0.2, { v.Haste, BRANCO }, { Quina = true })
	for i, q in { { 0.4, 1.7, -24, 1.9 }, { -0.42, 1.6, 26, 1.6 }, { 0, 1.7, 0, 1.4 }, { 0.3, 3.7, -30, 1.3 }, { -0.28, 4.6, 32, 1.1 }, { 0.22, 5.8, -34, 0.9 } } do
		c:b(q[1], q[2], if i == 3 then 0.4 else 0, 0.4, q[4], 0.4, if i % 2 == 0 then "#8FE3FF" else "#D6F6FF", if i == 3 then 24 else 0, 45, q[3], { Reflexo = 0.12 })
		c:b(q[1] * 1.6, q[2] + q[4] * 0.5, if i == 3 then 0.7 else 0, 0.24, q[4] * 0.4, 0.24, BRANCO, if i == 3 then 24 else 0, 45, q[3])
	end
	c:molinete("#8FE3FF", BRANCO, v.Cabo, 1.25)
	c:em(CF(0, 8.6, -0.4), function() -- floco de neve
		for i = 0, 2 do
			c:n(0, 0, 0, 0.16, 1.7, 0.16, "#C9F4FF", 0, 0, i * 60)
			for _, s in { -1, 1 } do
				c:em(ANG(0, 0, i * pi / 3), function()
					c:n(0, 0.6 * s, 0, 0.5, 0.12, 0.14, BRANCO)
				end)
			end
		end
	end)
end
function ESTILO.magma(c, v)
	c:cabo(v.Cabo, v.Haste, v.Detalhe)
	c:haste(8, 0.4, 0.2, { v.Haste, v.Detalhe }, { Peca = { Mat = NEON } })
	for i = 0, 6 do -- placas de rocha com a lava brilhando nas frestas
		local p, e = eixo((i + 0.5) / 7), 0.82 - i * 0.07
		c:b(p.X, p.Y, p.Z, e, 0.72, e, if i % 2 == 0 then "#3A262C" else "#4A3238", 0, i * 31, 0)
	end
	for i, q in { { 0.5, 2, -40 }, { -0.5, 3.1, 40 }, { 0.42, 4.6, -40 } } do
		c:b(q[1], q[2], 0, 0.3, 0.8, 0.3, "#3A262C", 0, 45, q[3])
		c:n(q[1] * 1.5, q[2] + 0.34, 0, 0.18, 0.3, 0.18, v.Detalhe, 0, 45, q[3])
	end
	c:molinete("#4A3238", v.Haste, v.Detalhe, 1.3)
	for i = 0, 3 do -- chama
		local z = c:n(0, 8.5 + i * 0.34, -0.42, 0.76 - i * 0.18, 0.5, 0.76 - i * 0.18, ({ "#FF4A1C", "#FF8A24", "#FFC02E", "#FFF0A0" })[i + 1], 0, i * 30 + 20)
		if i == 0 then
			c.Fogo = z
		end
	end
	Peca.Particulas(c.Fogo, "fire_main", { Cor = "#FFB02E", Cor2 = "#FF3D1A", Taxa = 9, Vida = 0.6, Vel = 2.4, Tam = 1.1, Abre = 25, Luz = 1 })
end
function ESTILO.lanterna(c, v)
	c:cabo(v.Cabo, v.Haste, v.Detalhe)
	c:haste(7, 0.5, 0.2, { v.Haste, tom(v.Haste, -0.25) }, { Torto = 0.05 })
	-- peixe-lanterna abraçado no molinete
	c:em(CF(0, 0.75, -0.75), function()
		c:b(0, 0.1, 0, 1.3, 1, 1.2, v.Haste)
		c:b(0, 0.5, 0, 1, 0.5, 1, tom(v.Haste, 0.14))
		c:b(0, -0.46, -0.2, 1.2, 0.3, 1.3, tom(v.Haste, -0.2), -14)
		for i = -2, 2 do
			c:b(i * 0.24, -0.24, -0.72, 0.14, 0.34, 0.14, BRANCO)
			c:b(i * 0.24 + 0.12, 0, -0.68, 0.12, 0.26, 0.12, BRANCO)
		end
		for _, s in { -1, 1 } do
			c:n(0.52 * s, 0.4, -0.5, 0.34, 0.34, 0.34, v.Detalhe)
			c:b(0.86 * s, 0, 0.2, 0.5, 0.7, 0.14, tom(v.Haste, 0.2), 0, 24 * s, -20 * s)
		end
	end)
	for i, t in { 0.3, 0.46, 0.62 } do -- olhos na haste
		local p = eixo(t)
		c:b(0.2, p.Y, p.Z, 0.34, 0.5, 0.5, BRANCO, 0, 0, 0)
		c:n(0.36, p.Y, p.Z, 0.12, 0.26, 0.26, if i == 2 then "#FF5CA8" else v.Detalhe)
	end
	c:barra(V3(0, 7.2, -0.3), V3(0.75, 8, -0.4), 0.18, v.Haste)
	c:barra(V3(0.75, 8, -0.4), V3(1.15, 7.4, -0.4), 0.16, v.Haste)
	local z = c:gema(1.2, 6.95, -0.4, 0.72, v.Detalhe)
	c:b(1.17, 7.4, -0.4, 0.4, 0.24, 0.4, v.Cabo)
	Peca.Luz(z, v.Detalhe, 12, 1.4)
end
function ESTILO.tridente(c, v)
	c:cabo(v.Cabo, v.Haste, v.Detalhe)
	c:haste(6, 0.52, 0.34, { v.Haste, tom(v.Haste, 0.2) }, { Peca = { Reflexo = 0.08 } })
	c:guias(v.Cabo, 0.3, 0.55)
	c:em(CF(0, 7.3, -0.3), function()
		c:gema(0, -0.2, 0, 0.7, v.Detalhe)
		c:b(0, 0.35, 0, 2.3, 0.4, 0.4, v.Haste)
		for x = -1, 1 do
			local y = if x == 0 then 0.5 else 0
			c:b(x * 1, 1 + y / 2, 0, 0.34, 1.2 + y, 0.34, v.Haste)
			c:b(x * 1, 1.7 + y, 0, 0.62, 0.24, 0.3, v.Haste)
			c:b(x * 1, 2 + y, 0, 0.42, 0.42, 0.24, tom(v.Haste, 0.35), 0, 0, 45)
			if x ~= 0 then
				c:b(x * 1.24, 0.5, 0, 0.3, 0.6, 0.3, v.Haste, 0, 0, -20 * x)
			end
		end
	end)
	c:molinete(v.Haste, v.Detalhe, v.Cabo, 1.3)
	for _, s in { -1, 1 } do -- asinhas de Hermes
		for i = 0, 2 do
			c:b((0.55 + i * 0.16) * s, 1.3 + i * 0.34, 0.1, 0.16, 1.2 - i * 0.24, 0.34, if i % 2 == 0 then BRANCO else "#D9FFF4", 0, 0, (-62 + i * 22) * s)
		end
	end
end
function ESTILO.estelar(c, v)
	c:cabo(v.Cabo, v.Haste, v.Detalhe)
	c:haste(7, 0.42, 0.2, { v.Haste, "#7A5CFF", "#FF7AD8" }, { Peca = { Mat = NEON }, Quina = true })
	c:molinete(v.Cabo, v.Haste, v.Detalhe, 1.25)
	c:estrela(CF(0, 1.6, 0.36), 0.78, 0.3, v.Detalhe, { Mat = NEON })
	for i, q in { { 0.42, 1.15, 20 }, { 0.6, 0.95, -28 } } do -- órbitas
		local p = eixo(q[1])
		c:em(CF(p) * ANG(rad(q[3]), 0, rad(q[3])), function()
			for k = 0, 9 do
				c:em(ANG(0, k / 10 * pi * 2, 0), function()
					c:n(0, 0, -q[2], q[2] * 0.6, 0.1, 0.1, if k % 2 == 0 then "#8FF0FF" else v.Detalhe)
				end)
			end
			c:gema(q[2], 0, 0, 0.42, if i == 1 then "#FF8A4C" else "#5C9BFF", false)
		end)
	end
	c:estrela(CF(0, 8.7, -0.42), 0.8, 0.3, v.Detalhe, { Mat = NEON })
end
function ESTILO.criador(c, v)
	c:cabo(v.Cabo, v.Haste, v.Detalhe)
	c:haste(7, 0.5, 0.22, { BRANCO, v.Haste }, { Peca = { Reflexo = 0.06 } })
	c:guias(v.Detalhe, 0.42, 0.66)
	c:molinete("#FFD34D", BRANCO, v.Detalhe, 1.35)
	for _, s in { -1, 1 } do -- asas grandes
		for i = 0, 4 do
			c:em(CF(0.3 * s, 1.3 + i * 0.12, 0.2) * ANG(0, rad(-12 * s), rad((-78 + i * 21) * s)), function()
				c:b(0, 0.95 - i * 0.06, 0, 0.36, 1.9 - i * 0.2, 0.16, if i % 2 == 0 then BRANCO else "#FFE3F6")
				c:b(0, 1.9 - i * 0.16, 0, 0.26, 0.3, 0.18, v.Detalhe, 0, 0, 45)
			end)
		end
	end
	c:gema(0, 1.7, 0.36, 0.56, v.Detalhe)
	for i = 0, 11 do -- auréola
		c:em(CF(0, 9.35, -0.42) * ANG(rad(12), 0, 0) * ANG(0, i / 12 * pi * 2, 0), function()
			c:n(0, 0, -0.78, 0.44, 0.16, 0.16, "#FFE98A")
		end)
	end
	local z = c:gema(0, 8.75, -0.42, 0.6, v.Detalhe)
	Peca.Particulas(z, "sparkles_main", { Cor = "#FFF3B0", Cor2 = v.Detalhe, Taxa = 7, Vida = 1, Vel = 2, Tam = 0.6, Luz = 1 })
end

function ConstrutorVara.Criar(varaId: string): Model
	local v = Varas.PorId[varaId] or Varas.Lista[1]
	local modelo, raiz = Peca.Modelo("Vara", CF())
	raiz.Name = "Cabo"
	raiz.Anchored = false
	raiz.Massless = true
	local c = setmetatable({ Modelo = modelo, Raiz = raiz, Em = CF() }, Ctx)
	ESTILO[v.Estilo](c, v)
	for _, p in modelo:GetChildren() do
		p.CastShadow = false
	end
	local ponta = Instance.new("Attachment")
	ponta.Name = "Ponta"
	ponta.Position = eixo(1)
	ponta.Parent = raiz
	Roupa.Vestir(modelo, "vara_" .. v.Id, { Raiz = raiz, Prioridade = 1, Sombra = false, Uv = 0.6, C = { "#" .. v.Cabo:ToHex(), "#" .. v.Haste:ToHex(), "#" .. v.Detalhe:ToHex() } })
	return modelo
end

return ConstrutorVara
