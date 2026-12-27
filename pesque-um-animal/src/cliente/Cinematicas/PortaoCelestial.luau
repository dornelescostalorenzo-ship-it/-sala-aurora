--!nonstrict
-- DIVINO · silêncio, acima das nuvens um portão de ouro se abre e o animal desce pela escada de luz.
local Sons = require(script.Parent.Parent.Sons)

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local NEON, METAL = Enum.Material.Neon, Enum.Material.Metal

return function(p)
	local Y = 90 -- altura do "céu" acima do mar
	p:Barras()
	local branco = p:Cobrir("#FFFFFF", 0.6)
	p:Cam(V3(0, 26, 20), V3(0, 60, -20), 0.6, 80, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	p:Som("abrir", { Tom = 0.5 })
	p:Esperar(0.65)

	p:Ceu({
		Hora = 10, Ambiente = rgb(196, 192, 214), Externo = rgb(204, 200, 220), Brilho = 2.6, Ar = rgb(255, 238, 214), ArFundo = rgb(170, 214, 255),
		Densidade = 0.3, Nevoa = 1.2, Nuvens = 0, Tinta = rgb(255, 252, 242), Saturacao = 0.12,
	}, 0.05)
	-- tapete de nuvens
	local n = 0
	for z = 0, 6 do
		for x = -4, 4 do
			n += 1
			local k = 2.5 + (n * 7 % 5) * 0.35
			p:Nuvem(x * 13 + (z % 2) * 6, Y - 5 + (n * 5 % 4) * 0.7, 12 - z * 11, k, "#FFFFFF", { Sombra = if n % 2 == 0 then "#E6EEFC" else "#FFF1E2" })
		end
	end
	-- portão
	local Z = -36
	for _, l in { -1, 1 } do
		p:Peca("cil", V3(3.2, 26, 3.2), p:CF(l * 11, Y + 13, Z), "#FFFDF5")
		for i = 0, 7 do
			p:Peca("cil", V3(0.5, 24, 0.5), p:CF(l * 11, Y + 13, Z) * ANG(0, rad(i * 45), 0) * CF(0, 0, -1.55), "#EFE6D2")
		end
		p:Peca("bloco", V3(5.2, 1.6, 5.2), p:CF(l * 11, Y + 0.8, Z), "#FFD45A", { Mat = METAL, Reflexo = 0.1 })
		p:Peca("bloco", V3(5.2, 1.4, 5.2), p:CF(l * 11, Y + 26.4, Z), "#FFD45A", { Mat = METAL, Reflexo = 0.1 })
		p:Peca("bola", V3(3.4, 3.4, 3.4), p:CF(l * 11, Y + 28.8, Z), "#FFE58A", { Mat = METAL, Reflexo = 0.2 })
	end
	for i = 0, 10 do
		local a = rad(180 * i / 10)
		p:Peca("bloco", V3(3.7, 1.7, 2.4), p:CF(math.cos(a) * 11, Y + 25 + math.sin(a) * 8.5, Z) * ANG(0, 0, a + rad(90)), if i % 2 == 0 then "#FFD45A" else "#FFFDF5")
	end
	local luz = p:Peca("bloco", V3(19, 27, 0.4), p:CF(0, Y + 13.5, Z - 1.5), "#FFFBE8", { Mat = NEON, Transp = 0.15 })
	local folhas = {}
	for _, l in { -1, 1 } do
		local folha, por = p:Grupo(p:CF(l * 9.4, Y + 1, Z))
		for i = 0, 4 do
			por("cil", V3(0.62, 22 + i * 0.9, 0.62), CF(-l * (0.6 + i * 2.05), 11.5 + i * 0.45, 0), "#FFCF4A", { Mat = METAL, Reflexo = 0.1 })
			por("bola", V3(1.1, 1.1, 1.1), CF(-l * (0.6 + i * 2.05), 23 + i * 0.9, 0), "#FFF0B5", { Mat = METAL })
		end
		for _, y in { 2, 11, 20.5 } do
			por("bloco", V3(9.2, 0.8, 0.8), CF(-l * 4.7, y, 0), "#FFE07A", { Mat = METAL })
		end
		por("bola", V3(3, 3, 3), CF(-l * 4.7, 11, 0.4), "#FFFFFF", { Mat = METAL, Reflexo = 0.2 })
		table.insert(folhas, { R = folha, L = l })
	end
	-- escada de luz
	local degraus = {}
	for i = 0, 9 do
		table.insert(degraus, p:Peca("bloco", V3(9.5, 0.5, 2.6), p:CF(0, Y + 7.6 - i * 0.8, Z + 4 + i * 2.9), if i % 2 == 0 then "#FFF6D0" else "#D9FAFF", { Mat = NEON, Transp = 1 }))
	end
	p:Cam(V3(0, Y + 9, 40), V3(0, Y + 15, -30), 0, 62)
	p:Anima(branco, 1, { BackgroundTransparency = 1 })
	p:Cam(V3(0, Y + 8, 26), V3(0, Y + 13, -30), 2.6, 62, Enum.EasingStyle.Sine)
	local function acorde(notas, vol)
		for _, nota in notas do
			Sons.Tocar("ping", { Tom = 0.5 * 2 ^ (nota / 12), Vol = vol, Dura = 5 })
		end
	end
	acorde({ 0, 7, 12 }, 0.5)
	p:Esperar(1)

	-- as portas se abrem
	acorde({ 5, 9, 12, 17 }, 0.55)
	p:Som("grave", { Tom = 0.7, Vol = 0.35 })
	p:Tremer(0.12, 1.6)
	for _, f in folhas do
		p:Anima(f.R, 1.7, { CFrame = f.R.CFrame * ANG(0, f.L * rad(106), 0) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	end
	local raios = p:Raios(p:CF(0, Y + 14, Z - 4), 20, 46, "#FFFFFF", "#FFEFB0", 0.42)
	p:Escalar(raios, 0.05, 1, 1.8, Enum.EasingStyle.Sine)
	p:Girar(raios, V3(0, 0, 0.12))
	p:Anima(luz, 1.4, { Transparency = 0 })
	for i, d in degraus do
		p:Anima(d, 0.4, { Transparency = 0.12 }, nil, nil, 0.3 + i * 0.09)
	end
	p:Esperar(1.25)

	-- o animal desce flutuando, com auréola e asas de luz
	acorde({ 7, 11, 14, 19 }, 0.55)
	p:Bicho(6)
	p:Por(V3(0, Y + 10 + p.Chao, Z + 2))
	p.Vigor = 1.1
	local halo, h = p:Grupo(CF(p.Pos.Value.Position))
	for i = 0, 27 do
		h("bloco", V3(1.15, 0.5, 0.5), ANG(0, 0, rad(i * 360 / 28)) * CF(0, 8.4, 0), if i % 7 == 0 then "#FFFFFF" else "#FFE27A", { Mat = NEON })
		if i % 4 == 0 then
			h("bloco", V3(0.6, 2.6, 0.4), ANG(0, 0, rad(i * 360 / 28)) * CF(0, 10.2, 0), "#FFF6D0", { Mat = NEON, Transp = 0.1 })
		end
	end
	local asas, w = p:Grupo(CF(p.Pos.Value.Position))
	for _, l in { -1, 1 } do
		for i = 0, 7 do
			local comp = 11 - math.abs(i - 2) * 1.1
			local g = ANG(0, 0, l * rad(-24 - i * 15)) * CF(0, 3 + comp / 2, 0)
			w("elip", V3(2.1, comp, 0.5), g, if i % 2 == 0 then "#FFFFFF" else "#D9FAFF", { Transp = 0.12 })
			w("elip", V3(1.1, comp * 0.62, 0.6), g * CF(0, -comp * 0.12, 0.1), "#A9F2FF", { Transp = 0.15 })
		end
	end
	p:Escalar(asas, 0.05, 1, 1.5, Enum.EasingStyle.Back)
	local meio = V3(0, p.Modelo:GetAttribute("Centro").Y, 0)
	local giro = 0
	p:Sempre(function(dt, t)
		giro += dt * 0.5
		local c = p.Pos.Value.Position + meio + V3(0, math.sin(t * 2.2) * p.Flutua, -3)
		halo.CFrame = CF(c) * ANG(0, 0, giro)
		asas.CFrame = CF(c + V3(0, -1, 0)) * ANG(math.sin(t * 2) * 0.05, 0, 0)
	end)
	p.PontoHeroi = V3(0, Y + p.Chao + 2.5, 0)
	p:Voar(p.PontoHeroi, 1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	p:Cam(V3(-6, Y + 10, 27), V3(0, Y + 8, -4), 1.7, 60, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	-- penas caindo
	local pena = 0
	p:Sempre(function(dt)
		pena += dt * 7
		while pena > 1 do
			pena -= 1
			local x, z = math.random(-22, 22), math.random(-14, 14)
			local f = p:Peca("elip", V3(0.7, 0.16, 2.2), p:CF(x, Y + 26, z) * ANG(0, x, 0.4), if x % 2 == 0 then "#FFFFFF" else "#DDF8FF")
			p:Anima(f, 4, { CFrame = p:CF(x + math.random(-6, 6), Y - 2, z) * ANG(1, x + 5, -0.6) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			p:Sumir(f, 4)
		end
	end)
	for i = 1, 8 do
		p:Nota(({ 0, 4, 7, 11, 12, 16, 19, 24 })[i], 0.35)
		p:Esperar(0.2)
	end
	acorde({ 0, 7, 12, 16, 19, 24 }, 0.5)
	p:Som("vitoria", { Tom = 0.9, Vol = 0.8 })
	p:Clarao("#FFFFFF", 1, 0.1)
	p:Anel(V3(0, Y + 8, -3), 6, 34, 1.2, "#FFFFFF", { Giro = ANG(rad(90), 0, 0), N = 40, Larg = 1 })
	p:Titulo({ Y = 0.17 })
	p:Esperar(1)
end
