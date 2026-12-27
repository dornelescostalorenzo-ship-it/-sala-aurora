--!nonstrict
--[[
	Visual do local de treino, um por nível.
	  Cenario(nivel, cf)  -> enfeites parados em volta do tapete (tudo ancorado)
	  Carga(nivel)        -> o que o jogador levanta (mova a raiz e o resto acompanha)
	Coordenadas: centro do tapete na origem, -Z aponta para o letreiro, +Z para o portão.
]]
local Peca = require(script.Parent.Peca)

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local M = Enum.Material
local LISO, NEON, MADEIRA, TABUA, METAL, TECIDO, MARMORE, PEDRA =
	M.SmoothPlastic, M.Neon, M.Wood, M.WoodPlanks, M.Metal, M.Fabric, M.Marble, M.Slate

local ConstrutorTreino = {}

local CENARIO, CARGA = {}, {}

------------------------------------------------------------------ 1. fardo de feno
CENARIO[1] = function(p)
	for _, f in { { -6, 0, -8, 0.2 }, { -5.6, 0, -4.4, -0.1 }, { -6, 2.4, -6.2, 0.1 }, { 6.2, 0, -8, 1.4 } } do
		p("bloco", V3(4.2, 2.4, 3), CF(f[1], f[2] + 1.2, f[3]) * ANG(0, f[4], 0), "#EBC45C", { Mat = TECIDO, Sombra = true })
		p("bloco", V3(0.3, 2.46, 3.06), CF(f[1], f[2] + 1.2, f[3]) * ANG(0, f[4], 0) * CF(1, 0, 0), "#B8483A")
		p("bloco", V3(0.3, 2.46, 3.06), CF(f[1], f[2] + 1.2, f[3]) * ANG(0, f[4], 0) * CF(-1, 0, 0), "#B8483A")
	end
	p("cil", V3(0.3, 6.4, 0.3), CF(6.4, 4.6, -5.6) * ANG(rad(-12), 0, rad(8)), "#8A5A33", { Mat = MADEIRA })
	for i = -1, 1 do
		p("cil", V3(0.16, 1.6, 0.16), CF(6.4 + i * 0.5, 8.2, -6.3) * ANG(rad(-12), 0, rad(8)), "#9AA3AD", { Mat = METAL })
	end
	p("bloco", V3(1.3, 0.2, 0.2), CF(6.3, 7.5, -6.2) * ANG(0, 0, rad(8)), "#9AA3AD", { Mat = METAL })
end
CARGA[1] = function(p)
	p("bloco", V3(5.2, 2.8, 3.2), CF(0, 1.4, 0), "#EBC45C", { Mat = TECIDO, Sombra = true })
	p("bloco", V3(0.35, 2.86, 3.26), CF(1.3, 1.4, 0), "#B8483A")
	p("bloco", V3(0.35, 2.86, 3.26), CF(-1.3, 1.4, 0), "#B8483A")
	for i = 1, 5 do
		p("bloco", V3(0.12, 1.2, 0.12), CF(-2.4 + i * 0.8, 2.9, (i % 2) - 0.5) * ANG(0.5, i, 0.4), "#F6DC8C")
	end
end

------------------------------------------------------------------ 2. halter de abóbora
local function abobora(p, cf, k, cara)
	for i = 0, 5 do
		p("elip", V3(2.1, 2.7, 3) * k, cf * ANG(0, i / 6 * math.pi, 0), if i % 2 == 0 then "#FF8A2B" else "#F27A1A", { Sombra = i == 0 })
	end
	p("elip", V3(0.5, 1, 0.5) * k, cf * CF(0, 1.5 * k, 0) * ANG(0, 0, 0.3), "#4E8A2E")
	if cara then
		for _, s in { -1, 1 } do
			p("cunha", V3(0.2, 0.55, 0.55) * k, cf * CF(0.55 * s * k, 0.35 * k, 1.42 * k) * ANG(0, rad(90), 0), "#2B1608")
		end
		p("elip", V3(1.4, 0.5, 0.3) * k, cf * CF(0, -0.45 * k, 1.38 * k), "#2B1608")
	end
end
CENARIO[2] = function(p)
	abobora(p, CF(-6, 1.6, -7.4), 1.15, true)
	abobora(p, CF(6.2, 1.2, -8), 0.85, true)
	abobora(p, CF(6.6, 1, -5.2), 0.7)
	abobora(p, CF(-6.6, 0.9, -4.2), 0.65)
	p("bloco", V3(5, 0.5, 2.6), CF(0, 2.4, -9.2), "#A8703D", { Mat = TABUA, Sombra = true })
	for _, s in { -2, 2 } do
		p("bloco", V3(0.5, 2.2, 2.2), CF(s, 1.1, -9.2), "#8A5A33", { Mat = MADEIRA })
	end
	abobora(p, CF(0, 3.5, -9.2), 0.6, true)
end
CARGA[2] = function(p)
	p("cilX", V3(8.4, 0.5, 0.5), CF(0, 0, 0), "#C89A5A", { Mat = MADEIRA })
	abobora(p, CF(-3.9, 0, 0), 0.95, true)
	abobora(p, CF(3.9, 0, 0), 0.95, true)
end

------------------------------------------------------------------ 3. tronco de carvalho
CENARIO[3] = function(p)
	for i, q in { { -6.2, 1.1, -8.4 }, { -6.2, 1.1, -6.2 }, { -6.2, 2.9, -7.3 } } do
		p("cilX", V3(4.4, 2.1, 2.1), CF(q[1], q[2], q[3]), "#8A5A33", { Mat = MADEIRA, Sombra = true })
		p("cilX", V3(4.5, 1.6, 1.6), CF(q[1], q[2], q[3]), "#E3B983", { Mat = MADEIRA })
	end
	p("cil", V3(3.2, 2, 3.2), CF(6, 1, -7), "#8A5A33", { Mat = MADEIRA, Sombra = true })
	p("cil", V3(2.6, 0.1, 2.6), CF(6, 2.05, -7), "#E3B983", { Mat = MADEIRA })
	p("cil", V3(0.32, 4, 0.32), CF(6.6, 3.6, -7) * ANG(0, 0, rad(-28)), "#B07A46", { Mat = MADEIRA })
	p("cunha", V3(0.4, 1.7, 1.3), CF(5.7, 2.8, -7) * ANG(0, rad(90), 0) * ANG(rad(150), 0, 0), "#C9D3DE", { Mat = METAL })
	for i = 1, 6 do
		p("elip", V3(0.9, 0.2, 0.5), CF(5 + math.sin(i) * 2.4, 0.1, -6.6 + math.cos(i * 1.7) * 2.2) * ANG(0, i, 0), "#E8C894")
	end
end
CARGA[3] = function(p)
	p("cilX", V3(10.5, 2.4, 2.4), CF(0, 1, 0), "#7A4E2C", { Mat = MADEIRA, Sombra = true })
	p("cilX", V3(10.7, 1.9, 1.9), CF(0, 1, 0), "#E3B983", { Mat = MADEIRA })
	p("cilX", V3(10.75, 1, 1), CF(0, 1, 0), "#C89A5A", { Mat = MADEIRA })
	p("cil", V3(0.8, 1.6, 0.8), CF(2.6, 2.6, 0) * ANG(0, 0, rad(-30)), "#7A4E2C", { Mat = MADEIRA })
	for _, s in { { 3.1, 3.4 }, { 3.7, 3 } } do
		p("elip", V3(1.3, 0.3, 0.8), CF(s[1], s[2], 0) * ANG(0, 0, rad(30)), "#6CC644")
	end
end

------------------------------------------------------------------ 4. pedra de moinho
CENARIO[4] = function(p)
	-- mini moinho
	for k = 0, 3 do
		p("cil", V3(5 - k * 0.7, 2.6, 5 - k * 0.7), CF(-5.4, 1.3 + k * 2.6, -7.6), if k % 2 == 0 then "#FFF3DC" else "#EAD9B8", { Mat = M.Brick, Sombra = k == 0 })
	end
	p("elip", V3(3.4, 3, 3.4), CF(-5.4, 10.8, -7.6), "#C8503F")
	for k = 0, 3 do
		local r = CF(-5.4, 9.4, -5.6) * ANG(0, 0, rad(90 * k + 25))
		p("bloco", V3(0.3, 4.6, 0.2), r * CF(0, 2.4, 0), "#8A5A33", { Mat = MADEIRA })
		p("bloco", V3(1.3, 3.4, 0.12), r * CF(0.7, 2.8, 0), "#FFFFFF", { Mat = TECIDO })
	end
	for i, q in { { 5.6, 0, -8.2 }, { 7, 0, -6 }, { 5.2, 0, -5.4 }, { 6, 2, -6.8 } } do
		p("elip", V3(2.6, 2.6, 2.2), CF(q[1], 1.1 + q[2], q[3]) * ANG(0, i, 0), "#F2E7D0", { Sombra = true })
		p("cil", V3(1, 0.5, 1), CF(q[1], 2.4 + q[2], q[3]), "#B8483A", { Mat = TECIDO })
	end
end
CARGA[4] = function(p)
	p("cil", V3(8.4, 1.6, 8.4), CF(0, 1, 0), "#B9BEC7", { Mat = PEDRA, Sombra = true })
	p("cil", V3(8.6, 0.5, 8.6), CF(0, 1, 0), "#5A6472", { Mat = METAL })
	p("cil", V3(2, 1.7, 2), CF(0, 1, 0), "#4A3A2A")
	for i = 0, 5 do
		p("bloco", V3(0.3, 0.12, 3.2), CF(0, 1.82, 0) * ANG(0, i / 6 * math.pi * 2, 0) * CF(0, 0, -2.6), "#8B929D")
	end
end

------------------------------------------------------------------ 5. trator
local function trator(p, c, k)
	local function q(forma, tam, cf, cor, o)
		return p(forma, tam * k, c * CF(cf.Position * k) * cf.Rotation, cor, o)
	end
	q("bloco", V3(3.4, 2.6, 5.6), CF(0, 2.4, -2.6), "#E23B2E", { Sombra = true })
	q("bloco", V3(3.8, 4.2, 4), CF(0, 4, 2), "#E23B2E", { Sombra = true })
	q("bloco", V3(3.9, 1.9, 3.2), CF(0, 4.8, 2), "#AEE6FF", { Mat = M.Glass, Transp = 0.15 })
	q("bloco", V3(4.5, 0.5, 4.7), CF(0, 6.4, 2), "#FFFFFF")
	q("bloco", V3(2.6, 1.7, 0.3), CF(0, 2.5, -5.45), "#FFD34D")
	q("cil", V3(0.5, 2.6, 0.5), CF(0.8, 4.6, -3.6), "#3B3F48", { Mat = METAL })
	for _, s in { -1, 1 } do
		q("elip", V3(0.7, 0.7, 0.4), CF(0.9 * s, 3.2, -5.5), "#FFF6C8")
		for _, r in { { 2.7, 1.9, 2.2, 5.2 }, { 2.4, 1.1, -3.6, 3.2 } } do
			q("cilX", V3(1.4, r[4], r[4]), CF(r[1] * s, r[2], r[3]), "#2B2D33", { Mat = M.Rubber })
			q("cilX", V3(1.5, r[4] * 0.55, r[4] * 0.55), CF(r[1] * s, r[2], r[3]), "#FFD34D")
		end
	end
end
CENARIO[5] = function(p)
	for i = 0, 3 do
		p("cil", V3(3.4, 1, 3.4), CF(-6, 0.5 + i, -7.4), "#2B2D33", { Mat = M.Rubber, Sombra = i == 0 })
		p("cil", V3(1.8, 1.02, 1.8), CF(-6, 0.5 + i, -7.4), "#4A4E57", { Mat = M.Rubber })
	end
	p("bloco", V3(2.4, 5, 1.6), CF(6.2, 2.5, -8), "#E23B2E", { Sombra = true })
	p("bloco", V3(1.8, 1.4, 0.2), CF(6.2, 3.8, -7.1), "#FFFFFF")
	p("bloco", V3(2.6, 0.5, 1.8), CF(6.2, 5.2, -8), "#FFFFFF")
	p("bola", V3(1.5, 1.5, 1.5), CF(6.2, 6.1, -8), "#FFD34D")
	for _, q in { { -6.8, -3.4 }, { 6.8, -4 } } do
		p("bloco", V3(1.6, 0.2, 1.6), CF(q[1], 0.1, q[2]), "#FF6A1F")
		p("cil", V3(1, 1, 1), CF(q[1], 0.7, q[2]), "#FF6A1F")
		p("cil", V3(0.7, 0.5, 0.7), CF(q[1], 1.4, q[2]), "#FFFFFF")
		p("cil", V3(0.42, 0.6, 0.42), CF(q[1], 1.9, q[2]), "#FF6A1F")
	end
end
CARGA[5] = function(p)
	trator(p, CF(0, -0.1, 0), 0.95)
end

------------------------------------------------------------------ 6. academia de aço
local function anilha(p, x, d, esp, cor)
	p("cilX", V3(esp, d, d), CF(x, 0, 0), cor, { Sombra = true })
	p("cilX", V3(esp + 0.1, d * 0.4, d * 0.4), CF(x, 0, 0), "#C9D3DE", { Mat = METAL })
end
CENARIO[6] = function(p)
	for _, s in { -1, 1 } do
		p("bloco", V3(0.6, 7, 0.6), CF(3.4 * s, 3.5, -8.6), "#3B3F48", { Mat = METAL, Sombra = true })
		p("bloco", V3(0.6, 0.6, 3), CF(3.4 * s, 0.3, -8.6), "#3B3F48", { Mat = METAL })
	end
	p("bloco", V3(7.4, 0.6, 0.6), CF(0, 6.8, -8.6), "#3B3F48", { Mat = METAL })
	for i = 0, 2 do
		p("cilX", V3(9, 0.28, 0.28), CF(0, 2 + i * 1.8, -8.2), "#C9D3DE", { Mat = METAL })
		for _, s in { -1, 1 } do
			p("cilX", V3(0.5, 2 - i * 0.3, 2 - i * 0.3), CF(4.2 * s, 2 + i * 1.8, -8.2), ({ "#E23B2E", "#3F8CFF", "#48D96A" })[i + 1])
		end
	end
	for i = 0, 2 do
		local z = -7 + i * 2.2
		p("bloco", V3(1.8, 1.2, 2), CF(7, 0.6, z), "#5A6472", { Mat = METAL })
		p("cil", V3(0.3, 1.6, 0.3), CF(7, 1.6, z) * ANG(rad(90), 0, 0), "#C9D3DE", { Mat = METAL })
		for _, s in { -1, 1 } do
			p("bola", V3(1, 1, 1), CF(7, 1.6, z + 0.75 * s), "#23262E")
		end
	end
	p("bloco", V3(0.3, 7, 8), CF(-8.1, 3.7, -5), "#BFE3F5", { Mat = M.Glass, Reflexo = 0.35 })
	p("bloco", V3(0.2, 7.6, 8.6), CF(-8.3, 3.7, -5), "#5A6472", { Mat = METAL })
end
CARGA[6] = function(p)
	p("cilX", V3(10.4, 0.4, 0.4), CF(0, 0, 0), "#C9D3DE", { Mat = METAL })
	for _, s in { -1, 1 } do
		anilha(p, 3.1 * s, 3.8, 0.5, "#E23B2E")
		anilha(p, 3.7 * s, 3.4, 0.5, "#3F8CFF")
		anilha(p, 4.3 * s, 2.8, 0.5, "#FFD34D")
		p("cilX", V3(0.3, 0.8, 0.8), CF(4.8 * s, 0, 0), "#3B3F48", { Mat = METAL })
	end
end

------------------------------------------------------------------ 7. dojo da maré
CENARIO[7] = function(p)
	for _, s in { -1, 1 } do
		p("cil", V3(1, 9.6, 1), CF(5 * s, 4.8, -8.4), "#D8372E", { Sombra = true })
		p("cil", V3(1.5, 1, 1.5), CF(5 * s, 0.5, -8.4), "#23262E")
	end
	p("bloco", V3(14.4, 0.9, 1.4), CF(0, 9.8, -8.4), "#D8372E", { Sombra = true })
	p("bloco", V3(15.8, 0.5, 1.8), CF(0, 10.5, -8.4), "#23262E")
	p("bloco", V3(11, 0.7, 0.9), CF(0, 7.9, -8.4), "#D8372E")
	for _, s in { -1, 1 } do
		p("cil", V3(3.4, 0.9, 3.4), CF(6.4 * s, 0.45, -3.6), "#8B929D", { Mat = PEDRA })
		p("cil", V3(2.8, 0.2, 2.8), CF(6.4 * s, 0.9, -3.6), "#5CD6FF", { Mat = NEON })
		for k = 0, 2 do
			p("elip", V3(1.6 - k * 0.3, 1.9, 1.6 - k * 0.3), CF(6.4 * s + 0.2 * k * s, 1.6 + k * 1.1, -3.6), if k % 2 == 0 then "#3FA9F5" else "#8FE3FF", { Transp = 0.15 })
		end
		p("elip", V3(1.6, 1.9, 1.6), CF(5 * s, 6.6, -8.4), "#FFE27A", { Mat = LISO })
	end
end
CARGA[7] = function(p)
	-- uma onda inteira, com crista e um peixinho confuso dentro
	for i = 0, 6 do
		local a = rad(-30 + i * 34)
		local r = 2.6
		p("elip", V3(7 - i * 0.55, 1.7, 2.4), CF(0, 1.6 + math.sin(a) * r, 0.4 - math.cos(a) * r) * ANG(a, 0, 0), if i % 2 == 0 then "#2E9BE8" else "#4DB8F5", { Transp = 0.12, Sombra = i == 0 })
	end
	for i = -2, 2 do
		p("bola", V3(1.2, 1.2, 1.2), CF(i * 0.95, 3.9 - math.abs(i) * 0.2, 1.9), "#FFFFFF")
	end
	p("elip", V3(6.4, 1.6, 4.6), CF(0, 0.5, 0), "#2488D8", { Transp = 0.1 })
	p("elip", V3(0.7, 0.9, 1.6), CF(0.4, 1.6, 0.2) * ANG(0, 0.6, 0), "#FF8A24")
	p("elip", V3(0.2, 0.9, 0.8), CF(-0.1, 1.6, 1) * ANG(0, 0.6, 0), "#FF6A12")
end

------------------------------------------------------------------ 8. forja do vulcão
CENARIO[8] = function(p)
	p("cil", V3(6, 1.4, 6), CF(-5, 0.7, -7.4), "#3E2A2E", { Mat = M.Basalt, Sombra = true })
	p("cil", V3(4.6, 0.3, 4.6), CF(-5, 1.35, -7.4), "#FF7A24", { Mat = NEON })
	p("elip", V3(1.6, 0.5, 1.2), CF(-5.6, 1.5, -6.8), "#FFC24D")
	p("bloco", V3(4, 6.4, 3.4), CF(5.6, 3.2, -8.2), "#5A3A36", { Mat = M.Brick, Sombra = true })
	p("bloco", V3(2.4, 2.2, 0.4), CF(5.6, 2, -6.5), "#FF8A24", { Mat = NEON })
	p("bloco", V3(2.4, 4.4, 2.2), CF(5.6, 8.4, -8.4), "#4A2E2C", { Mat = M.Brick })
	-- bigorna
	p("bloco", V3(1.6, 1.8, 1.4), CF(6.6, 0.9, -3.4), "#4A3A2A", { Mat = MADEIRA })
	p("bloco", V3(3, 0.9, 1.3), CF(6.6, 2.3, -3.4), "#4A4E57", { Mat = METAL, Sombra = true })
	p("elip", V3(1.6, 0.8, 1), CF(4.9, 2.4, -3.4), "#4A4E57")
	for i = 1, 5 do
		p("elip", V3(1.4, 0.24, 0.5), CF(-7 + i * 0.7, 0.1, -2.6 - i * 0.5) * ANG(0, i * 1.3, 0), "#FF7A24")
	end
	local f = p("bloco", V3(1.6, 0.2, 1.6), CF(5.6, 10.6, -8.4), "#2A1A1A")
	Peca.Particulas(f, "smoke_main", { Cor = "#6A5A58", Taxa = 5, Vida = 2.6, Vel = 4, Tam = 3, Fim = 1.4, Abre = 14, Transp = 0.4 })
	local g = p("bloco", V3(2.2, 0.2, 0.4), CF(5.6, 1.2, -6.4), "#FF8A24", { Mat = NEON })
	Peca.Particulas(g, "fire_main", { Cor = "#FFB02E", Cor2 = "#FF3D1A", Taxa = 14, Vida = 0.7, Vel = 3, Tam = 1.6, Abre = 12, Luz = 1 })
	Peca.Luz(g, "#FF8A24", 16, 2)
end
CARGA[8] = function(p)
	p("cilX", V3(9.6, 0.6, 0.6), CF(0, 0, 0), "#4A4E57", { Mat = METAL })
	for _, s in { -1, 1 } do
		p("bola", V3(4.2, 4.2, 4.2), CF(3.9 * s, 0, 0), "#3E2A2E", { Mat = M.Basalt, Sombra = true })
		for i = 0, 5 do
			local a = i * 1.05
			p("elip", V3(1.5, 0.5, 0.9), CF(3.9 * s, 0, 0) * ANG(a, a * 1.7, 0) * CF(0, 2.02, 0), "#FF8A24")
		end
		local z = p("bola", V3(1.1, 1.1, 1.1), CF(3.9 * s, 1.5, 0), "#FFB02E", { Mat = NEON })
		Peca.Particulas(z, "fire_main", { Cor = "#FFB02E", Cor2 = "#FF3D1A", Taxa = 10, Vida = 0.7, Vel = 3, Tam = 1.8, Abre = 25, Luz = 1 })
	end
end

------------------------------------------------------------------ 9. templo de poseidon
CENARIO[9] = function(p)
	for _, q in { { -6.6, -8.6 }, { 6.6, -8.6 }, { -7.4, -2.6 }, { 7.4, -2.6 } } do
		p("bloco", V3(2.4, 0.8, 2.4), CF(q[1], 0.4, q[2]), "#F2EBDB", { Mat = MARMORE })
		p("cil", V3(1.6, 8, 1.6), CF(q[1], 4.6, q[2]), "#FFFFFF", { Mat = MARMORE, Sombra = true })
		p("bloco", V3(2.4, 0.7, 2.4), CF(q[1], 8.9, q[2]), "#FFD34D", { Reflexo = 0.1 })
		p("bola", V3(1.3, 1.3, 1.3), CF(q[1], 9.9, q[2]), "#5CFFE0", { Mat = NEON })
	end
	-- fonte de concha
	p("cil", V3(4.4, 1, 4.4), CF(0, 0.5, -9), "#F2EBDB", { Mat = MARMORE })
	p("cil", V3(3.8, 0.2, 3.8), CF(0, 1, -9), "#5CD6FF", { Mat = NEON, Transp = 0.1 })
	for i = -2, 2 do
		p("elip", V3(1, 3.4, 0.5), CF(i * 0.75, 2.4 - math.abs(i) * 0.24, -9.9) * ANG(0, 0, rad(-16 * i)), if i % 2 == 0 then "#FFD9E2" else "#FFC2D1")
	end
	p("bola", V3(1.2, 1.2, 1.2), CF(0, 1.8, -9.1), "#FFFFFF", { Reflexo = 0.2 })
end
CARGA[9] = function(p)
	p("cilX", V3(10.6, 0.56, 0.56), CF(0, 0, 0), "#FFD34D", { Reflexo = 0.2, Sombra = true })
	for _, s in { -1, 1 } do
		p("bloco", V3(0.5, 0.5, 3.4), CF(4.4 * s, 0, 0), "#FFD34D", { Reflexo = 0.2 })
		for k = -1, 1 do
			p("cilX", V3(2.2 + (if k == 0 then 0.6 else 0), 0.42, 0.42), CF((5.6 + (if k == 0 then 0.3 else 0)) * s, 0, 1.5 * k), "#FFD34D", { Reflexo = 0.2 })
			p("elip", V3(1.1, 0.7, 0.5), CF((6.8 + (if k == 0 then 0.6 else 0)) * s, 0, 1.5 * k), "#5CFFE0")
		end
		p("bola", V3(1.5, 1.5, 1.5), CF(3.4 * s, 0, 0), "#5CFFE0", { Mat = NEON })
	end
end

------------------------------------------------------------------ 10. câmara gravitacional
CENARIO[10] = function(p)
	p("cil", V3(13.6, 0.4, 13.6), CF(0, 0.1, 0), "#2A1F4A", { Mat = METAL })
	p("cil", V3(12, 0.44, 12), CF(0, 0.1, 0), "#7A5CFF", { Mat = NEON, Transp = 0.3 })
	p("cil", V3(10.6, 0.48, 10.6), CF(0, 0.1, 0), "#2A1F4A", { Mat = METAL })
	for i = 0, 3 do
		local a = rad(45 + i * 90)
		local x, z = math.sin(a) * 8.6, math.cos(a) * 8.6
		p("bloco", V3(1.4, 7, 1.4), CF(x, 3.5, z), "#3B2F66", { Mat = METAL, Sombra = true })
		p("bloco", V3(0.4, 6, 1.5), CF(x, 3.5, z), "#B388FF", { Mat = NEON })
		p("bola", V3(1.8, 1.8, 1.8), CF(x, 7.8, z), "#5CF0FF", { Mat = NEON })
	end
	for i = 0, 19 do
		local a = i / 20 * math.pi * 2
		p("bloco", V3(2.6, 0.3, 0.3), CF(0, 9.6, 0) * ANG(0, a, 0) * CF(0, 0, -7.6), if i % 2 == 0 then "#B388FF" else "#5CF0FF", { Mat = NEON })
	end
	for _, s in { -1, 1 } do
		p("bloco", V3(3.4, 2.2, 0.16), CF(5.6 * s, 4, -9.6) * ANG(rad(-10), rad(-20 * s), 0), "#5CF0FF", { Mat = NEON, Transp = 0.55 })
	end
end
CARGA[10] = function(p)
	p("cilX", V3(9.4, 0.5, 0.5), CF(0, 0, 0), "#E9E4FF", { Mat = NEON })
	local function planeta(x, tam, cor, corAnel, incl)
		p("bola", V3(tam, tam, tam), CF(x, 0, 0), cor, { Sombra = true })
		p("elip", V3(tam * 1.02, tam * 0.24, tam * 1.02), CF(x, tam * 0.12, 0) * ANG(0.2, 0, 0.2), corAnel)
		for i = 0, 15 do
			p("bloco", V3(tam * 0.4, 0.12, tam * 0.2), CF(x, 0, 0) * ANG(incl, 0, incl * 0.6) * ANG(0, i / 16 * math.pi * 2, 0) * CF(0, 0, -tam * 0.88), corAnel, { Mat = NEON, Transp = 0.2 })
		end
	end
	planeta(-4.6, 4.6, "#FF8A5C", "#FFE27A", 0.4)
	planeta(4.6, 3.8, "#5C7BFF", "#A8E8FF", -0.5)
	p("bola", V3(1, 1, 1), CF(0, 2.4, 0), "#FFF6C8", { Mat = NEON })
end

function ConstrutorTreino.Cenario(nivel: number, cf: CFrame, pai: Instance?): Model
	local m = Instance.new("Model")
	m.Name = "Cenario"
	CENARIO[math.clamp(nivel, 1, #CENARIO)](function(forma, tam, c, cor, o)
		o = o or {}
		o.Pai = m
		return Peca.Nova(forma, tam, cf * c, cor, o)
	end)
	m.Parent = pai
	return m
end

function ConstrutorTreino.Carga(nivel: number, cf: CFrame?, pai: Instance?): Model
	local m, raiz = Peca.Modelo("Carga", cf)
	CARGA[math.clamp(nivel, 1, #CARGA)](function(forma, tam, c, cor, o)
		o = o or {}
		o.Pai = m
		o.Solda = raiz
		return Peca.Nova(forma, tam, c, cor, o)
	end)
	m.Parent = pai
	return m
end

return ConstrutorTreino
