--!nonstrict
-- MÍTICO · céu em chamas, um meteoro cai no mar, a rocha pulsa como um ovo e se abre numa flor de magma.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Peca = require(ReplicatedStorage:WaitForChild("Compartilhado").Peca)
local Camera = require(script.Parent.Parent.Camera)

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local NEON = Enum.Material.Neon
local PEDRA, PEDRA2, PEDRA3 = "#3B2226", "#2A171B", "#513036"
local AMARELO, LARANJA, VERMELHO = "#FFE27A", "#FF8A2B", "#E8321C"

return function(p)
	p:Barras()
	p:Ceu({
		Hora = 18, Ambiente = rgb(160, 92, 80), Externo = rgb(168, 92, 76), Brilho = 1.7, Ar = rgb(255, 104, 64), ArFundo = rgb(150, 18, 18),
		Densidade = 0.46, Nevoa = 2.7, Agua = rgb(128, 26, 20), Nuvens = 0.95, NuvemCor = rgb(150, 52, 42), Tinta = rgb(255, 228, 216), Contraste = 0.12,
	}, 0.5)
	p:Cam(V3(-8, 3.5, 31), V3(22, 44, -70), 0.6, 74, Enum.EasingStyle.Sine)
	p:Som("batida")
	p:Esperar(0.3)
	p:Som("batida", { Tom = 0.8 })
	p:Esperar(0.3)

	-- a queda
	local queda = CFrame.lookAt(p.S + V3(58, 96, -140), p.S)
	local meteoro, por = p:Grupo(queda)
	if not p:Vestir(meteoro, "meteoro", { Sombra = false }) then
		p.Rocha(por, CF(), V3(12, 11, 12), PEDRA, PEDRA3)
		p.Rocha(por, ANG(0.7, 0.5, 0.9), V3(11, 10.4, 11), PEDRA2, PEDRA)
		for i = 1, 8 do
			por("bloco", V3(0.9, 6, 0.9), ANG(i * 1.3, i * 2.1, i * 0.7) * CF(0, 0, -7), if i % 2 == 0 then AMARELO else LARANJA, { Mat = NEON })
		end
		por("bola", V3(19, 19, 19), CF(0, 0, 0.6), LARANJA, { Mat = NEON, Transp = 0.7 })
		for i = 1, 12 do -- cauda em blocos
			local k = 13.4 - i * 0.92
			por("bloco", V3(k, k, k * 1.3), CF(math.sin(i * 2) * 1.1, math.cos(i * 2.6) * 1.1, 2 + i * 6) * ANG(0, 0, i * 0.7), if i < 4 then AMARELO elseif i < 8 then LARANJA else VERMELHO, { Mat = NEON, Transp = 0.24 + i * 0.055 })
		end
	end
	Peca.Particulas(meteoro, "fire_main", { Cor = "#FFD25A", Cor2 = "#FF3B1A", Taxa = if p.Leve then 30 else 60, Vida = 0.9, Vel = 9, Tam = 11, Luz = 1, Fim = 0.2 })
	Peca.Particulas(meteoro, "smoke_main", { Cor = "#5A2A24", Cor2 = "#1E1010", Taxa = if p.Leve then 14 else 30, Vida = 1.6, Vel = 6, Tam = 15, Transp = 0.35, Fim = 1.5 })
	Peca.Luz(meteoro, "#FF7A24", 60, 4)
	p:Anima(meteoro, 1.5, { CFrame = CF(p.S) * queda.Rotation }, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
	local olho = p.S + V3(-8, 4, 32)
	Camera.Seguir(function()
		return CFrame.lookAt(olho, meteoro.Position:Lerp(p.S + V3(0, 6, 0), 0.25))
	end, 9, 66)
	p:Som("grave", { Tom = 0.8, Dura = 3 })
	local parar = p:Linhas("#FFD9A0", { N = 26, Forca = 0.45, Dura = 1.6 })
	for i = 1, 10 do
		p:Tremer(0.08 + i * 0.07, 0.3)
		if i % 3 == 0 then
			p:Som("explosao", { Tom = 0.5 + i * 0.05, Vol = 0.2 + i * 0.05 })
		end
		p:Nota(12 - i * 2, 0.4)
		p:Esperar(0.148)
	end
	parar()

	-- impacto
	meteoro.Parent:Destroy()
	p:Som("explosao", { Tom = 0.8, Vol = 1.2 })
	p:Som("grave", { Vol = 1.2 })
	p:Som("aguaGrande")
	p:Cam(V3(-8, 9, 31), V3(0, 8, 0), 0.25, 82)
	p:Vidro(0.5, 0.56, "#FFE9CC", { N = 9 })
	p:Impacto("#FFFFFF", 4)
	for _, q in p.Gui:GetChildren() do
		if q.Name == "Vidro" then
			q:Destroy()
		end
	end
	p:Tremer(2.2, 1.2)
	for i = 0, 2 do
		p:Anel(V3(0, 0.3 + i * 0.4, 0), 2, 32 + i * 14, 0.9 + i * 0.25, ({ "#FFFFFF", "#FFB02E", "#FF4A1F" })[i + 1], { Larg = 2.4 - i * 0.4, N = 32, Estilo = Enum.EasingStyle.Quart })
	end
	for i = 0, 17 do -- muralha de água que sobe e desaba
		local a = i / 18 * math.pi * 2
		local alto, r = 12 + (i * 7 % 9), 13 + i % 3 * 2.4
		local pe = p:CF(0, 0, 0) * ANG(0, a, 0) * CF(0, 0, -r)
		if pe.Position.Z - p.S.Z < 9 then
			local c = p:Peca("jorro", V3(4.6, 0.4, 3.6), pe, if i % 3 == 0 then "#FFD9C2" elseif i % 3 == 1 then "#FF9C6B" else "#FFFFFF", { Transp = 0.08 })
			p:Anima(c, 0.34, { Size = V3(5, alto * 1.25, 4), CFrame = pe * CF(0, alto / 2 - 0.5, -1.2) * ANG(rad(-13), 0, 0) })
			p:Anima(c, 0.55, { Size = V3(4.2, 0.2, 3.4), CFrame = pe * CF(0, -0.3, -4) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0.34)
			p:Sumir(c, 0.95)
		end
	end
	p:Pedacos(V3(0, 2, 0), if p.Leve then 12 else 24, 24, 1.9, { PEDRA, "#FF7A24", PEDRA3, "#FFC24A" }, { Forma = "bloco", Tempo = 1.3 })
	p:Estouro(V3(0, 3, 0), "smoke_main", if p.Leve then 16 else 36, { Cor = "#8A4A3C", Cor2 = "#2A1614", Vida = 1.8, Vel = 16, Tam = 14, Transp = 0.3, Fim = 1.4 })

	-- cratera de magma e a rocha pulsando como um ovo
	local cratera, chao = p:Grupo(p:CF(0, 0.1, 0))
	if not p:Vestir(cratera, "cratera") then
		p.Oito(chao, 29, 0.5, CF(0, 0, 0), PEDRA2)
		p.Oito(chao, 23, 0.8, CF(0, 0, 0) * ANG(0, 0.3, 0), PEDRA)
		p.Oito(chao, 17, 1, CF(0, 0, 0), VERMELHO, { Mat = NEON })
		p.Oito(chao, 13, 1.1, CF(0, 0, 0) * ANG(0, 0.3, 0), LARANJA, { Mat = NEON })
		p.Oito(chao, 8, 1.2, CF(0, 0, 0), AMARELO, { Mat = NEON })
	end
	p:Escalar(cratera, 0.05, 1, 0.4)
	p:Rachaduras(V3(0, 0.35, 0), 11, 34, "#FF7A24", { Larg = 1.3 })
	local ovo, ro = p:Grupo(p:CF(0, -13, 0))
	if not p:Vestir(ovo, "ovo") then
		for i, d in { { 7.6, 2.2, 1.1 }, { 10.8, 3.4, 4.1 }, { 9.6, 2.8, 7.4 }, { 6.6, 2.2, 10 }, { 3.2, 1, 11.5 } } do
			p.Oito(ro, d[1], d[2], CF(0, d[3], 0) * ANG(rad(i % 2 * 5 - 2), i * 0.35, rad(3 - i)), if i % 2 == 0 then PEDRA else PEDRA3)
			if i < 5 then -- veio aceso entre as camadas
				p.Oito(ro, d[1] * 0.97, 0.8, CF(0, d[3] + d[2] / 2 + 0.1, 0) * ANG(0, i * 0.35, 0), if i % 2 == 0 then AMARELO else LARANJA, { Mat = NEON })
			end
		end
		for i = 0, 6 do
			ro("bloco", V3(0.55, 3.2, 0.6), CF(0, 4 + i % 3 * 2.2, 0) * ANG(0, i * 0.9, 0) * CF(0, 0, -5.2) * ANG(0, 0, rad(i * 47 - 60)), if i % 2 == 0 then AMARELO else LARANJA, { Mat = NEON })
		end
	end
	p:Anima(ovo, 0.5, { CFrame = p:CF(0, 0.6, 0) }, Enum.EasingStyle.Back)
	p:Esperar(0.45)
	p:Cam(V3(-5, 7, 27), V3(0, 6.5, 0), 1.5, 58, Enum.EasingStyle.Sine)
	for i = 1, 3 do
		p:Escalar(ovo, 1 + i * 0.07, 1, 0.3, Enum.EasingStyle.Quad)
		p:Som("batida", { Tom = 0.9 + i * 0.12, Vol = 1.2 })
		p:Nota(i * 3 - 12, 0.8)
		p:Tremer(0.25 * i, 0.25)
		p:Clarao("#FF6A24", 0.3, 0.86 - i * 0.1)
		p:Anel(V3(0, 1, 0), 7, 15 + i * 4, 0.5, "#FFB02E", { Larg = 1, N = 22 })
		for j = 1, i * 3 do -- luz escapando pelos veios
			local a = j * 2.4 + i
			local dir = V3(math.sin(a), 0.35 + (j % 3) * 0.3, math.cos(a) * 0.7).Unit
			local f = p:Peca("bloco", V3(0.4, 0.4, 1), CFrame.lookAt(p:P(0, 6, 0), p:P(0, 6, 0) + dir), AMARELO, { Mat = NEON, Transp = 0.2 })
			p:Anima(f, 0.5, { Size = V3(1.7, 1.7, 28), CFrame = f.CFrame * CF(0, 0, -14), Transparency = 1 }, Enum.EasingStyle.Quad)
			p:Sumir(f, 0.5)
		end
		p:Esperar(0.4 - i * 0.06)
	end

	-- nasce: a rocha se abre como uma flor
	ovo.Parent:Destroy()
	p:Impacto("#FFF0D0", 2)
	p:Tremer(1.6, 0.8)
	p:Som("explosao")
	p:Som("vitoria", { Tom = 0.8 })
	p:Explodir(V3(0, 6, 0), 6, { AMARELO, "#FF6A24", PEDRA, PEDRA3 }, { N = if p.Leve then 14 else 26, Tempo = 1.2 })
	p:Petalas(V3(0, 0.6, 0), if p.Leve then 8 else 11, 9.4, 11.5, PEDRA, LARANJA, { Fase = 0.5, Abre = 34, T = 0.45 })
	p:Bicho(6.4)
	p.PontoHeroi = V3(0, p.Chao + 0.9, 0)
	p:Por(p.PontoHeroi)
	p:Escalar(p.Raiz, 0.2, 1, 0.4)
	p.Vigor = 2.6
	p:Rodopio(1, 0.9)
	p:Cam(V3(5, 8, 24), V3(0, 7, 0), 0.7, 62, Enum.EasingStyle.Back)
	for i, d in { { -17, -5, 1.5 }, { 17, -6, 1.6 }, { -11, -15, 1.9 }, { 11.5, -15, 1.8 }, { 0, -18, 2.3 } } do
		if not p.Leve or i ~= 5 then
			p:Chama(V3(d[1], 0.2, d[2]), d[3], { AMARELO, LARANJA, VERMELHO })
		end
	end
	p:Subindo(16, 18, 18, { AMARELO, LARANJA, VERMELHO }, { Tam = 0.5, Forma = "caco" })
	p:Titulo({ Y = 0.17 })
	for i = 1, 4 do
		p:Nota(({ 0, 7, 12, 19 })[i], 0.8)
		p:Anel(V3(0, 6, -2), 5, 18 + i * 4, 0.6, if i % 2 == 0 then AMARELO else VERMELHO, { Giro = ANG(rad(90), 0, 0), N = 26, Larg = 0.9 })
		p:Esperar(0.16)
	end
	p.Vigor = 1.6
	p:Esperar(0.3)
end
