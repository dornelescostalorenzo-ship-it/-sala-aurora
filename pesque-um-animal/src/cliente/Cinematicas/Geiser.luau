--!nonstrict
-- RARO · o mar ferve e uma coluna d'água lança o animal para o alto, dentro de anéis azuis.
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local LISO = Enum.Material.SmoothPlastic

return function(p)
	p:Cam(V3(0, 4, 27), V3(0, 5, 0), 0.5, 64)
	p:Bicho(5.6)
	p:Por(V3(0, -14, 0))
	-- fervura
	p:Tremer(0.22, 0.9)
	p:Som("nadar", { Tom = 0.7, Vol = 1.4 })
	for i = 1, 14 do
		local a, r = i * 2.4, 1 + (i % 5) * 1.1
		local b = p:Peca("elip", V3(0.4, 0.4, 0.4), p:CF(math.sin(a) * r, 0, math.cos(a) * r), if i % 2 == 0 then "#FFFFFF" else p.Cor2, { Transp = 0.15 })
		p:Anima(b, 0.3, { Size = V3(2.2, 1.6, 2.2), CFrame = b.CFrame * CF(0, 0.5, 0), Transparency = 1 })
		p:Sumir(b, 0.32)
		if i % 4 == 0 then
			p:Anel(V3(0, 0.1, 0), 1, 7, 0.5, p.Cor2, { Larg = 0.4, Mat = LISO })
		end
		p:Esperar(0.05)
	end
	-- erupção
	local alto = 15
	local O = V3(0, 0, 0)
	p:Som("aguaGrande")
	p:Som("explosao", { Tom = 1.3, Vol = 0.6 })
	p:Tremer(0.9, 0.7)
	p:Clarao(p.Cor2, 0.35, 0.4)
	local colunas = {
		{ p:Coluna(O, 5.4, 0.3, p.Cor, { Transp = 0.55 }), 4.4 },
		{ p:Coluna(O, 4, 0.3, p.Cor2, { Transp = 0.35 }), 3.3 },
		{ p:Coluna(O, 2.4, 0.3, "#FFFFFF", { Transp = 0.12 }), 1.9 },
	}
	for i, c in colunas do
		p:Crescer(c[1], O, c[2], alto - i * 0.6, 0.38, Enum.EasingStyle.Back)
	end
	-- espuma na base e no topo
	local espuma = {}
	for i = 0, 13 do
		local a = i / 14 * math.pi * 2
		local e = p:Peca("elip", V3(3.4, 2.4, 3.4), p:CF(0, 0, 0), if i % 3 == 0 then "#DDF6FF" else "#FFFFFF", { Transp = 0.05 })
		table.insert(espuma, { P = e, A = a, F = i * 1.7 })
	end
	local altura = Instance.new("NumberValue")
	altura.Value = 0
	altura.Parent = p.Pasta
	p:Anima(altura, 0.38, { Value = alto }, Enum.EasingStyle.Back)
	p:Sempre(function(_, t)
		for i, e in espuma do
			local s = 0.8 + math.sin(t * 9 + e.F) * 0.25
			if i % 2 == 0 then
				e.P.CFrame = CF(p.S + V3(math.sin(e.A + t) * 5.6, 0.3, math.cos(e.A + t) * 5.6))
				e.P.Size = V3(3.8, 2.6, 3.8) * s
			else
				e.P.CFrame = CF(p.S + V3(math.sin(e.A - t * 1.5) * 3.4, altura.Value - 0.6 + math.sin(t * 8 + e.F) * 0.4, math.cos(e.A - t * 1.5) * 3.4))
				e.P.Size = V3(3.8, 2.4, 3.8) * s
			end
		end
	end)
	p.Vigor = 3
	p:Por(V3(0, -4, 0))
	p:Voar(V3(0, alto + p.Chao + 1.5, 0), 0.4, Enum.EasingStyle.Back)
	p:Rodopio(3, 1.5)
	p:Cam(V3(6, 9, 28), V3(0, alto * 0.72, 0), 0.45, 72, Enum.EasingStyle.Back)
	p:Esperar(0.18)
	for i = 0, 3 do
		p:Anel(V3(0, 3 + i * 3.4, 0), 4.5, 12 - i, 0.75, if i % 2 == 0 then p.Cor else p.Cor2, { Larg = 0.6, N = 24 })
		p:Nota(i * 4, 0.7)
		p:Pedacos(V3(0, 5 + i * 3, 0), 7, 9, 0.6, { "#FFFFFF", p.Cor2 }, { Cai = 12, Tempo = 1 })
		p:Esperar(0.13)
	end
	p:Esperar(0.4)
	-- a coluna baixa e vira um chafariz calmo
	local baixo = 4.6
	for i, c in colunas do
		p:Crescer(c[1], O, c[2] * 1.1, baixo - i * 0.4, 0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	end
	p:Anima(altura, 0.65, { Value = baixo }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	p.PontoHeroi = V3(0, baixo + p.Chao, 0)
	p:Voar(p.PontoHeroi, 0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	p:Som("agua")
	p:Esperar(0.6)
	p.Vigor = 1.5
	p:Anel(V3(0, 0.1, 0), 6, 15, 0.7, p.Cor2, { Larg = 0.7 })
end
