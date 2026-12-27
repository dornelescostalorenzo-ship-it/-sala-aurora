--!nonstrict
-- MÍTICO · céu em chamas, um meteoro cai no mar, a rocha pulsa como um ovo e explode.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Peca = require(ReplicatedStorage:WaitForChild("Compartilhado").Peca)
local Camera = require(script.Parent.Parent.Camera)

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local NEON = Enum.Material.Neon

return function(p)
	p:Barras()
	p:Ceu({
		Hora = 18, Ambiente = rgb(160, 92, 80), Externo = rgb(168, 92, 76), Brilho = 1.7, Ar = rgb(255, 104, 64), ArFundo = rgb(150, 18, 18),
		Densidade = 0.4, Nevoa = 2.5, Agua = rgb(128, 26, 20), Nuvens = 0.95, NuvemCor = rgb(150, 52, 42), Tinta = rgb(255, 228, 216), Contraste = 0.12,
	}, 0.6)
	p:Cam(V3(-8, 3.5, 31), V3(22, 44, -70), 0.7, 74, Enum.EasingStyle.Sine)
	p:Som("batida")
	p:Esperar(0.35)
	p:Som("batida", { Tom = 0.8 })
	p:Esperar(0.35)

	-- a queda
	local de = V3(80, 128, -200)
	local queda = CFrame.lookAt(p.S + de, p.S)
	local meteoro, por = p:Grupo(queda)
	por("elip", V3(9.5, 8.6, 9.5), CF(), "#3B1C17")
	for i = 1, 7 do
		por("elip", V3(4.6, 4.2, 4.2), ANG(i * 1.9, i * 2.7, i) * CF(0, 0, -3.1), if i % 2 == 0 then "#4C2720" else "#2C1512")
		por("bloco", V3(0.6, 4.4, 0.6), ANG(i * 1.3, i * 2.1, i * 0.7) * CF(0, 0, -4.7), if i % 2 == 0 then "#FFB02E" else "#FF5A1F", { Mat = NEON })
	end
	por("bola", V3(12.5, 12.5, 12.5), CF(0, 0, 0.6), "#FF7A24", { Mat = NEON, Transp = 0.62 })
	for i = 1, 9 do
		local k = 11.5 - i * 1.05
		por("bola", V3(k, k, k), CF(math.sin(i * 2) * 0.7, math.cos(i * 2.6) * 0.7, 2 + i * 4.3), if i < 3 then "#FFE27A" elseif i < 6 then "#FF8A2B" else "#D8301C", { Mat = NEON, Transp = 0.3 + i * 0.065 })
	end
	Peca.Particulas(meteoro, "fire_main", { Cor = "#FFD25A", Cor2 = "#FF3B1A", Taxa = 70, Vida = 0.9, Vel = 9, Tam = 11, Luz = 1, Fim = 0.2 })
	Peca.Particulas(meteoro, "smoke_main", { Cor = "#5A2A24", Cor2 = "#1E1010", Taxa = 34, Vida = 1.6, Vel = 6, Tam = 15, Transp = 0.35, Fim = 1.5 })
	Peca.Luz(meteoro, "#FF7A24", 60, 4)
	p:Anima(meteoro, 1.55, { CFrame = CF(p.S) * queda.Rotation }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local olho = p.S + V3(-8, 4, 32)
	Camera.Seguir(function()
		return CFrame.lookAt(olho, meteoro.Position:Lerp(p.S + V3(0, 6, 0), 0.25))
	end, 9, 66)
	p:Som("grave", { Tom = 0.8, Dura = 3 })
	for i = 1, 10 do
		p:Tremer(0.08 + i * 0.07, 0.3)
		if i % 3 == 0 then
			p:Som("explosao", { Tom = 0.5 + i * 0.05, Vol = 0.2 + i * 0.05 })
		end
		p:Esperar(0.15)
	end
	p:Esperar(0.05)

	-- impacto
	meteoro.Parent:Destroy()
	p:Clarao("#FFFFFF", 0.9, 0)
	p:Tremer(2.2, 1.3)
	p:Som("explosao", { Tom = 0.8, Vol = 1.2 })
	p:Som("grave", { Vol = 1.2 })
	p:Som("aguaGrande")
	p:Cam(V3(-10, 9, 40), V3(0, 9, 0), 0.25, 76)
	for i = 0, 2 do
		p:Anel(V3(0, 0.3 + i * 0.4, 0), 2, 30 + i * 14, 0.9 + i * 0.25, ({ "#FFFFFF", "#FFB02E", "#FF4A1F" })[i + 1], { Larg = 2.2 - i * 0.4, N = 36, Estilo = Enum.EasingStyle.Quart })
	end
	for i = 0, 19 do
		local a = i / 20 * math.pi * 2
		local b = V3(math.sin(a) * (11 + i % 3 * 2.5), 0, math.cos(a) * (9 + i % 2 * 3))
		if b.Z < 9 then
			local alto = 11 + (i * 7 % 9)
			local c = p:Coluna(b, 1.7, 0.3, if i % 3 == 0 then "#FFD9C2" elseif i % 3 == 1 then "#FF9C6B" else "#FFFFFF", { Transp = 0.12 })
			p:Crescer(c, b, 1.9, alto, 0.34)
			p:Crescer(c, b, 2.6, 0.2, 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0.36)
			p:Sumir(c, 1)
		end
	end
	p:Pedacos(V3(0, 2, 0), 22, 22, 1.7, { "#3B1C17", "#FF7A24", "#5A2F27", "#FFC24A" }, { Forma = "bloco", Tempo = 1.3 })
	p:Estouro(V3(0, 3, 0), "smoke_main", 40, { Cor = "#8A4A3C", Cor2 = "#2A1614", Vida = 1.8, Vel = 16, Tam = 14, Transp = 0.3, Fim = 1.4 })

	-- a rocha rachada fica pulsando
	local rocha, ro = p:Grupo(p:CF(0, -8, 0))
	ro("elip", V3(12, 13, 11.4), CF(0, 5, 0), "#35191A")
	for i = 0, 9 do
		ro("elip", V3(6, 5.6, 5.6), CF(0, 5, 0) * ANG(i * 1.7, i * 2.4, i) * CF(0, 0, -3.8), if i % 2 == 0 then "#472224" else "#2A1315")
	end
	local fendas = {}
	for i = 0, 15 do
		local g = CF(0, 5, 0) * ANG(0, rad(i * 47), 0) * ANG(rad(-46 + i % 5 * 23), 0, 0) * CF(0, 0, -6.35) * ANG(0, 0, rad(i * 61))
		table.insert(fendas, ro("bloco", V3(0.5, 3.6, 0.5), g, if i % 3 == 0 then "#FFE27A" else "#FF6A24", { Mat = NEON }))
	end
	local lava, chao = p:Grupo(p:CF(0, 0.1, 0))
	chao("cil", V3(26, 0.5, 26), CF(), "#2A1315")
	chao("cil", V3(20, 0.7, 20), CF(), "#3B1C17")
	for i = 0, 11 do
		chao("bloco", V3(0.7, 0.8, 8 + i % 3 * 2), ANG(0, rad(i * 30), 0) * CF(0, 0.02, -7), if i % 2 == 0 then "#FF6A24" else "#FFB02E", { Mat = NEON })
	end
	p:Escalar(lava, 0.05, 1, 0.5)
	p:Anima(rocha, 0.55, { CFrame = p:CF(0, 0.4, 0) }, Enum.EasingStyle.Back)
	p:Esperar(0.5)
	p:Cam(V3(-5, 6, 27), V3(0, 6, 0), 1.7, 58, Enum.EasingStyle.Sine)
	for i = 1, 3 do
		p:Escalar(rocha, 1 + i * 0.05, 1, 0.3, Enum.EasingStyle.Quad)
		p:Som("batida", { Tom = 0.9 + i * 0.12, Vol = 1.2 })
		p:Nota(i * 3 - 12, 0.8)
		p:Tremer(0.25 * i, 0.25)
		p:Clarao("#FF6A24", 0.3, 0.86 - i * 0.1)
		p:Anel(V3(0, 0.6, 0), 6, 14 + i * 3, 0.5, "#FFB02E", { Larg = 0.8 })
		for j = 1, i * 2 do -- luz escapando pelas rachaduras
			local a = j * 2.4 + i
			local dir = V3(math.sin(a), 0.35 + (j % 3) * 0.3, math.cos(a) * 0.7).Unit
			local f = p:Peca("bloco", V3(0.4, 0.4, 1), CFrame.lookAt(p:P(0, 6, 0), p:P(0, 6, 0) + dir), "#FFE27A", { Mat = NEON, Transp = 0.25 })
			p:Anima(f, 0.5, { Size = V3(1.5, 1.5, 26), CFrame = f.CFrame * CF(0, 0, -13), Transparency = 1 }, Enum.EasingStyle.Quad)
			p:Sumir(f, 0.5)
		end
		p:Esperar(0.42 - i * 0.06)
	end

	-- nasce
	rocha.Parent:Destroy()
	p:Clarao("#FFF0D0", 0.6, 0)
	p:Tremer(1.6, 0.8)
	p:Som("explosao")
	p:Som("vitoria", { Tom = 0.8 })
	p:Explodir(V3(0, 6, 0), 6, { "#FFE27A", "#FF6A24", "#3B1C17", "#472224" }, { N = 26, Tempo = 1.2 })
	p:Bicho(6.4)
	p:Por(V3(0, p.Chao + 0.5, 0))
	p.PontoHeroi = V3(0, p.Chao + 0.5, 0)
	p.Vigor = 2.6
	p:Rodopio(1, 0.9)
	for i = 0, 8 do
		local a = rad(i * 40 + 20)
		local pos = V3(math.sin(a) * 11.5, 0.4, math.cos(a) * 11.5)
		if pos.Z < 9 then
			local pedra = p:Peca("elip", V3(3.4, 2.6, 3), CF(p.S + pos) * ANG(0, i, 0), "#2A1315")
			Peca.Particulas(pedra, "fire_main", { Cor = "#FFD25A", Cor2 = "#FF3B1A", Taxa = 16, Vida = 0.9, Vel = 7, Tam = 4.5, Luz = 1, Abre = 14 })
			local chama = p:Peca("elip", V3(2, 5, 2), CF(p.S + pos + V3(0, 2.4, 0)), "#FF8A2B", { Transp = 0.25 })
			local miolo = p:Peca("elip", V3(1.1, 3.2, 1.1), CF(p.S + pos + V3(0, 1.9, 0)), "#FFE27A", { Transp = 0.1 })
			p:Sempre(function(_, t)
				local s = 1 + math.sin(t * 13 + i * 2) * 0.16
				chama.Size = V3(2 / s, 5 * s, 2 / s)
				miolo.Size = V3(1.1, 3.2 * s, 1.1)
			end)
		end
	end
	local brasa = 0
	p:Sempre(function(dt)
		brasa += dt * 14
		while brasa > 1 do
			brasa -= 1
			local a, r = math.random() * 6.28, 4 + math.random() * 12
			local b = p:Peca("bloco", V3(0.3, 0.3, 0.3), p:CF(math.sin(a) * r, 0.5, math.cos(a) * r), if math.random() < 0.5 then "#FFB02E" else "#FF4A1F", { Mat = NEON })
			p:Anima(b, 1.6, { CFrame = p:CF(math.sin(a + 0.6) * r, 13 + math.random() * 8, math.cos(a + 0.6) * r) * ANG(3, 4, 2), Transparency = 1 }, Enum.EasingStyle.Linear)
			p:Sumir(b, 1.62)
		end
	end)
	p:Titulo({ Y = 0.17 })
	p:Esperar(1)
end
