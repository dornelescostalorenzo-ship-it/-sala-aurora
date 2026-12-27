--!nonstrict
-- LENDÁRIO · um raio de sol abre as nuvens, sobe um pedestal de ouro e chovem moedas.
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local NEON = Enum.Material.Neon

return function(p)
	local O = V3(0, 0, 0)
	p:Barras()
	p:Ceu({
		Hora = 17.5, Ambiente = rgb(196, 160, 110), Externo = rgb(200, 164, 112), Brilho = 2.4, Ar = rgb(255, 214, 138), ArFundo = rgb(255, 150, 60),
		Densidade = 0.36, Nevoa = 2, Agua = rgb(206, 132, 34), Nuvens = 0.9, NuvemCor = rgb(255, 206, 130), Tinta = rgb(255, 243, 214), Saturacao = 0.2,
	}, 0.8)
	p:Cam(V3(0, 2.5, 30), V3(0, 24, -6), 0.8, 70, Enum.EasingStyle.Sine)
	p:Som("batida", { Tom = 0.7 })
	p:Esperar(0.75)

	-- o feixe desce do céu
	local alto = 110
	local function feixe(r, cor, tr)
		local f = p:Peca("cil", V3(r * 2, 1, r * 2), p:CF(0, alto, 0), cor, { Mat = NEON, Transp = tr })
		p:Anima(f, 0.4, { Size = V3(alto, r * 2, r * 2), CFrame = p:CF(0, alto / 2, 0) * ANG(0, 0, rad(90)) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		return f
	end
	local fino, medio = feixe(0.5, "#FFFFFF", 0), feixe(1.1, p.Cor2, 0.45)
	p:Som("espada", { Tom = 0.6 })
	p:Esperar(0.2)
	p:Cam(V3(0, 5, 31), V3(0, 7, 0), 0.75, 64, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	p:Esperar(0.2)
	p:Clarao("#FFF3C0", 0.5, 0.15)
	p:Tremer(0.9, 0.6)
	p:Som("explosao", { Tom = 0.8 })
	p:Som("aguaGrande", { Vol = 0.6 })
	p:Anel(O, 1, 18, 0.8, p.Cor2, { Larg = 1.2, N = 28 })
	p:Anel(V3(0, 0.6, 0), 1, 11, 0.6, "#FFFFFF", { Larg = 0.8, N = 24 })
	p:Anima(fino, 0.5, { Size = V3(alto, 4.4, 4.4), Transparency = 0.35 }, Enum.EasingStyle.Back)
	p:Anima(medio, 0.5, { Size = V3(alto, 13, 13), Transparency = 0.74 }, Enum.EasingStyle.Back)

	-- pedestal de mármore e ouro sobe com a silhueta em cima
	local pedestal, por = p:Grupo(p:CF(0, -9, 0))
	-- { diâmetro, altura, y, cor, é de ouro? }
	for _, d in { { 13.6, 1.6, -2.2, "#FFFFFF" }, { 12.4, 0.6, -1.1, "#FFC93B", true }, { 11, 3, 0.7, "#FFF6E0" }, { 12, 0.7, 2.55, "#FFC93B", true }, { 13, 0.7, 3.25, "#FFE58A" } } do
		por("cil", V3(d[1], d[2], d[1]), CF(0, d[3], 0), d[4], { Mat = if d[5] then Enum.Material.Metal else nil, Reflexo = if d[5] then 0.15 else 0 })
	end
	for i = 0, 9 do
		por("cil", V3(1.1, 3.1, 1.1), ANG(0, rad(i * 36), 0) * CF(0, 0.7, -5.4), "#FFE9B0")
	end
	p:Bicho(5.8, true)
	p:Prender(pedestal, 3.6)
	p:Anima(pedestal, 1.15, { CFrame = p:CF(0, 1.4, 0) }, Enum.EasingStyle.Quart)
	local NOTAS = { 0, 4, 7, 12, 16, 19, 24, 28 }
	local moeda = 0
	local function chuva(n: number)
		for _ = 1, n do
			moeda += 1
			local a = moeda * 2.4
			local r = 5 + moeda % 7 * 1.6
			local c = p:Peca("cil", V3(1.5, 0.3, 1.5), p:CF(math.sin(a) * r, 26 + moeda % 5 * 3, math.cos(a) * r * 0.8), if moeda % 3 == 0 then "#FFE27A" else "#FFC021", { Mat = Enum.Material.Metal, Reflexo = 0.2 })
			p:Anima(c, 1.1, { CFrame = p:CF(math.sin(a) * r, -0.5, math.cos(a) * r * 0.8) * ANG(a * 6, a, 9) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			p:Sumir(c, 1.12)
		end
	end
	for _, n in NOTAS do
		p:Nota(n, 0.8)
		chuva(4)
		p:Esperar(0.13)
	end
	p:Esperar(0.12)

	-- revelação
	p:Clarao("#FFFFFF", 0.7, 0)
	p:Som("vitoria")
	p:Tremer(0.7, 0.5)
	p:Bicho(5.8)
	p:Prender(pedestal, 3.6)
	p.Vigor = 2
	local sol = p:Raios(p:CF(0, 9.5, -9), 18, 30, p.Cor, p.Cor2, 0.3)
	p:Escalar(sol, 0.05, 1, 0.7, Enum.EasingStyle.Back)
	p:Girar(sol, V3(0, 0, 0.35))
	p:Anel(V3(0, 9, -6), 3, 22, 0.9, "#FFFFFF", { Giro = ANG(rad(90), 0, 0), N = 34, Larg = 0.9 })
	p:Rodopio(1, 1.1)
	p:Cam(V3(-7, 7, 27), V3(0, 9, 0), 0.1, 60)
	p:Titulo({ Y = 0.17 })
	for _ = 1, 9 do
		chuva(5)
		p:Som("moeda", { Vol = 0.5, Varia = 0.4 })
		p:Esperar(0.12)
	end
	p:Sempre(function(dt)
		if math.random() < dt * 9 then
			chuva(1)
		end
	end)
	p:Esperar(0.35)
end
