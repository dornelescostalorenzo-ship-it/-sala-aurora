--!nonstrict
--[[
	As oito bases. Cada lote tem 62 de frente por 90 de fundo:
	  à esquerda, o cercado (cerca em X, portão com placa, cofre, vagas);
	  à direita, fora da cerca, o LOCAL DE TREINO com a placa de melhoria e o celeirinho.
	L(u, y, d): u = para o lado, d = para o fundo do lote (0 é a beira da avenida).
]]
local roblox = require("@lune/roblox")
local P = require("./pecas")
local CFrame, Enum = roblox.CFrame, roblox.Enum
local V3, CF, ANG, rad = roblox.Vector3.new, CFrame.new, CFrame.Angles, math.rad
local bloco, cil, dentro, grupo, tom, hex = P.bloco, P.cil, P.dentro, P.grupo, P.tom, P.hex
local NEON = Enum.Material.Neon
local M = Enum.Material
local malha, marcado = P.malha, P.marcado

local CORES = { "#F2503F", "#3F8CFF", "#FFC02E", "#9B5CFF", "#3CCB6C", "#FF7AB8", "#FF8A2B", "#22C3C9" }

return function(D)
	local pasta = grupo("Bases", "Folder")

	-- placa azul-marinho de melhoria, com botão de preço (o cliente escreve os valores)
	local function quadro(cf, titulo, tinta)
		return dentro(grupo("Quadro"), function(g)
			marcado("Moldura", function()
				malha("moldura", cf * ANG(0, math.pi, 0), { P = { 9.4, 6.8, 4 }, T = tinta })
				bloco("Haste", V3(0.9, 5, 0.9), cf * CF(0, 2.5, 0.3), "#3A4468")
				bloco("Borda", V3(10.4, 7.8, 0.5), cf * CF(0, 7.4, -0.2), "#0E1230", nil, { Sombra = false })
			end)
			local q = bloco("Tela", V3(9.4, 6.8, 0.7), cf * CF(0, 7.4, 0), "#1C2347")
			P.texto(q, "Back", {
				{ Nome = "Titulo", T = titulo, H = 0.24, Y = 0.17, Cor = "#FFFFFF" },
				{ Nome = "Nivel", T = "Nível 1", H = 0.22, Y = 0.43, Cor = "#7FE3FF" },
				{ Nome = "Preco", T = "...", H = 0.34, Y = 0.76, W = 0.86, Fundo = "#3FCB3A" },
			}, { Ppe = 40 })
			g.PrimaryPart = q
		end)
	end

	local function base(n, lado, zc)
		local cor = CORES[n]
		local origem = CFrame.lookAt(V3(20 * lado, 0, zc), V3(200 * lado, 0, zc))
		local function L(u, y, d)
			return origem * CF(u, y, -d)
		end
		local function Q(u, y, d)
			return L(u, y, d).Position
		end
		local GX = -9.5 -- centro do cercado e do portão
		local E, R, F, T = -30, 11, 7, 88.4 -- esquerda, direita, frente e fundo do cercado
		local g = grupo("Base" .. n, "Model", pasta)
		g:SetAttribute("Numero", n)
		g:SetAttribute("Cor", hex(cor))
		dentro(g, function()
			local nucleo = P.parede("Nucleo", V3(1, 1, 1), origem)
			nucleo.CanCollide, nucleo.CanQuery = false, false
			g.PrimaryPart = nucleo

			-- cercado
			bloco("Curral", V3(R - E, 0.3, T - F), L(GX, 0.02, (F + T) / 2), "#93E650", M.Grass, { Sombra = false })
			dentro(grupo("Cercas", "Folder"), function()
				P.cercaX(Q(E, 0, F), Q(E, 0, T), 6)
				P.cercaX(Q(R, 0, F), Q(R, 0, T), 6)
				P.cercaX(Q(E, 0, T), Q(R, 0, T), 3, nil, nil, { SemPonta = true })
				P.cercaX(Q(E, 0, F), Q(GX - 8, 0, F), 1, nil, nil, { SemPonta = true })
				P.cercaX(Q(GX + 8, 0, F), Q(R, 0, F), 1, nil, nil, { SemPonta = true })
			end)
			P.parede("Muro", V3(1.4, 40, T - F), L(E, 20, (F + T) / 2))
			P.parede("Muro", V3(1.4, 40, T - F), L(R, 20, (F + T) / 2))
			P.parede("Muro", V3(R - E, 40, 1.4), L(GX, 20, T))
			P.parede("Muro", V3(12.5, 40, 1.4), L(E + 6.25, 20, F))
			P.parede("Muro", V3(12.5, 40, 1.4), L(R - 6.25, 20, F))

			-- capim nos cantos do cercado
			for i = 0, 11 do
				local lado2 = if i % 2 == 0 then E + 1.8 else R - 1.8
				local q = Q(lado2 + P.rnd(-0.6, 0.6), 0, 12 + i * 6.6)
				P.capim(q.X, 0.1, q.Z, P.rnd(0.8, 1.3))
			end

			-- portal com o nome do dono
			marcado("Portal", function()
			malha("portal", L(GX, 0, F), { T = cor })
			for _, s in { -1, 1 } do
				bloco("PilarBase", V3(3.4, 1.8, 3.4), L(GX + 8.6 * s, 0.9, F), "#5C3A2C")
				bloco("Pilar", V3(2.2, 13, 2.2), L(GX + 8.6 * s, 6.5, F), "#8A5530", nil, { Colide = true })
				bloco("Faixa", V3(2.5, 1.4, 2.5), L(GX + 8.6 * s, 4, F), cor, nil, { Sombra = false })
				bloco("PilarTopo", V3(3, 1.4, 3), L(GX + 8.6 * s, 13.6, F), cor)
				bloco("PilarTopo", V3(1.7, 1.2, 1.7), L(GX + 8.6 * s, 14.8, F), "#FFD84A", nil, { Sombra = false })
			end
			bloco("PlacaBorda", V3(18.6, 6.4, 0.6), L(GX, 10.6, F), cor, nil, { Sombra = false })
			end)
			local placa = bloco("Placa", V3(17.4, 5.2, 0.9), L(GX, 10.6, F), "#3A2418", M.WoodPlanks)
			for _, face in { "Front", "Back" } do
				P.texto(placa, face, {
					{ Nome = "Dono", T = "BASE LIVRE", H = 0.52, Y = 0.33 },
					{ Nome = "Renda", T = "esperando fazendeiro", H = 0.34, Y = 0.77, Cor = "#7DFF5A" },
				}, { Nome = face, Ppe = 32 })
			end
			local campo = bloco("CampoDeForca", V3(15, 13, 0.8), L(GX, 6.5, F), "#5CD6FF", Enum.Material.ForceField, { Transp = 1, Sombra = false })
			campo.CanCollide = false

			-- vagas: 5 colunas x 6 fileiras, liberadas conforme o nível do cercado
			local vagas = grupo("Vagas", "Folder")
			for fila = 1, 6 do
				for col = 1, 5 do
					local i = (fila - 1) * 5 + col
					local cf = L(GX + (col - 3) * 7.9, 0.2, 27.4 + (fila - 1) * 11.4)
					local v = bloco("Vaga" .. i, V3(6.4, 0.36, 6.4), cf * CF(0, 0.14, 0), "#F7E3A8", nil, { Pai = vagas, Sombra = false })
					v:SetAttribute("Indice", i)
					malha("vaga", cf * CF(0, -0.1, 0) * ANG(0, math.pi / 2 * P.variante(4), 0), { V = P.variante(2), Em = v })
					bloco("Borda", V3(7.2, 0.36, 7.2), cf, "#C98A4B", nil, { Pai = v, Sombra = false })
				end
			end

			-- cofre: pise para receber (o monte de dinheiro é desenhado pelo cliente)
			local cofre = cil("Cofre", 9, 0.4, L(-23.6, 0.3, 14.6), "#7DFF5A", nil, { Sombra = false, Transp = 0.45 })
			cofre:SetAttribute("Raio", 5)
			local cp = L(-23.6, 0.34, 14.6).Position
			P.anel(cp.X, cp.Y, cp.Z, 4.9, "#4CFF3A", 16)
			-- melhoria do cercado
			local mc = cil("MelhoriaCercado", 6, 0.4, L(5.4, 0.3, 14.4), "#7FD8FF", nil, { Sombra = false, Transp = 0.45 })
			mc:SetAttribute("Raio", 3.6)
			local mp = L(5.4, 0.34, 14.4).Position
			P.anel(mp.X, mp.Y, mp.Z, 3.4, "#38C8FF", 14)
			quadro(L(5.4, 0, 19.6), "Mais vagas", "#38B6FF").Name = "QuadroCercado"
			-- tranca
			dentro(grupo("Tranca"), function(t)
				local b = cil("Botao", 2, 0.8, L(0.6, 4, 9.6), "#FF3B30", NEON, { Sombra = false })
				marcado("Pe", function()
					malha("tranca", L(0.6, 0, 9.6))
					bloco("Pedestal", V3(2.8, 3.6, 2.8), L(0.6, 1.8, 9.6), "#4A526A", nil, { Colide = true })
					bloco("Faixa", V3(3, 0.7, 3), L(0.6, 3, 9.6), "#FFD34D", nil, { Sombra = false })
				end)
				t.PrimaryPart = b
			end)

			-- LOCAL DE TREINO: ao lado do cercado, aberto para a avenida
			dentro(grupo("Treino"), function(t)
				local x = 21.8
				marcado("PisoDeTreino", function()
				malha("pisotreino", L(x, 0.2, 20.6), { T = cor })
				bloco("PisoBorda", V3(18.4, 0.7, 41), L(x, 0.2, 20.6), "#5A6480", nil, { Sombra = false })
				bloco("Piso", V3(16.8, 0.8, 39.4), L(x, 0.22, 20.6), "#C9CFDC", nil, { Sombra = false })
				for i = 0, 2 do
					for j = 0, 6 do
						if (i + j) % 2 == 0 then
							bloco("PisoXadrez", V3(5.6, 0.82, 5.63), L(x - 5.6 + i * 5.6, 0.23, 3.7 + j * 5.63), "#B4BCCD", nil, { Sombra = false })
						end
					end
				end
				bloco("Tapete", V3(12, 0.3, 17), L(x, 0.6, 26.4), cor, nil, { Sombra = false })
				bloco("Tapete", V3(10.4, 0.32, 15.4), L(x, 0.61, 26.4), "#FFF6E0", nil, { Sombra = false })
				end)
				local zona = P.parede("Zona", V3(17, 16, 22), L(x, 8, 26))
				zona.CanCollide, zona.CanQuery = false, false
				local ancora = P.parede("Ancora", V3(1, 1, 1), L(x, 0.72, 26.6))
				ancora.CanCollide, ancora.CanQuery = false, false
				t.PrimaryPart = ancora
				-- letreiro ao fundo
				marcado("Moldura", function()
				malha("moldura", L(x, 0.4, 39.8) * ANG(0, math.pi, 0), { P = { 15.4, 5.6, 7 }, T = cor })
				for _, s in { -7.6, 7.6 } do
					bloco("Poste", V3(1.2, 13, 1.2), L(x + s, 6.5, 40), "#3A4468")
					bloco("PosteTopo", V3(1.8, 1, 1.8), L(x + s, 13.4, 40), "#FFD84A", nil, { Sombra = false })
				end
				bloco("LetreiroBorda", V3(16.6, 6.8, 0.5), L(x, 10.2, 40.2), cor, nil, { Sombra = false })
				end)
				local letreiro = bloco("Letreiro", V3(15.4, 5.6, 0.8), L(x, 10.2, 40), "#1C2347")
				P.texto(letreiro, "Back", {
					{ Nome = "Titulo", T = "LOCAL DE TREINO", H = 0.34, Y = 0.22, Cor = "#FFD84A" },
					{ Nome = "Nivel", T = "Fardo de Feno · Nv. 1", H = 0.27, Y = 0.55 },
					{ Nome = "Ganho", T = "+1 força/s", H = 0.27, Y = 0.83, Cor = "#7DFF5A" },
				}, { Ppe = 34 })
				local mt = cil("MelhoriaTreino", 6, 0.4, L(x - 3.4, 0.7, 7), "#7DFF5A", nil, { Sombra = false, Transp = 0.4 })
				mt:SetAttribute("Raio", 4)
				local tp = L(x - 3.4, 0.74, 7).Position
				P.anel(tp.X, tp.Y, tp.Z, 3.4, "#4CFF3A", 14)
				quadro(L(x + 4.4, 0.4, 10.4) * ANG(0, rad(-14), 0), "Melhoria", "#4CD93A").Name = "QuadroTreino"
			end)

			-- celeirinho do dono
			dentro(grupo("Casa"), function()
				local x, d = 21.8, 66
				marcado("Celeirinho", function()
				malha("casa", L(x, 0, d) * ANG(0, math.pi, 0), { T = cor })
				local parede, parede2 = "#E5533D", "#D24430"
				bloco("Alicerce", V3(16.4, 1.2, 21), L(x, 0.6, d), "#A9A2B4", nil, { Colide = true })
				bloco("Paredes", V3(14.4, 9, 19), L(x, 5.7, d), parede, nil, { Colide = true })
				for i = -2, 2 do
					if i ~= 0 then
						bloco("Tabua", V3(1.5, 9, 0.4), L(x + i * 2.9, 5.7, d - 9.5), parede2, nil, { Sombra = false })
					end
				end
				bloco("Frontao", V3(10.4, 3, 18.8), L(x, 11.6, d), parede)
				bloco("Frontao", V3(5.4, 2.4, 18.8), L(x, 14, d), parede2)
				for _, s in { -1, 1 } do
					bloco("Quina", V3(1.2, 9.2, 1.2), L(x + 7 * s, 5.8, d - 9.4), "#FFFFFF")
					bloco("Telhado", V3(6.4, 1, 22), L(x + 6.5 * s, 11.7, d) * ANG(0, 0, rad(-52 * s)), cor)
					bloco("Telhado", V3(6.4, 1, 22), L(x + 2.8 * s, 15, d) * ANG(0, 0, rad(-30 * s)), tom(cor, -0.1))
					bloco("PortaX", V3(0.6, 7.4, 0.4), L(x, 4.6, d - 9.95) * ANG(0, 0, rad(32 * s)), "#FFFFFF", nil, { Sombra = false })
				end
				bloco("Porta", V3(5, 6.8, 0.6), L(x, 4.6, d - 9.6), "#B23524")
				bloco("Batente", V3(6, 7.6, 0.4), L(x, 5, d - 9.55), "#FFFFFF")
				bloco("Sotao", V3(3, 2.6, 0.5), L(x, 12, d - 9.5), "#5E3A34")
				bloco("SotaoM", V3(4, 3.6, 0.4), L(x, 12, d - 9.45), "#FFFFFF")
				end)
				local fp = Q(x - 5.4, 0, d - 14)
				P.feno(fp.X, 0, fp.Z, 0.3, 0.8)
				local bp = Q(x + 5.6, 0, d - 13)
				P.barril(bp.X, 0, bp.Z, 0.8)
			end)

			-- ponto de nascimento
			local sp = roblox.Instance.new("SpawnLocation")
			sp.Name = "Nascimento"
			sp.Size = V3(6, 0.4, 6)
			sp.CFrame = L(GX, 0.24, 13) * ANG(0, math.pi, 0)
			sp.Anchored, sp.CanCollide, sp.CanTouch, sp.CanQuery = true, false, false, false
			sp.Transparency = 1
			sp.Neutral = true
			sp.Enabled = true
			sp.Duration = 0
			sp.Parent = g
		end)
	end

	for i, z in D.ZS do
		base(i * 2 - 1, -1, z)
		base(i * 2, 1, z)
	end
end
