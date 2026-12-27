--!nonstrict
-- Chão quadriculado, estrada, penhascos em degraus em volta da fazenda e tudo que cresce em cima deles.
local roblox = require("@lune/roblox")
local P = require("./pecas")
local CFrame, Enum = roblox.CFrame, roblox.Enum
local V3, CF, ANG, rad = roblox.Vector3.new, CFrame.new, CFrame.Angles, math.rad
local bloco, cil, dentro, grupo, rnd, tom = P.bloco, P.cil, P.dentro, P.grupo, P.rnd, P.tom
local NEON = Enum.Material.Neon
local M = Enum.Material
local malha, marcado = P.malha, P.marcado

local LIMA, LIMA2 = "#86DE3C", "#7AD133"
local AREIA, AREIA2 = "#F8E0A0", "#F1D48A"
local TERRA, TERRA2 = "#E9BE84", "#DEAF72"
local BARRO = { "#CC8E52", "#BD7E43", "#5FCB35", "#4DB429" } -- parede, xadrez, grama, franja

return function(D)
	local LINHA = D.Linha

	dentro(grupo("Chao", "Folder"), function()
		bloco("Grama", V3(700, 20, 460), CF(0, -10, 48 + 230), LIMA, M.Grass, { Colide = true, Sombra = false })
		P.xadrez("GramaXadrez", -113, 113, 48, 404, 0, 14, LIMA2, { Mat = M.Grass })
		bloco("Areia", V3(700, 20, 47.2), CF(0, -10, 0.8 + 23.6), AREIA, M.Sand, { Colide = true, Sombra = false })
		P.xadrez("AreiaXadrez", -172, 172, 0.8, 44, 0, 12, AREIA2, { Mat = M.Sand })
		-- a grama avança na areia em blocos
		for i = 0, 31 do
			local prof = rnd(2, 9)
			bloco("Recorte", V3(7.1, 0.3, prof), CF(-110 + i * 7.1, 0, 48 - prof / 2), if i % 2 == 0 then LIMA else LIMA2, M.Grass, { Sombra = false })
		end

		-- avenida de terra e os ramais de cada base
		bloco("Estrada", V3(17, 0.2, 336), CF(0, 0, 24 + 168), TERRA, M.Ground, { Sombra = false })
		for t = 0, 6 do
			local z0 = 24 + t * 48
			marcado("Trilha", function()
				for k = 0, 3 do
					if z0 + k * 12 >= 40 then
						malha("trilha", CF(0, 0, z0 + k * 12 + 6) * ANG(0, math.pi * ((t + k) % 2), 0), { V = (t * 2 + k) % 3 + 1 })
					end
				end
				P.xadrez("EstradaXadrez", -9, 9, z0, z0 + 48, 0.03, 9, TERRA2, { Esp = 0.28, Mat = M.Ground, Par = t })
				for i = 0, 4 do
					for _, s in { -1, 1 } do
						if rnd() < 0.55 and z0 > 40 then
							bloco("BordaEstrada", V3(rnd(1.4, 3), 0.27, rnd(4, 8)), CF(s * 9.8, 0, z0 + 4 + i * 9 + rnd(-2, 2)), TERRA, M.Ground, { Sombra = false })
						end
					end
				end
			end)
		end
		bloco("Calcadao", V3(196, 0.1, 10), CF(0, 0, 38.5), "#8A5F38", M.Ground, { Sombra = false })
		for i = 0, 13 do
			marcado("Deck", function()
				malha("deck", CF(-91 + i * 14, 0, 38.5), { V = P.variante(3) })
				P.xadrez("CalcadaoXadrez", -98 + i * 14, -84 + i * 14, 33.5, 43.5, 0.035, 7, "#D29A5E", { Esp = 0.28, Mat = M.WoodPlanks, Par = 0 })
				P.xadrez("CalcadaoXadrez", -98 + i * 14, -84 + i * 14, 33.5, 43.5, 0.03, 7, "#C48C50", { Esp = 0.28, Mat = M.WoodPlanks, Par = 1 })
			end)
		end
		for _, z in D.ZS do
			for _, s in { -1, 1 } do
				-- o portão fica 9,5 para o lado do centro da base (ver bases.luau)
				bloco("Ramal", V3(22, 0.2, 11), CF(s * 17, 0.005, z - 9.5 * s), TERRA, M.Ground, { Sombra = false })
				marcado("Trilha", function()
					for k = 0, 1 do
						malha("trilha", CF(s * (13 + k * 10.6), 0.01, z - 9.5 * s) * ANG(0, math.pi / 2, 0), { V = P.variante(3), S = V3(12 / 18, 1, 10.6 / 12) })
					end
					bloco("RamalXadrez", V3(6, 0.3, 6), CF(s * 12, 0.02, z - 9.5 * s - 3), TERRA2, M.Ground, { Sombra = false })
					bloco("RamalXadrez", V3(6, 0.3, 6), CF(s * 18, 0.02, z - 9.5 * s + 3), TERRA2, M.Ground, { Sombra = false })
					bloco("RamalXadrez", V3(4, 0.3, 6), CF(s * 23, 0.02, z - 9.5 * s - 3), TERRA2, M.Ground, { Sombra = false })
				end)
			end
		end
		bloco("Praca", V3(76, 0.2, 40), CF(0, 0, 374), "#D9D2E6", M.Cobblestone, { Sombra = false })
		marcado("Calcada", function()
			for i = 0, 3 do
				for j = 0, 1 do
					malha("calcada", CF(-28.5 + i * 19, 0, 364 + j * 20), { V = (i + j) % 2 + 1 })
				end
			end
			P.xadrez("PracaXadrez", -38, 38, 354, 394, 0.03, 9.5, "#C6BCD9", { Esp = 0.3, Mat = M.Cobblestone })
		end)
	end)

	-- PENHASCOS ---------------------------------------------------------------------------
	dentro(grupo("Penhascos", "Folder"), function()
		for _, s in { -1, 1 } do
			local dentroFace = if s > 0 then "O" else "L"
			local function d(a, b, z0, z1, y0, y1, faces, o)
				P.degrau(math.min(s * a, s * b), math.max(s * a, s * b), z0, z1, y0, y1, BARRO, faces, o)
			end
			d(113, 172, 48, 404, -2, 17, "N" .. dentroFace, { Passo = 9 })
			d(139, 200, 76, 440, 17, 34, "N" .. dentroFace, { Passo = 9 })
			d(168, 300, 108, 480, 34, 51, "N" .. dentroFace, { Passo = 10, Longe = true })
			d(206, 300, 150, 480, 51, 66, "N" .. dentroFace, { Passo = 12, Longe = true })
		end
		P.degrau(-113, 113, 404, 440, -2, 17, BARRO, "N", { Passo = 9 })
		P.degrau(-172, 172, 440, 470, 17, 34, BARRO, "N", { Passo = 9, Longe = true })
		P.degrau(-210, 210, 470, 540, 34, 51, BARRO, "N", { Passo = 10, Longe = true })
	end)

	-- PLANTAS DOS DEGRAUS ------------------------------------------------------------------
	dentro(grupo("Fazenda", "Folder"), function()
		local ROSA = { "#FF9FC8", "#F585B4" }
		for _, s in { -1, 1 } do
			-- degrau de baixo: lavouras diferentes atrás de cada base
			for q, zc in { 92, 160, 230, 300, 362 } do
				local tipo = (q + (if s > 0 then 2 else 0)) % 5
				local y = 17.3
				if tipo < 4 then
					bloco("Terra", V3(19, 0.5, 40), CF(s * 126, y, zc), "#A66A38", M.Ground, { Sombra = false })
					marcado("Lavoura", function()
					for r = 0, 2 do
						malha("leira", CF(s * (119.5 + r * 6), y, zc))
						bloco("Leira", V3(3.6, 0.8, 38), CF(s * (119.5 + r * 6), y + 0.4, zc), "#8C5529", nil, { Sombra = false })
						for k = 0, 5 do
							local x, z = s * (119.5 + r * 6), zc - 16 + k * 6.4
							malha(({ [0] = "milho", "abobora", "cenoura", "girassol" })[tipo], CF(x, y + 0.5, z) * (if tipo == 3 then ANG(0, rad(rnd(-14, 14)), 0) else P.giro()), { V = P.variante(2), S = rnd(0.88, 1.14) })
							if tipo == 0 then
								bloco("Milho", V3(0.9, 6.4, 0.9), CF(x, y + 3.6, z), "#5DB536", nil, { Sombra = false })
								bloco("FolhaMilho", V3(3.6, 0.5, 1), CF(x, y + 3, z) * ANG(0, k, 0), "#79CC45", nil, { Sombra = false })
								bloco("Espiga", V3(1.3, 2.4, 1.3), CF(x, y + 6.4, z), "#FFD23F", nil, { Sombra = false })
							elseif tipo == 1 then
								bloco("Abobora", V3(3.2, 2.4, 2.6), CF(x, y + 1.9, z), "#FF8A2B", nil, { Sombra = false })
								bloco("Abobora", V3(2.6, 2.6, 3.2), CF(x, y + 1.9, z), "#F77B1C", nil, { Sombra = false })
								bloco("Talo", V3(0.6, 1, 0.6), CF(x, y + 3.6, z), "#4E8A2E", nil, { Sombra = false })
							elseif tipo == 2 then
								bloco("Cenoura", V3(1.8, 1.3, 1.8), CF(x, y + 1.3, z), "#FF7A1F", nil, { Sombra = false })
								bloco("Rama", V3(0.7, 2.4, 2.2), CF(x, y + 3, z) * ANG(0, k, 0), "#58B946", nil, { Sombra = false })
								bloco("Rama", V3(2.2, 2, 0.7), CF(x, y + 2.8, z) * ANG(0, k, 0), "#6CCB52", nil, { Sombra = false })
							else
								bloco("Girassol", V3(0.6, 6, 0.6), CF(x, y + 3.6, z), "#5AA83A", nil, { Sombra = false })
								bloco("Petalas", V3(0.8, 3.4, 3.4), CF(x, y + 7, z) * ANG(rad(45 * (k % 2)), 0, 0), "#FFC92E", nil, { Sombra = false })
								bloco("Miolo", V3(1, 1.7, 1.7), CF(x, y + 7, z), "#7A4A22", nil, { Sombra = false })
							end
						end
					end
					end)
				else
					-- canto do feno com espantalho
					P.feno(s * 120, y, zc - 10, 0.2)
					P.feno(s * 121, y, zc - 4, -0.2)
					P.feno(s * 120.5, y + 3, zc - 7, 0.1)
					local x, z = s * 124, zc + 8
					marcado("Espantalho", function()
					malha("espantalho", CF(x, y, z) * ANG(0, rad(90 * s), 0))
					bloco("Estaca", V3(0.8, 9, 0.8), CF(x, y + 4.5, z), "#8A5A33")
					bloco("Bracos", V3(0.8, 0.8, 8), CF(x, y + 6.6, z), "#8A5A33")
					bloco("Camisa", V3(1.8, 3.8, 4), CF(x, y + 5.8, z), "#3F7FD8")
					bloco("Cabeca", V3(2.4, 2.4, 2.4), CF(x, y + 9, z), "#EBC98A")
					bloco("Aba", V3(4.6, 0.5, 4.6), CF(x, y + 10.3, z), "#D8A53E")
					bloco("Copa", V3(2.4, 1.6, 2.4), CF(x, y + 11.2, z), "#E3B44C")
					end)
				end
				P.pedra(s * rnd(115.5, 118), y, zc + 24, rnd(0.6, 0.9))
				P.arbusto(s * rnd(116, 118), y, zc - 24.5, rnd(0.9, 1.2))
				P.flor(s * 115.4, y, zc + 28, "#FFFFFF")
				P.flor(s * 116.6, y, zc + 30, "#FF6B8A")
			end
			-- degrau do meio: árvores, cogumelos e pedras
			for i = 0, 9 do
				local z = 86 + i * 35 + rnd(-6, 6)
				local x = s * rnd(145, 160)
				if i % 5 == 2 then
					P.arvore(x, 34.3, z, rnd(0.9, 1.15), ROSA)
				elseif i % 5 == 4 then
					P.cogumelo(x, 34.3, z, rnd(1.6, 2.4), if i % 2 == 0 then "#F0403A" else "#A855F0")
				else
					P.arvore(x, 34.3, z, rnd(0.85, 1.25))
				end
				if i % 2 == 0 then
					P.arbusto(s * rnd(141.5, 144), 34.3, z + 14, rnd(0.9, 1.3))
				end
			end
			-- alto: pinheiros
			for i = 0, 7 do
				P.pinheiro(s * rnd(176, 200), 51.3, 118 + i * 38 + rnd(-8, 8), rnd(0.9, 1.4))
			end
			for i = 0, 4 do
				P.pinheiro(s * rnd(216, 260), 66.3, 168 + i * 56 + rnd(-10, 10), rnd(1.2, 1.8))
			end
		end
		for i = 0, 7 do
			local x = -196 + i * 56 + rnd(-8, 8)
			P.pinheiro(x, 51.3, rnd(484, 510), rnd(1.1, 1.6))
		end
		for i = 0, 7 do
			local x = -150 + i * 43 + rnd(-5, 5)
			if math.abs(x) > 34 then
				P.arvore(x, 34.3, rnd(448, 460), rnd(0.9, 1.2), if i % 3 == 1 then ROSA else nil)
			end
		end
		for _, x in { -96, -70, 70, 98 } do
			P.arvore(x, 17.3, 422, rnd(0.8, 1))
		end

		-- CELEIRO no fim da avenida
		marcado("Celeiro", function()
			local z = 420
			malha("celeiro", CF(0, 0, z))
			local VERM, VERM2, BR = "#E0452F", "#CC3A26", "#FFFFFF"
			bloco("Corpo", V3(54, 24, 40), CF(0, 12, z), VERM, nil, { Colide = true })
			for i = -4, 4 do
				bloco("Tabua", V3(3, 24, 0.4), CF(i * 6, 12, z - 20.1), VERM2, nil, { Sombra = false })
			end
			-- frontão em degraus e telhado de placas
			for k, q in { { 46, 6 }, { 35, 6 }, { 22, 5 } } do
				bloco("Frontao", V3(q[1], q[2], 39.4), CF(0, 24 + (k - 1) * 6 + q[2] / 2, z), if k % 2 == 0 then VERM else VERM2)
			end
			for _, s in { -1, 1 } do
				for k, q in { { 27, 24.4, 10, -52 }, { 20.6, 32.4, 11.4, -46 }, { 11, 39.4, 14, -24 } } do
					bloco("Telhado", V3(q[3], 1.6, 45), CF(q[1] * s, q[2], z) * ANG(0, 0, rad(q[4] * s)), if k % 2 == 0 then "#6B4038" else "#5C352F")
				end
				bloco("Quina", V3(2, 24, 2), CF(26.6 * s, 12, z - 19.8), BR)
				bloco("Porta", V3(9, 15, 0.8), CF(4.7 * s, 7.6, z - 20.4), "#B53424")
				bloco("PortaX", V3(1.1, 17, 0.6), CF(4.7 * s, 7.6, z - 21) * ANG(0, 0, rad(30)), BR)
				bloco("PortaX", V3(1.1, 17, 0.6), CF(4.7 * s, 7.6, z - 21) * ANG(0, 0, rad(-30)), BR)
				bloco("PortaM", V3(1.1, 15.6, 0.8), CF(9.7 * s, 7.7, z - 21), BR)
				bloco("Janela", V3(5, 5, 0.6), CF(18.4 * s, 9, z - 20.4), "#8FE3FF")
				bloco("JanelaM", V3(6.4, 6.4, 0.4), CF(18.4 * s, 9, z - 20.3), BR)
				bloco("JanelaM", V3(0.6, 5, 0.8), CF(18.4 * s, 9, z - 20.5), BR, nil, { Sombra = false })
				bloco("JanelaM", V3(5, 0.6, 0.8), CF(18.4 * s, 9, z - 20.5), BR, nil, { Sombra = false })
			end
			bloco("PortaM", V3(20.6, 1.2, 0.8), CF(0, 15.6, z - 21), BR)
			bloco("Sotao", V3(8, 7, 0.8), CF(0, 30.4, z - 20.1), "#5E3A34")
			bloco("SotaoM", V3(9.6, 8.6, 0.5), CF(0, 30.4, z - 20), BR)
			-- letreiro do jogo em cima do telhado, à vista desde a praia
			for _, q in { -20, 20 } do
				P.fica(bloco("LetreiroPe", V3(1.6, 12, 1.6), CF(q, 44, z - 18), "#5C352F", M.WoodPlanks))
			end
			bloco("LetreiroBorda", V3(62, 12.6, 1.2), CF(0, 51, z - 19.4), "#FFD84A")
			malha("moldura", CF(0, 44.6, z - 20.2), { P = { 60, 10.8, 1 }, T = "#FFD84A" })
			local p = bloco("Letreiro", V3(59.6, 10.2, 1.6), CF(0, 51, z - 19.6), "#7A2A20")
			P.texto(p, "Front", { { T = "PESQUE UM ANIMAL", H = 0.8, Y = 0.5, Cor = "#FFFFFF", Esp = 5 } }, { Ppe = 18, Luz = 0.1 })
			for k = -7, 7 do
				for _, y in { 45.2, 56.8 } do
					bloco("Lampada", V3(1.1, 1.1, 1), CF(k * 4.1, y, z - 20.2), if k % 2 == 0 then "#FFF6C8" else "#FF8A5C", Enum.Material.Neon, { Sombra = false }):SetAttribute("Fica", true)
				end
			end
		end)
		for _, q in { { 46, 424, 46, 1 }, { 64, 432, 38, 0.9 } } do
			marcado("Silo", function()
				malha("silo", CF(q[1], 0, q[2]), { P = { q[3], 15 * q[4] } })
				for k = 0, 5 do
					P.cil("Torre", 15 * q[4], q[3] / 6, CF(q[1], q[3] / 6 * (k + 0.5), q[2]), if k % 2 == 0 then "#D5DEE8" else "#C2CDD9", nil, { Colide = k == 0 })
				end
				for k = 0, 2 do
					P.cil("Cupula", (15.8 - k * 4.4) * q[4], 2.6, CF(q[1], q[3] + 1.3 + k * 2.4, q[2]), if k % 2 == 0 then "#E2503F" else "#CC3F30")
				end
			end)
		end
		-- moinhos: um no alto do degrau, virado para a praia, e outro no fundo
		local function moinho(x, y, z, k, giro)
			marcado("Moinho", function()
				local b = CF(x, y, z) * ANG(0, rad(giro), 0)
				malha("moinho", b, { S = k })
				for i = 0, 5 do
					local l = (15 - i * 1.7) * k
					bloco("Torre", V3(l, 5.4 * k, l), b * CF(0, (2.7 + i * 5.4) * k, 0), if i % 2 == 0 then "#FFF6E3" else "#F0E0C2")
				end
				bloco("Telhado", V3(10.4, 3.4, 10.4) * k, b * CF(0, 34 * k, 0), "#D8503C")
				bloco("Telhado", V3(7, 3, 7) * k, b * CF(0, 37 * k, 0), "#C4432F")
				bloco("Telhado", V3(3.4, 2.6, 3.4) * k, b * CF(0, 39.6 * k, 0), "#D8503C")
				bloco("Porta", V3(4, 7, 1) * k, b * CF(0, 3.5 * k, -7.3 * k), "#8A5A33")
				bloco("Janela", V3(2.6, 2.6, 1) * k, b * CF(0, 18 * k, -5 * k), "#8FE3FF")
				marcado("Helices", function(h)
					h:SetAttribute("Girar", 26)
					h:SetAttribute("Local", true)
					local c = b * CF(0, 32 * k, -7 * k)
					malha("helice", c, { S = k })
					local eixo = P.novo("Part", "Eixo", c * ANG(0, rad(90), 0), V3(3, 2.4, 2.4) * k, "#8A5A33")
					eixo.Shape = Enum.PartType.Cylinder
					h.PrimaryPart = eixo
					for i = 0, 3 do
						local r = c * CF(0, 0, -0.8 * k) * ANG(0, 0, rad(90 * i + 20))
						bloco("Pa", V3(0.8, 19, 0.6) * k, r * CF(0, 10 * k, 0), "#8A5A33")
						for j = 0, 3 do
							bloco("Vela", V3(4.4, 3, 0.35) * k, r * CF(2.4 * k, (6 + j * 3.5) * k, 0), if (i + j) % 2 == 0 then "#FFFFFF" else "#FF6B5E", nil, { Sombra = false })
						end
					end
				end)
			end)
		end
		moinho(-152, 34.3, 262, 1.05, -70)
		moinho(-66, 17.3, 424, 0.9, 0)
		-- cachoeira na ponta da praia
		marcado("Cachoeira", function()
			malha("cachoeira", CF(171, 0, 20.6))
			for i = 0, 6 do
				bloco("Agua", V3(1.2, 26, 2.2), CF(170.9, 11, 14 + i * 2.2), if i % 2 == 0 then "#6FD8FF" else "#A8EBFF", nil, { Sombra = false })
				bloco("Agua", V3(22, 0.5, 2.2), CF(183, 24.5, 14 + i * 2.2), if i % 2 == 0 then "#6FD8FF" else "#A8EBFF", nil, { Sombra = false })
			end
			for i = 0, 9 do
				local l = rnd(2, 4)
				bloco("Espuma", V3(l, l * 0.8, l), CF(169 - rnd(0, 3), rnd(0, 1.4), 12 + i * 2) * ANG(0, rnd(0, 1.5), 0), "#FFFFFF", nil, { Sombra = false })
			end
			bloco("Poca", V3(13, 0.3, 22), CF(165, 0.1, 20.6), "#7CDCFF", nil, { Sombra = false })
			bloco("Poca", V3(7, 0.3, 14), CF(156, 0.09, 20.6), "#7CDCFF", nil, { Sombra = false })
		end)

		-- enfeites da praça e da avenida
		P.feno(-30, 0, 388, 0.2)
		P.feno(-35, 0, 390, -0.1)
		P.feno(-32.5, 3, 389, 0.1)
		P.barril(31, 0, 389)
		P.barril(35, 0, 391)
		P.caixote(33, 0, 384.6, 0.9, 0.3)
		for _, s in { -1, 1 } do
			P.poste(s * 34, 0, 358)
			P.poste(s * 14, 0, 46)
			for i, z in { 125, 195, 265 } do
				P.poste(s * 16, 0, z)
				for k = 0, 4 do
					P.arbusto(s * (24 + k * 18 + rnd(-3, 3)), 0, z, rnd(0.8, 1), if (k + i) % 2 == 0 then "#4DB035" else "#5FC443")
				end
				P.flor(s * 20.4, 0, z + 1.4, "#FF6B8A")
				P.flor(s * 21.8, 0, z - 1.6, "#FFFFFF")
				P.flor(s * 33, 0, z + 1.2, "#FFD23F")
			end
			for i, z in { 338, 344, 350 } do
				P.arbusto(s * (100 - i * 6), 0, z + 6, 1.4, "#4DB035")
			end
			P.arvore(s * 92, 0, 368, 1.2)
			P.arvore(s * 70, 0, 384, 1.05, ROSA)
			P.cogumelo(s * 56, 0, 350, 1.3)
		end
		-- capim, flores e pedrinhas soltas: longe dos caminhos e fora dos cercados
		for _, s in { -1, 1 } do
			for i = 0, 62 do
				local z = 50 + i * 5.6 + rnd(-2, 2)
				P.capim(s * (12.6 + rnd(0, 4.6)), 0, z, rnd(0.7, 1.15))
				if i % 2 == 0 then
					P.capim(s * rnd(106, 111.6), 0, z, rnd(0.9, 1.5))
				end
				if i % 9 == 4 then
					P.flor(s * (13 + rnd(0, 3)), 0, z + 1.6, ({ "#FFFFFF", "#FF6B8A", "#FFD23F", "#C58BFF" })[P.variante(4)])
				end
			end
			for i, z in { 125, 195, 265, 334 } do
				for k = 0, 11 do
					P.capim(s * (22 + k * 7.4 + rnd(-2, 2)), 0, z + rnd(-3.4, 3.4), rnd(0.7, 1.2))
				end
				P.flor(s * (47 + i * 9), 0, z + 2, "#C58BFF")
				P.flor(s * (62 + i * 7), 0, z - 2, "#FFFFFF")
			end
			for i = 0, 15 do
				P.capim(s * (44 + i * 4.3 + rnd(-1, 1)), 0, 398 + rnd(-5, 2), rnd(0.9, 1.5))
				P.capim(s * rnd(18, 110), 0, 49 + rnd(0, 2.4), rnd(0.7, 1.1))
			end
			-- capim na beirada dos degraus
			for i = 0, 26 do
				P.capim(s * rnd(114.4, 116.6), 17.3, 60 + i * 13 + rnd(-3, 3), rnd(0.9, 1.5))
				P.capim(s * rnd(140.4, 143), 34.3, 84 + i * 13 + rnd(-3, 3), rnd(1, 1.7))
			end
		end
		-- trator
		marcado("Trator", function()
			local c = CF(56, 0, 372) * ANG(0, rad(38), 0)
			malha("trator", c)
			bloco("Capo", V3(4.6, 3.6, 8), c * CF(0, 5, -4), "#F0483A", nil, { Colide = true })
			bloco("Capo", V3(4.8, 1, 8.2), c * CF(0, 5.4, -4), "#FFD34D", nil, { Sombra = false })
			bloco("Cabine", V3(5.4, 6, 5.6), c * CF(0, 7.4, 2.6), "#F0483A", nil, { Colide = true })
			bloco("Vidro", V3(5.6, 3, 4.6), c * CF(0, 8.6, 2.6), "#9FE6FF", nil, { Sombra = false })
			bloco("Teto", V3(6.4, 0.9, 6.6), c * CF(0, 10.8, 2.6), "#FFFFFF")
			bloco("Escape", V3(0.9, 4, 0.9), c * CF(1.2, 8.4, -5.6), "#3B3F48")
			for _, s in { -1, 1 } do
				bloco("Farol", V3(1, 1, 0.5), c * CF(1.4 * s, 5.6, -8.1), "#FFF6C8", NEON, { Sombra = false })
				for _, w in { { 3.8, 3.8, 2.6, 7.6 }, { 3.4, 2.3, -5.6, 4.6 } } do
					local r = P.novo("Part", "Roda", c * CF(w[1] * s, w[2], w[3]), V3(2, w[4], w[4]), "#2B2D33")
					r.Shape = Enum.PartType.Cylinder
					local a = P.novo("Part", "Aro", c * CF(w[1] * s, w[2], w[3]), V3(2.2, w[4] * 0.55, w[4] * 0.55), "#FFD34D", nil, { Sombra = false })
					a.Shape = Enum.PartType.Cylinder
				end
			end
		end)

		-- nuvens de bloco
		for i, q in { { -230, 150, -160 }, { 210, 168, -260 }, { -120, 176, -420 }, { 150, 190, -560 }, { -260, 170, 180 }, { 250, 160, 120 }, { 60, 184, 420 }, { -170, 176, 470 }, { 20, 200, -820 }, { -210, 190, -700 } } do
			P.nuvem(q[1], q[2], q[3], 1.3 + (i % 3) * 0.35)
		end

		-- limites invisíveis
		for _, s in { -1, 1 } do
			P.parede("Limite", V3(2, 120, 360), CF(s * 113.6, 58, 226))
			P.parede("Limite", V3(62, 120, 2), CF(s * 143, 58, 47.4))
			P.parede("Limite", V3(2, 120, 52), CF(s * 171.4, 58, 22))
		end
		P.parede("Limite", V3(230, 120, 2), CF(0, 58, 397.6))
	end)
end
