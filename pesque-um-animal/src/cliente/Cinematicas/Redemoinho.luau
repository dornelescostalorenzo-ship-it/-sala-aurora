--!nonstrict
-- ÉPICO · o céu fica roxo, abre um redemoinho, três raios caem e o animal emerge entre cristais.
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local NEON = Enum.Material.Neon

return function(p)
	p:Ceu({
		Hora = 20.4, Ambiente = rgb(128, 96, 176), Externo = rgb(128, 92, 180), Brilho = 1.2, Ar = rgb(120, 70, 190), ArFundo = rgb(60, 20, 120),
		Densidade = 0.42, Nevoa = 2.2, Agua = rgb(62, 22, 128), Nuvens = 0.96, NuvemCor = rgb(74, 44, 128), Tinta = rgb(242, 228, 255), Contraste = 0.12,
	}, 0.3)
	p:Cam(V3(0, 17, 23), V3(0, 0, 0), 0.01, 66)
	p:Som("grave", { Vol = 0.5 })
	p:Tremer(0.2, 2.6)

	-- redemoinho: degraus escurecendo e cinco braços em espiral
	local olho, por = p:Grupo(p:CF(0, 0.2, 0))
	if not p:Vestir(olho, "olho", { Sombra = false }) then
		for i, d in { { 17, "#4A1F8C" }, { 13.6, "#381570" }, { 10.2, "#270D54" }, { 7, "#180638" }, { 4, "#05010F" } } do
			p.Oito(por, d[1] * 2, 0.12, CF(0, i * 0.06, 0) * ANG(0, i * 0.4, 0), d[2])
		end
		for braco = 0, 4 do
			for k = 0, 9 do
				local r = 2.8 + k * 1.5
				local a = rad(braco * 72 + k * 27)
				local cor = if k % 3 == 0 then p.Cor2 elseif k % 3 == 1 then p.Cor else "#F3E4FF"
				por("bloco", V3(0.6 + k * 0.1, 0.4, 1.5 + k * 0.28), ANG(0, a, 0) * CF(0, 0.5, -r) * ANG(0, rad(68), 0), cor, { Mat = NEON })
			end
		end
	end
	p:Escalar(olho, 0.05, 1, 0.6, Enum.EasingStyle.Quad)
	p:Girar(olho, V3(0, 6, 0))
	p:Cam(V3(-7, 9, 24), V3(0, 3, 0), 1.5, 66, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	p:Esperar(0.45)

	-- a sombra sobe devagar enquanto os raios caem
	p:Bicho(6.8, true, nil, 2)
	p:Contorno(p.Cor2)
	p:Por(V3(0, -10, 0))
	p.Vigor = 2.4
	p:Voar(V3(0, 8, 0), 1.1, Enum.EasingStyle.Sine)
	for i, x in { -11, 12, 0 } do
		local alvo = V3(if i == 3 then 0 else x * 0.8, 0.4, if i == 3 then 0 else -3)
		p:Raio(V3(x * 1.7, 74, -16), alvo, if i == 3 then "#FFFFFF" else p.Cor2, 0.7 + i * 0.4, 0.34, { N = 9, Abre = 0.06 })
		p:Raio(V3(x * 1.2, 44, -10), alvo + V3(i * 2 - 4, 0, 2), p.Cor, 0.45, 0.26, { N = 6 })
		p:Clarao(if i == 3 then "#FFFFFF" else p.Cor2, 0.26, 0.72 - i * 0.12)
		p:Tremer(0.4 + i * 0.35, 0.35)
		p:Som("explosao", { Tom = 1.5 - i * 0.25, Vol = 0.5 + i * 0.15 })
		p:Anel(alvo, 0.8, 7 + i * 3, 0.45, p.Cor2, { Larg = 0.9 })
		p:Nota(i * 5 - 5, 0.8)
		-- onde o raio bate nasce um punhado de cristais
		if i < 3 then
			local onde = V3(x * 1.12, 0, -6)
			local c, cr = p:Grupo(p:CF(onde.X, -9, onde.Z) * ANG(0, 0, rad(-x * 1.2)))
			if not p:Vestir(c, "cristal", { CF = CF(0, 1, 0) * ANG(0, i, 0), Escala = 2.5 }) then
				p.Cristal(cr, CF(0, 1, 0), 2.3, p.Cor, p.Cor2)
				p.Cristal(cr, CF(2.4, -0.8, 0.8) * ANG(rad(10), 0, rad(-26)), 1.4, p.Cor, p.Cor2)
				p.Cristal(cr, CF(-2.2, -1, 1) * ANG(rad(12), 0, rad(24)), 1.3, p.Cor, p.Cor2)
			end
			p:Anima(c, 0.3, { CFrame = p:CF(onde.X, 2.2, onde.Z) * ANG(0, 0, rad(-x * 1.2)) }, Enum.EasingStyle.Back)
		end
		p:Esperar(if i == 3 then 0.02 else 0.36)
	end

	-- o terceiro raio acerta em cheio: a sombra ganha cor
	p:Impacto(p.Cor2, 3)
	p:Bicho(6.8)
	p:Por(V3(0, 8, 0))
	p:Som("aguaGrande")
	p:Som("espada", { Tom = 1.2 })
	p:Rodopio(2, 1.2)
	p:Cam(V3(4, 7.5, 21), V3(0, 7.6, 0), 0.7, 60, Enum.EasingStyle.Back)
	p:Explodir(V3(0, 8, -1), 3.6, { p.Cor2, p.Cor, "#FFFFFF" }, { Mat = NEON, N = if p.Leve then 12 else 22 })
	-- trono de cristais brota em leque atrás dele
	for i = -3, 3 do
		local a = rad(i * 23)
		local alto = 3.5 - math.abs(i) * 0.36
		local pe = p:CF(math.sin(a) * 13, 0, -math.cos(a) * 12) * ANG(0, -a, 0) * ANG(rad(-12), 0, 0) * ANG(0, 0, rad(-i * 9))
		local c, cr = p:Grupo(pe * CF(0, -14, 0))
		if not p:Vestir(c, "cristal", { CF = ANG(0, i * 1.3, 0), Escala = alto }) then
			p.Cristal(cr, CF(0, 0, 0), alto, p.Cor, p.Cor2)
			p.Cristal(cr, CF(2.6, -3, 1.6) * ANG(0, 0, rad(-18)), alto * 0.5, p.Cor, p.Cor2)
		end
		p:Anima(c, 0.45, { CFrame = pe * CF(0, 4.6 - math.abs(i) * 0.5, 0) }, Enum.EasingStyle.Back, nil, math.abs(i) * 0.06)
	end
	-- lascas flutuam em órbita baixa
	local orbita, lasca = p:Grupo(p:CF(0, 3.4, 0))
	for i = 0, 5 do
		local cf = ANG(0, rad(i * 60), 0) * CF(0, math.sin(i * 2) * 0.9, -9.5) * ANG(rad(20), 0, rad(if i % 2 == 0 then 24 else -24))
		if not p:Vestir(orbita, "lasca", { CF = cf, Escala = 0.6 + i % 2 * 0.2 }) then
			p.Cristal(lasca, cf, 0.5, p.Cor, p.Cor2)
		end
	end
	p:Escalar(orbita, 0.05, 1, 0.8)
	p:Girar(orbita, V3(0, 1.1, 0))
	for i = 1, 5 do
		p:Nota(({ 3, 7, 10, 15, 19 })[i], 0.8)
		p:Anel(V3(0, 8, 0), 5 + i, 16 + i * 2, 0.6, if i % 2 == 0 then p.Cor else p.Cor2, { Giro = ANG(rad(60 + i * 16), 0, rad(i * 36)), Larg = 0.6, N = 26 })
		p:Esperar(0.12)
	end
	p:Girar(olho, V3(0, 2, 0))
	p.Vigor = 1.6
	p.PontoHeroi = V3(0, 8, 0)
	p:Subindo(12, 16, 15, { p.Cor2, p.Cor, "#FFFFFF" }, { Tam = 0.4 })
	p:Sempre(function(dt)
		if math.random() < dt * 0.9 then
			local x = math.random(-50, 50)
			p:Raio(V3(x, 70, -60), V3(x + math.random(-9, 9), 0, -52), p.Cor2, 0.7, 0.3, { N = 8 })
		end
	end)
	p:Esperar(0.35)
end
