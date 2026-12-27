--!nonstrict
-- PRIMORDIAL · tudo é sugado para um ponto, o nada, a explosão, uma galáxia e a constelação do animal.
local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local NEON = Enum.Material.Neon

-- cor do arco-íris (0..1) em tom vivo
local function iris(h: number, s: number?, v: number?): Color3
	return Color3.fromHSV(h % 1, s or 0.6, v or 1)
end

-- Liga cada ponto ao vizinho já ligado mais próximo: vira o desenho de uma constelação.
local function ligar(pontos: { Vector3 }): { { number } }
	local usados, linhas = { [1] = true }, {}
	for _ = 2, #pontos do
		local melhor, de, para = math.huge, 1, 1
		for i in usados do
			for j, q in pontos do
				if not usados[j] then
					local d = (pontos[i] - q).Magnitude
					if d < melhor then
						melhor, de, para = d, i, j
					end
				end
			end
		end
		usados[para] = true
		table.insert(linhas, { de, para })
	end
	return linhas
end

return function(p)
	local O = V3(0, 260, 0) -- o vazio fica bem acima do mapa
	p:Barras()
	p:Cam(V3(0, 7, 27), V3(0, 8, 0), 0.4, 78)

	-- 1. o mundo é sugado
	p:Som("espada", { Tom = 0.4, Dura = 3 })
	p:Tremer(0.5, 1.1)
	local semente = p:Peca("bola", V3(1, 1, 1), p:CF(0, 8, 0), "#FFFFFF", { Mat = NEON })
	p:Anima(semente, 1, { Size = V3(3.4, 3.4, 3.4) })
	for i = 1, 46 do
		local a, e = i * 2.4, (i * 0.618 % 1) * 2 - 1
		local r = 24 + i % 6 * 3
		local pos = V3(math.sin(a) * r, 8 + e * 16, math.cos(a) * r * 0.6 - 4)
		local c = p:Peca(if i % 2 == 0 then "bloco" else "bola", V3(1.6, 1.6, 1.6) * (0.6 + i % 4 * 0.3), CF(p.S + pos) * ANG(i, i, 0), iris(i * 0.07), { Mat = NEON })
		p:Anima(c, 0.55 + i % 7 * 0.08, { CFrame = p:CF(0, 8, 0) * ANG(9, i, 7), Size = V3(0.1, 0.1, 3) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		p:Sumir(c, 1.1)
	end
	for i = 0, 5 do
		p:Nota(12 - i * 4, 0.7)
		p:Esperar(0.13)
	end
	local preto = p:Cobrir("#000000", 0.35, 7)
	p:Cam(V3(0, 8, 9), V3(0, 8, 0), 0.4, 40, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	p:Esperar(0.42)

	-- 2. o nada
	for _, d in { V3(1, 0, 0), V3(-1, 0, 0), V3(0, 1, 0), V3(0, -1, 0), V3(0, 0, 1), V3(0, 0, -1) } do
		local a = V3(math.abs(d.X), math.abs(d.Y), math.abs(d.Z))
		p:Peca("bloco", V3(400, 400, 400) - a * 396, CF(p.S + O + d * 170), "#000000", { Mat = NEON })
	end
	p:Ceu({ Hora = 12, Ambiente = rgb(176, 160, 206), Externo = rgb(176, 160, 206), Brilho = 2.2, Densidade = 0, Nevoa = 0, Nuvens = 0, Saturacao = 0.18 }, 0.05)
	semente.CFrame = CF(p.S + O)
	semente.Size = V3(0.2, 0.2, 0.2)
	p:Cam(O + V3(0, 0, 30), O, 0, 50)
	p:Anima(preto, 0.3, { BackgroundTransparency = 1 })
	p:Sumir(preto, 0.32)
	p:Esperar(0.4)
	local frase = p:Letreiro("No começo não havia nada.", "#FFFFFF", { Y = 0.74, Max = 34, Esp = 0, Borda = false, De = 1 })
	p:Som("batida", { Tom = 0.6 })
	p:Anima(semente, 0.12, { Size = V3(1, 1, 1) })
	p:Anima(semente, 0.5, { Size = V3(0.4, 0.4, 0.4) }, nil, nil, 0.14)
	p:Esperar(1.05)
	frase.Text = "E o nada estava com tédio."
	p:Som("batida", { Tom = 0.7 })
	p:Anima(semente, 0.12, { Size = V3(1.6, 1.6, 1.6) })
	p:Anima(semente, 0.5, { Size = V3(0.6, 0.6, 0.6) }, nil, nil, 0.14)
	p:Esperar(1.05)
	frase:Destroy()
	p:Anima(semente, 0.35, { Size = V3(0.05, 0.05, 0.05) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	p:Som("espada", { Tom = 0.9 })
	p:Esperar(0.45)

	-- 3. BANG
	semente:Destroy()
	p:Clarao("#FFFFFF", 1.1, 0)
	p:Tremer(2.4, 1.6)
	p:Som("explosao", { Tom = 0.7, Vol = 1.3 })
	p:Som("grave", { Vol = 1.3 })
	p:Cam(O + V3(0, 4, 44), O, 0.35, 88, Enum.EasingStyle.Quart)
	for i = 0, 4 do
		p:Anel(O, 2, 60 + i * 14, 1.5 + i * 0.25, iris(i * 0.2), { Giro = ANG(rad(20 + i * 34), 0, rad(i * 40)), N = 40, Larg = 2.4, Alt = 0.8, Estilo = Enum.EasingStyle.Quart })
	end
	for i = 1, 60 do
		local dir = V3(math.sin(i * 2.4) * math.sqrt(1 - ((i / 30) - 1) ^ 2), (i / 30) - 1, math.cos(i * 2.4) * math.sqrt(1 - ((i / 30) - 1) ^ 2))
		local c = p:Peca("bloco", V3(0.7, 0.7, 5), CFrame.lookAt(p.S + O + dir * 2, p.S + O + dir * 9), iris(i / 60, 0.5), { Mat = NEON })
		p:Anima(c, 1 + i % 5 * 0.12, { CFrame = c.CFrame + dir * (70 + i % 4 * 12), Size = V3(0.2, 0.2, 9), Transparency = 1 }, Enum.EasingStyle.Quart)
		p:Sumir(c, 1.6)
	end

	-- 4. estrelas, galáxia e planetas
	for i = 1, 90 do
		local a, y = i * 2.39996, ((i * 0.618034) % 1) * 2 - 1
		local r = 120 + i % 5 * 8
		local pos = V3(math.sin(a) * r * 0.95, y * 84, -math.abs(math.cos(a)) * r)
		local k = 0.5 + (i * 7 % 6) * 0.22
		p:Peca("bola", V3(k, k, k), CF(p.S + O + pos), if i % 5 == 0 then "#A8E8FF" elseif i % 7 == 0 then "#FFC8F0" else "#FFFFFF", { Mat = NEON })
	end
	local galaxia, por = p:Grupo(CF(p.S + O + V3(0, 1, -34)) * ANG(rad(58), 0, rad(14)))
	por("elip", V3(13, 4.6, 13), CF(), "#FFE9FA", { Transp = 0.25 })
	por("bola", V3(6.4, 6.4, 6.4), CF(), "#FFFFFF", { Mat = NEON })
	por("bola", V3(10, 10, 10), CF(), "#FF9BE8", { Mat = NEON, Transp = 0.7 })
	for braco = 0, 2 do
		for k = 1, 34 do
			local r = 5 + k * 0.92
			local a = rad(braco * 120 + k * 10.5)
			local desvio = math.sin(k * 5.1 + braco) * (0.7 + k * 0.05)
			local tam = 2.5 - k * 0.045 + (k * 3 % 4) * 0.2
			por("bola", V3(1, 1, 1) * tam, CF(math.sin(a) * (r + desvio), math.sin(k * 3.3) * 0.7, math.cos(a) * (r + desvio)), iris(0.86 - k / 34 * 0.36, 0.35 + k / 34 * 0.35), { Mat = NEON, Transp = 0.08 + (k % 3) * 0.16 })
		end
	end
	p:Escalar(galaxia, 0.02, 1, 1.5, Enum.EasingStyle.Quint)
	p:Sempre(function(dt)
		galaxia.CFrame *= ANG(0, dt * 0.32, 0)
	end)
	for i, d in { { "#FF9A5A", "#FFD9A0", 5, -34, 13 }, { "#5AC8FF", "#E4FBFF", 3.6, 32, -9 }, { "#B889FF", "#FFD1F5", 4.4, 38, 17 } } do
		local mundo, m = p:Grupo(CF(p.S + O + V3(0, 0, -20)))
		m("elip", V3(2, 2, 2) * d[3], CF(), d[1])
		m("elip", V3(2.04, 0.7, 2.04) * d[3], CF(0, d[3] * 0.15, 0) * ANG(0.2, 0, 0.1), d[2], { Transp = 0.15 })
		if i ~= 2 then
			for j = 0, 23 do
				m("bloco", V3(d[3] * 0.48, 0.16, d[3] * 0.4), ANG(0.35, 0, 0.3) * ANG(0, rad(j * 15), 0) * CF(0, 0, -d[3] * 1.75), if j % 2 == 0 then d[2] else "#FFFFFF", { Transp = 0.15 })
			end
		end
		p:Anima(mundo, 1.6, { CFrame = CF(p.S + O + V3(d[4], d[5], -26)) }, Enum.EasingStyle.Quint)
		p:Girar(mundo, V3(0, 0.4, 0))
	end
	p:Esperar(0.7)
	p:Cam(O + V3(0, 3, 27), O + V3(0, 0, -6), 1.3, 62, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	p:Esperar(0.8)

	-- 5. a constelação do animal
	p:Bicho(7.4, true)
	p:Por(O)
	local partes = {}
	for _, x in p.Modelo:GetChildren() do
		if x:IsA("BasePart") and x.Transparency < 1 then
			local s = x.Size
			table.insert(partes, { P = x.Position, V = s.X * s.Y * s.Z })
			x.Transparency = 1
		end
	end
	table.sort(partes, function(a, b)
		return a.V > b.V
	end)
	local pontos = {}
	for _, x in partes do
		local longe = true
		for _, q in pontos do
			longe = longe and (q - x.P).Magnitude > 1.7
		end
		if longe then
			table.insert(pontos, x.P)
		end
		if #pontos >= 15 then
			break
		end
	end
	local tracos = {}
	for i, q in pontos do
		local e = p:Peca("bola", V3(0.1, 0.1, 0.1), CF(q), "#FFFFFF", { Mat = NEON })
		p:Anima(e, 0.3, { Size = V3(0.75, 0.75, 0.75) }, Enum.EasingStyle.Back, nil, i * 0.03)
		table.insert(tracos, e)
	end
	p:Esperar(0.35)
	local ESCALA = { 0, 4, 7, 11, 12, 16, 19, 23, 24, 28, 31, 35, 36, 36, 36 }
	for i, l in ligar(pontos) do
		local a, b = pontos[l[1]], pontos[l[2]]
		local t = p:Peca("bloco", V3(0.16, 0.16, 0.1), CFrame.lookAt(a, b), iris(i / #pontos, 0.45), { Mat = NEON })
		p:Anima(t, 0.14, { Size = V3(0.16, 0.16, (b - a).Magnitude), CFrame = CFrame.lookAt((a + b) / 2, b) })
		table.insert(tracos, t)
		p:Nota(ESCALA[math.min(i, #ESCALA)] - 5, 0.6)
		p:Esperar(0.085)
	end
	p:Esperar(0.35)

	-- 6. ele abre os olhos
	p:Clarao("#FFFFFF", 0.9, 0)
	p:Som("vitoria", { Vol = 1.3 })
	p:Som("explosao", { Tom = 0.6 })
	p:Tremer(1.6, 0.9)
	for _, t in tracos do
		t:Destroy()
	end
	p:Bicho(7.4)
	p:Por(O)
	p.PontoHeroi = O
	p.Vigor = 1.8
	p:Rodopio(1, 1.2)
	p:Explodir(O, 4, { p.Cor, p.Cor2, "#FFFFFF" }, { Mat = NEON, N = 22 })
	local coroa, c = p:Grupo(CF(p.S + O))
	for i = 0, 35 do
		c("bloco", V3(1.75, 0.35, 0.35), ANG(0, rad(i * 10), 0) * CF(0, 0, -10.6), iris(i / 36), { Mat = NEON })
	end
	local volta = 0
	p:Sempre(function(dt, t)
		volta += dt
		coroa.CFrame = CF(p.S + O) * ANG(math.sin(t * 0.8) * 0.35 + 0.25, volta * 0.9, math.cos(t * 0.7) * 0.3)
	end)
	p:Escalar(coroa, 0.05, 1, 0.9)
	p:Cam(O + V3(-7, 3, 27), O, 1.2, 60)
	local titulo = p:Titulo({ Y = 0.17, Max = 92 })
	p:Sempre(function(_, t)
		titulo.TextColor3 = iris(t * 0.35, 0.55)
	end)
	for i = 0, 8 do
		p:Anel(O, 3, 22 + i * 3, 0.8, iris(i / 9), { Giro = ANG(rad(90), 0, 0), N = 34, Larg = 0.8 })
		p:Nota(({ 0, 4, 7, 12, 16, 19, 24, 28, 31 })[i + 1], 0.7)
		p:Esperar(0.15)
	end
	p:Esperar(0.6)
end
