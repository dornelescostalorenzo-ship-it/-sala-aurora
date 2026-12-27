--!nonstrict
-- ÉPICO · o céu fica roxo, abre um redemoinho, caem três raios e o animal emerge entre cristais.
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local NEON = Enum.Material.Neon

return function(p)
	p:Ceu({
		Hora = 19.4, Ambiente = rgb(128, 96, 176), Externo = rgb(128, 92, 180), Brilho = 1.3, Ar = rgb(120, 70, 190), ArFundo = rgb(60, 20, 120),
		Densidade = 0.42, Nevoa = 2.2, Agua = rgb(70, 26, 140), Nuvens = 0.96, NuvemCor = rgb(74, 44, 128), Tinta = rgb(242, 228, 255),
	}, 0.7)
	p:Cam(V3(0, 15, 24), V3(0, 0, 0), 0.7, 66)
	p:Som("grave", { Vol = 0.5 })
	p:Tremer(0.2, 2.6)

	-- redemoinho: discos escurecendo + braços em espiral
	local olho, por = p:Grupo(p:CF(0, 0.12, 0))
	for i, d in { { 15, "#4A1F8C" }, { 12, "#381570" }, { 9, "#270D54" }, { 6.2, "#180638" }, { 3.6, "#0A021C" } } do
		por("cil", V3(d[1] * 2, 0.1, d[1] * 2), CF(0, i * 0.05, 0), d[2])
	end
	for braco = 0, 4 do
		for k = 0, 9 do
			local r = 2.6 + k * 1.32
			local a = rad(braco * 72 + k * 27)
			local cor = if k % 3 == 0 then p.Cor2 elseif k % 3 == 1 then p.Cor else "#F3E4FF"
			por("bloco", V3(0.5 + k * 0.09, 0.3, 1.3 + k * 0.24), ANG(0, a, 0) * CF(0, 0.42, -r) * ANG(0, rad(68), 0), cor, { Mat = if k % 3 == 2 then nil else NEON, Transp = 0.12 + k * 0.035 })
		end
	end
	p:Escalar(olho, 0.05, 1, 0.8, Enum.EasingStyle.Quad)
	p:Girar(olho, V3(0, 5.5, 0))
	p:Bicho(5.8)
	p:Por(V3(0, -14, 0))
	p.Vigor = 3
	p:Esperar(0.75)

	-- três raios, cada um mais forte
	for i, x in { -9, 10, 0 } do
		local alvo = V3(if i == 3 then 0 else x * 0.35, 0.3, if i == 3 then 0 else 2)
		p:Raio(V3(x * 1.6, 70, -14), alvo, if i == 3 then "#FFFFFF" else p.Cor2, 0.5 + i * 0.3, 0.32, { N = 9, Abre = 0.06 })
		p:Raio(V3(x * 1.2, 40, -10), alvo + V3(i * 2 - 4, 0, 3), p.Cor, 0.35, 0.25, { N = 6 })
		p:Clarao(if i == 3 then "#FFFFFF" else p.Cor2, 0.28, 0.75 - i * 0.18)
		p:Tremer(0.4 + i * 0.35, 0.35)
		p:Som("explosao", { Tom = 1.5 - i * 0.25, Vol = 0.5 + i * 0.15 })
		p:Anel(alvo, 0.6, 5 + i * 3, 0.45, p.Cor2, { Larg = 0.6 })
		p:Nota(i * 5 - 5, 0.8)
		p:Esperar(if i == 3 then 0.12 else 0.3)
	end

	-- emerge girando, com cristais em volta
	p:Cam(V3(-3, 6, 27), V3(0, 6.5, 0), 0.8, 64, Enum.EasingStyle.Sine)
	p:Som("aguaGrande")
	p:Voar(V3(0, 7.5, 0), 1, Enum.EasingStyle.Back)
	p:Rodopio(2, 1.4)
	p:Pedacos(V3(0, 0, 0), 20, 11, 0.7, { p.Cor2, "#FFFFFF", p.Cor }, { Tempo = 1, Cai = 6 })
	local coroa, cristal = p:Grupo(p:CF(0, 7, 0))
	for i = 0, 7 do
		local giro = ANG(0, rad(i * 45), 0) * CF(0, math.sin(i * 2) * 2.4, -9.5) * ANG(rad(12), 0, rad(if i % 2 == 0 then 14 else -14))
		local k = 1 + (i % 3) * 0.3
		cristal("bloco", V3(1.1, 2.6, 1.1) * k, giro * ANG(0, rad(45), 0), if i % 2 == 0 then p.Cor else p.Cor2, { Mat = NEON, Transp = 0.08 })
		cristal("bloco", V3(0.78, 0.78, 0.78) * k, giro * CF(0, 1.3 * k, 0) * ANG(0, rad(45), 0) * ANG(rad(45), 0, rad(35)), "#FFFFFF", { Mat = NEON, Transp = 0.1 })
		cristal("bloco", V3(0.78, 0.78, 0.78) * k, giro * CF(0, -1.3 * k, 0) * ANG(0, rad(45), 0) * ANG(rad(45), 0, rad(35)), p.Cor2, { Mat = NEON, Transp = 0.1 })
	end
	p:Escalar(coroa, 0.05, 1, 0.9)
	p:Girar(coroa, V3(0, 1.5, 0))
	for i = 1, 4 do
		p:Nota(({ 3, 7, 10, 15 })[i], 0.8)
		p:Esperar(0.14)
	end
	p:Esperar(0.35)
	p:Explodir(V3(0, 7, 0), 3.4, { p.Cor2, p.Cor, "#FFFFFF" }, { Mat = NEON, N = 16 })
	p:Som("espada", { Tom = 1.2 })
	p:Clarao(p.Cor, 0.4, 0.35)
	p:Girar(olho, V3(0, 2, 0))
	p.Vigor = 1.6
	p.PontoHeroi = V3(0, 7, 0)
	p:Esperar(0.4)
end
