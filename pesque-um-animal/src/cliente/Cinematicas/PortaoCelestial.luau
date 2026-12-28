--!nonstrict
-- DIVINO · silêncio. Acima das nuvens um portão de ouro se abre e o animal desce a escada de luz com asas de penas.
local Sons = require(script.Parent.Parent.Sons)

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local NEON = Enum.Material.Neon
local OURO, OURO2, MARMORE, MARMORE2 = "#FFCB3D", "#FFE79A", "#FFFDF5", "#E9E1D0"

return function(p)
	local Y = 90 -- altura do "céu" acima do mar
	p:Barras()
	local branco = p:Cobrir("#FFFFFF", 0.6)
	p:Cam(V3(0, 26, 20), V3(0, 60, -20), 0.6, 80, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	p:Som("abrir", { Tom = 0.5 })
	p:Esperar(0.65)

	p:Ceu({
		Hora = 10, Ambiente = rgb(196, 192, 214), Externo = rgb(204, 200, 220), Brilho = 2.6, Ar = rgb(255, 238, 214), ArFundo = rgb(160, 210, 255),
		Densidade = 0.36, Nevoa = 1.6, Nuvens = 0, Tinta = rgb(255, 252, 242), Saturacao = 0.14,
	}, 0.05)
	-- mar de nuvens: um vale baixinho no meio, morros fofos dos lados
	local nuvens, tufo = p:Grupo(p:CF(0, Y, 0))
	local n = 0
	for z = 0, 7 do
		for x = -6, 6 do
			n += 1
			local longe = math.max(math.abs(x) - 1, 0)
			if not p.Leve or n % 2 == 0 or longe == 0 then
				local d = 13 + (n * 7 % 5) * 1.7 + longe * 1.5
				local topo = -0.6 + longe * 1.7 + (n * 5 % 4) * 0.8 + (if z >= 6 then 2 else 0)
				local pos = V3(x * 7.4 + (z % 2) * 3.6 + math.sign(x) * longe * 1.2, topo - d / 2, 18 - z * 9.6)
				tufo("bola", V3(d, d, d), CF(pos), if n % 3 == 0 then "#E6F0FF" elseif n % 3 == 1 then "#FFF3E2" else "#FFFFFF")
				if n % 2 == 1 and longe > 0 then
					local k = d * 0.6
					tufo("bola", V3(k, k, k), CF(pos + V3(d * 0.3, d * 0.34, d * 0.16)), "#FFFFFF")
				end
			end
		end
	end
	tufo("bloco", V3(190, 2, 150), CF(0, -9, -30), "#FFFFFF")
	p:Sempre(function(_, t)
		nuvens.CFrame = p:CF(0, Y + math.sin(t * 0.7) * 0.35, 0)
	end)

	-- portão
	local Z = -36
	local arco, ar = p:Grupo(p:CF(0, Y, Z))
	if not p:Vestir(arco, "arco") then
		for _, l in { -1, 1 } do
			p.Oito(ar, 4, 25, CF(l * 11.4, 13, 0), MARMORE)
			for i = 0, 3 do
				ar("bloco", V3(4.4, 23.4, 0.7), CF(l * 11.4, 13, 0) * ANG(0, rad(i * 45 + 22.5), 0), MARMORE2)
			end
			for _, d in { { 6.4, 1.6, 0.8 }, { 5.4, 1.2, 2.1 }, { 5.4, 1.1, 24.6 }, { 6.6, 1.5, 25.9 } } do
				ar("bloco", V3(d[1], d[2], d[1]), CF(l * 11.4, d[3], 0), if d[1] > 6 then OURO else OURO2)
			end
			-- gema no topo da coluna
			p.Cristal(ar, CF(l * 11.4, 30, 0), 1.3, p.Cor, p.Cor2)
		end
		for i = 0, 10 do
			local a = rad(180 * i / 10)
			ar("bloco", V3(4, 2.2, 3), CF(math.cos(a) * 11.4, 26 + math.sin(a) * 8.6, 0) * ANG(0, 0, a + rad(90)), if i % 2 == 0 then OURO else MARMORE)
		end
		ar("bloco", V3(4.4, 4.4, 3.6), CF(0, 35, 0) * ANG(0, 0, rad(45)), OURO2)
		ar("bloco", V3(2.2, 2.2, 4.2), CF(0, 35, 0) * ANG(0, 0, rad(45)), p.Cor2, { Mat = NEON })
	end
	local luz = p:Peca("bloco", V3(19.4, 33, 0.4), p:CF(0, Y + 14.6, Z - 1.5), "#FFFBE8", { Mat = NEON, Transp = 0.15 })
	local folhas = {}
	for _, l in { -1, 1 } do
		local folha, por = p:Grupo(p:CF(l * 9.6, Y + 1, Z))
		if not p:Vestir(folha, if l < 0 then "folha1" else "folha2") then
			for i = 0, 4 do
				local alto = 21 + i * 1.5
				por("bloco", V3(0.72, alto, 0.72), CF(-l * (0.6 + i * 2.05), alto / 2 + 0.4, 0) * ANG(0, rad(45), 0), OURO)
				por("bloco", V3(1.1, 1.8, 1.1), CF(-l * (0.6 + i * 2.05), alto + 0.9, 0) * ANG(0, rad(45), 0), OURO2)
			end
			for _, y in { 2, 11.5, 20.4 } do
				por("bloco", V3(9.4, 0.9, 0.9), CF(-l * 4.7, y, 0), OURO2)
			end
			por("bloco", V3(3.4, 3.4, 1.1), CF(-l * 4.7, 11.5, 0) * ANG(0, 0, rad(45)), MARMORE)
			por("bloco", V3(1.8, 1.8, 1.5), CF(-l * 4.7, 11.5, 0) * ANG(0, 0, rad(45)), p.Cor2, { Mat = NEON })
		end
		table.insert(folhas, { R = folha, L = l })
	end
	-- escada de luz
	local degraus = {}
	for i = 0, 9 do
		table.insert(degraus, p:Peca("degrau", V3(10 + i * 0.5, 0.6, 2.7), p:CF(0, Y + 8 - i * 0.7, Z + 4 + i * 2.9), if i % 2 == 0 then "#FFF3C4" else "#D2F7FF", { Mat = NEON, Transp = 1 }))
	end
	p:Cam(V3(0, Y + 9, 40), V3(0, Y + 15, -30), 0, 62)
	p:Anima(branco, 1, { BackgroundTransparency = 1 })
	p:Cam(V3(0, Y + 8, 24), V3(0, Y + 14, -30), 2.4, 62, Enum.EasingStyle.Sine)
	local function acorde(notas, vol)
		for _, nota in notas do
			Sons.Tocar("ping", { Tom = 0.5 * 2 ^ (nota / 12), Vol = vol, Dura = 5 })
		end
	end
	acorde({ 0, 7, 12 }, 0.5)
	p:Esperar(0.9)

	-- as portas se abrem
	acorde({ 5, 9, 12, 17 }, 0.55)
	p:Som("grave", { Tom = 0.7, Vol = 0.35 })
	p:Tremer(0.12, 1.6)
	for _, f in folhas do
		p:Anima(f.R, 1.6, { CFrame = f.R.CFrame * ANG(0, f.L * rad(106), 0) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	end
	local raios = p:Raios(p:CF(0, Y + 15, Z - 4), 20, 52, "#FFFFFF", "#FFE9A0", 0.35)
	p:Escalar(raios, 0.05, 1, 1.7, Enum.EasingStyle.Sine)
	p:Girar(raios, V3(0, 0, 0.12))
	p:Anima(luz, 1.4, { Transparency = 0 })
	for i, d in degraus do
		p:Anima(d, 0.4, { Transparency = 0.05 }, nil, nil, 0.3 + i * 0.09)
	end
	p:Esperar(1.15)

	-- o animal desce flutuando, com auréola e asas
	acorde({ 7, 11, 14, 19 }, 0.55)
	p:Bicho(6, true)
	p:Contorno("#FFFFFF")
	p:Por(V3(0, Y + 10 + p.Chao, Z + 2))
	p.Vigor = 1.1
	local halo, h = p:Grupo(CF(p.Pos.Value.Position))
	if not p:Vestir(halo, "aureola", { Sombra = false }) then
		for i = 0, 23 do
			h("bloco", V3(1.4, 0.6, 0.6), ANG(0, 0, rad(i * 15)) * CF(0, 9.4, 0), if i % 6 == 0 then "#FFFFFF" else "#FFD84A", { Mat = NEON })
			if i % 3 == 0 then
				h("bloco", V3(0.8, 2.4, 0.5), ANG(0, 0, rad(i * 15)) * CF(0, 11.3, 0), OURO2, { Mat = NEON })
				h("bloco", V3(0.4, 3.4, 0.4), ANG(0, 0, rad(i * 15)) * CF(0, 11.9, 0), "#FFFFFF", { Mat = NEON })
			end
		end
	end
	local asas, w = p:Grupo(CF(p.Pos.Value.Position))
	if not p:Vestir(asas, "asas", { Sombra = false }) then
		for _, l in { -1, 1 } do
			for i = 0, 7 do -- penas longas: três blocos cada, que afinam na ponta
				local comp = 13.5 - math.abs(i - 2) * 1.3
				local g = ANG(0, 0, l * rad(-26 - i * 15)) * CF(0, 3 + comp / 2, -i * 0.12)
				w("bloco", V3(2.1, comp * 0.8, 0.5), g * CF(0, -comp * 0.08, 0), if i % 2 == 0 then "#FFFFFF" else "#E3F7FF")
				w("bloco", V3(1.3, comp * 0.94, 0.56), g, if i % 2 == 0 then "#F2FCFF" else "#FFFFFF")
				w("bloco", V3(0.6, comp, 0.62), g * CF(0, 0.2, 0), p.Cor2, { Mat = NEON })
			end
			for i = 0, 5 do -- penas curtas por cima
				local comp = 5.6 - i * 0.3
				local g = ANG(0, 0, l * rad(-32 - i * 19)) * CF(0, 2.6 + comp / 2, 0.5)
				w("bloco", V3(1.5, comp * 0.84, 0.5), g * CF(0, -0.3, 0), if i % 2 == 0 then "#CFF1FF" else "#FFFFFF")
				w("bloco", V3(0.8, comp, 0.56), g, if i % 2 == 0 then "#EAFAFF" else "#DDF3FF")
			end
		end
	end
	p:Escalar(asas, 0.05, 1, 1.4)
	local meio = V3(0, p.Meio.Y, 0)
	local giro = 0
	p:Sempre(function(dt, t)
		giro += dt * 0.5
		local c = p.Pos.Value.Position + meio + V3(0, math.sin(t * 2.2) * p.Flutua, -3.4)
		halo.CFrame = CF(c - V3(0, 0, 1)) * ANG(0, 0, giro)
		asas.CFrame = CF(c + V3(0, -1, 0)) * ANG(math.sin(t * 2) * 0.05, 0, 0)
	end)
	p.PontoHeroi = V3(0, Y + p.Chao + 2.7, 0)
	p.Longe = 2.35
	p:Voar(p.PontoHeroi, 1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	p:Cam(V3(-6, Y + 10, 27), V3(0, Y + 8.6, -4), 1.6, 60, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	-- penas caindo
	local pena = 0
	p:Sempre(function(dt)
		pena += dt * (if p.Leve then 4 else 7)
		while pena > 1 do
			pena -= 1
			local x, z = math.random(-22, 22), math.random(-16, 2)
			local f = p:Peca("pena", V3(0.9, 0.2, 2.6), p:CF(x, Y + 26, z) * ANG(0, x, 0.4), if x % 2 == 0 then "#FFFFFF" else "#D6F6FF")
			p:Anima(f, 4, { CFrame = p:CF(x + math.random(-6, 6), Y - 2, z) * ANG(1, x + 5, -0.6) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			p:Sumir(f, 4)
		end
	end)
	for i = 1, 8 do
		p:Nota(({ 0, 4, 7, 11, 12, 16, 19, 24 })[i], 0.35)
		p:Esperar(0.18)
	end

	-- a luz revela quem é
	acorde({ 0, 7, 12, 16, 19, 24 }, 0.5)
	p:Som("vitoria", { Tom = 0.9, Vol = 0.8 })
	local motorPos = p.Pos.Value
	p:Bicho(6)
	p.Pos.Value = motorPos
	p:Voar(p.PontoHeroi, 0.3)
	p:Rodopio(1, 1)
	p:Clarao("#FFFFFF", 0.9, 0)
	local disco = p:Disco(V3(0, Y + 2.5, 0), 6, OURO, OURO2)
	p:Escalar(disco, 0.05, 1, 0.4)
	p:Anel(V3(0, Y + 8, -3), 6, 36, 1.1, "#FFFFFF", { Giro = ANG(rad(90), 0, 0), N = 34, Larg = 1.1 })
	p:Anel(V3(0, Y + 2.8, 0), 6, 26, 0.9, p.Cor2, { N = 28, Larg = 1 })
	p:Subindo(12, 15, 18, { "#FFFFFF", OURO2, p.Cor2 }, { Tam = 0.36, Y = Y + 1, Tempo = 2.4 })
	p:Titulo({ Y = 0.17 })
	p:Esperar(0.95)
end
