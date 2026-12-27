--!nonstrict
--[[
	O oceano no lugar do túnel: um corredor de água entre penhascos, com nove áreas.
	Cada área tem cores próprias na água, nas paredes e nos enfeites, como nos jogos do gênero.
	As ondas de perto são desenhadas pelo cliente (src/cliente/Ondas.luau); aqui fica a água parada.
]]
local roblox = require("@lune/roblox")
local P = require("./pecas")
local CFrame, Enum = roblox.CFrame, roblox.Enum
local V3, CF, ANG, rad = roblox.Vector3.new, CFrame.new, CFrame.Angles, math.rad
local bloco, cil, vol, barra, dentro, grupo, rnd, tom = P.bloco, P.cil, P.vol, P.barra, P.dentro, P.grupo, P.rnd, P.tom
local NEON = Enum.Material.Neon
local malha, marcado, giro = P.malha, P.marcado, P.giro
-- estilo do paredão de malha em cada área (ver Cenario/Rochas.luau)
local ESTILO = { praia = "barro", recife = "coral", aberto = "calcario", naufragio = "pirata", gelo = "gelo", vulcao = "basalto", abismo = "abismo", atlantida = "atlantida", cosmico = "cosmico" }

return function(D)
	local AGUA = D.Agua
	local MEIA = 172 -- metade da largura do corredor
	local function Z(d)
		return D.Linha - d
	end
	local Oceano = grupo("Oceano", "Folder")

	local AREAS = {
		{ Id = "praia", Nome = "PRAIA RASA", Ini = 0, Fim = 100, Cor = "#40CDD7", Agua = { "#36CBE0", "#4DDAEC" }, Parede = { "#D9A05E", "#CB9150", "#5FCB35", "#4DB429" }, H = { 24, 42 } },
		{ Id = "recife", Nome = "RECIFE DE CORAL", Ini = 100, Fim = 210, Cor = "#FF7896", Agua = { "#1FB9CC", "#33C9DA" }, Parede = { "#FA93AC", "#EC7D9A", "#45DCC8", "#30C2AE" }, H = { 22, 38 } },
		{ Id = "aberto", Nome = "MAR ABERTO", Ini = 210, Fim = 340, Cor = "#2D78EB", Agua = { "#2580E6", "#3691F4" }, Parede = { "#EEF2F8", "#D6DEEA", "#69CE58", "#54B645" }, H = { 28, 50 } },
		{ Id = "naufragio", Nome = "NAUFRÁGIO PIRATA", Ini = 340, Fim = 490, Cor = "#C08A4A", Agua = { "#237886", "#2E8896" }, Parede = { "#7E6452", "#6E5645", "#62804C", "#4F6A3C" }, H = { 26, 46 } },
		{ Id = "gelo", Nome = "MAR CONGELADO", Ini = 490, Fim = 660, Cor = "#6CCBF5", Agua = { "#74C2E6", "#8CD2F1" }, Parede = { "#C4E7F9", "#9FD3F0", "#FFFFFF", "#F0F9FF" }, H = { 32, 58 } },
		{ Id = "vulcao", Nome = "VULCÃO SUBMARINO", Ini = 660, Fim = 850, Cor = "#FF6224", Agua = { "#8C2F20", "#A53A22" }, Parede = { "#503639", "#40292E", "#33252A", "#FF7A24" }, H = { 30, 54 }, FranjaNeon = true },
		{ Id = "abismo", Nome = "FOSSA ABISSAL", Ini = 850, Fim = 1060, Cor = "#7A5CE8", Agua = { "#1A1452", "#241C68" }, Parede = { "#3E2F82", "#31246A", "#5F43C4", "#8A6BF5" }, H = { 36, 66 } },
		{ Id = "atlantida", Nome = "ATLÂNTIDA", Ini = 1060, Fim = 1290, Cor = "#2FC9A0", Agua = { "#149C8E", "#21B0A0" }, Parede = { "#F2EAD4", "#DED3B6", "#3FD6B4", "#2DBB9A" }, H = { 34, 60 } },
		{ Id = "cosmico", Nome = "MAR CÓSMICO", Ini = 1290, Fim = 1540, Cor = "#CD5AFF", Agua = { "#371272", "#461890" }, Parede = { "#6F34C8", "#5C28AC", "#FF9AEA", "#E070FF" }, H = { 40, 74 } },
	}
	local porId, pastas = {}, {}

	-- mar de fora, para não aparecer vazio nas câmeras altas
	bloco("MarDeFora", V3(3000, 2, 3000), CF(0, -16, -1000), "#2C8FC4", nil, { Sombra = false, Pai = Oceano })

	for i, a in AREAS do
		porId[a.Id] = a
		pastas[a.Id] = dentro(grupo(a.Id, "Folder", Oceano), function()
			local comp, zc = a.Fim - a.Ini, Z((a.Ini + a.Fim) / 2)
			local ini = if i == 1 then 3 else a.Ini
			bloco("Agua", V3(MEIA * 2, 6, a.Fim - ini), CF(0, AGUA - 0.9 - 3, Z((ini + a.Fim) / 2)), a.Agua[1], nil, { Sombra = false })
			P.xadrez("AguaXadrez", -MEIA, MEIA, Z(a.Fim), Z(ini), AGUA - 0.9, 28.6, a.Agua[2], { Esp = 0.2, Par = i })
			local passo = if i <= 3 then 12 else 16
			for _, s in { -1, 1 } do
				local face = if s > 0 then "O" else "L"
				local antes = AREAS[i - 1]
				local function d(x0, x1, y0, y1, faces, pe, peS, longe)
					P.degrau(math.min(s * x0, s * x1), math.max(s * x0, s * x1), Z(a.Fim), if i == 1 then 108 else Z(a.Ini), y0, y1, a.Parede, faces, { Passo = passo, Grama = 3, Aba = 1.5, MatFranja = if a.FranjaNeon then NEON else nil, Chance = 0.5, Estilo = ESTILO[a.Id], Longe = longe, Pe = { L = pe, O = pe, S = peS } })
				end
				d(MEIA, MEIA + 30, -14, a.H[1], face .. (if i > 1 then "S" else ""), AGUA - 1.6, antes and antes.H[1], false)
				d(MEIA + 26, MEIA + 96, a.H[1] - 2, a.H[2], face .. (if i > 1 then "S" else ""), a.H[1], antes and antes.H[2], true)
				-- espuma no pé do penhasco
				for k = 0, math.floor(comp / 16) - 1 do
					marcado("Espuma", function()
						local c = if i == 6 then "#FFB02E" elseif i == 7 then "#8A6BF5" elseif i == 9 then "#FF9AEA" else "#FFFFFF"
						malha("espuma", CF(s * (MEIA - 2.6), AGUA, Z(a.Ini + 8 + k * 16)) * ANG(0, rad(90 * s), 0), { V = P.variante(3), S = V3(1.6, 1.2, 1.4), C = { c, if i == 6 then "neon" else nil } })
						bloco("Espuma", V3(rnd(1.4, 3.4), 0.8, rnd(8, 14)), CF(s * (MEIA - 1), AGUA - 0.2, Z(a.Ini + 8 + k * 16)), c, if i == 6 then NEON else nil, { Sombra = false })
					end)
				end
			end
			if i > 1 then
				-- fronteira: boias e duas placas flutuantes com o nome da área
				for k = -6, 6 do
					local b = CF(k * 26, AGUA + 0.2, Z(a.Ini))
					marcado("Boia", function()
						malha("boia", b * giro(), { T = a.Cor, Longe = k % 2 ~= 0 })
						bloco("Boia", V3(3.6, 3, 3.6), b, if k % 2 == 0 then a.Cor else "#FFFFFF", nil, { Sombra = false })
						bloco("BoiaTopo", V3(2, 1.4, 2), b * CF(0, 2, 0), if k % 2 == 0 then "#FFFFFF" else a.Cor, nil, { Sombra = false })
					end)
				end
				for _, x in { -112, 112 } do
					marcado("PortalArea", function()
						malha("placaarea", CF(x, AGUA + 0.4, Z(a.Ini)), { T = a.Cor })
						for _, s in { -1, 1 } do
							bloco("Mastro", V3(2, 24, 2), CF(x + 22 * s, 9, Z(a.Ini)), "#3A4468")
							bloco("MastroTopo", V3(3.4, 2.4, 3.4), CF(x + 22 * s, 22, Z(a.Ini)), a.Cor, NEON, { Sombra = false })
							bloco("MastroBoia", V3(8, 3.4, 8), CF(x + 22 * s, AGUA, Z(a.Ini)), a.Cor)
						end
						local p = bloco("Faixa", V3(42, 9.6, 1), CF(x, 15.6, Z(a.Ini)), "#1C2347")
						bloco("FaixaBorda", V3(44, 11.6, 0.7), CF(x, 15.6, Z(a.Ini) - 0.2), a.Cor, nil, { Sombra = false })
						P.texto(p, "Back", { { T = a.Nome, H = 0.52, Y = 0.34 }, { T = "a partir de " .. a.Ini .. " m", H = 0.3, Y = 0.77, Cor = "#FFE27A" } }, { Ppe = 14, Luz = 0.1 })
					end)
				end
			end
		end)
	end

	-- espalha coisas nos degraus de uma área: fn(x, y, z, k, lado, andar)
	local function espalhar(id, porLado, fn)
		local a = porId[id]
		local comp = a.Fim - a.Ini
		for _, s in { -1, 1 } do
			for k = 1, porLado do
				local z = Z(a.Ini + (k - 0.5) / porLado * comp + rnd(-5, 5))
				if k % 2 == 1 then
					fn(s * rnd(MEIA + 5, MEIA + 20), a.H[1] + 0.35, z, k, s, 1)
				else
					fn(s * rnd(MEIA + 34, MEIA + 56), a.H[2] + 0.35, z, k, s, 2)
				end
			end
		end
	end

	-- 1. PRAIA RASA -----------------------------------------------------------------------------
	dentro(pastas.praia, function()
		espalhar("praia", 9, function(x, y, z, k)
			if k % 3 == 0 then
				P.arbusto(x, y, z, 1.6)
				P.pedra(x + 6, y, z + 4, 1)
			else
				P.palmeira(x, y, z, rnd(1.1, 1.5))
			end
		end)
		for _, d in { { -124, 52, 1 }, { 100, 66, 1.1 } } do
			local x, z, k = d[1], Z(d[2]), d[3]
			marcado("Ilhota", function()
				malha("ilhota", CF(x, AGUA + 0.4, z), { V = if k > 1 then 2 else 1, S = k })
				bloco("Ilhota", V3(26, 4, 18) * k, CF(x, AGUA - 0.6, z), "#F8E0A0")
				bloco("Ilhota", V3(18, 4, 26) * k, CF(x, AGUA - 0.5, z), "#F1D48A", nil, { Sombra = false })
				bloco("IlhotaGrama", V3(15, 2.4, 13) * k, CF(x, AGUA + 2.2, z), "#5FCB35")
			end)
			P.palmeira(x, AGUA + 3, z, 1.1 * k)
			P.pedra(x + 7 * k, AGUA + 1.6, z + 5 * k, 0.8)
		end
		for i, d in { { 34, 56, "#FF7AB8" }, { -76, 34, "#FFD23F" }, { 140, 32, "#3FA9F5" } } do
			marcado("BoiaInflavel", function(g)
				local c = CF(d[1], AGUA + 0.3, Z(d[2]))
				g:SetAttribute("Flutua", 0.35)
				malha("anelboia", c * ANG(0, i, 0), { C = { d[3] } })
				for k = 0, 11 do
					local a = k / 12 * math.pi * 2
					local p = bloco("BoiaInflavel", V3(2.4, 1.7, 2), CF(d[1] + math.sin(a) * 3.6, AGUA + 0.5, Z(d[2]) + math.cos(a) * 3.6) * ANG(0, a, 0), if k % 4 < 2 then d[3] else "#FFFFFF", nil, { Sombra = false })
					g.PrimaryPart = g.PrimaryPart or p
				end
			end)
		end
		marcado("PatoInflavel", function(g)
			local c = CF(-14, AGUA, Z(62)) * ANG(0, rad(152), 0)
			malha("pato", c)
			g:SetAttribute("Flutua", 0.7)
			g.PrimaryPart = bloco("Corpo", V3(11, 6, 14), c * CF(0, 2.4, 0), "#FFD633")
			bloco("Corpo", V3(8.6, 7.6, 11), c * CF(0, 2.6, 0.4), "#FFDE55")
			bloco("Cabeca", V3(6.4, 6.4, 6.4), c * CF(0, 9, -4), "#FFDE55")
			bloco("Bico", V3(4.4, 1.5, 3.4), c * CF(0, 8.4, -8.4), "#FF8A2B")
			bloco("Bico", V3(3.4, 1, 2.6), c * CF(0, 7.4, -8), "#F2741A", nil, { Sombra = false })
			bloco("Rabo", V3(4.6, 3, 4), c * CF(0, 6, 7) * ANG(rad(-25), 0, 0), "#FFD633")
			for _, s in { -1, 1 } do
				bloco("Olho", V3(0.6, 2, 1.7), c * CF(3.1 * s, 10, -5.4), "#1E1A28", nil, { Sombra = false })
				bloco("Brilho", V3(0.7, 0.7, 0.6), c * CF(3.15 * s, 10.6, -5.8), "#FFFFFF", nil, { Sombra = false })
				bloco("Asa", V3(1.6, 3.6, 7), c * CF(5.8 * s, 3.8, 1) * ANG(rad(-12), 0, 0), "#FFC91F")
			end
			for k = 0, 4 do
				bloco("Faixa", V3(11.4 - k * 0.1, 0.9, 1.6), c * CF(0, 1, -5.4 + k * 2.7), "#FFFFFF", nil, { Sombra = false })
			end
		end)
		marcado("Barquinho", function(g)
			local c = CF(72, AGUA, Z(26)) * ANG(0, rad(30), 0)
			malha("barquinho", c)
			g:SetAttribute("Flutua", 0.5)
			g.PrimaryPart = bloco("Casco", V3(6.4, 2.6, 13), c * CF(0, 0.9, 0), "#C8503F")
			bloco("Proa", V3(4.4, 2.6, 3), c * CF(0, 1.1, -7.6), "#C8503F")
			bloco("Borda", V3(7.2, 0.7, 13.6), c * CF(0, 2.4, 0), "#FFFFFF")
			bloco("Interior", V3(5.2, 0.8, 11.6), c * CF(0, 2.5, 0), "#A8683A", nil, { Sombra = false })
			bloco("Banco", V3(5.6, 0.6, 1.8), c * CF(0, 3, 1), "#E3B273")
			for _, s in { -1, 1 } do
				barra("Remo", (c * CF(2 * s, 3.4, 0)).Position, (c * CF(8 * s, 0.4, 3)).Position, 0.5, "#E3B273", nil, { Sombra = false })
			end
		end)
	end)

	-- 2. RECIFE -----------------------------------------------------------------------------------
	local CORAIS = { "#FF5F86", "#FF9F3D", "#B066F0", "#35D9C4", "#FFD84A", "#FF6AD0" }
	local function coral(x, y, z, k, cor)
		marcado("Coral", function()
			local b = CF(x, y, z) * ANG(0, rnd(0, 3), 0)
			malha("coral", b, { V = table.find(CORAIS, cor) % 3 + 1, S = k * 1.06, C = { cor } })
			bloco("Tronco", V3(2.6, 9, 2.6) * k, b * CF(0, 4.5 * k, 0), cor)
			for i = 0, 3 do
				local c = b * ANG(0, i * math.pi / 2, 0)
				local h = (3 + (i * 7 % 4) * 1.4) * k
				bloco("Ramo", V3(1.8, 1.8, 4) * k, c * CF(0, h, -2.6 * k), tom(cor, -0.08), nil, { Sombra = false })
				bloco("Ramo", V3(1.8, 5, 1.8) * k, c * CF(0, h + 2 * k, -4.4 * k), cor)
				bloco("Ponta", V3(2.4, 1.4, 2.4) * k, c * CF(0, h + 4.8 * k, -4.4 * k), tom(cor, 0.35), nil, { Sombra = false })
			end
			bloco("Ponta", V3(3.2, 1.6, 3.2) * k, b * CF(0, 9.4 * k, 0), tom(cor, 0.35), nil, { Sombra = false })
		end)
	end
	local function tubos(x, y, z, k, cor)
		marcado("Tubos", function()
		malha("tubos", CF(x, y, z) * giro(), { S = k, C = { cor } })
		for i = 0, 4 do
			local a = i * 1.26
			local h = (5 + (i * 3 % 5) * 1.6) * k
			local px, pz = x + math.sin(a) * 2.4 * k, z + math.cos(a) * 2.4 * k
			cil("Tubo", 2.6 * k, h, CF(px, y + h / 2, pz), if i % 2 == 0 then cor else tom(cor, 0.12))
			cil("TuboBoca", 1.7 * k, 0.4, CF(px, y + h + 0.05, pz), tom(cor, -0.55), nil, { Sombra = false })
		end
		end)
	end
	dentro(pastas.recife, function()
		espalhar("recife", 11, function(x, y, z, k)
			local cor = CORAIS[(k * 5) % 6 + 1]
			if k % 3 == 0 then
				tubos(x, y, z, rnd(1, 1.5), cor)
			else
				coral(x, y, z, rnd(1, 1.6), cor)
			end
		end)
		for i = 1, 15 do
			local x, z = (if i % 2 == 0 then 1 else -1) * rnd(24, 158), Z(rnd(110, 202))
			local cor = CORAIS[i % 6 + 1]
			if i % 3 == 0 then
				marcado("CoralCerebro", function()
					local k = rnd(0.8, 1.2)
					malha("cerebro", CF(x, AGUA - 0.4, z) * giro(), { S = k, C = { cor } })
					vol("CoralCerebro", V3(12, 9, 12) * k, CF(x, AGUA, z), cor)
				end)
			elseif i % 3 == 1 then
				coral(x, AGUA - 4, z, rnd(1, 1.5), cor)
			else
				tubos(x, AGUA - 3, z, rnd(1, 1.4), cor)
			end
		end
		marcado("ArcoDeCoral", function()
			malha("arcocoral", CF(-74, AGUA, Z(156)))
			for k = 0, 12 do
				local a = k / 12 * math.pi
				bloco("Arco", V3(8, 8, 9), CF(-74 + math.cos(a) * 27, AGUA + math.sin(a) * 25, Z(156)) * ANG(0, 0, a), if k % 2 == 0 then "#FF8FA8" else "#FFB36B")
				if k % 3 == 1 then
					bloco("ArcoPonta", V3(3, 4, 3), CF(-74 + math.cos(a) * 33, AGUA + math.sin(a) * 31, Z(156)) * ANG(0, 0, a - math.pi / 2), "#45DCC8", nil, { Sombra = false })
				end
			end
		end)
	end)

	-- 3. MAR ABERTO --------------------------------------------------------------------------------
	dentro(pastas.aberto, function()
		espalhar("aberto", 9, function(x, y, z, k, s, andar)
			if andar == 1 and k % 4 == 3 then
				-- casinha caiada de telhado azul
				local g = CF(x, y, z) * ANG(0, rad(90 * s), 0)
				marcado("Casinha", function()
				malha("casinha", g)
				bloco("Casinha", V3(11, 8, 9), g * CF(0, 4, 0), "#FFFFFF")
				bloco("Casinha", V3(7, 5, 7), g * CF(1, 10, 0), "#F4F7FB")
				bloco("Teto", V3(8, 1.4, 8), g * CF(1, 13, 0), "#3F8CFF")
				bloco("Teto", V3(4.6, 2, 4.6), g * CF(1, 14.6, 0), "#5CA0FF")
				bloco("Porta", V3(2.6, 4.6, 0.6), g * CF(-2, 2.3, 4.5), "#3F8CFF", nil, { Sombra = false })
				bloco("Janela", V3(2, 2.2, 0.6), g * CF(2.6, 4.6, 4.5), "#8FE3FF", nil, { Sombra = false })
				end)
			elseif k % 3 == 0 then
				P.pedra(x, y, z, 1.5, "#C9D3DF")
			else
				P.pinheiro(x, y, z, rnd(1, 1.5))
			end
		end)
		marcado("Farol", function()
			local x, z = 192, Z(268)
			malha("farol", CF(x, 28.4, z) * ANG(0, rad(90), 0))
			for k = 0, 6 do
				local l = 14 - k * 1.1
				bloco("Torre", V3(l, 7, l), CF(x, 32 + k * 7, z), if k % 2 == 0 then "#FFFFFF" else "#F0402F")
			end
			bloco("Varanda", V3(12, 1.4, 12), CF(x, 78.6, z), "#3A4468")
			local l = P.fica(cil("Lampada", 4.6, 4.4, CF(x, 81.4, z), "#FFF0A8", NEON, { Sombra = false }))
			P.luz(l, "#FFE9A0", 40, 2)
			bloco("Cupula", V3(8.4, 2.4, 8.4), CF(x, 86, z), "#F0402F")
			bloco("Cupula", V3(5, 2.2, 5), CF(x, 88, z), "#D8321F")
		end)
		for _, d in { { -120, 240, "#FF6B5E", 20 }, { 74, 304, "#FFC92E", -30 }, { -44, 326, "#9B5CFF", 60 } } do
			marcado("Veleiro", function(g)
				local c = CF(d[1], AGUA, Z(d[2])) * ANG(0, rad(d[4]), 0)
				malha("veleiro", c, { C = { d[3] } })
				g:SetAttribute("Flutua", 0.8)
				g.PrimaryPart = bloco("Casco", V3(8, 4, 20), c * CF(0, 1.4, 0), "#FFFFFF")
				bloco("Proa", V3(5.4, 4, 4), c * CF(0, 1.6, -11.6), "#FFFFFF")
				bloco("Faixa", V3(8.2, 1.2, 20.2), c * CF(0, 1.6, 0), d[3], nil, { Sombra = false })
				bloco("Conves", V3(6.8, 0.8, 18.6), c * CF(0, 3.6, 0), "#D9A766", nil, { Sombra = false })
				bloco("Mastro", V3(1, 30, 1), c * CF(0, 18, -1), "#8A5A33")
				for k = 0, 5 do
					bloco("Vela", V3(0.5, 3.6, 11.4 - k * 1.8), c * CF(0, 7 + k * 3.6, 5.6 - k * 0.9), if k % 2 == 0 then d[3] else "#FFFFFF")
				end
				for k = 0, 3 do
					bloco("Vela", V3(0.5, 3.6, 6.4 - k * 1.5), c * CF(0, 7 + k * 3.6, -5.2 + k * 0.75), "#FFFFFF", nil, { Sombra = false })
				end
			end)
		end
		marcado("RaboDeBaleia", function(g)
			local c = CF(-92, AGUA, Z(290)) * ANG(0, rad(-20), 0)
			malha("caudabaleia", c)
			g:SetAttribute("Flutua", 1.4)
			g.PrimaryPart = bloco("Tronco", V3(8, 9, 7), c * CF(0, 2, 0), "#3576C4")
			bloco("Tronco", V3(6, 8, 5), c * CF(0, 9, 0), "#3E84D4")
			for _, s in { -1, 1 } do
				bloco("Lobo", V3(8, 3.4, 5), c * CF(4.6 * s, 13.6, 0) * ANG(0, 0, rad(18 * s)), "#3576C4")
				bloco("Lobo", V3(7, 3, 4), c * CF(10.6 * s, 16.4, 0) * ANG(0, 0, rad(30 * s)), "#3E84D4")
				bloco("LoboPonta", V3(4, 2.2, 3), c * CF(14.8 * s, 19.4, 0) * ANG(0, 0, rad(44 * s)), "#CFE6FF", nil, { Sombra = false })
			end
		end)
		for i = 1, 8 do
			marcado("Rochedo", function()
				local tam = V3(rnd(6, 13), rnd(6, 16), rnd(6, 12))
				local c = CF((if i % 2 == 0 then 1 else -1) * rnd(146, 168), AGUA + rnd(0, 2), Z(rnd(216, 334))) * ANG(0, rnd(0, 0.5), 0)
				malha("rochedo", c, { V = i % 3 + 1, S = tam / 10, C = { "#D6DEEA", "#A9B6C8" } })
				bloco("Pedra", tam, c, if i % 2 == 0 then "#D6DEEA" else "#C2CCDA")
			end)
		end
	end)

	-- 4. NAUFRÁGIO PIRATA -----------------------------------------------------------------------------
	dentro(pastas.naufragio, function()
		espalhar("naufragio", 10, function(x, y, z, k)
			if k % 4 == 0 then
				P.caixote(x, y, z, 1.4, 0.3)
				P.caixote(x + 5, y, z + 3, 1.1, 0.8)
				P.barril(x - 4, y, z + 4, 1.4)
			elseif k % 4 == 1 then
				-- bandeira rasgada
				marcado("BandeiraPirata", function()
				malha("bandeirapirata", CF(x, y, z))
				bloco("Mastro", V3(1, 20, 1), CF(x, y + 10, z), "#6B4528")
				bloco("Bandeira", V3(0.5, 7, 10), CF(x, y + 15.6, z + 5.4), "#231F2B")
				bloco("Bandeira", V3(0.5, 3, 3), CF(x, y + 11, z + 8.6), "#231F2B", nil, { Sombra = false })
				bloco("Caveira", V3(0.9, 3, 3.4), CF(x, y + 16.4, z + 5.2), "#F4F0E4", nil, { Sombra = false })
				bloco("Caveira", V3(0.9, 1.4, 2), CF(x, y + 14.4, z + 5.2), "#F4F0E4", nil, { Sombra = false })
				end)
			elseif k % 4 == 2 then
				-- árvore seca
				marcado("ArvoreSeca", function()
				malha("seca", CF(x, y, z) * giro(), { V = P.variante(2), S = 1.1, C = { "#5A4636" } })
				bloco("Tronco", V3(2.4, 14, 2.4), CF(x, y + 7, z) * ANG(0, 0.4, 0.08), "#5A4636")
				for q = 0, 3 do
					local a = q * 1.7 + k
					barra("Galho", V3(x, y + 8 + q * 1.8, z), V3(x + math.sin(a) * 7, y + 12 + q * 2, z + math.cos(a) * 7), 1.1, "#6A5240", nil, { Sombra = false })
				end
				end)
			else
				P.pedra(x, y, z, 1.8, "#8D7C6C")
				P.arbusto(x + 7, y, z + 3, 1.4, "#5F7D48", { "#3E5836", "#8FA868" })
			end
		end)
		marcado("NavioPirata", function()
			local c = CF(-104, AGUA - 1, Z(420)) * ANG(rad(8), rad(-62), rad(-12))
			malha("naviopirata", c)
			local M1, M2, M3 = "#6B4329", "#5B3822", "#8F5E36"
			for k, q in { { 24, 7, 74, -2 }, { 28, 7, 80, 4 }, { 30, 6, 84, 10 } } do
				bloco("Casco", V3(q[1], q[2], q[3]), c * CF(0, q[4], 0), if k % 2 == 0 then M1 else M2)
			end
			bloco("Proa", V3(18, 12, 14), c * CF(0, 6, -46), M1)
			bloco("Proa", V3(10, 8, 9), c * CF(0, 9, -56), M2)
			bloco("Buraco", V3(0.8, 9, 14), c * CF(14.8, 4, 6), "#1A1012", nil, { Sombra = false })
			bloco("Conves", V3(26, 1.6, 76), c * CF(0, 13.4, 0), M3)
			for k = -4, 4 do
				bloco("ConvesTabua", V3(26.2, 1.62, 4.2), c * CF(0, 13.4, k * 8.4), "#A36F42", nil, { Sombra = false })
			end
			for _, s in { -1, 1 } do
				bloco("Amurada", V3(1.6, 5, 78), c * CF(14 * s, 16, 0), M2)
				for k = -3, 3 do
					bloco("Portinhola", V3(1, 3.6, 3.6), c * CF(15 * s, 9.6, k * 10), "#E0A93A", nil, { Sombra = false })
					local r = P.novo("Part", "Canhao", c * CF(16.4 * s, 9.6, k * 10), V3(5, 2.4, 2.4), "#23262E", nil, { Sombra = false })
					r.Shape = Enum.PartType.Cylinder
				end
			end
			bloco("Popa", V3(26, 14, 18), c * CF(0, 20, 32), M1)
			bloco("PopaBorda", V3(28, 2, 20), c * CF(0, 28, 32), "#E0A93A")
			for k = -1, 1 do
				bloco("PopaJanela", V3(4.6, 5, 0.8), c * CF(k * 7.6, 21, 41.2), "#FFD98A", NEON, { Sombra = false })
			end
			for q, m in { { -18, 50 }, { 12, 60 } } do
				bloco("Mastro", V3(2.6, m[2], 2.6), c * CF(0, 13 + m[2] / 2, m[1]), "#7A4E2C")
				bloco("Verga", V3(36, 1.6, 1.6), c * CF(0, m[2] * 0.78 + 13, m[1]), "#7A4E2C")
				for k = 0, 3 do
					bloco("Vela", V3(31 - (k % 2) * 3, 6, 0.7), c * CF((k % 2) * 1.4, m[2] * 0.78 + 9 - k * 6, m[1] - 1.2), if k % 2 == 0 then "#2A2530" else "#332D3B")
				end
			end
			local v = c * CF(0, 60 * 0.78 + 2, 10.2)
			bloco("Caveira", V3(10, 8, 1.4), v, "#F4F0E4", nil, { Sombra = false })
			bloco("Queixo", V3(6, 3.4, 1.4), v * CF(0, -5.4, 0), "#F4F0E4", nil, { Sombra = false })
			for _, s in { -1, 1 } do
				bloco("Orbita", V3(2.6, 3, 1.8), v * CF(2.3 * s, 0, -0.2), "#1A1620", nil, { Sombra = false })
				bloco("Osso", V3(17, 1.8, 0.9), v * CF(0, -7, 0.4) * ANG(0, 0, rad(28 * s)), "#F4F0E4", nil, { Sombra = false })
			end
		end)
		for i = 1, 8 do
			local x, z = rnd(20, 156), Z(rnd(356, 478))
			if i % 3 == 0 then
				marcado("MastroQuebrado", function()
					malha("mastroquebrado", CF(x, 0, z), { V = i % 2 + 1 })
					barra("Mastro", V3(x, -8, z), V3(x + 9, 24, z + 4), 2.4, "#7A4E2C")
					bloco("Trapo", V3(12, 8, 0.6), CF(x + 5, 15, z + 2) * ANG(0, 0.4, 0.24), "#D8CDB4")
				end)
			elseif i % 3 == 1 then
				P.caixote(x, AGUA - 1.6, z, 1.6, rnd(0, 1.5))
			else
				marcado("IlhaDoTesouro", function()
				malha("ilhatesouro", CF(x, AGUA + 0.2, z) * giro(), { S = 0.86, C = { "#E3C98A" } })
				bloco("Ilha", V3(22, 4, 16), CF(x, AGUA - 0.6, z), "#E3C98A")
				bloco("Ilha", V3(15, 4, 21), CF(x, AGUA - 0.5, z), "#D6B972", nil, { Sombra = false })
				bloco("Bau", V3(7, 3.6, 4.6), CF(x, AGUA + 3.4, z) * ANG(0, 0.5, 0), "#8A5630")
				bloco("BauTampa", V3(7, 1.2, 4.6), CF(x, AGUA + 7.2, z + 1.8) * ANG(rad(-58), 0, 0) * ANG(0, 0.3, 0), "#A06A3C", nil, { Sombra = false })
				bloco("Ouro", V3(6, 1.6, 3.8), CF(x, AGUA + 5.6, z) * ANG(0, 0.5, 0), "#FFCB3D", nil, { Sombra = false })
				bloco("Ouro", V3(3, 1.4, 2.4), CF(x, AGUA + 6.6, z) * ANG(0, 0.9, 0), "#FFE27A", nil, { Sombra = false })
				end)
			end
		end
	end)

	-- 5. MAR CONGELADO -----------------------------------------------------------------------------------
	local function cristal(x, y, z, k, cor, neon)
		marcado("Cristais", function()
		malha("cristal", CF(x, y, z) * giro(), { V = P.variante(2), S = k, C = { cor, if neon then "neon" else nil } })
		for q = 0, 3 do
			local h = (14 - q * 2.6) * k
			local g = CF(x + (q % 2 * 2 - 1) * q * 1.5 * k, y, z + (q // 2 * 2 - 1) * q * 0.9 * k) * ANG(rnd(-0.26, 0.26), rnd(0, 1.5), rnd(-0.26, 0.26))
			bloco("Cristal", V3(3.2, h, 3.2) * V3(k, 1, k), g * CF(0, h / 2 - k, 0), if q % 2 == 0 then cor else tom(cor, 0.3), if neon then NEON else nil, { Sombra = not neon })
			bloco("CristalPonta", V3(2, 2.4, 2) * k, g * CF(0, h - 0.2 * k, 0) * ANG(0, rad(45), 0), tom(cor, 0.5), if neon then NEON else nil, { Sombra = false })
		end
		end)
	end
	dentro(pastas.gelo, function()
		local NEVE = { "#F2FAFF", "#CDE9F8", "#FFFFFF", Malha = { "#A9D3EC", "#FFFFFF", "#7A6A78", "#FFFFFF" } }
		local NEVADO = { "#3E9AA8", "#F2FAFF", "#FFFFFF", Malha = { "#1F7486", "#58BCC4", "#6B4226", "#FFFFFF" } }
		espalhar("gelo", 11, function(x, y, z, k, s)
			if k % 4 == 3 then
				cristal(x, y, z, 1.3, "#8FDCFF")
			elseif k % 5 == 4 then
				-- boneco de neve
				marcado("BonecoDeNeve", function()
				malha("bonecodeneve", CF(x, y, z) * ANG(0, rad(90 * s), 0), { V = k % 2 + 1, S = 0.95 })
				bloco("Boneco", V3(7, 5.6, 7), CF(x, y + 2.8, z), "#FFFFFF")
				bloco("Boneco", V3(5.2, 4.4, 5.2), CF(x, y + 7.6, z), "#F2FAFF")
				bloco("Cartola", V3(5.6, 0.7, 5.6), CF(x, y + 10, z), "#1E2230")
				bloco("Cartola", V3(3.4, 3, 3.4), CF(x, y + 11.6, z), "#1E2230")
				bloco("Cachecol", V3(5.8, 1.2, 5.8), CF(x, y + 5.6, z), "#F0403A", nil, { Sombra = false })
				end)
			else
				P.pinheiro(x, y, z, rnd(1.1, 1.7), if k % 2 == 0 then NEVE else NEVADO)
			end
		end)
		-- castelo de gelo no alto do penhasco
		marcado("CasteloDeGelo", function()
			local x, y, z = -222, 58, Z(575)
			malha("castelogelo", CF(x, y, z))
			bloco("Muralha", V3(44, 18, 58), CF(x, y + 9, z), "#EAF7FF")
			for k = -3, 3 do
				bloco("Ameia", V3(4, 3.4, 4.6), CF(x + 21, y + 19.4, z + k * 8.6), "#FFFFFF", nil, { Sombra = false })
			end
			for q, t in { { 22, -28, 34, 12 }, { 22, 28, 34, 12 }, { -4, 0, 58, 16 }, { 4, -16, 44, 11 }, { 4, 17, 48, 11 } } do
				bloco("Torre", V3(t[4], t[3], t[4]), CF(x + t[1], y + t[3] / 2, z + t[2]), if q % 2 == 0 then "#F4FBFF" else "#DDF2FF")
				for k = 0, 2 do
					bloco("TorreTeto", V3(t[4] + 1.6 - k * 4.4, 4.4, t[4] + 1.6 - k * 4.4), CF(x + t[1], y + t[3] + 2.2 + k * 4.4, z + t[2]), if k % 2 == 0 then "#6CC8FF" else "#8FD8FF")
				end
				bloco("Janela", V3(0.8, 5, 2.8), CF(x + t[1] + t[4] / 2, y + t[3] * 0.72, z + t[2]), "#9FF3FF", NEON, { Sombra = false })
			end
			bloco("Portao", V3(1, 11, 9), CF(x + 22.2, y + 5.5, z), "#6FE0FF", NEON, { Sombra = false })
		end)
		for i, d in { { -140, 540, 1.3 }, { 138, 520, 1.2 }, { 84, 622, 1 }, { -70, 640, 1.1 }, { 150, 634, 1.3 } } do
			local x, z, k = d[1], Z(d[2]), d[3]
			local r = rnd(0, 0.6)
			marcado("Iceberg", function()
				malha("iceberg", CF(x, AGUA, z) * ANG(0, r + i * 1.3, 0), { V = i % 2 + 1, S = k })
				bloco("Gelo", V3(26, 10, 22) * k, CF(x, AGUA + 1 * k, z) * ANG(0, r, 0), "#D4F0FF")
				bloco("Gelo", V3(18, 12, 15) * k, CF(x + 1 * k, AGUA + 10 * k, z) * ANG(0, r + 0.2, 0), "#B4E2FB")
				bloco("Gelo", V3(10, 10, 9) * k, CF(x - 2 * k, AGUA + 19 * k, z) * ANG(0, r + 0.5, 0), "#D4F0FF")
				bloco("Neve", V3(19, 2.4, 16) * k, CF(x + 1 * k, AGUA + 16.6 * k, z) * ANG(0, r + 0.2, 0), "#FFFFFF", nil, { Sombra = false })
				bloco("Neve", V3(11, 2.6, 10) * k, CF(x - 2 * k, AGUA + 24.6 * k, z) * ANG(0, r + 0.5, 0), "#FFFFFF", nil, { Sombra = false })
			end)
		end
		for i = 1, 15 do
			local l = rnd(11, 26)
			marcado("PlacaDeGelo", function()
				local fundo = l * rnd(0.6, 1)
				local c = CF(rnd(-158, 158), AGUA + 0.1, Z(rnd(500, 650))) * ANG(0, rnd(0, 1.5), 0)
				malha("placagelo", c * CF(0, 0.3, 0), { V = i % 3 + 1, S = V3(l / 18, 1, fundo / 18) })
				bloco("Placa", V3(l, 1.6, fundo), c, if i % 2 == 0 then "#F7FDFF" else "#E2F5FF", nil, { Sombra = false })
			end)
		end
		marcado("Iglu", function()
			local x, z = 26, Z(568)
			malha("iglu", CF(x, AGUA + 0.6, z))
			bloco("Placa", V3(52, 3, 44), CF(x, AGUA + 0.4, z), "#FFFFFF")
			bloco("Placa", V3(42, 3, 54), CF(x, AGUA + 0.5, z), "#EAF7FF", nil, { Sombra = false })
			for k, l in { 24, 21, 15, 8 } do
				bloco("Iglu", V3(l, 4.2, l * 0.72), CF(x, AGUA + 3.6 + (k - 1) * 4, z), if k % 2 == 0 then "#DDF2FF" else "#F2FBFF")
				bloco("Iglu", V3(l * 0.72, 4.2, l), CF(x, AGUA + 3.7 + (k - 1) * 4, z), if k % 2 == 0 then "#D0ECFC" else "#E6F6FF")
			end
			bloco("Tunel", V3(9, 8, 9), CF(x, AGUA + 5.6, z + 14), "#E6F6FF")
			bloco("Boca", V3(5.6, 6, 0.6), CF(x, AGUA + 4.8, z + 18.4), "#1F3A56", nil, { Sombra = false })
		end)
	end)

	-- 6. VULCÃO SUBMARINO ------------------------------------------------------------------------------------
	dentro(pastas.vulcao, function()
		espalhar("vulcao", 10, function(x, y, z, k)
			if k % 3 == 0 then
				marcado("ArvoreQueimada", function()
				malha("seca", CF(x, y, z) * giro(), { V = P.variante(2), C = { "#2A2024", "#FF8A24" } })
				bloco("Tronco", V3(2.6, 12, 2.6), CF(x, y + 6, z), "#231A1E")
				for q = 0, 2 do
					local a = q * 2.1 + k
					barra("Galho", V3(x, y + 7 + q * 2, z), V3(x + math.sin(a) * 6, y + 11 + q * 2, z + math.cos(a) * 6), 1.2, "#2E2226", nil, { Sombra = false })
				end
				bloco("Brasa", V3(3, 1, 3), CF(x, y + 0.6, z), "#FF8A24", NEON, { Sombra = false })
				end)
			elseif k % 3 == 1 then
				marcado("PedraEmBrasa", function()
					malha("brasa", CF(x, y, z) * giro(), { V = P.variante(2), S = 1.5 })
					bloco("Pedra", V3(10, 6.4, 8.4), CF(x, y + 2.8, z), "#4A3438")
					bloco("Brasa", V3(4, 1.4, 4), CF(x + 1, y + 6, z), "#FF6A1F", NEON, { Sombra = false })
				end)
			else
				cristal(x, y, z, 1.1, "#FF7A24", true)
			end
		end)
		-- cascatas de lava nas paredes
		for _, q in { { -1, 690 }, { -1, 760 }, { 1, 700 }, { -1, 826 }, { 1, 834 } } do
			marcado("CascataDeLava", function()
			malha("lavafall", CF(q[1] * 171, 0, Z(q[2]) + 4.5) * ANG(0, if q[1] > 0 then 0 else math.pi, 0))
			for k = 0, 3 do
				bloco("Lava", V3(1.6, 34 - (k % 2) * 3, 3), CF(q[1] * 170.9, 13.6, Z(q[2]) + k * 3), if k % 2 == 0 then "#FF7A24" else "#FFB02E", NEON, { Sombra = false })
			end
			bloco("LavaPoca", V3(12, 0.8, 18), CF(q[1] * 165, AGUA - 0.1, Z(q[2]) + 4.5), "#FFA02E", NEON, { Sombra = false })
			end)
		end
		marcado("Vulcao", function()
			local x, z = 112, Z(766)
			malha("vulcao", CF(x, 0, z))
			for k = 0, 9 do
				local l = 96 - k * 7.4
				local cor = if k % 2 == 0 then "#4A3338" else "#3C272D"
				bloco("Cone", V3(l, 9, l * 0.76), CF(x, -5 + k * 8, z) * ANG(0, k * 0.12, 0), cor)
				bloco("Cone", V3(l * 0.76, 9, l), CF(x, -4.9 + k * 8, z) * ANG(0, k * 0.12, 0), tom(cor, 0.05))
			end
			bloco("Cratera", V3(23, 2, 23), CF(x, 72.4, z) * ANG(0, 1.1, 0), "#FF8A24", NEON, { Sombra = false })
			for i = 0, 5 do
				local a = i / 6 * math.pi * 2 + 0.3
				for k = 0, 7 do
					local l = (96 - k * 7.4) / 2 * 0.99
					bloco("Lava", V3(5 - (k % 2), 9, 3), CF(x, 3 + k * 8, z) * ANG(0, a + (k % 3) * 0.07, 0) * CF(0, 0, -l + 1.6), if (i + k) % 2 == 0 then "#FF7A24" else "#FFB02E", NEON, { Sombra = false })
				end
			end
			local boca = P.parede("Fumaca", V3(16, 1, 16), CF(x, 74, z))
			boca.CanCollide, boca.CanQuery = false, false
			P.particulas(boca, "smoke_main", "#5A4448", 6, 6, 14, 22, { Cor2 = "#2A2024", Fim = 1.6, Transp = 0.35 })
			P.particulas(boca, "fire_main", "#FFB02E", 14, 2.2, 22, 8, { Cor2 = "#FF3D1A", Luz = 1, Abre = 22 })
			P.luz(boca, "#FF7A24", 60, 3)
		end)
		for i = 1, 9 do
			local x, z = -rnd(16, 158), Z(rnd(676, 838))
			local k = rnd(1.4, 2.6)
			marcado("PedraEmBrasa", function()
				malha("brasa", CF(x, AGUA - 0.6, z) * giro(), { V = P.variante(2), S = k * 0.86 })
				bloco("Pedra", V3(5, 3.2, 4.2) * k, CF(x, AGUA - 1 + 1.4 * k, z), "#4A3338")
				bloco("Brasa", V3(3, 1.2, 3) * k, CF(x, AGUA + 2.4 * k, z), "#FF7A24", NEON, { Sombra = false })
			end)
		end
		-- ladrilhos de lava viva entre os de rocha quente
		for i = 1, 22 do
			local gx, gz = math.floor(rnd(-11, 3.99)), math.floor(rnd(1, 12.99))
			local x, z = (gx + 0.5) * 14.3, Z(662 + gz * 14.3)
			marcado("PocaDeLava", function()
				malha("pocalava", CF(x, AGUA + 0.1, z) * giro(), { V = i % 3 + 1, S = V3(0.86, 1, 0.86) })
				bloco("PocaDeLava", V3(14, 0.5, 14), CF(x, AGUA - 0.75, z), "#FF7A24", NEON, { Sombra = false })
				local p = bloco("PocaDeLava", V3(9, 0.6, 9), CF(x, AGUA - 0.66, z), if i % 2 == 0 then "#FFC24A" else "#FFA02E", NEON, { Transp = 0.05, Sombra = false })
				p:SetAttribute("Pulsa", true)
			end)
		end
	end)

	-- 7. FOSSA ABISSAL ------------------------------------------------------------------------------------------
	dentro(pastas.abismo, function()
		local BRILHO = { "#5CF0FF", "#B388FF", "#FF5CF0", "#4DFFC2" }
		espalhar("abismo", 12, function(x, y, z, k)
			local cor = BRILHO[k % 4 + 1]
			if k % 3 == 0 then
				marcado("CogumeloGigante", function()
				malha("cogumelao", CF(x, y, z) * giro(), { C = { cor } })
				bloco("CogumeloPe", V3(2.6, 11, 2.6), CF(x, y + 5.5, z), "#8F7CE8")
				bloco("CogumeloChapeu", V3(13, 3, 13), CF(x, y + 11, z), cor, NEON, { Transp = 0.1, Sombra = false })
				bloco("CogumeloChapeu", V3(8.6, 2.6, 8.6), CF(x, y + 13.8, z), tom(cor, 0.3), NEON, { Transp = 0.1, Sombra = false })
				bloco("CogumeloBrilho", V3(9, 0.6, 9), CF(x, y + 9.2, z), tom(cor, 0.6), NEON, { Sombra = false })
				end)
			else
				cristal(x, y, z, rnd(1, 1.7), cor, true)
			end
		end)
		-- olhos observando de dentro das paredes
		for i = 1, 9 do
			local s = if i % 2 == 0 then 1 else -1
			local y, z = rnd(6, 26), Z(rnd(866, 1046))
			marcado("Toca", function()
			malha("toca", CF(s * 170.6, y, z) * ANG(0, rad(90 * s), 0), { V = i % 2 + 1, C = { if i % 3 == 0 then "#FF5C6A" else "#FFE95C" } })
			bloco("Toca", V3(0.8, 8, 13), CF(s * 171.7, y, z), "#0B0720", nil, { Sombra = false })
			for _, q in { -2.7, 2.7 } do
				bloco("Olho", V3(0.7, 2.6, 2), CF(s * 171.2, y + 0.4, z + q) * ANG(rad(if q > 0 then -14 else 14), 0, 0), if i % 3 == 0 then "#FF5C6A" else "#FFE95C", NEON, { Sombra = false })
			end
			end)
		end
		marcado("Voragem", function()
			local x, z = -74, Z(962)
			malha("voragem", CF(x, AGUA + 0.7, z))
			for k = 0, 6 do
				cil("Anel", 74 - k * 10.6, 0.6, CF(x, AGUA - 0.3 + k * 0.12, z), if k % 2 == 0 then "#120C3C" else "#36279A", nil, { Sombra = false })
			end
			marcado("Braco", function(g)
				g:SetAttribute("Girar", -50)
				malha("voragembraco", CF(x, AGUA + 0.9, z))
				g.PrimaryPart = cil("Olho", 9, 0.9, CF(x, AGUA + 0.9, z), "#05030E", nil, { Sombra = false })
				for b = 0, 3 do
					for k = 0, 5 do
						local a, r = b / 4 * math.pi * 2 + k * 0.42, 7 + k * 4.8
						bloco("Espuma", V3(2.2 + k * 0.4, 0.6, 7 + k * 1.2), CF(x + math.sin(a) * r, AGUA + 0.9, z + math.cos(a) * r) * ANG(0, a + 1.9, 0), if k % 2 == 0 then "#8F7CFF" else "#B8A8FF", nil, { Sombra = false })
					end
				end
			end)
		end)
		for i, d in { { 92, 905, 1.3 }, { 118, 924, 1 }, { 88, 942, 1.15 }, { 44, 1030, 1.4 }, { 72, 1040, 1 }, { 128, 1010, 1.2 } } do
			marcado("Tentaculo", function()
				malha("tentaculo", CF(d[1], AGUA, Z(d[2])) * ANG(0, i * 1.9, 0), { V = i % 3 + 1, S = d[3] })
				local p = V3(d[1], AGUA - 6, Z(d[2]))
				local ang = i * 1.3
				for k = 1, 10 do
					local t = k / 10
					local q = p + V3(math.sin(ang + t * 3.4) * 3.4, 5 * (1 - t * 0.5), math.cos(ang + t * 3.4) * 3.4) * d[3]
					local l = (7 - k * 0.58) * d[3]
					barra("Gomo", p, q, l, if k % 2 == 0 then "#5A2E96" else "#6A38AE", nil, { Sombra = k < 6 })
					bloco("Ventosa", V3(l * 0.5, l * 0.5, l * 0.36), CFrame.lookAt((p + q) / 2, q) * CF(0, -l * 0.5, 0) * ANG(rad(90), 0, 0), "#FF8AD6", nil, { Sombra = false })
					p = q
				end
			end)
		end
	end)

	-- 8. ATLÂNTIDA --------------------------------------------------------------------------------------------------
	dentro(pastas.atlantida, function()
		local OURO = "#FFCB3D"
		local coluna
		function coluna(x, y, z, alt, inclina, quebrada, semMalha)
			local c = CF(x, y, z) * ANG(inclina or 0, 0, inclina or 0)
			if not semMalha then
				return marcado("Coluna", function()
					local a = math.clamp(math.floor(alt / 5 + 0.5) * 5, 10, 25)
					malha("coluna", c, { P = { a, if quebrada then "quebrada" else nil }, S = V3(1, (alt + 4) / (a + 4), 1) })
					coluna(x, y, z, alt, inclina, quebrada, true)
				end)
			end
			bloco("Base", V3(8.4, 2, 8.4), c * CF(0, 1, 0), "#F7F0E0")
			for k = 0, 2 do
				cil("Fuste", 5.6, alt / 3, c * CF(0, 2 + alt / 3 * (k + 0.5), 0), if k % 2 == 0 then "#FFFFFF" else "#EFE8D8")
			end
			if not quebrada then
				bloco("Capitel", V3(8.4, 1.6, 8.4), c * CF(0, alt + 2.8, 0), OURO)
				bloco("Capitel", V3(7, 1.2, 7), c * CF(0, alt + 4.2, 0), "#FFFFFF", nil, { Sombra = false })
			end
		end
		espalhar("atlantida", 11, function(x, y, z, k)
			if k % 4 == 0 then
				-- domo
				marcado("Domo", function()
				malha("domo", CF(x, y, z))
				bloco("DomoBase", V3(16, 6, 16), CF(x, y + 3, z), "#F7F0E0")
				for q = 0, 3 do
					local l = 14.6 - q * 3.7
					bloco("Domo", V3(l, 2.8, l), CF(x, y + 7.4 + q * 2.8, z), if q % 2 == 0 then "#2FC9A8" else "#4DDCBC")
				end
				bloco("Pinaculo", V3(1.6, 4, 1.6), CF(x, y + 19.6, z), OURO, nil, { Sombra = false })
				end)
			elseif k % 4 == 2 then
				P.arvore(x, y, z, 1.2, { "#2FC9A8", "#23B394", Malha = { "#137F6C", "#66F2CE" } })
			else
				coluna(x, y, z, rnd(12, 24), if k % 5 == 0 then 0.14 else 0, k % 3 == 0)
			end
		end)
		marcado("Templo", function()
			local x, z = -96, Z(1180)
			malha("templo", CF(x, AGUA + 1, z))
			bloco("Plataforma", V3(84, 5, 60), CF(x, AGUA + 1, z), "#E9DFC6")
			bloco("Degrau", V3(76, 3, 53), CF(x, AGUA + 5, z), "#F7F0E0")
			bloco("Degrau", V3(68, 2.4, 46), CF(x, AGUA + 7.6, z), "#FFFFFF")
			for k = 0, 4 do
				coluna(x - 28 + k * 14, AGUA + 8, z + 18, 22, nil, nil, true)
				coluna(x - 28 + k * 14, AGUA + 8, z - 18, 22, nil, nil, true)
			end
			bloco("Entablamento", V3(72, 5, 50), CF(x, AGUA + 37, z), "#F7F0E0")
			bloco("Friso", V3(73.4, 1.6, 51.4), CF(x, AGUA + 40, z), OURO)
			for k = 0, 4 do
				bloco("Frontao", V3(70 - k * 14, 3.4, 48), CF(x, AGUA + 42.6 + k * 3.4, z), if k % 2 == 0 then "#2FC9A8" else "#4DDCBC")
			end
			-- tridente dourado
			local tz = z + 27
			bloco("Tridente", V3(2, 30, 2), CF(x, AGUA + 22, tz), OURO)
			bloco("Travessa", V3(13, 2, 2), CF(x, AGUA + 37, tz), OURO)
			for q = -1, 1 do
				bloco("Dente", V3(1.8, 9, 1.8), CF(x + q * 5.4, AGUA + 41 + (if q == 0 then 2 else 0), tz), OURO)
				bloco("DentePonta", V3(3, 2.4, 2), CF(x + q * 5.4, AGUA + 45.4 + (if q == 0 then 2 else 0), tz) * ANG(0, 0, rad(45)), "#FFE27A", nil, { Sombra = false })
			end
		end)
		for _, d in { { 40, 1090, 22 }, { 84, 1120, 12, 0.2, true }, { 146, 1100, 26 }, { 24, 1150, 14, -0.16, true }, { 118, 1168, 20 }, { 62, 1210, 26 }, { 152, 1212, 13, 0.24, true }, { 20, 1256, 18 }, { 100, 1262, 24, 0.1 }, { -26, 1272, 22 } } do
			coluna(d[1], AGUA - 1, Z(d[2]), d[3], d[4], d[5])
		end
		for i = 1, 8 do
			marcado("Ruina", function()
				local tam = V3(rnd(6, 14), rnd(4, 8), rnd(6, 12))
				local c = CF((if i % 2 == 0 then 1 else -1) * rnd(20, 156), AGUA + 0.4, Z(rnd(1072, 1280))) * ANG(rnd(-0.1, 0.1), rnd(0, 1.5), rnd(-0.1, 0.1))
				malha("ruina", c * CF(0, -1, 0), { V = if i % 3 == 0 then 2 else 1 + (i % 2) * 2, S = tam.X / 9 })
				bloco("Ruina", tam, c, if i % 3 == 0 then "#4DDCBC" else "#EFE6D0")
			end)
		end
	end)

	-- 9. MAR CÓSMICO ----------------------------------------------------------------------------------------------------
	dentro(pastas.cosmico, function()
		local ESTRELA = { "#FFFFFF", "#FFE66D", "#7AF0FF", "#FF9DE8" }
		espalhar("cosmico", 12, function(x, y, z, k)
			if k % 3 == 0 then
				marcado("Pilar", function()
					malha("pilarestelar", CF(x, y, z))
					bloco("Pilar", V3(6, 14, 6), CF(x, y + 7, z), "#4A1F92")
					bloco("PilarLuz", V3(6.6, 1.6, 6.6), CF(x, y + 10, z), "#7AF0FF", NEON, { Sombra = false })
				end)
				marcado("PilarEstrela", function(g)
					g:SetAttribute("Girar", 40)
					malha("estrelinha", CF(x, y + 19, z), { C = { ESTRELA[k % 4 + 1] } })
					g.PrimaryPart = bloco("Estrela", V3(4, 4, 4), CF(x, y + 19, z) * ANG(rad(35), rad(45), 0), ESTRELA[k % 4 + 1], NEON, { Sombra = false })
				end)
			else
				cristal(x, y, z, rnd(1, 1.6), ({ "#FF7AE8", "#7A8CFF", "#5CF0FF" })[k % 3 + 1], true)
			end
		end)
		local function planeta(x, y, d, tam, cor, corAnel, v)
			marcado("Planeta", function(g)
				g:SetAttribute("Flutua", 3)
				local c = CF(x, y, Z(d))
				malha("planeta", c, { V = v, S = tam * 1.06, C = { cor, corAnel } })
				g.PrimaryPart = bloco("Esfera", V3(tam, tam * 0.66, tam * 0.66), c, cor, nil, { Sombra = false })
				bloco("Esfera", V3(tam * 0.66, tam, tam * 0.66), c, tom(cor, 0.12), nil, { Sombra = false })
				bloco("Esfera", V3(tam * 0.66, tam * 0.66, tam), c, tom(cor, -0.12), nil, { Sombra = false })
				bloco("Esfera", V3(tam * 0.84, tam * 0.84, tam * 0.6), c, tom(cor, 0.05), nil, { Sombra = false })
				bloco("Esfera", V3(tam * 0.6, tam * 0.84, tam * 0.84), c, tom(cor, -0.05), nil, { Sombra = false })
				for k = 0, 19 do
					local a = k / 20 * math.pi * 2
					bloco("Anel", V3(tam * 0.28, 0.9, tam * 0.24), c * ANG(0.35, 0, 0.3) * ANG(0, a, 0) * CF(0, 0, -tam * 0.86), if k % 2 == 0 then corAnel else tom(corAnel, 0.3), NEON, { Transp = 0.1, Sombra = false })
				end
			end)
		end
		planeta(-112, 62, 1370, 40, "#FF7A4A", "#FFD98A", 1)
		planeta(120, 80, 1450, 52, "#4A6BFF", "#A8E8FF", 3)
		planeta(26, 44, 1404, 15, "#5AF0B4", "#FFFFFF", 2)
		planeta(-52, 92, 1510, 24, "#FF6AD0", "#FFE27A", 4)
		for i = 1, 18 do
			local k = rnd(3, 10)
			marcado("Asteroide", function(g)
				local c = CF((if i % 2 == 0 then 1 else -1) * rnd(14, 160), rnd(4, 46), Z(rnd(1300, 1530))) * ANG(rnd(0, 6), rnd(0, 6), rnd(0, 6))
				local cor = if i % 3 == 0 then "#9A78E0" else "#6A55A8"
				g:SetAttribute("Flutua", rnd(1, 3))
				malha("asteroide", c, { V = i % 4 + 1, S = k * 1.24, C = { cor } })
				g.PrimaryPart = bloco("Asteroide", V3(k * 1.3, k, k * 1.1), c, cor, nil, { Sombra = false })
			end)
		end
		for i = 1, 38 do
			local l = rnd(0.8, 2)
			marcado("Estrela", function()
				local c = CF(rnd(-168, 168), rnd(6, 90), Z(rnd(1296, 1536)))
				malha("estrelinha", c * ANG(0.3, i, 0.2), { S = l * 0.34, C = { ESTRELA[i % 4 + 1] }, Longe = true })
				bloco("Estrela", V3(l, l, l), c * ANG(rad(35), rad(45), 0), ESTRELA[i % 4 + 1], NEON, { Sombra = false })
			end)
		end
		marcado("PortalFinal", function(g)
			local c = CF(0, 50, Z(1556))
			malha("portalfinal", c)
			for k = 0, 35 do
				local a = k / 36 * math.pi * 2
				bloco("Aro", V3(10, 9, 9), c * ANG(0, 0, a) * CF(0, 54, 0), if k % 2 == 0 then "#5A25A8" else "#6F34C8", nil, { Sombra = false })
				bloco("Runa", V3(5, 3, 9.6), c * ANG(0, 0, a) * CF(0, 54, 0), if k % 2 == 0 then "#FF9DE8" else "#5CF0FF", NEON, { Sombra = false })
			end
			local v = P.novo("Part", "Vortice", c * ANG(0, rad(90), 0), V3(1, 102, 102), "#8A3AF0", NEON, { Transp = 0.3, Sombra = false })
			v.Shape = Enum.PartType.Cylinder
			P.fica(v)
			g.PrimaryPart = v
		end)
		-- parede do fim do mundo
		P.degrau(-330, 330, Z(1640), Z(1566), -14, 128, { "#3A1786", "#2F1070", "#FF9AEA", "#E070FF" }, "S", { Passo = 24, Grama = 5, Aba = 2.4, Estilo = "cosmico", Longe = true, Pe = { S = 0 } })
	end)
end
