--!nonstrict
-- INCOMUM · uma bolha gigante sobe do mar, estoura e solta o animal num jardim de vitórias-régias.
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local LISO, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon

return function(p)
	-- vitória-régia com lótus na beirada (as de tamanho par têm o botão ainda fechado)
	local function folha(x: number, z: number, d: number, giro: number, flor: boolean?)
		local base = p:CF(x, 0.25, z) * ANG(0, rad(giro), 0)
		local raiz, por = p:Grupo(base)
		if not p:Vestir(raiz, if d % 2 == 0 then "botao" else "vitoria", { Escala = d / 17 }) then
			p.Oito(por, d, 0.5, CF(0, 0, 0), "#2F8F45")
			p.Oito(por, d * 0.92, 0.6, CF(0, 0.02, 0), "#4FC25A")
			for i = 0, 7 do
				por("bloco", V3(d * 0.022, 0.64, d * 0.4), ANG(0, rad(i * 45 + 22), 0) * CF(0, 0.03, -d * 0.22), "#93EA8C")
			end
			if flor then
				local c, k = CF(d * 0.3, 0.5, d * 0.2), math.max(d * 0.085, 0.55)
				for i = 0, 5 do
					por("bloco", V3(1.3, 0.4, 2.6) * k, c * ANG(0, rad(i * 60), 0) * ANG(rad(24), 0, 0) * CF(0, 0.1, -1.5 * k), "#FF7FBF")
					por("bloco", V3(1, 0.4, 2) * k, c * ANG(0, rad(i * 60 + 30), 0) * ANG(rad(56), 0, 0) * CF(0, 0.1, -1.2 * k), "#FFC2E2")
				end
				por("bloco", V3(1.1, 0.9, 1.1) * k, c * CF(0, 0.7 * k, 0), "#FFD84A", { Mat = NEON })
			end
		end
		return raiz, base
	end
	local central, base = folha(0, 0, 17, 0, true)
	local empurrar = p:Boiar(central, base)
	p:Escalar(central, 0.05, 1, 0.5)

	p:Cam(V3(-5, 5.5, 23), V3(0, 6.4, 0), 0.55, 62)
	p:Bicho(6)
	p:Por(V3(0, -14, 0))
	p.Vigor = 2.4
	local R = 7.4
	local miolo = V3(0, p.Meio.Y, 0)
	local bolha = p:Peca("bola", V3(1, 1, 1), CF(p.Pos.Value.Position), p.Cor2, { Mat = Enum.Material.ForceField, Transp = 0 })
	local casca = p:Peca("bola", V3(1, 1, 1), CF(p.Pos.Value.Position), p.Cor2, { Mat = Enum.Material.Glass, Transp = 0.72, Reflexo = 0.08 })
	local brilhos = {}
	for _, d in { { -0.5, 0.56, 0.62, 1.5, 2.4 }, { -0.68, 0.24, 0.64, 0.7, 1.1 }, { 0.46, -0.58, 0.62, 0.7, 1.5 } } do
		table.insert(brilhos, { P = p:Peca("bloco", V3(d[4], d[5], 0.2), CF(p.Pos.Value.Position), "#FFFFFF", { Mat = NEON, Transp = 0.12 }), D = V3(d[1], d[2], d[3]) * R })
	end
	local viva = true
	p:Sempre(function(_, t)
		if viva then
			local c = p.Pos.Value.Position + miolo
			local d = 2 * R * (1 + math.sin(t * 8) * 0.03)
			bolha.Size, casca.Size = V3(d, d, d), V3(d, d, d) * 0.97
			bolha.CFrame, casca.CFrame = CF(c), CF(c)
			for _, b in brilhos do
				b.P.CFrame = CF(c + b.D) * ANG(0, rad(-20), rad(38))
			end
		end
	end)
	p:Voar(V3(0, 9.4, 0), 1.05, Enum.EasingStyle.Sine)
	p:Som("nadar", { Tom = 1.4 })
	for i = 1, 9 do
		local a, k = i * 2.4, 0.9 + i % 3 * 0.5
		local mini = p:Peca("bola", V3(k, k, k), p:CF(math.sin(a) * 9, -1, math.cos(a) * 6), p.Cor2, { Mat = Enum.Material.Glass, Transp = 0.4 })
		p:Anima(mini, 1, { CFrame = p:CF(math.sin(a) * 10, 11 + i % 4 * 2, math.cos(a) * 7), Transparency = 1 }, Enum.EasingStyle.Sine)
		p:Sumir(mini, 1)
		p:Nota(i, 0.3)
		p:Esperar(0.1)
	end
	p:Esperar(0.24)

	-- ploc!
	viva = false
	p:Som("estouro")
	p:Som("ping", { Tom = 2.2 })
	for _, b in brilhos do
		b.P:Destroy()
	end
	for _, b in { bolha, casca } do
		p:Anima(b, 0.12, { Size = b.Size * 1.35, Transparency = 1 })
		p:Sumir(b, 0.13)
	end
	local c = p.Pos.Value.Position + miolo - p.S
	p:Clarao(p.Cor2, 0.3, 0.4)
	p:Tremer(0.4, 0.25)
	p:Anel(c, R * 0.9, R * 2.1, 0.4, p.Cor2, { Giro = ANG(rad(90), 0, 0), N = 24, Larg = 0.7 })
	p:Pedacos(c, if p.Leve then 14 else 26, 12, 0.8, { p.Cor2, "#FF9CCB", "#FFFFFF", p.Cor }, { Forma = "bloco", Cai = 9, Tempo = 1 })
	p:Voar(V3(0, p.Chao + 0.6, 0), 0.34, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	p:Rodopio(1, 0.45)
	p:Cam(V3(4.5, 5.5, 19), V3(0, 4.6, 0), 0.7, 60)
	p:Esperar(0.34)
	p:Prender(central, 0.35)
	p.Vigor = 1.4
	empurrar(-1.6)
	p:Som("agua", { Vol = 0.6 })
	p:Anel(V3(0, 0.1, 0), 8, 15, 0.6, "#E9FBFF", { Mat = LISO, Larg = 0.7, N = 16 })
	-- o jardim floresce em volta
	for i, d in { { -13, -6, 9 }, { 13.5, -8, 8 }, { -9, -15, 7 }, { 8, -16, 8 }, { 0, -21, 10 } } do
		local f = folha(d[1], d[2], d[3], i * 50, true)
		p:Escalar(f, 0.05, 1, 0.4)
		p:Nota(({ 0, 4, 7, 12, 16 })[i] + 2, 0.5)
		p:Esperar(0.08)
	end
	p:Subindo(7, 16, 10, { p.Cor2, "#FFFFFF", "#FFC2E2" }, { Tam = 0.3, Tempo = 2.2 })
	p:Esperar(0.1)
end
