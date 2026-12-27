--!nonstrict
-- Beira do mar: linha vermelha, cais de pedra, letras no chão, lojas com toldo listrado e rankings.
local roblox = require("@lune/roblox")
local P = require("./pecas")
local CFrame, Enum = roblox.CFrame, roblox.Enum
local V3, CF, ANG, rad = roblox.Vector3.new, CFrame.new, CFrame.Angles, math.rad
local bloco, cil, dentro, grupo, rnd, tom = P.bloco, P.cil, P.dentro, P.grupo, P.rnd, P.tom
local NEON = Enum.Material.Neon
local M = Enum.Material
local malha, marcado = P.malha, P.marcado

-- peça deitada no chão cujo lado "Front" olha para cima e se lê de frente para o mar
local function deitada(x, y, z)
	return CFrame.fromMatrix(V3(x, y, z), V3(-1, 0, 0), V3(0, 0, -1), V3(0, -1, 0))
end

return function(D)
	local LINHA = D.Linha

	dentro(grupo("Praia", "Folder"), function()
		bloco("LinhaVermelha", V3(343, 0.34, 1.9), CF(0, 0.12, LINHA), "#FF2036", NEON, { Sombra = false })
		for _, d in { -1.7, 1.7 } do
			bloco("BordaBranca", V3(343, 0.24, 0.7), CF(0, 0.08, LINHA + d), "#FFFFFF", nil, { Sombra = false })
		end
		P.parede("Barreira", V3(620, 120, 2), CF(0, 58, LINHA - 1.8))
		-- letras gigantes, como a "zona segura" dos jogos do gênero
		for _, q in { { 0, "ZONA DE PESCA", 150, 13, 13, "#FFFFFF" }, { -122, "NÃO PASSE DA LINHA", 74, 8, 9.4, "#FF4B5C" }, { 122, "NÃO PASSE DA LINHA", 74, 8, 9.4, "#FF4B5C" } } do
			local p = bloco("Letras", V3(q[3], q[4], 0.1), deitada(q[1], 0.14, q[5]), "#FFFFFF", nil, { Transp = 1, Sombra = false })
			P.texto(p, "Front", { { T = q[2], H = 0.94, Y = 0.5, W = 0.98, Cor = q[6], Esp = 7 } }, { Ppe = 14, Luz = 0.6 })
		end

		-- cais de pedra entre a linha e a água
		for i = 0, 33 do
			local x = -168.3 + i * 10.2
			marcado("Cais", function()
				malha("cais", CF(x, 0.3, -2.4), { V = P.variante(3) })
				bloco("Cais", V3(10.2, 11, 6), CF(x, -5.2 + (i % 3 == 1 and 0.12 or 0), -2.4), if i % 2 == 0 then "#D5DAE4" else "#C3CAD8", nil, { Sombra = false })
			end)
			if i % 4 == 1 then
				marcado("Mourao", function()
					malha("cabeco", CF(x, 0.3, -3.6) * P.giro())
					bloco("Mourao", V3(1.7, 3.4, 1.7), CF(x, 1.5, -3.8), "#FFFFFF", nil, { Sombra = false })
					bloco("MouraoTopo", V3(2.1, 1, 2.1), CF(x, 3.4, -3.8), "#FF4B3E", nil, { Sombra = false })
				end)
			end
		end
		for i = 0, 42 do
			marcado("Espuma", function()
				malha("espuma", CF(-168 + i * 8, D.Agua, -6.2), { V = P.variante(3) })
				bloco("Espuma", V3(rnd(4, 8), 0.7, rnd(0.8, 2.6)), CF(-168 + i * 8, D.Agua - 0.1, -5.8), "#FFFFFF", nil, { Sombra = false })
			end)
		end

		-- guarda-sóis de bloco, toalhas e pranchas
		for i, q in { { -152, 30, "#FF6B5E" }, { -116, 22, "#3FA9F5" }, { 104, 22, "#FFB52E" }, { 138, 28, "#7A5CFF" } } do
			marcado("GuardaSol", function()
				local x, z = q[1], q[2]
				malha("guardasol", CF(x, 0, z), { T = q[3] })
				bloco("Cabo", V3(0.6, 11, 0.6), CF(x, 5.5, z), "#F2F2F2")
				for k, l in { { 12, 10 }, { 8.6, 11.3 }, { 5, 12.6 } } do
					bloco("Lona", V3(l[1], 1.4, l[1]), CF(x, l[2], z), if k % 2 == 1 then q[3] else "#FFFFFF")
				end
				for a = 0, 3 do
					bloco("Barra", V3(2.6, 1.5, 0.5), CF(x, 9.2, z) * ANG(0, rad(a * 90), 0) * CF(3, 0, -5.9), "#FFFFFF", nil, { Sombra = false })
					bloco("Barra", V3(2.6, 1.5, 0.5), CF(x, 9.2, z) * ANG(0, rad(a * 90), 0) * CF(-3, 0, -5.9), "#FFFFFF", nil, { Sombra = false })
				end
				for k = 0, 4 do
					bloco("Toalha", V3(5.4, 0.24, 2), CF(x + 9, 0.12, z + 1) * ANG(0, rad(8 * i), 0) * CF(0, 0, -4 + k * 2), if k % 2 == 0 then q[3] else "#FFFFFF", nil, { Sombra = false })
				end
			end)
		end
		for _, q in { { -164, 14, 1.1 }, { -136, 41, 1 }, { 163, 40, 1.05 }, { 118, 41, 0.95 } } do
			P.palmeira(q[1], 0, q[2], q[3])
		end
		for i, q in { { -98, 26, "#FF6B5E" }, { -94.5, 27, "#3FA9F5" }, { 94, 27, "#FFD23F" } } do
			local c = CF(q[1], 5.4, q[2]) * ANG(rad(8), rad(12 * i), 0)
			marcado("Prancha", function()
				malha("prancha", CF(q[1], 0, q[2]) * ANG(0, rad(12 * i), 0), { V = i, T = q[3] })
				bloco("Prancha", V3(2.8, 9, 0.7), c, q[3])
				bloco("Prancha", V3(1.8, 1.6, 0.7), c * CF(0, 5.2, 0), q[3], nil, { Sombra = false })
				bloco("PranchaFaixa", V3(0.8, 10, 0.8), c, "#FFFFFF", nil, { Sombra = false })
			end)
		end
		marcado("BolaDePraia", function()
			malha("bola", CF(-80, 0, 26))
			bloco("BolaDePraia", V3(3.4, 2.4, 2.4), CF(-80, 1.8, 26), "#FFFFFF")
			bloco("BolaDePraia", V3(2.4, 3.4, 2.4), CF(-80, 1.8, 26), "#FF4B5C", nil, { Sombra = false })
			bloco("BolaDePraia", V3(2.4, 2.4, 3.4), CF(-80, 1.8, 26), "#3FA9F5", nil, { Sombra = false })
		end)
		marcado("CasteloDeAreia", function()
			local x, z = 84, 25
			malha("castelo", CF(x, 0, z))
			bloco("Base", V3(9, 2.6, 9), CF(x, 1.3, z), "#EBC977")
			for _, a in { { -4, -4 }, { 4, -4 }, { -4, 4 }, { 4, 4 } } do
				bloco("Torre", V3(2.8, 5, 2.8), CF(x + a[1], 2.5, z + a[2]), "#F3D992")
				bloco("Ameia", V3(3.4, 0.8, 3.4), CF(x + a[1], 5.2, z + a[2]), "#E3BC63", nil, { Sombra = false })
			end
			bloco("Torreao", V3(3.8, 6, 3.8), CF(x, 4.6, z), "#F3D992")
			bloco("Mastro", V3(0.3, 3.4, 0.3), CF(x, 9, z), "#FFFFFF")
			bloco("Bandeira", V3(2, 1.2, 0.2), CF(x + 1.1, 10, z), "#FF4B3E", nil, { Sombra = false })
		end)
		for i = 1, 22 do
			local x, z = rnd(-150, 150), rnd(17, 31)
			marcado("Conchas", function()
				if i % 3 == 0 then
					malha("estrela", CF(x, 0.05, z) * ANG(0, i, 0), { C = { if i % 2 == 0 then "#FF8A5C" else "#FF6B8A" } })
					bloco("EstrelaDoMar", V3(2.4, 0.4, 0.7), CF(x, 0.2, z) * ANG(0, i, 0), "#FF8A5C", nil, { Sombra = false })
					bloco("EstrelaDoMar", V3(0.7, 0.42, 2.4), CF(x, 0.2, z) * ANG(0, i, 0), "#FF8A5C", nil, { Sombra = false })
				else
					malha("concha", CF(x, 0.05, z) * ANG(0, i, 0), { V = i % 2 + 1, C = { if i % 2 == 0 then "#FFB8CB" else "#FFF1D6" } })
					bloco("Concha", V3(1.3, 0.8, 1), CF(x, 0.3, z) * ANG(0, i, 0), if i % 2 == 0 then "#FFB8CB" else "#FFF1D6", nil, { Sombra = false })
				end
			end)
		end
		-- montinhos de areia, pedras e capim-da-praia
		for i = 0, 27 do
			local x = -166 + i * 12.3 + rnd(-3, 3)
			-- fora das letras do chão (z de 6 a 20)
			if math.abs(x) > 20 then
				P.so("Duna", "duna", CF(x, 0, rnd(21.5, 25)) * ANG(0, rnd(-0.4, 0.4), 0), { V = P.variante(3), S = rnd(0.6, 1) })
			end
			if i % 2 == 0 and math.abs(x) > 86 then
				P.so("Duna", "duna", CF(x + 4, 0, rnd(29, 36)) * ANG(0, rnd(-0.4, 0.4), 0), { V = P.variante(3), S = rnd(0.8, 1.5) })
			end
		end
		for _, q in { { -160, 34 }, { -142, 20 }, { -126, 38 }, { 124, 34 }, { 148, 20 }, { 166, 30 }, { -108, 40 }, { 112, 40 } } do
			P.pedra(q[1], 0, q[2], rnd(0.5, 0.9), "#C9BBA4", "#B3A48C")
			P.capim(q[1] + 2.4, 0, q[2] + 1.6, 1.3)
			P.capim(q[1] - 1.8, 0, q[2] + 2, 1.1)
		end
	end)

	-- LOJAS (viradas para o mar) --------------------------------------------------------------
	dentro(grupo("Lojas", "Folder"), function()
		local function ponto(g, x, z, raio, cor)
			local pad = cil("Ponto", raio * 2 - 1, 0.4, CF(x, 0.26, z), tom(cor, 0.25), nil, { Sombra = false, Transp = 0.45 })
			pad:SetAttribute("Raio", raio)
			P.anel(x, 0.34, z, raio - 0.7, cor, 20)
			cil("Halo", raio * 2 - 1.6, 2.4, CF(x, 1.4, z), cor, NEON, { Sombra = false, Transp = 0.88 })
			g.PrimaryPart = pad
			return pad
		end
		local function vendedor(x, y, z, animal)
			local v = P.parede("Vendedor", V3(1, 1, 1), CF(x, y, z))
			v.CanCollide, v.CanQuery = false, false
			v:SetAttribute("Animal", animal)
		end
		local function barraca(nome, x, cor, corAnel, titulo, corTitulo, animal, extra)
			return dentro(grupo(nome), function(g)
				local z = 52
				marcado("Barraca", function()
				malha("barraca", CF(x, 0, z), { P = { if nome == "LojaVaras" then "varas" else "vender" }, T = cor })
				bloco("Deck", V3(25, 0.8, 13), CF(x, 0.4, z), "#B9763F", nil, { Colide = true })
				for k = 0, 5 do
					if k % 2 == 0 then
						bloco("DeckTabua", V3(25.2, 0.84, 2.17), CF(x, 0.41, z - 5.4 + k * 2.17), "#C98449", nil, { Sombra = false })
					end
				end
				for _, sx in { -11, 11 } do
					for _, sz in { -5, 5 } do
						bloco("Coluna", V3(1.5, 10, 1.5), CF(x + sx, 5.6, z + sz), "#7A4A28", nil, { Colide = true })
					end
					bloco("Trave", V3(1, 1, 11), CF(x + sx, 10.2, z), "#7A4A28", nil, { Sombra = false })
				end
				bloco("Fundo", V3(21, 7, 0.8), CF(x, 4.4, z + 5), "#D9995C", nil, { Colide = true })
				for k = -2, 2 do
					bloco("FundoTabua", V3(2, 7, 0.9), CF(x + k * 4.2, 4.4, z + 4.95), "#C98449", nil, { Sombra = false })
				end
				bloco("Balcao", V3(18, 3.4, 2.4), CF(x, 2.4, z - 3.6), "#A8683A", nil, { Colide = true })
				bloco("BalcaoFaixa", V3(18.2, 1, 2.6), CF(x, 2.4, z - 3.6), cor, nil, { Sombra = false })
				bloco("Tampo", V3(19.4, 0.7, 3.4), CF(x, 4.4, z - 3.6), "#F6D9A6")
				-- telhado de duas águas, listrado, com barrado
				for k = 0, 8 do
					local c = if k % 2 == 0 then cor else "#FFFFFF"
					local px = x - 12.4 + k * 3.1
					bloco("Toldo", V3(3.1, 0.7, 9.4), CF(px, 13, z - 3.9) * ANG(rad(-32), 0, 0), c)
					bloco("Toldo", V3(3.1, 0.7, 9.4), CF(px, 13, z + 3.9) * ANG(rad(32), 0, 0), c, nil, { Sombra = false })
					bloco("Barrado", V3(3.1, 1.7, 0.6), CF(px, 9.9, z - 7.8), tom(c, -0.06), nil, { Sombra = false })
				end
				bloco("Cumeeira", V3(29, 1.1, 1.4), CF(x, 15.5, z), "#8A5530")
				for _, sx in { -13.6, 13.6 } do
					P.barra("Empena", V3(x + sx, 10, z - 7.4), V3(x + sx, 15.6, z), 0.9, "#8A5530", nil, { Sombra = false })
					P.barra("Empena", V3(x + sx, 10, z + 7.4), V3(x + sx, 15.6, z), 0.9, "#8A5530", nil, { Sombra = false })
				end
				if extra then
					extra(x, z)
				end
				end)
				local pad = ponto(g, x, 38.6, 6, corAnel)
				P.flutuante(pad, 19.6, 25, 5, { { T = titulo, H = 1, Y = 0.5, Cor = corTitulo } })
				vendedor(x, 0.8, z + 0.6, animal)
			end)
		end
		barraca("LojaVaras", -72, "#2FA0F5", "#38C8FF", "LOJA DE VARAS", "#5CDCFF", "gatopescador", function(x, z)
			for i = 0, 5 do
				local px = x - 9 + i * 3.6
				local c = ({ "#8A5A33", "#C4CE68", "#3FA9F5", "#FF608C", "#AAE8FF", "#FF681E" })[i + 1]
				P.barra("VaraExposta", V3(px, 1.2, z + 4), V3(px + 1.2, 9.4, z + 4.3), 0.45, c, nil, { Sombra = false })
				bloco("Carretel", V3(0.9, 0.9, 0.9), CF(px + 0.3, 3, z + 3.7), "#2B2D33", nil, { Sombra = false })
			end
			bloco("Isca", V3(1.5, 1.5, 1.5), CF(x - 6.6, 5.5, z - 3.6), "#FF4B3E", nil, { Sombra = false })
			bloco("Isca", V3(1.5, 0.7, 1.5), CF(x - 6.6, 6.5, z - 3.6), "#FFFFFF", nil, { Sombra = false })
			bloco("Aquario", V3(3.4, 2.4, 2.2), CF(x + 6, 6, z - 3.6), "#8FE8FF", nil, { Sombra = false, Transp = 0.35 })
			bloco("Peixinho", V3(0.4, 0.7, 1.2), CF(x + 6, 6, z - 3.6) * ANG(0, 1.4, 0), "#FF8A2B", nil, { Sombra = false })
			-- anzol gigante no alto
			P.barra("Anzol", V3(x, 22, z), V3(x, 17, z), 1, "#DCE4EE")
			P.barra("Anzol", V3(x, 17.4, z), V3(x + 2.4, 16.2, z), 1, "#DCE4EE", nil, { Sombra = false })
			P.barra("Anzol", V3(x + 2.2, 16.2, z), V3(x + 3.6, 18.4, z), 1, "#DCE4EE", nil, { Sombra = false })
		end)
		barraca("Mercador", 72, "#F0483A", "#2FF0C8", "VENDER", "#FF4040", "vacamarinha", function(x, z)
			for i = 0, 3 do
				local c = ({ "#F0403A", "#FFB52E", "#6CC644", "#FF7AB8" })[i + 1]
				bloco("Caixote", V3(3.8, 2, 3), CF(x - 6.6 + i * 4.4, 5.7, z - 3.6), "#C98A4B", nil, { Sombra = false })
				for k = -1, 1 do
					bloco("Fruta", V3(1.1, 1.1, 1.1), CF(x - 6.6 + i * 4.4 + k * 1.15, 7, z - 3.6), c, nil, { Sombra = false })
				end
			end
			bloco("SacoDeDinheiro", V3(3.4, 3.4, 3.4), CF(x + 13.8, 1.7, z - 5), "#D9B36A")
			bloco("SacoDeDinheiro", V3(1.8, 1.4, 1.8), CF(x + 13.8, 4, z - 5), "#C49A4E", nil, { Sombra = false })
			bloco("Cifrao", V3(0.5, 2.2, 0.3), CF(x + 13.8, 1.9, z - 6.8), "#3FAE3A", nil, { Sombra = false })
			for k = 0, 4 do
				bloco("Moeda", V3(1.8, 0.4, 1.8), CF(x - 14 + (k % 2) * 0.2, 0.2 + k * 0.42, z - 5), if k % 2 == 0 then "#FFD23F" else "#F0B420", nil, { Sombra = false })
			end
		end)

		-- baú do prêmio diário
		dentro(grupo("Bau"), function(g)
			local x, z = 36, 52
			marcado("BauAberto", function()
			malha("bau", CF(x, 0, z))
			bloco("Palco", V3(15, 1, 12), CF(x, 0.5, z), "#E9E4F5", nil, { Colide = true })
			bloco("Palco", V3(12, 1, 9), CF(x, 1.4, z), "#D3CBEA", nil, { Colide = true })
			bloco("Caixa", V3(8.4, 3.8, 5.6), CF(x, 3.8, z), "#A8642F", nil, { Colide = true })
			bloco("Tampa", V3(8.4, 1.6, 5.6), CF(x, 6.5, z), "#C07A3C")
			bloco("Tampa", V3(8.4, 1.2, 3.8), CF(x, 7.8, z), "#CE8848", nil, { Sombra = false })
			for _, s in { -3.4, 0, 3.4 } do
				bloco("Ferro", V3(1.1, 4, 6), CF(x + s, 3.8, z), "#FFD34D", nil, { Sombra = false })
				bloco("Ferro", V3(1.1, 1.8, 6), CF(x + s, 6.6, z), "#FFD34D", nil, { Sombra = false })
				bloco("Ferro", V3(1.1, 1.3, 4.2), CF(x + s, 7.9, z), "#FFD34D", nil, { Sombra = false })
			end
			bloco("Fecho", V3(2, 2.2, 0.7), CF(x, 5.4, z - 3.1), "#FFF3C2", nil, { Sombra = false })
			bloco("Buraco", V3(0.6, 1, 0.3), CF(x, 5.3, z - 3.5), "#3A2414", nil, { Sombra = false })
			local brilho = bloco("Fresta", V3(7.6, 0.4, 5.7), CF(x, 5.7, z), "#FFF07A", NEON, { Sombra = false })
			P.luz(brilho, "#FFD84A", 16, 2)
			P.particulas(brilho, "sparkles_main", "#FFE27A", 9, 1.6, 3, 0.7, { Luz = 1, Abre = 40 })
			end)
			local pad = ponto(g, x, 39.4, 5.5, "#FFD21F")
			P.flutuante(pad, 12.6, 21, 6.4, { { T = "PRÊMIO DIÁRIO", H = 0.56, Y = 0.3, Cor = "#FFE03D" }, { T = "GRÁTIS!", H = 0.42, Y = 0.79, Cor = "#5CFF3A" } })
		end)

		-- livro do bestiário
		dentro(grupo("Bestiario"), function(g)
			local x, z = -36, 53
			marcado("Livro", function()
			malha("livro", CF(x, 0, z))
			bloco("Pe", V3(14, 1, 9), CF(x, 0.5, z), "#E9E4F5", nil, { Colide = true })
			bloco("Pe", V3(11, 1, 6.6), CF(x, 1.4, z), "#D3CBEA", nil, { Colide = true })
			bloco("Suporte", V3(3, 4, 2.6), CF(x, 3.4, z + 1.4), "#8A5530", nil, { Colide = true })
			local livro = CF(x, 8.4, z) * ANG(rad(-20), 0, 0)
			bloco("Capa", V3(16.4, 10.6, 0.8), livro, "#7A3FE0")
			bloco("Lombada", V3(1.6, 10.8, 1.2), livro * CF(0, 0, 0.2), "#5A28B8", nil, { Sombra = false })
			for _, s in { -1, 1 } do
				bloco("Folhas", V3(7.2, 9.4, 0.8), livro * CF(3.9 * s, 0, -0.45), "#E9DDBE", nil, { Sombra = false })
				local pg = bloco("Pagina", V3(7, 9.2, 0.5), livro * CF(3.8 * s, 0, -0.85), "#FFF8E6", nil, { Sombra = false })
				P.texto(pg, "Front", if s == -1
					then { { T = "84", H = 0.44, Y = 0.3, Cor = "#7A3FE0", Contorno = "#FFFFFF" }, { T = "animais", H = 0.2, Y = 0.62, Cor = "#5A4430", Contorno = false }, { T = "9 áreas", H = 0.17, Y = 0.82, Cor = "#5A4430", Contorno = false } }
					else { { T = "9", H = 0.44, Y = 0.3, Cor = "#FF4FA8", Contorno = "#FFFFFF" }, { T = "raridades", H = 0.18, Y = 0.62, Cor = "#5A4430", Contorno = false }, { T = "8 mutações", H = 0.17, Y = 0.82, Cor = "#5A4430", Contorno = false } }, { Ppe = 30 })
			end
			bloco("Marcador", V3(1.2, 5, 0.3), livro * CF(5.6, -6, -0.8), "#FF4B5C", nil, { Sombra = false })
			end)
			local pad = ponto(g, x, 39.4, 5.5, "#B05CFF")
			P.flutuante(pad, 16.4, 22, 4.6, { { T = "BESTIÁRIO", H = 1, Y = 0.5, Cor = "#C98AFF" } })
		end)

		-- portal do renascimento, na praça
		dentro(grupo("Altar"), function(g)
			local x, z = 0, 378
			local cy = 13.4
			marcado("Arco", function()
			malha("altar", CF(x, 0, z))
			for k, q in { { 30, 1, "#BDB2D6" }, { 25, 1, "#D3CBEA" }, { 20, 1, "#EFEAFB" } } do
				bloco("Degrau", V3(q[1], 1, q[1] * 0.62), CF(x, k - 0.5, z), q[3], nil, { Colide = true })
			end
			local ARCO = { "#FF5C5C", "#FF9A3D", "#FFD84A", "#6CFF6A", "#4DE8FF", "#5C8BFF", "#B05CFF", "#FF6AD0" }
			for k = 0, 23 do
				local a = k / 24 * math.pi * 2
				bloco("Aro", V3(3, 2.6, 3), CF(x, cy, z) * ANG(0, 0, a) * CF(0, 10, 0), if k % 2 == 0 then "#6B5C94" else "#83739F")
				if k % 3 == 0 then
					bloco("Runa", V3(1.2, 1.2, 3.4), CF(x, cy, z) * ANG(0, 0, a) * CF(0, 10, 0), ARCO[k // 3 + 1], NEON, { Sombra = false })
				end
			end
			for _, s in { -1, 1 } do
				bloco("Cristal", V3(2.6, 7, 2.6), CF(x + 13 * s, 6, z - 1) * ANG(rad(8), rad(45), rad(-10 * s)), "#8FE8FF", NEON, { Transp = 0.1, Sombra = false })
				bloco("Cristal", V3(1.8, 4.6, 1.8), CF(x + 15 * s, 4.4, z - 2) * ANG(rad(-6), rad(30), rad(-24 * s)), "#FF9DE8", NEON, { Transp = 0.1, Sombra = false })
				bloco("Pedra", V3(6, 2.4, 5), CF(x + 13.8 * s, 2.6, z - 1), "#6B5C94")
			end
			end)
			local v = P.novo("Part", "Vortice", CF(x, cy, z) * ANG(0, rad(90), 0), V3(0.6, 17.6, 17.6), "#B77CFF", NEON, { Transp = 0.25, Sombra = false })
			v.Shape = Enum.PartType.Cylinder
			local h = grupo("Espiral")
			h:SetAttribute("Girar", 70)
			h:SetAttribute("Local", true)
			dentro(h, function()
				local eixo = P.novo("Part", "Eixo", CF(x, cy, z - 0.7) * ANG(0, rad(90), 0), V3(0.5, 3, 3), "#FFFFFF", NEON, { Sombra = false })
				eixo.Shape = Enum.PartType.Cylinder
				h.PrimaryPart = eixo
				for b = 0, 3 do
					for k = 1, 5 do
						local a = b * math.pi / 2 + k * 0.42
						bloco("Risco", V3(2.6 - k * 0.24, 1.1, 0.4), CF(x, cy, z - 0.7) * ANG(0, 0, a) * CF(0, 1.4 + k * 1.35, 0) * ANG(0, 0, 0.5), if k % 2 == 0 then "#FFFFFF" else "#E2B8FF", NEON, { Sombra = false, Transp = 0.15 })
					end
				end
			end)
			P.luz(v, "#B48CFF", 30, 2)
			ponto(g, x, 356, 6, "#C77CFF")
			P.flutuante(v, 15.4, 28, 5.8, { { T = "RENASCER", H = 1, Y = 0.5, Cor = "#E0A6FF" } })
		end)
	end)

	-- RANKINGS, encostados no paredão da praia ---------------------------------------------------
	dentro(grupo("Rankings", "Folder"), function()
		for _, d in { { "Dinheiro", "MAIS RICOS", -153, "#2FB53A" }, { "Forca", "MAIS FORTES", -130, "#F0483A" }, { "Raro", "MAIOR SORTE", 130, "#A04CF0" }, { "Renascer", "RENASCIDOS", 153, "#F0A21F" } } do
			dentro(grupo(d[1]), function(g)
				local cf = CF(d[3], 8.6, 45.8)
				marcado("Moldura", function()
					malha("moldura", CF(d[3], 0, 45.6), { P = { 16, 12.6, 2.3 }, T = d[4] })
					for _, s in { -8.6, 8.6 } do
						bloco("Poste", V3(1.6, 17, 1.6), CF(d[3] + s, 8.5, 46), "#3A4468", nil, { Colide = true })
						bloco("PosteTopo", V3(2.2, 1.2, 2.2), CF(d[3] + s, 17.6, 46), "#FFD84A", nil, { Sombra = false })
					end
					bloco("QuadroBorda", V3(17.2, 13.8, 0.5), cf * CF(0, 0, 0.2), "#0E1230", nil, { Sombra = false })
				end)
				local p = bloco("Quadro", V3(16, 12.6, 0.7), cf, "#1C2347")
				local topo = bloco("Topo", V3(17.2, 3, 1.5), cf * CF(0, 8.7, -0.2), d[4])
				P.texto(topo, "Front", { { T = d[2], H = 0.82, Y = 0.5 } }, { Ppe = 34 })
				local sg = roblox.Instance.new("SurfaceGui")
				sg.Name = "Lista"
				sg.Face = Enum.NormalId.Front
				sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				sg.PixelsPerStud = 32
				sg.LightInfluence = 0.2
				sg.Parent = p
				g.PrimaryPart = p
			end)
		end
	end)
end
