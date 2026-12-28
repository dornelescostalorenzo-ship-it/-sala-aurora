--!nonstrict
--[[
	Visual do local de treino, um por nível. Os blocos daqui são a reserva: a malha (Cenario/Treino.luau) entra por cima.
	  Cenario(nivel, cf)  -> enfeites parados em volta do tapete (tudo ancorado)
	  Carga(nivel)        -> o que o jogador levanta (mova a raiz e o resto acompanha)
	Coordenadas: centro do tapete na origem, -Z aponta para o letreiro, +Z para a avenida.
]]
local Peca = require(script.Parent.Peca)
local Roupa = require(script.Parent.Roupa)

local V3, CF, ANG, rad, pi = Vector3.new, CFrame.new, CFrame.Angles, math.rad, math.pi
local NEON, VIDRO = Enum.Material.Neon, Enum.Material.Glass
local PRETO, BRANCO = Color3.new(0, 0, 0), Color3.new(1, 1, 1)

local ConstrutorTreino = {}
local CENARIO, CARGA = {}, {}

local function tom(cor, k: number): Color3
	local c = if type(cor) == "string" then Color3.fromHex(cor) else cor
	return if k >= 0 then c:Lerp(BRANCO, k) else c:Lerp(PRETO, -k)
end

-- PINCEL: atalhos para desenhar com blocos ------------------------------------------------------
local Pincel = {}
Pincel.__index = Pincel
function Pincel:peca(forma, tam, cf, cor, o)
	return self.Nova(forma, tam, self.Em * cf, cor, o)
end
function Pincel:b(x, y, z, sx, sy, sz, cor, rx, ry, rz, o)
	return self:peca("bloco", V3(sx, sy, sz), CF(x, y, z) * ANG(rad(rx or 0), rad(ry or 0), rad(rz or 0)), cor, o)
end
function Pincel:n(x, y, z, sx, sy, sz, cor, rx, ry, rz)
	return self:b(x, y, z, sx, sy, sz, cor, rx, ry, rz, { Mat = NEON })
end
-- volume de cantos chanfrados: três blocos cruzados
function Pincel:v(x, y, z, sx, sy, sz, cor, rx, ry, rz, o)
	local cf, k = CF(x, y, z) * ANG(rad(rx or 0), rad(ry or 0), rad(rz or 0)), 0.72
	local op = o or { Sombra = true }
	self:peca("bloco", V3(sx, sy * k, sz * k), cf, cor, op)
	self:peca("bloco", V3(sx * k, sy, sz * k), cf, tom(cor, 0.06), op)
	self:peca("bloco", V3(sx * k, sy * k, sz), cf, tom(cor, -0.05), op)
end
-- octógono perfeito: quatro blocos girados de 45 em 45 graus (eixo Y)
local OITAVO = math.tan(pi / 8)
function Pincel:oito(cf, d, alt, cor, o)
	local n = if d < 1.3 then 2 else 4
	for i = 0, n - 1 do
		local largo = if n == 2 then d * 0.8 else d * OITAVO
		self:peca("bloco", V3(if n == 2 then largo else d, alt - i * 0.004, largo), cf * ANG(0, i * pi / 4, 0), cor, if i == 0 then o else (if o and (o.Mat or o.Reflexo) then { Mat = o.Mat, Reflexo = o.Reflexo, Transp = o.Transp } else nil))
	end
end
-- tora deitada no eixo X, com as pontas claras
function Pincel:tora(x, y, z, comp, d, cor, ponta, ry, rz)
	local cf = CF(x, y, z) * ANG(0, rad(ry or 0), rad(rz or 0)) * ANG(0, 0, pi / 2)
	self:oito(cf, d, comp, cor, { Sombra = true })
	self:oito(cf, d * 0.76, comp + 0.12, ponta)
	self:peca("bloco", V3(d * 0.3, comp + 0.2, d * 0.3), cf * ANG(0, rad(20), 0), tom(ponta, -0.22))
end
-- coluna de oito lados em pé
function Pincel:coluna(x, y, z, d, alt, cor, o)
	self:oito(CF(x, y, z), d, alt, cor, o or { Sombra = true })
end
function Pincel:luz(p, cor, alcance, brilho)
	return Peca.Luz(p, cor, alcance, brilho)
end
-- desenha outra coisa num lugar (escala não muda)
function Pincel:em(cf, fn, ...)
	local antes = self.Em
	self.Em = antes * cf
	fn(self, ...)
	self.Em = antes
end
local function pincel(nova)
	return setmetatable({ Nova = nova, Em = CF() }, Pincel)
end

------------------------------------------------------------------ 1. fardo de feno
local function fardo(p, sx, sy, sz)
	p:b(0, sy / 2, 0, sx, sy, sz, "#F2CB55", 0, 0, 0, { Sombra = true })
	p:b(0, sy / 2, 0, sx * 0.94, sy + 0.14, sz * 0.94, "#FFE07A")
	for _, s in { -1, 1 } do
		p:b(sx * 0.27 * s, sy / 2, 0, 0.34, sy + 0.24, sz + 0.12, "#D8412F")
	end
	for i = -2, 2 do -- palha saindo
		p:b(sx / 2, sy * (0.5 + i * 0.13), i * sz * 0.16, 0.5, 0.12, 0.12, "#FFF0A8", 0, i * 14, i * 12)
		p:b(-sx / 2, sy * (0.5 - i * 0.13), i * sz * 0.16, 0.5, 0.12, 0.12, "#FFF0A8", 0, i * 14, i * 12)
	end
end
CENARIO[1] = function(p)
	for _, f in { { -6.1, 0, -7.6, 8 }, { -6, 0, -3.9, -6 }, { -6, 2.5, -5.8, 4 }, { 6, 0, -8, 82 } } do
		p:em(CF(f[1], f[2], f[3]) * ANG(0, rad(f[4]), 0), fardo, 4.6, 2.5, 3.3)
	end
	-- forcado espetado no fardo
	p:em(CF(6, 2.4, -7.6) * ANG(rad(-10), 0, rad(10)), function()
		p:b(0, 2.4, 0, 0.42, 5.4, 0.42, "#A9683A", 0, 0, 0, { Sombra = true })
		p:b(0, 5.2, 0, 2.1, 0.36, 0.36, "#8D97A8")
		for i = -1, 1 do
			p:b(i * 0.9, 6.1, 0, 0.3, 1.9, 0.3, "#B9C3D2")
			p:b(i * 0.9, 7.15, 0, 0.18, 0.5, 0.18, "#DDE4EE")
		end
	end)
	-- latão de leite e feixe de trigo
	p:coluna(6.6, 1.2, -3.2, 2.1, 2.4, "#C6D0DE")
	p:coluna(6.6, 2.8, -3.2, 1.3, 0.9, "#AEB9CA")
	p:coluna(6.6, 3.4, -3.2, 1.7, 0.4, "#E8433A")
	for i = 0, 6 do
		local a = i * 0.9
		p:b(6.4 + math.sin(a) * 0.5, 1.5, 0.2 + math.cos(a) * 0.5, 0.18, 3, 0.18, "#E0A92E", math.cos(a) * 12, 0, -math.sin(a) * 12)
		p:v(6.4 + math.sin(a) * 0.85, 3.3, 0.2 + math.cos(a) * 0.85, 0.5, 1, 0.5, "#FFD34D", math.cos(a) * 14, 0, -math.sin(a) * 14, {})
	end
	p:b(6.4, 1.3, 0.2, 1.3, 0.4, 1.3, "#D8412F", 0, 20)
end
CARGA[1] = function(p)
	fardo(p, 6, 3, 3.6)
end

------------------------------------------------------------------ 2. halter de abóbora
local function abobora(p, k, cara)
	for i = 0, 3 do
		p:b(0, 0, 0, 1.55 * k, (2.5 - i % 2 * 0.16) * k, 3.1 * k, if i % 2 == 0 then "#FF8F1F" else "#F27512", 0, i * 45, 0, { Sombra = i == 0 })
	end
	p:b(0, 1.36 * k, 0, 1.3 * k, 0.24 * k, 1.3 * k, "#E0640C", 0, 22)
	p:b(0, 1.72 * k, 0, 0.46 * k, 0.8 * k, 0.46 * k, "#4FAE36", 14)
	p:b(0.5 * k, 1.56 * k, 0.1, 1 * k, 0.14 * k, 0.6 * k, "#6CD048", 0, 20, -10)
	if cara then -- carinha acesa por dentro
		for _, s in { -1, 1 } do
			p:n(0.52 * s * k, 0.36 * k, 1.5 * k, 0.52 * k, 0.62 * k, 0.16 * k, "#FFE34D", 0, 0, 14 * s)
		end
		p:n(0, -0.46 * k, 1.53 * k, 1.5 * k, 0.3 * k, 0.16 * k, "#FFE34D")
		for i = -1, 1, 2 do
			p:n(0.62 * i * k, -0.28 * k, 1.53 * k, 0.3 * k, 0.4 * k, 0.16 * k, "#FFE34D")
			p:b(0.24 * i * k, -0.38 * k, 1.58 * k, 0.2 * k, 0.2 * k, 0.16 * k, "#F27512")
		end
	end
end
CENARIO[2] = function(p)
	p:em(CF(-6.2, 1.6, -4.4), abobora, 1.25, true)
	p:em(CF(-6.6, 1, -0.8) * ANG(0, 0.6, 0), abobora, 0.8)
	p:em(CF(6.4, 1.1, -3) * ANG(0, -0.4, 0), abobora, 0.9, true)
	-- mesa com abóboras
	p:b(5.6, 2.5, -8.2, 6, 0.5, 2.8, "#B9713A", 0, 0, 0, { Sombra = true })
	p:b(5.6, 2.8, -8.2, 5.4, 0.16, 3, "#F2E3C0")
	for _, s in { -1, 1 } do
		p:b(5.6 + 2.3 * s, 1.15, -8.2, 0.6, 2.3, 2.2, "#8A5430")
	end
	p:em(CF(4.1, 3.7, -8.2), abobora, 0.62, true)
	p:em(CF(6.9, 3.6, -8.2), abobora, 0.52)
	-- espantalho
	p:em(CF(-6, 0, -8.4) * ANG(0, 0.25, 0), function()
		p:b(0, 3, 0, 0.5, 6, 0.5, "#8A5430")
		p:b(0, 5.4, 0, 6.4, 0.42, 0.42, "#8A5430")
		p:v(0, 4.6, 0, 2.5, 2.7, 1.5, "#3D7BE0")
		for i = -1, 1 do
			p:b(i * 0.8, 4.6, 0.02, 0.26, 2.2, 1.56, "#2A56B0")
		end
		for _, s in { -1, 1 } do
			p:b(1.9 * s, 5.4, 0, 1.6, 0.9, 0.95, "#3D7BE0")
			p:b(2.9 * s, 5.4, 0, 0.8, 0.5, 0.5, "#FFE07A", 20)
			p:b(0.6 * s, 2.9, 0, 0.7, 0.8, 0.6, "#FFE07A", 0, 0, 8 * s)
		end
		p:em(CF(0, 6.9, 0), abobora, 0.62, true)
		p:b(0, 7.7, 0, 2.9, 0.24, 2.9, "#E8B23C", 0, 20)
		p:b(0, 8.2, 0, 1.5, 0.9, 1.5, "#F2C95B", 0, 20)
		p:b(0, 7.95, 0, 1.62, 0.3, 1.62, "#D8412F", 0, 20)
	end)
end
CARGA[2] = function(p)
	p:b(0, 0, 0, 8.4, 0.6, 0.6, "#D9A25C", 0, 0, 0, { Sombra = true })
	for _, s in { -1, 1 } do
		p:b(1.6 * s, 0, 0, 0.5, 0.8, 0.8, "#D8412F")
		p:em(CF(4 * s, 0, 0), abobora, 1.05, true)
	end
end

------------------------------------------------------------------ 3. tronco de carvalho
CENARIO[3] = function(p)
	for _, q in { { -6.2, 1.25, -8.2 }, { -6.2, 1.25, -5.6 }, { -6.2, 3.45, -6.9 } } do
		p:tora(q[1], q[2], q[3], 5, 2.5, "#9A6236", "#FFD9A0")
	end
	-- toco com machado
	p:coluna(6, 1.1, -6.6, 3.6, 2.2, "#9A6236")
	p:coluna(6, 2.24, -6.6, 2.9, 0.14, "#FFD9A0", {})
	p:coluna(6, 2.3, -6.6, 1.2, 0.14, "#E3B070", {})
	p:em(CF(6.3, 2.3, -6.6) * ANG(0, 0, rad(-30)), function()
		p:b(0, 2, 0, 0.46, 4.4, 0.5, "#D9A25C", 0, 0, 0, { Sombra = true })
		p:b(-0.5, 0.5, 0, 1.5, 1.2, 0.5, "#E8433A")
		p:b(-1.35, 0.5, 0, 0.5, 1.7, 0.36, "#E4ECF7")
	end)
	-- pinheirinho e cavacos
	p:coluna(6.8, 0.8, -1.6, 0.9, 1.6, "#8A5430")
	for i = 0, 3 do
		p:b(6.8, 2 + i * 1.15, -1.6, 3.8 - i * 0.85, 1, 3.8 - i * 0.85, if i % 2 == 0 then "#3FA64A" else "#56C45A", 0, i * 22, 0, { Sombra = true })
	end
	for i = 1, 7 do
		p:b(4.6 + math.sin(i * 2.4) * 2.6, 0.14, -4.6 + math.cos(i * 1.7) * 1.8, 0.8, 0.2, 0.44, "#FFD9A0", 0, i * 50)
	end
	for i, q in { { -6.4, -2.4 }, { -7.2, -1.2 } } do -- cogumelos
		p:b(q[1], 0.5, q[2], 0.5, 1, 0.5, "#FFF6E0")
		p:v(q[1], 1.2, q[2], 1.7 - i * 0.3, 0.8, 1.7 - i * 0.3, "#E8433A", 0, 20)
		p:b(q[1], 1.62, q[2], 0.4, 0.1, 0.4, BRANCO)
	end
end
CARGA[3] = function(p)
	p:tora(0, 1.2, 0, 11, 2.9, "#9A6236", "#FFD9A0")
	for i = -2, 2 do
		p:b(i * 2, 1.2, 1.42, 1.1, 0.26, 0.2, "#7A4A28", 0, 0, i * 5)
	end
	p:b(2.8, 2.9, 0, 0.8, 1.7, 0.8, "#9A6236", 0, 0, -28)
	p:v(3.5, 4, 0, 1.7, 1.1, 1.5, "#56C45A", 0, 0, -20, {})
	p:v(-3, 2.9, 0.2, 1.3, 0.7, 1.2, "#7ADB5A", 0, 15, 6, {})
end

------------------------------------------------------------------ 4. pedra de moinho
local function saco(p, k)
	p:v(0, 1.1 * k, 0, 2.5 * k, 2.3 * k, 2.1 * k, "#FFF3DA")
	p:b(0, 2.35 * k, 0, 0.95 * k, 0.5 * k, 0.95 * k, "#D8412F")
	p:b(0, 2.75 * k, 0, 1.4 * k, 0.5 * k, 1.3 * k, "#FFF3DA", 0, 20)
	p:b(0, 1.1 * k, 1.02 * k, 1.1 * k, 1.1 * k, 0.12, "#E8B23C", 0, 0, 45)
end
CENARIO[4] = function(p)
	-- mini moinho
	for k = 0, 3 do
		p:coluna(-5.8, 1.4 + k * 2.7, -7, 6 - k * 0.8, 2.8, if k % 2 == 0 then "#FFF6E4" else "#FFE3BC")
	end
	for k = 0, 2 do
		p:b(-5.8, 11.5 + k * 0.8, -7, 4.4 - k * 1.3, 0.9, 4.4 - k * 1.3, if k % 2 == 0 then "#E8433A" else "#C4312B", 0, 22, 0, { Sombra = k == 0 })
	end
	p:b(-5.8, 1.6, -4.1, 1.7, 3, 0.3, "#8A5430")
	p:n(-5.8, 6.4, -4.62, 1, 1.1, 0.2, "#FFE07A")
	p:b(-5.8, 9.4, -4.4, 0.9, 0.9, 1.2, "#8A5430")
	for k = 0, 3 do
		p:em(CF(-5.8, 9.4, -3.9) * ANG(0, 0, rad(90 * k + 25)), function()
			p:b(0, 2.8, 0, 0.36, 5.4, 0.3, "#8A5430")
			p:b(0.8, 3.4, 0, 1.3, 3.8, 0.16, if k % 2 == 0 then BRANCO else "#FF9C92", 0, 0, 0, { Sombra = true })
		end)
	end
	for i, q in { { 5.4, 0, -8 }, { 7.2, 0, -5.8 }, { 5, 0, -5 }, { 6, 2.5, -6.4 } } do
		p:em(CF(q[1], q[2], q[3]) * ANG(0, i * 0.7, 0), saco, 1)
	end
	for i = 0, 5 do -- farinha derramada
		p:b(5.6 + math.sin(i) * 2, 0.1, -2.6 + math.cos(i * 1.9) * 1, 1.4, 0.16, 1.1, BRANCO, 0, i * 33)
	end
end
CARGA[4] = function(p)
	p:coluna(0, 1.1, 0, 9.4, 2, "#B9C2D2")
	p:coluna(0, 1.1, 0, 9.7, 0.6, "#7C879E")
	p:coluna(0, 2.14, 0, 7.4, 0.2, "#D6DDE9", {})
	p:coluna(0, 1.2, 0, 2.4, 2.3, "#8A5430", {})
	for i = 0, 7 do
		p:em(CF(0, 2.28, 0) * ANG(0, i / 8 * pi * 2, 0), function()
			p:b(0, 0, -2.6, 0.36, 0.12, 2.1, "#8E99AF")
		end)
	end
end

------------------------------------------------------------------ 5. trator
local function roda(p, d, larg, cor)
	local cf = ANG(0, 0, pi / 2)
	p:oito(cf, d, larg, "#2B2F3A", { Sombra = true })
	for i = 0, 7 do -- gomos do pneu
		p:em(ANG(i * pi / 4 + pi / 8, 0, 0), function()
			p:b(0, d * 0.47, 0, larg + 0.12, 0.4, d * 0.13, "#3D4354")
		end)
	end
	p:oito(cf, d * 0.6, larg + 0.16, cor)
	p:oito(cf, d * 0.24, larg + 0.3, BRANCO)
end
local function trator(p)
	p:v(0, 2.7, -2.6, 3.4, 2.8, 5.8, "#F0402F")
	p:b(0, 4.15, -2.6, 2.4, 0.3, 5, "#FF6A54")
	p:v(0, 3, 2.2, 4, 3.2, 3.8, "#F0402F")
	p:b(0, 5.2, 2.2, 3.5, 2.2, 3.2, "#A6E9FF", 0, 0, 0, { Mat = VIDRO, Transp = 0.25 })
	for _, x in { -1, 1 } do
		for _, z in { 0.7, 3.7 } do
			p:b(1.7 * x, 5.2, z, 0.34, 2.4, 0.34, "#FFFFFF")
		end
	end
	p:b(0, 6.6, 2.2, 4.7, 0.5, 4.5, "#FFFFFF", 0, 0, 0, { Sombra = true })
	p:b(0, 6.9, 2.2, 3.9, 0.3, 3.7, "#FFD34D")
	for i = -1, 1 do
		p:b(i * 0.7, 2.7, -5.6, 0.34, 1.7, 0.3, "#FFD34D")
	end
	p:b(0.8, 5, -3.4, 0.5, 2.4, 0.5, "#4A5166")
	p:b(0.8, 6.2, -3.4, 0.8, 0.4, 0.8, "#2B2F3A")
	for _, s in { -1, 1 } do
		p:n(1.2 * s, 3.5, -5.5, 0.6, 0.6, 0.3, "#FFF6B0")
		p:em(CF(2.75 * s, 2.3, 2.4), roda, 5.2, 1.5, "#FFD34D")
		p:em(CF(2.4 * s, 1.4, -3.8), roda, 3.2, 1.3, "#FFD34D")
	end
end
CENARIO[5] = function(p)
	for i = 0, 2 do
		p:em(CF(-6, 0.65 + i * 1.3, -7) * ANG(0, 0, pi / 2) * ANG(i * 0.4, 0, 0), roda, 4.2, 1.25, if i % 2 == 0 then "#FFD34D" else "#FF8F1F")
	end
	-- bomba de combustível
	p:v(6.2, 2.7, -7.6, 3, 5.4, 2.1, "#F0402F")
	p:b(6.2, 3.9, -6.6, 1.8, 1.4, 0.24, "#FFFFFF")
	p:n(6.2, 4.1, -6.46, 1.4, 0.5, 0.1, "#5CFF7A")
	p:b(6.2, 5.7, -7.6, 3.2, 0.5, 2.3, "#FFFFFF")
	p:v(6.2, 6.8, -7.6, 1.8, 1.7, 1.2, "#FFD34D")
	p:b(4.5, 2.6, -7.4, 0.3, 3, 0.3, "#2B2F3A")
	p:b(4.7, 1.2, -7.2, 0.8, 0.3, 0.3, "#2B2F3A")
	-- caixa de ferramentas e cones
	p:b(-6.4, 0.8, -2.8, 3, 1.5, 1.6, "#3D7BE0", 0, 14, 0, { Sombra = true })
	p:b(-6.4, 1.7, -2.8, 3.1, 0.4, 1.7, "#5C9BFF", 0, 14)
	p:b(-6.4, 2.2, -2.8, 1.4, 0.24, 0.24, "#2B2F3A", 0, 14)
	for _, q in { { 6.8, -3.2 }, { 7.2, -0.6 } } do
		p:b(q[1], 0.14, q[2], 1.9, 0.26, 1.9, "#FF6A1F")
		for i = 0, 3 do
			p:b(q[1], 0.6 + i * 0.62, q[2], 1.3 - i * 0.28, 0.64, 1.3 - i * 0.28, if i % 2 == 0 then "#FF6A1F" else BRANCO, 0, 10)
		end
	end
end
CARGA[5] = function(p)
	p:em(CF(0, -0.1, 0), trator)
end

------------------------------------------------------------------ 6. academia de aço
local function anilha(p, x, d, esp, cor)
	local cf = CF(x, 0, 0) * ANG(0, 0, pi / 2)
	p:oito(cf, d, esp, cor, { Sombra = true })
	if d > 2 then
		p:oito(cf, d * 0.68, esp + 0.08, tom(cor, -0.16))
	end
	p:oito(cf, d * 0.32, esp + 0.18, "#F2F6FC")
end
CENARIO[6] = function(p)
	-- rack com barras coloridas
	for _, s in { -1, 1 } do
		p:b(4 * s, 3.8, -8.4, 0.8, 7.6, 0.8, "#39415A", 0, 0, 0, { Sombra = true })
		p:b(4 * s, 0.4, -8.2, 0.9, 0.7, 3.4, "#39415A")
		p:n(4 * s, 3.8, -7.96, 0.26, 7, 0.1, "#38C8FF")
	end
	p:b(0, 7.5, -8.4, 8.8, 0.8, 0.8, "#39415A")
	for i = 0, 2 do
		p:b(0, 1.9 + i * 1.9, -7.8, 9.4, 0.32, 0.32, "#DDE4EE")
		for _, s in { -1, 1 } do
			p:em(CF(4.7 * s, 1.9 + i * 1.9, -7.8), anilha, 0, 2.4 - i * 0.3, 0.6, ({ "#FF3B30", "#3F8CFF", "#48D94A" })[i + 1])
		end
	end
	-- halteres
	p:b(7.2, 0.9, -3.4, 1.9, 1.7, 6, "#4A5370", 0, 0, 0, { Sombra = true })
	p:n(6.2, 0.9, -3.4, 0.1, 0.3, 5.6, "#38C8FF")
	for i = 0, 2 do
		local z, cor = -5.4 + i * 2, ({ "#FF3B30", "#FFC928", "#48D94A" })[i + 1]
		p:b(7.2, 2.2, z, 1.6, 0.34, 0.34, "#DDE4EE")
		for _, s in { -1, 1 } do
			p:em(CF(7.2 + 0.8 * s, 2.2, z), anilha, 0, 1.3, 0.6, cor)
		end
	end
	-- saco de pancada
	p:b(-7, 4.6, -4.6, 0.6, 9.2, 0.6, "#39415A")
	p:b(-6, 9, -4.6, 2.8, 0.5, 0.5, "#39415A")
	p:b(-5, 8.1, -4.6, 0.2, 1.4, 0.2, "#DDE4EE")
	p:coluna(-5, 5.3, -4.6, 2.1, 4.2, "#FF3B30")
	p:coluna(-5, 6.5, -4.6, 2.2, 0.5, "#FFFFFF", {})
	p:coluna(-5, 4.1, -4.6, 2.2, 0.5, "#FFFFFF", {})
	-- garrafa de vitamina
	p:coluna(-7, 0.9, -0.8, 1.2, 1.8, "#48D94A")
	p:coluna(-7, 2, -0.8, 0.8, 0.5, "#2B2F3A")
end
CARGA[6] = function(p)
	p:b(0, 0, 0, 11, 0.46, 0.46, "#E4ECF7", 0, 0, 0, { Sombra = true })
	for _, s in { -1, 1 } do
		p:em(CF(3.1 * s, 0, 0), anilha, 0, 5, 0.7, "#FF3B30")
		p:em(CF(3.9 * s, 0, 0), anilha, 0, 4.4, 0.7, "#3F8CFF")
		p:em(CF(4.6 * s, 0, 0), anilha, 0, 3.5, 0.6, "#FFC928")
		p:b(5.1 * s, 0, 0, 0.36, 0.9, 0.9, "#39415A")
	end
end

------------------------------------------------------------------ 7. dojo da maré
CENARIO[7] = function(p)
	-- portal
	for _, s in { -1, 1 } do
		p:coluna(5 * s, 5, -8.2, 1.5, 9.6, "#F0402F")
		p:coluna(5 * s, 0.6, -8.2, 2.3, 1.2, "#2B2F3A")
		p:b(5 * s, 6.6, -7, 1.5, 1.9, 1.5, "#FFE07A", 0, 45, 0, { Mat = NEON })
		p:b(5 * s, 7.7, -7, 1.7, 0.3, 1.7, "#2B2F3A", 0, 45)
		p:b(5 * s, 5.5, -7, 1.7, 0.3, 1.7, "#2B2F3A", 0, 45)
		p:b(7.3 * s, 11, -8.2, 2.6, 0.7, 2.3, "#2B3348", 0, 0, 16 * s)
	end
	p:b(0, 10.2, -8.2, 13.6, 1, 1.5, "#F0402F", 0, 0, 0, { Sombra = true })
	p:b(0, 10.9, -8.2, 13.4, 0.6, 2.2, "#2B3348")
	p:b(0, 8.2, -8.2, 11, 0.8, 1, "#F0402F")
	p:b(0, 9.2, -8.2, 1.4, 1.4, 1.1, "#FFD34D")
	-- fontes com água saltando
	for _, s in { -1, 1 } do
		p:coluna(6.6 * s, 0.6, -3, 3.8, 1.2, "#8E99AF")
		p:coluna(6.6 * s, 1.24, -3, 3, 0.16, "#5CE1FF", { Mat = NEON })
		for k = 0, 2 do
			p:b(6.6 * s, 1.9 + k * 0.95, -3, 1.5 - k * 0.36, 1, 1.5 - k * 0.36, if k % 2 == 0 then "#38B6FF" else "#9BE8FF", 0, k * 30)
		end
		p:b(6.6 * s, 4.6, -3, 0.5, 0.5, 0.5, BRANCO, 45, 45)
	end
	-- cerejeira
	p:b(-7.2, 1.6, 0.6, 0.8, 3.4, 0.8, "#8A5430", 0, 0, 10)
	p:b(-6.6, 3.2, 0.6, 0.6, 1.8, 0.6, "#8A5430", 0, 0, -36)
	for _, q in { { -7.6, 4.2, 0.6, 2.8 }, { -5.8, 4.4, 0.9, 2.3 }, { -6.8, 5.4, 0.2, 2.3 } } do
		p:v(q[1], q[2], q[3], q[4], q[4] * 0.72, q[4], "#FF9CC8", 0, q[1] * 30)
	end
end
CARGA[7] = function(p)
	-- a grande onda, de perfil: sobe pela esquerda e se fecha em caracol, com espuma e um peixe confuso dentro
	local cores = { "#1667C2", "#1F7FD6", "#2A95EA", "#3FAEFA", "#66C6FF", "#8FDBFF" }
	p:b(0, 0.5, 0, 10, 1.4, 4.4, "#1667C2", 0, 0, 0, { Sombra = true })
	p:b(0.3, 1.2, 0, 9, 0.5, 3.8, "#2A95EA")
	p:v(-4.4, 1.5, 0, 1.4, 1, 3.6, BRANCO, 0, 0, 0, {})
	for i = 0, 8 do
		local a = rad(-62 + i * 33)
		local r = 3.1 - i * 0.13
		local esp = 2.5 - i * 0.17
		p:peca("bloco", V3(2.3 - i * 0.1, esp, 4.2 - i * 0.12), CF(0.4 + math.cos(a) * r, 3.7 + math.sin(a) * r, 0) * ANG(0, 0, a + pi / 2), cores[math.min(i // 1.5 + 1, 6)], { Sombra = i < 5 })
		if i >= 3 then -- crista de espuma
			local f = r + esp * 0.5
			p:v(0.4 + math.cos(a) * f, 3.7 + math.sin(a) * f, 0, 1.3, 1.1, 4.4 - i * 0.12, BRANCO, 0, 0, math.deg(a), {})
		end
	end
	for i, q in { { -2.6, 3.4 }, { -1.7, 2.6 }, { -3.3, 2.4 }, { -2.4, 1.9 } } do -- respingos
		p:b(q[1], q[2], (i % 2 - 0.5) * 2, 0.62, 0.62, 0.62, if i % 2 == 0 then BRANCO else "#BFEFFF", 30, i * 25, 20)
	end
	for _, z in { -1.2, 1.2 } do
		p:em(CF(0.6, 3.6, z) * ANG(0, 0, 0.25), function()
			p:v(0, 0, 0, 2, 1.3, 0.9, "#FF8F1F", 0, 0, 0, {})
			p:b(-1.2, 0, 0, 0.7, 1.2, 0.3, "#FFB547", 0, 0, 45)
			p:b(0.5, 0.2, 0, 0.36, 0.4, 1, "#17121F")
		end)
	end
end

------------------------------------------------------------------ 8. forja do vulcão
CENARIO[8] = function(p)
	-- poço de lava
	for i = 0, 7 do
		p:em(CF(-5.6, 0, -6.6) * ANG(0, i / 8 * pi * 2, 0), function()
			p:b(0, 0.8 + (i % 3) * 0.2, -2.9, 2.5, 1.7 + (i % 3) * 0.4, 1.4, if i % 2 == 0 then "#4A3238" else "#3A262C", 0, 0, i * 7 % 9 - 4, { Sombra = true })
		end)
	end
	p:coluna(-5.6, 1, -6.6, 5.6, 0.4, "#FF7A1F", { Mat = NEON })
	p:n(-6.2, 1.2, -6, 1.8, 0.2, 1.4, "#FFD23F", 0, 30)
	p:n(-4.6, 1.2, -7.6, 1.1, 0.2, 0.9, "#FFD23F", 0, 60)
	-- fornalha
	p:v(5.8, 3.4, -7.8, 5, 6.8, 4, "#5E3B3F")
	for i = 0, 3 do
		p:b(5.8, 0.9 + i * 1.7, -7.8, 4.2, 0.2, 4.1, "#472B30")
	end
	local boca = p:n(5.8, 2.4, -5.8, 2.6, 2.4, 0.4, "#FF8A24")
	p:n(5.8, 1.9, -5.6, 1.5, 1.4, 0.3, "#FFE34D", 0, 0, 45)
	p:b(5.8, 3.9, -5.6, 3.4, 0.6, 0.6, "#8E99AF")
	p:coluna(5.8, 8.6, -7.8, 2.6, 4, "#4A3238")
	local fumo = p:coluna(5.8, 10.8, -7.8, 3.2, 0.7, "#5E3B3F")
	local topo = p:b(5.8, 11.2, -7.8, 1.4, 0.2, 1.4, "#FF7A1F", 0, 0, 0, { Mat = NEON })
	Peca.Particulas(topo, "smoke_main", { Cor = "#7A6864", Taxa = 5, Vida = 2.6, Vel = 4, Tam = 3, Fim = 1.4, Abre = 14, Transp = 0.4 })
	Peca.Particulas(boca, "fire_main", { Cor = "#FFB02E", Cor2 = "#FF3D1A", Taxa = 12, Vida = 0.7, Vel = 3, Tam = 1.6, Abre = 12, Luz = 1 })
	p:luz(boca, "#FF8A24", 16, 2)
	-- bigorna com espada em brasa
	p:coluna(6.6, 0.8, -2.2, 2, 1.6, "#8A5430")
	p:b(6.6, 2.1, -2.2, 1.6, 1, 1.3, "#5A6480", 0, 0, 0, { Sombra = true })
	p:b(6.4, 2.9, -2.2, 3.8, 0.8, 1.6, "#7C879E", 0, 0, 0, { Sombra = true })
	p:n(6, 3.45, -2.2, 3.6, 0.2, 0.6, "#FF9A2E", 0, 12)
	p:b(8.1, 3.45, -2.6, 0.5, 0.3, 1.5, "#FFD34D", 0, 12)
	-- lava rachando o chão
	for i, q in { { -6.8, -2, 20 }, { -5.8, -1.2, 70 }, { -7, 0, -10 }, { 7, 0.8, 40 } } do
		p:n(q[1], 0.06, q[2], 1.9, 0.16, 0.36, if i % 2 == 0 then "#FF7A1F" else "#FFB02E", 0, q[3])
	end
end
CARGA[8] = function(p)
	p:b(0, 0, 0, 9.8, 0.7, 0.7, "#5A6480", 0, 0, 0, { Sombra = true })
	for _, s in { -1, 1 } do
		p:em(CF(4 * s, 0, 0) * ANG(s * 0.4, 0, s * 0.3), function()
			p:v(0, 0, 0, 4.2, 4.2, 4.2, "#4A3238", 0, 0, 0)
			p:b(0, 0, 0, 3.2, 3.2, 3.2, "#3A262C", 45, 0, 45)
			for i = 0, 2 do -- rachaduras acesas
				p:em(ANG(i == 0 and 0 or pi / 2, 0, i == 2 and pi / 2 or 0), function()
					p:n(0.5, 2.06, 0.2, 1.9, 0.2, 0.4, "#FF8A24", 0, 30)
					p:n(-0.6, 2.06, -0.4, 1.4, 0.2, 0.36, "#FFC02E", 0, -40)
					p:n(0.4, -2.06, 0.3, 2, 0.2, 0.4, "#FF8A24", 0, -20)
				end)
			end
		end)
		local z = p:n(4 * s, 1.6, 0, 0.8, 0.8, 0.8, "#FFB02E")
		Peca.Particulas(z, "fire_main", { Cor = "#FFB02E", Cor2 = "#FF3D1A", Taxa = 10, Vida = 0.7, Vel = 3, Tam = 2, Abre = 25, Luz = 1 })
	end
end

------------------------------------------------------------------ 9. templo de poseidon
CENARIO[9] = function(p)
	for i, q in { { -6.8, -8.2, 9 }, { 6.8, -8.2, 9 }, { -7.4, -2, 6 }, { 7.4, -2, 7.6 } } do
		p:b(q[1], 0.5, q[2], 3, 1, 3, "#FFF9EC", 0, 0, 0, { Sombra = true })
		p:b(q[1], 1.2, q[2], 2.5, 0.5, 2.5, "#FFD34D")
		p:coluna(q[1], q[3] / 2 + 1.2, q[2], 2, q[3], "#FFFFFF")
		for a = 0, 3 do
			p:em(CF(q[1], q[3] / 2 + 1.2, q[2]) * ANG(0, a * pi / 2, 0), function()
				p:b(0, 0, 0.98, 0.3, q[3] - 0.4, 0.16, "#DDE7F2")
			end)
		end
		p:b(q[1], q[3] + 1.4, q[2], 2.6, 0.5, 2.6, "#FFD34D")
		p:b(q[1], q[3] + 1.95, q[2], 3.1, 0.7, 3.1, "#FFF9EC", 0, 0, 0, { Sombra = true })
		p:n(q[1], q[3] + 3.1, q[2], 1.2, 1.2, 1.2, if i % 2 == 0 then "#5CFFE0" else "#5CD6FF", 45, 45)
	end
	p:b(0, 11.6, -8.2, 17, 1, 2.6, "#FFF9EC", 0, 0, 0, { Sombra = true })
	p:b(0, 12.3, -8.2, 17.6, 0.5, 3, "#FFD34D")
	for i = 0, 3 do
		p:b(0, 12.9 + i * 0.7, -8.2, 14 - i * 3.6, 0.72, 2.4, if i % 2 == 0 then "#FFF9EC" else "#EAF2FA")
	end
	p:n(0, 13.6, -6.9, 1.4, 1.4, 0.3, "#5CFFE0", 0, 0, 45)
	-- concha com pérola
	p:coluna(0, 0.6, -8.4, 5, 1.2, "#FFF9EC")
	p:coluna(0, 1.24, -8.4, 4.2, 0.2, "#5CE1FF", { Mat = NEON })
	for i = -3, 3 do
		p:b(i * 0.62, 2.9 - math.abs(i) * 0.22, -9.4, 0.8, 3.6, 0.5, if i % 2 == 0 then "#FFC2DA" else "#FFE3EE", -14, 0, -15 * i)
	end
	p:v(0, 1.9, -8.2, 1.5, 1.5, 1.5, "#FFFFFF", 20, 30, 0, { Reflexo = 0.12 })
end
CARGA[9] = function(p)
	local OURO = { Reflexo = 0.1, Sombra = true }
	p:b(0, 0, 0, 9.6, 0.7, 0.7, "#FFC928", 0, 0, 0, OURO)
	for i = -3, 3, 2 do
		p:b(i * 0.8, 0, 0, 0.4, 0.95, 0.95, "#1FA99A")
	end
	for _, s in { -1, 1 } do
		p:n(3.5 * s, 0, 0, 1.3, 1.3, 1.3, "#5CFFE0", 45, 0, 45)
		p:b(4.6 * s, 0, 0, 0.8, 0.8, 4.4, "#FFC928", 0, 0, 0, OURO)
		for k = -1, 1 do
			local x = if k == 0 then 1 else 0
			p:b((5.9 + x * 0.5) * s, 0, 1.8 * k, 2.2 + x, 0.6, 0.6, "#FFD95A", 0, 0, 0, OURO)
			p:b((7.1 + x) * s, 0, 1.8 * k, 1.1, 0.66, 1.1, "#5CFFE0", 0, 45)
			p:b((6.7 + x) * s, 0, 1.8 * k, 0.5, 0.8, 1.2, "#FFC928")
		end
	end
end

------------------------------------------------------------------ 10. câmara gravitacional
local function planeta(p, d, cor, corFaixa, corAnel, incl)
	for i, q in { { -0.42, 0.62 }, { -0.22, 0.9 }, { 0.04, 1 }, { 0.27, 0.86 }, { 0.44, 0.56 } } do
		p:oito(CF(0, q[1] * d, 0), q[2] * d, d * 0.27, if i == 3 then corFaixa elseif i % 2 == 0 then cor else tom(cor, -0.08), { Sombra = i == 3 })
	end
	p:em(ANG(incl, 0, incl * 0.6), function()
		for i = 0, 11 do
			p:em(ANG(0, i / 12 * pi * 2, 0), function()
				p:n(0, 0, -d * 0.86, d * 0.48, 0.16, d * 0.2, if i % 3 == 0 then BRANCO else corAnel)
			end)
		end
	end)
end
CENARIO[10] = function(p)
	p:coluna(0, 0.24, 0, 14, 0.3, "#2A1F52", {})
	p:coluna(0, 0.28, 0, 12.6, 0.3, "#8C6BFF", { Mat = NEON })
	p:coluna(0, 0.32, 0, 11.4, 0.3, "#2A1F52", {})
	for i = 0, 7 do
		p:em(CF(0, 0.5, 0) * ANG(0, i / 8 * pi * 2, 0), function()
			p:n(0, 0, -4, 0.3, 0.06, 2.2, "#5CF0FF")
		end)
	end
	for i = 0, 3 do
		p:em(ANG(0, rad(45 + i * 90), 0) * CF(0, 0, 9), function()
			p:v(0, 1, 0, 2.8, 2, 2.8, "#3A2C70")
			p:b(0, 4.4, 0, 1.5, 6, 1.5, "#2A1F52", 0, 0, 0, { Sombra = true })
			p:n(0, 4.4, 0, 0.4, 5.6, 1.62, "#B98CFF")
			p:n(0, 4.4, 0, 1.62, 5.6, 0.4, "#B98CFF")
			p:v(0, 7.8, 0, 2.3, 1, 2.3, "#3A2C70")
			p:n(0, 9.2, 0, 1.3, 1.3, 1.3, "#5CF0FF", 45, 0, 45)
		end)
	end
	for i = 0, 23 do -- anel de energia
		p:em(CF(0, 11, 0) * ANG(0, i / 24 * pi * 2, 0), function()
			p:n(0, 0, -8.8, 2.1, 0.4, 0.4, if i % 2 == 0 then "#B98CFF" else "#5CF0FF")
		end)
	end
	for i, q in { { -7.4, 4, -4 }, { 7.6, 5.4, -3 }, { -6.6, 7.6, 0.6 }, { 7, 2.6, 0.4 } } do -- pedras flutuando
		p:v(q[1], q[2], q[3], 1.7 - i * 0.16, 1.3, 1.4, "#6B5BA8", i * 30, i * 50, i * 20)
		p:n(q[1], q[2] - 1, q[3], 0.7, 0.14, 0.7, "#5CF0FF", 0, i * 40)
	end
end
CARGA[10] = function(p)
	p:n(0, 0, 0, 9.4, 0.6, 0.6, "#EDE6FF")
	for i = -2, 2 do
		p:n(i * 0.9, 0, 0, 0.3, 1, 1, "#5CF0FF", i * 20)
	end
	p:em(CF(-4.8, 0, 0), planeta, 4.8, "#FF8A4C", "#FFC27A", "#FFE27A", 0.4)
	p:em(CF(4.8, 0, 0), planeta, 4, "#4C74FF", "#7FB4FF", "#A8F0FF", -0.5)
	p:n(0, 2.4, 0, 0.9, 0.9, 0.9, "#FFF6C8", 45, 0, 45)
end

-- detalhe: 2 para a base do jogador, 1 para as vizinhas
function ConstrutorTreino.Cenario(nivel: number, cf: CFrame, pai: Instance?, detalhe: number?): Model
	nivel = math.clamp(nivel, 1, #CENARIO)
	local m = Instance.new("Model")
	m.Name = "Cenario"
	CENARIO[nivel](pincel(function(forma, tam, c, cor, o)
		o = if o then table.clone(o) else {}
		o.Pai = m
		return Peca.Nova(forma, tam, cf * c, cor, o)
	end))
	m.Parent = pai
	Roupa.Vestir(m, "treino" .. nivel, { CF = cf, Q = detalhe })
	return m
end

function ConstrutorTreino.Carga(nivel: number, cf: CFrame?, pai: Instance?): Model
	nivel = math.clamp(nivel, 1, #CARGA)
	local m, raiz = Peca.Modelo("Carga", cf)
	CARGA[nivel](pincel(function(forma, tam, c, cor, o)
		o = if o then table.clone(o) else {}
		o.Pai = m
		o.Solda = raiz
		return Peca.Nova(forma, tam, c, cor, o)
	end))
	m.Parent = pai
	Roupa.Vestir(m, "carga" .. nivel, { Raiz = raiz, Prioridade = 1 })
	return m
end

return ConstrutorTreino
