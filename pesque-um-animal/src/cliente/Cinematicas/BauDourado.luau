--!nonstrict
-- LENDÁRIO · um raio de sol fura as nuvens e ergue do mar um baú gigante, que treme, abre e jorra moedas.
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local NEON = Enum.Material.Neon

local W, H, D = 15.5, 6.4, 10
local MADEIRA, MADEIRA2, OURO, OURO2, SOMBRA = "#8E4A1E", "#A9602B", "#FFC21F", "#FFE27A", "#E09512"

return function(p)
	p:Barras()
	p:Ceu({
		Hora = 17.5, Ambiente = rgb(196, 160, 110), Externo = rgb(200, 164, 112), Brilho = 2.4, Ar = rgb(255, 214, 138), ArFundo = rgb(255, 150, 60),
		Densidade = 0.42, Nevoa = 2.2, Agua = rgb(214, 138, 36), Nuvens = 0.9, NuvemCor = rgb(255, 206, 130), Tinta = rgb(255, 245, 222), Saturacao = 0.2,
	}, 0.5)
	p:Cam(V3(0, 2.5, 28), V3(0, 22, -8), 0.55, 72, Enum.EasingStyle.Sine)
	p:Som("batida", { Tom = 0.7 })
	p:Esperar(0.42)

	-- o raio de sol desce
	local feixe = p:Feixe(V3(0, 0, 0), 7.5, p.Cor, p.Cor2, 0.3, 110)
	p:Som("espada", { Tom = 0.6 })
	p:Cam(V3(-5, 4, 30), V3(0, 6, 0), 0.6, 64, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	p:Esperar(0.3)
	p:Clarao("#FFF3C0", 0.5, 0.15)
	p:Tremer(0.9, 1.2)
	p:Som("explosao", { Tom = 0.8 })
	p:Som("aguaGrande", { Vol = 0.7 })
	p:Anel(V3(0, 0.2, 0), 1, 24, 0.8, p.Cor2, { Larg = 1.4, N = 28 })
	p:Rachaduras(V3(0, 0.3, 0), 11, 28, p.Cor2, { Larg = 1, Dura = 1.3 })
	p:Pedacos(V3(0, 0, 0), if p.Leve then 12 else 24, 17, 1.3, { "#FFF1C4", "#FFFFFF", "#FFD66B" }, { Forma = "bloco", Tempo = 1.1 })

	-- o baú
	local bau, por = p:Grupo(p:CF(0, -17, 0))
	if not p:Vestir(bau, "bau") then
		for i = 0, 3 do
			por("bloco", V3(W - 0.5, H / 4 - 0.14, D - 0.5), CF(0, H / 8 + i * H / 4, 0), if i % 2 == 0 then MADEIRA else MADEIRA2)
		end
		por("bloco", V3(W - 0.8, H - 0.4, D - 0.8), CF(0, H / 2, 0), "#5A2C10")
		for _, x in { -1, 1 } do
			for _, z in { -1, 1 } do
				por("bloco", V3(2, H + 0.3, 2), CF(x * (W / 2 - 0.7), H / 2, z * (D / 2 - 0.7)), OURO)
				por("bloco", V3(2.6, 1.6, 2.6), CF(x * (W / 2 - 0.7), 0.7, z * (D / 2 - 0.7)), SOMBRA)
			end
		end
		por("bloco", V3(W + 0.5, 0.9, 1.1), CF(0, H, D / 2 - 0.2), OURO)
		por("bloco", V3(W + 0.5, 0.9, 1.1), CF(0, H, -D / 2 + 0.2), OURO)
		por("bloco", V3(1.1, 0.9, D), CF(W / 2 - 0.2, H, 0), OURO)
		por("bloco", V3(1.1, 0.9, D), CF(-W / 2 + 0.2, H, 0), OURO)
		-- monte de moedas
		por("bloco", V3(W - 2, 1.2, D - 2), CF(0, H - 0.1, 0), SOMBRA)
		por("bloco", V3(W - 4.5, 1.2, D - 3.4), CF(0, H + 0.6, 0) * ANG(0, 0.1, 0), OURO)
		for i = 1, 16 do
			local a = i * 2.4
			local r = 1.4 + (i * 5 % 7) * 0.72
			local x, z = math.sin(a) * r * 1.25, math.cos(a) * r * 0.75
			por("cil", V3(2, 0.4, 2), CF(x, H + 1.5 - r * 0.16, z) * ANG(math.sin(i * 3) * 0.6, i, math.cos(i * 5) * 0.6), if i % 3 == 0 then OURO2 elseif i % 3 == 1 then OURO else "#FFD449")
		end
	end
	-- tampa abaulada, presa na dobradiça de trás
	local tampa, tp = p:Grupo(bau.CFrame)
	if not p:Vestir(tampa, "tampa") then
		for i, d in { { 1.7, 1, 0 }, { 1.4, 0.84, 1.45 }, { 1.1, 0.54, 2.5 } } do
			tp("bloco", V3(W - 0.4, d[1], (D - 0.3) * d[2]), CF(0, 0.45 + d[1] / 2 + d[3], D / 2), if i % 2 == 0 then MADEIRA2 else MADEIRA)
			for _, x in { -1, 0, 1 } do
				tp("bloco", V3(1.9, d[1] + 0.24, (D + 0.1) * d[2] + 0.16), CF(x * (W / 2 - 0.9), 0.45 + d[1] / 2 + d[3], D / 2), if x == 0 then OURO2 else OURO)
			end
		end
		tp("bloco", V3(W + 0.6, 0.9, D + 0.6), CF(0, 0.55, D / 2), OURO)
		tp("bloco", V3(W - 1.6, 0.3, D - 1.6), CF(0, 0.04, D / 2), "#FFF0B0", { Mat = NEON })
		tp("bloco", V3(3, 3, 0.9), CF(0, 0, D + 0.3), OURO2) -- fecho
		tp("bloco", V3(0.8, 1.3, 1), CF(0, -0.1, D + 0.36), "#3A1E08")
	end
	local abre = Instance.new("NumberValue")
	abre.Parent = p.Pasta
	local sobe = Instance.new("NumberValue")
	sobe.Value = -17
	sobe.Parent = p.Pasta
	local treme = 0
	p:Sempre(function(_, t)
		bau.CFrame = p:CF(0, sobe.Value, 0) * ANG(math.sin(t * 41) * 0.03 * treme, math.sin(t * 29) * 0.02 * treme, math.sin(t * 47) * 0.05 * treme)
		tampa.CFrame = bau.CFrame * CF(0, H, -D / 2) * ANG(-rad(abre.Value), 0, 0)
	end)
	treme = 0.6
	p:Anima(sobe, 0.85, { Value = 0.3 }, Enum.EasingStyle.Back)
	for i = 0, 5 do
		local a = i * 1.05
		p:Respingo(V3(math.sin(a) * 9, 0.1, math.cos(a) * 6), 0.9, "#FFF4D6")
		p:Nota(({ 0, 4, 7, 12, 16, 19 })[i + 1] - 5, 0.7)
		p:Esperar(0.12)
	end
	p:Cam(V3(4, 6, 25), V3(0, 6.5, 0), 1.2, 58, Enum.EasingStyle.Sine)
	p:Esperar(0.2)

	-- tem alguém lá dentro
	for i = 1, 3 do
		treme = 1 + i * 0.7
		p:Som("peso", { Tom = 0.7 + i * 0.1, Vol = 1.5 })
		p:Som("batida", { Tom = 0.9 + i * 0.15 })
		p:Tremer(0.2 + i * 0.14, 0.2)
		p:Anima(abre, 0.09, { Value = 6 + i * 4 })
		p:Anima(abre, 0.13, { Value = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0.1)
		p:Anel(V3(0, 0.3, 0), 9, 15 + i * 2, 0.45, p.Cor2, { Larg = 0.8, N = 22 })
		p:Pedacos(V3(0, H + 0.8, D / 2), 4 + i * 2, 7, 0.9, { OURO, OURO2 }, { Forma = "moeda", Cai = 7, Tempo = 0.8 })
		p:Nota(i * 4 - 3, 0.9)
		p:Esperar(0.16)
		treme = 0
		p:Esperar(0.17 - i * 0.03)
	end

	-- abre!
	p:Impacto(p.Cor2, 3)
	p:Som("vitoria")
	p:Som("explosao", { Tom = 1.1 })
	p:Tremer(1, 0.6)
	p:Anima(abre, 0.5, { Value = 112 }, Enum.EasingStyle.Back)
	for _, f in feixe do
		p:Anima(f, 0.5, { Transparency = 1 })
	end
	local moeda = 0
	local function chafariz(n: number, forca: number)
		for _ = 1, n do
			moeda += 1
			local a, k = moeda * 2.4, forca * (0.7 + moeda % 5 * 0.12)
			local x, z = math.sin(a) * k * 0.8, math.cos(a) * k * 0.62
			local c = p:Peca("moeda", V3(1.8, 0.4, 1.8), p:CF(0, H + 1, 0), if moeda % 3 == 0 then OURO2 else OURO, { Mat = if moeda % 3 == 0 then NEON else nil })
			p:Anima(c, 0.5, { CFrame = p:CF(x * 0.55, H + 6 + k * 0.75, z * 0.55) * ANG(a * 5, a, 4) }, Enum.EasingStyle.Quad)
			p:Anima(c, 0.7, { CFrame = p:CF(x, -0.6, z) * ANG(a * 11, a * 2, 11) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0.5)
			p:Sumir(c, 1.22)
		end
	end
	p:Bicho(5.8)
	p.Vigor = 2.6
	local pouso = V3(0, H + 2 + p.Chao, 0)
	p:Por(V3(0, H, 0))
	p:Escalar(p.Raiz, 0.12, 1, 0.45)
	p:Voar(pouso + V3(0, 6.5, 0), 0.36, Enum.EasingStyle.Quad)
	p:Rodopio(2, 1)
	p:Cam(V3(-4, 10, 25), V3(0, H + 7, 0), 0.5, 66, Enum.EasingStyle.Back)
	local sol = p:Raios(p:CF(0, H + 7, -11), 18, 34, p.Cor, p.Cor2, 0.25)
	p:Escalar(sol, 0.05, 1, 0.6)
	p:Girar(sol, V3(0, 0, 0.35))
	p:Anel(V3(0, H + 6, -7), 3, 24, 0.8, "#FFFFFF", { Giro = ANG(rad(90), 0, 0), N = 30, Larg = 1 })
	p:Titulo({ Y = 0.17 })
	for i = 1, 4 do
		chafariz(if p.Leve then 4 else 7, 18)
		p:Som("moeda", { Vol = 0.6, Varia = 0.4 })
		p:Nota(({ 7, 12, 16, 19 })[i], 0.7)
		p:Esperar(0.09)
	end
	p:Voar(pouso, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	p:Esperar(0.3)
	p.PontoHeroi = pouso
	p.Vigor = 1.6
	p:Som("peso", { Vol = 1.2 })
	treme = 1
	p:Tremer(0.4, 0.25)
	p:Pedacos(V3(0, H + 1.6, 0), if p.Leve then 8 else 14, 11, 1.2, { OURO, OURO2 }, { Forma = "moeda", Cai = 7, Tempo = 1 })
	p:Esperar(0.12)
	treme = 0
	-- moedas seguem caindo do céu
	local conta = 0
	p:Sempre(function(dt)
		conta += dt * (if p.Leve then 5 else 9)
		while conta > 1 do
			conta -= 1
			moeda += 1
			local a, r = moeda * 2.4, 9 + moeda % 7 * 1.9
			local x, z = math.sin(a) * r, -math.abs(math.cos(a)) * r * 0.8
			local c = p:Peca("moeda", V3(1.7, 0.38, 1.7), p:CF(x, 27, z), if moeda % 3 == 0 then OURO2 else OURO)
			p:Anima(c, 1.3, { CFrame = p:CF(x, -0.6, z) * ANG(a * 6, a, 9) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			p:Sumir(c, 1.32)
		end
	end)
	p:Subindo(8, 15, 16, { OURO2, "#FFFFFF" }, { Tam = 0.35 })
	p:Esperar(0.35)
end
