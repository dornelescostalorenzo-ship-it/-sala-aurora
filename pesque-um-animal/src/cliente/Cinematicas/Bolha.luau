--!nonstrict
-- INCOMUM · uma bolha gigante sobe do mar, estoura e solta o animal numa vitória-régia.
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad

return function(p)
	local base = p:CF(0, 0.15, 0)
	local folha, por = p:Grupo(base)
	por("cil", V3(15, 0.4, 15), CF(), "#3B9A49")
	por("cil", V3(14, 0.44, 14), CF(0, 0.03, 0), "#57C45D")
	for i = 0, 8 do
		por("bloco", V3(0.24, 0.46, 6.4), ANG(0, rad(i * 40 + 14), 0) * CF(0, 0.06, -3.4), "#8BE08A")
	end
	for i = 0, 6 do
		por("elip", V3(1.1, 0.5, 2.6), CF(5, 0.6, 3.2) * ANG(0, rad(i * 51.4), 0) * ANG(rad(30), 0, 0) * CF(0, 0, -1.1), "#FF9CCB")
	end
	por("elip", V3(1.2, 1, 1.2), CF(5, 1, 3.2), "#FFE27A")
	local empurrar = p:Boiar(folha, base)
	p:Escalar(folha, 0.05, 1, 0.55)

	p:Cam(V3(-4, 5, 26), V3(0, 6.5, 0), 0.6, 62)
	p:Bicho(4.6)
	p:Por(V3(0, -10, 0))
	p.Vigor = 2.4
	local R = 6.4
	local centro = V3(0, p.Modelo:GetAttribute("Centro").Y, 0)
	local bolha = p:Peca("elip", V3(1, 1, 1), CF(p.Pos.Value.Position), p.Cor2, { Transp = 0.62, Reflexo = 0.12 })
	local casca = p:Peca("elip", V3(1, 1, 1), CF(p.Pos.Value.Position), "#FFFFFF", { Transp = 0.86 })
	local brilhos = {}
	for _, d in { { -0.52, 0.55, 0.6, 1.5 }, { -0.7, 0.28, 0.6, 0.8 }, { 0.5, -0.6, 0.58, 0.9 } } do
		table.insert(brilhos, { P = p:Peca("elip", V3(d[4], d[4] * 1.5, 0.3), CF(p.Pos.Value.Position), "#FFFFFF", { Transp = 0.15 }), D = V3(d[1], d[2], d[3]) * R })
	end
	local viva = true
	p:Sempre(function(_, t)
		if not viva then
			return
		end
		local c = p.Pos.Value.Position + centro
		local g = math.sin(t * 7) * 0.05
		bolha.Size = V3(R * (1 + g), R * (1 - g), R * (1 + g)) * 2
		casca.Size = bolha.Size * 1.05
		bolha.CFrame = CF(c)
		casca.CFrame = CF(c)
		for _, b in brilhos do
			b.P.CFrame = CF(c + b.D) * ANG(0, 0, rad(35))
		end
	end)
	p:Voar(V3(0, 8, 0), 1.05, Enum.EasingStyle.Sine)
	p:Som("nadar", { Tom = 1.4 })
	for i = 1, 9 do
		local a = i * 2.4
		local mini = p:Peca("elip", V3(0.9, 0.9, 0.9) * (0.6 + (i % 3) * 0.35), p:CF(math.sin(a) * 6, -1, math.cos(a) * 4), p.Cor2, { Transp = 0.45 })
		p:Anima(mini, 0.9, { CFrame = p:CF(math.sin(a) * 7, 9 + i % 4 * 2, math.cos(a) * 5), Transparency = 1 }, Enum.EasingStyle.Sine)
		p:Nota(i, 0.25)
		p:Esperar(0.1)
	end
	p:Esperar(0.22)
	-- ploc!
	viva = false
	p:Som("estouro")
	p:Som("ping", { Tom = 2.2 })
	for _, b in brilhos do
		b.P:Destroy()
	end
	for _, b in { bolha, casca } do
		p:Anima(b, 0.12, { Size = b.Size * 1.3, Transparency = 1 })
	end
	local c = p.Pos.Value.Position + centro - p.S
	p:Clarao(p.Cor2, 0.3, 0.55)
	p:Anel(c, R * 0.9, R * 1.9, 0.4, p.Cor2, { Giro = ANG(rad(90), 0, 0), N = 26, Larg = 0.5 })
	p:Pedacos(c, 18, 9, 0.7, { p.Cor2, "#FFFFFF", p.Cor }, { Cai = 7, Tempo = 0.7 })
	p:Voar(V3(0, p.Chao + 0.4, 0), 0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	p:Rodopio(1, 0.45)
	p:Esperar(0.32)
	p:Prender(folha, 0.35)
	p.Vigor = 1.4
	empurrar(-1.5)
	p:Som("agua", { Vol = 0.6 })
	p:Anel(V3(0, 0.05, 0), 7, 13, 0.6, "#E9FBFF", { Mat = Enum.Material.SmoothPlastic, Larg = 0.6 })
	p:Esperar(0.35)
end
