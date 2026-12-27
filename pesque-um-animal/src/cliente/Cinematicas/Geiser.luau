--!nonstrict
-- RARO · um círculo de runas azuis acende no mar, a água ferve e um gêiser lança o animal para o alto.
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local NEON = Enum.Material.Neon

return function(p)
	p:Ceu({
		Hora = 18.9, Ambiente = rgb(110, 134, 190), Externo = rgb(104, 134, 196), Brilho = 1.5, Ar = rgb(70, 140, 235), ArFundo = rgb(24, 56, 150),
		Densidade = 0.38, Nevoa = 2, Agua = rgb(16, 64, 160), Nuvens = 0.3, NuvemCor = rgb(120, 160, 230), Tinta = rgb(232, 242, 255), Contraste = 0.1,
	}, 0.3)
	p:Cam(V3(0, 9, 22), V3(0, 1.5, 0), 0.01, 64)
	p:Cam(V3(-6, 4.5, 23), V3(0, 4.5, 0), 0.9, 64, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local circulo = p:Circulo(V3(0, 0.3, 0), 10, p.Cor, p.Cor2)
	p:Escalar(circulo, 0.05, 1, 0.4)
	p:Girar(circulo, V3(0, 1.4, 0))
	p:Som("espada", { Tom = 0.9 })
	p:Som("nadar", { Tom = 0.7, Vol = 1.4 })
	p:Tremer(0.2, 0.9)
	for i = 1, 15 do -- fervura
		local a, r = i * 2.4, 1 + (i % 5) * 1.3
		local k = 0.8 + i % 3 * 0.5
		local b = p:Peca("gota", V3(k, 0.3, k), p:CF(math.sin(a) * r, 0.2, math.cos(a) * r) * ANG(0, i, 0), if i % 2 == 0 then "#FFFFFF" else p.Cor2, { Mat = NEON })
		p:Anima(b, 0.32, { Size = V3(0.5, 2.2 + i * 0.32, 0.5), CFrame = b.CFrame * CF(0, 1.4 + i * 0.16, 0), Transparency = 1 })
		p:Sumir(b, 0.34)
		p:Nota(i - 12, 0.4)
		p:Esperar(0.05)
	end

	-- erupção: três colunas de oito lados sobem prontas de dentro d'água
	local ALTO, BAIXO, H = 17, 5, 22
	local coluna, por = p:Grupo(p:CF(0, -1, 0))
	if not p:Vestir(coluna, "jato", { Sombra = false }) then
		p.Oito(por, 11, H, CF(0, -H / 2, 0), p.Cor, { Mat = NEON, Transp = 0.72 })
		p.Oito(por, 8, H, CF(0, -H / 2, 0), p.Cor2, { Mat = NEON, Transp = 0.45 })
		p.Oito(por, 4.6, H, CF(0, -H / 2, 0), "#FFFFFF", { Mat = NEON, Transp = 0.05 })
		p.Oito(por, 12.6, 0.7, CF(0, -0.35, 0), "#FFFFFF", { Transp = 0.1 })
		p.Oito(por, 10, 1.1, CF(0, -0.2, 0), "#DDF6FF")
	end
	local altura = Instance.new("NumberValue")
	altura.Value = -1
	altura.Parent = p.Pasta
	local espuma, fios = {}, {}
	for i = 1, 14 do
		espuma[i] = p:Peca("tufo", V3(2, 2, 2), p:CF(0, -5, 0), if i % 3 == 0 then "#BFE9FF" else "#FFFFFF")
	end
	for i = 1, 12 do
		fios[i] = p:Peca("gota", V3(0.55, 4, 0.55), p:CF(0, -9, 0), if i % 2 == 0 then "#FFFFFF" else p.Cor2, { Mat = NEON })
	end
	p:Sempre(function(_, t)
		local h = altura.Value
		coluna.CFrame = p:CF(0, h, 0) * ANG(0, t * 1.2, 0)
		for i, e in espuma do
			local a = i / #espuma * math.pi * 2 + (if i % 2 == 0 then t * 0.8 else -t)
			local s = 2.2 + math.sin(t * 9 + i * 1.7) * 0.7
			local r, y = 6.4, 0.3
			if i % 2 == 0 then
				r, y = 5.2, h - 0.5
			end
			e.Size = V3(s, s, s)
			e.CFrame = p:CF(math.sin(a) * r, y + math.sin(t * 8 + i) * 0.4, math.cos(a) * r) * ANG(t * 3 + i, i, 0)
		end
		for i, f in fios do
			local a = i / #fios * math.pi * 2 + t * 0.6
			local y = (t * 24 + i * 7.3) % math.max(h, 1)
			f.CFrame = p:CF(math.sin(a) * 6, y, math.cos(a) * 6)
		end
	end)
	p:Som("aguaGrande")
	p:Som("explosao", { Tom = 1.3, Vol = 0.7 })
	p:Tremer(1, 0.8)
	p:Clarao(p.Cor2, 0.35, 0.25)
	p:Rachaduras(V3(0, 0.25, 0), 9, 24, p.Cor2, { Larg = 0.8, Dura = 0.7 })
	p:Anima(altura, 0.4, { Value = ALTO }, Enum.EasingStyle.Back)
	p:Bicho(6.4)
	p.Vigor = 3
	p:Por(V3(0, -8, 0))
	p:Voar(V3(0, ALTO + p.Chao, 0), 0.4, Enum.EasingStyle.Back)
	p:Rodopio(3, 1.5)
	p:Cam(V3(7, 7, 28), V3(0, ALTO * 0.74, 0), 0.4, 74, Enum.EasingStyle.Back)
	local parar = p:Linhas("#FFFFFF", { N = 22, Forca = 0.5, Dura = 1 })
	p:Esperar(0.16)
	for i = 0, 4 do
		p:Anel(V3(0, 2 + i * 3.4, 0), 6, 15 - i, 0.75, if i % 2 == 0 then p.Cor else p.Cor2, { Larg = 0.9, N = 20 })
		p:Nota(i * 4 - 2, 0.7)
		p:Pedacos(V3(0, 5 + i * 3, 0), if p.Leve then 4 else 8, 11, 0.7, { "#FFFFFF", p.Cor2 }, { Forma = "bloco", Cai = 14, Tempo = 1 })
		p:Esperar(0.12)
	end
	parar()
	p:Esperar(0.3)

	-- a coluna baixa e vira um pedestal de água com fitas de luz
	p:Anima(altura, 0.6, { Value = BAIXO }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	p.PontoHeroi = V3(0, BAIXO + p.Chao, 0)
	p.Longe = 2.5
	p:Voar(p.PontoHeroi, 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	p:Cam(V3(-3, BAIXO + 6, 19), V3(0, BAIXO + 4, 0), 0.7, 60, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	p:Som("agua")
	p:Esperar(0.5)
	p.Vigor = 1.5
	local fitas = p:Fitas(V3(0, BAIXO + p.TamBicho * 0.7, -p.TamBicho * 1.7), 3, p.TamBicho * 1.25, p.TamBicho * 1.9, { p.Cor2, "#FFFFFF", p.Cor }, { Larg = 0.42, Malha = "fitas" })
	p:Escalar(fitas, 0.05, 1, 0.45)
	p:Anel(V3(0, 0.3, 0), 7, 20, 0.7, p.Cor2, { Larg = 1 })
	p:Subindo(12, 12, 16, { p.Cor2, "#FFFFFF" }, { Tam = 0.35, Tempo = 1.6 })
	p:Esperar(0.2)
end
