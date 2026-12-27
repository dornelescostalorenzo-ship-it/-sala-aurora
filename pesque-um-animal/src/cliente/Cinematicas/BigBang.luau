--!nonstrict
-- PRIMORDIAL · tudo é sugado para um ponto, o nada, a explosão, uma galáxia e a constelação do animal.
local Letras = require(script.Parent.Parent.Letras)

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local NEON = Enum.Material.Neon

-- cor do arco-íris (0..1) em tom vivo
local function iris(h: number, s: number?, v: number?): Color3
	return Color3.fromHSV(h % 1, s or 0.6, v or 1)
end

-- Olha de a para b, mesmo que um esteja bem em cima do outro.
local function mira(a: Vector3, b: Vector3): CFrame
	return CFrame.lookAt(a, b, if math.abs((b - a).Unit.Y) > 0.95 then V3(1, 0, 0) else V3(0, 1, 0))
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
		local c = p:Peca(({ "caco", "gota", "caco2" })[i % 3 + 1], V3(1.6, 1.6, 1.6) * (0.6 + i % 4 * 0.3), CF(p.S + pos) * ANG(i, i, 0), iris(i * 0.07), { Mat = NEON })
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
		local c = p:Peca("bloco", V3(0.7, 0.7, 5), mira(p.S + O + dir * 2, p.S + O + dir * 9), iris(i / 60, 0.5), { Mat = NEON })
		p:Anima(c, 1 + i % 5 * 0.12, { CFrame = c.CFrame + dir * (70 + i % 4 * 12), Size = V3(0.2, 0.2, 9), Transparency = 1 }, Enum.EasingStyle.Quart)
		p:Sumir(c, 1.6)
	end

	-- 4. estrelas, galáxia e planetas
	local sorte = Random.new(11)
	for i = 1, (if p.Leve then 60 else 120) do
		local dir = Vector3.new(sorte:NextNumber(-1, 1), sorte:NextNumber(-0.75, 1), sorte:NextNumber(-1, -0.35)).Unit
		local pos = dir * sorte:NextNumber(118, 156)
		local k = sorte:NextNumber(0.5, 1.7)
		local cor = if i % 5 == 0 then "#A8E8FF" elseif i % 7 == 0 then "#FFC8F0" else "#FFFFFF"
		if i % 12 == 0 then -- de vez em quando, uma estrela em cruz
			p:Peca("estrela", V3(k * 7, k * 7, 0.6), CF(p.S + O + pos), cor, { Mat = NEON })
		end
		p:Peca("caco", V3(k, k, k), CF(p.S + O + pos) * ANG(0, 0, rad(45)), cor, { Mat = NEON })
	end
	local galaxia, por = p:Grupo(CF(p.S + O + V3(0, 1, -36)) * ANG(rad(52), 0, rad(16)))
	if not p:Vestir(galaxia, "galaxia", { Sombra = false }) then
		p.Oito(por, 6.5, 3.4, CF(), "#FFFFFF", { Mat = NEON })
		p.Oito(por, 10, 2.4, CF() * ANG(0, 0.4, 0), "#FFE9FA", { Mat = NEON, Transp = 0.25 })
		p.Oito(por, 14, 1.4, CF(), "#FF9BE8", { Mat = NEON, Transp = 0.6 })
		for braco = 0, 2 do
			for k = 1, (if p.Leve then 20 else 32) do
				local passo = if p.Leve then 1.6 else 1
				local r = 5 + k * passo * 0.98
				local a = rad(braco * 120 + k * passo * 10.5)
				local desvio = math.sin(k * 5.1 + braco) * (0.7 + k * 0.05)
				local tam = 2.7 - k * passo * 0.045 + (k * 3 % 4) * 0.25
				por("bloco", V3(tam * 1.5, tam * 0.5, tam), CF(math.sin(a) * (r + desvio), math.sin(k * 3.3) * 0.8, math.cos(a) * (r + desvio)) * ANG(0, a + 0.3, 0), iris(0.86 - k * passo / 32 * 0.36, 0.35 + k * passo / 32 * 0.4), { Mat = NEON, Transp = 0.04 + (k % 3) * 0.14 })
			end
		end
	end
	p:Escalar(galaxia, 0.02, 1, 1.5, Enum.EasingStyle.Quint)
	p:Sempre(function(dt)
		galaxia.CFrame *= ANG(0, dt * 0.32, 0)
	end)
	p:Planetas({
		{ -34, O.Y + 13, -30, 5.4, "#FF9A5A", "#FFD9A0", "#FFFFFF" },
		{ 33, O.Y - 10, -26, 3.8, "#5AC8FF", "#E4FBFF" },
		{ 38, O.Y + 17, -34, 4.8, "#B889FF", "#FFD1F5", "#FFFFFF" },
	}, 1.2)
	p:Esperar(0.7)
	p:Cam(O + V3(0, 3, 27), O + V3(0, 0, -6), 1.3, 62, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	p:Esperar(0.8)

	-- 5. a constelação do animal
	local ALTO = O + V3(0, 74, 0) -- um pedaço escuro do céu, longe da galáxia
	p:Cam(ALTO + V3(0, 1, 25), ALTO, 0.8, 58, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	p:Bicho(8.6, true, nil, 2)
	p:Por(ALTO)
	p:Esperar(0.55)
	-- candidatos: pontos do corpo; ficam os mais afastados entre si, que desenham o contorno
	local candidatos = p:Pontos()
	for _, x in p.Modelo:GetDescendants() do
		if x:IsA("BasePart") then
			x.Transparency = 1
		end
	end
	local pontos, perto = {}, {}
	local centro = p.S + ALTO
	local proximo, melhor = 1, -1
	for i, q in candidatos do
		perto[i] = math.huge
		if (q - centro).Magnitude > melhor then
			proximo, melhor = i, (q - centro).Magnitude
		end
	end
	for _ = 1, 17 do
		local novo = candidatos[proximo]
		table.insert(pontos, novo)
		melhor = 1.6
		local achou = nil
		for i, q in candidatos do
			local d = q - novo
			perto[i] = math.min(perto[i], V3(d.X, d.Y, d.Z * 0.35).Magnitude) -- vista de frente: profundidade conta pouco
			if perto[i] > melhor then
				achou, melhor = i, perto[i]
			end
		end
		if not achou then
			break
		end
		proximo = achou
	end
	local tracos = {}
	for i, q in pontos do
		local e = p:Peca("estrela", V3(0.1, 0.1, 0.1), CF(q), "#FFFFFF", { Mat = NEON })
		p:Anima(e, 0.3, { Size = V3(1, 1, 0.3) * (if i % 4 == 1 then 2.6 else 1.6) }, Enum.EasingStyle.Back, nil, i * 0.03)
		table.insert(tracos, e)
	end
	p:Esperar(0.35)
	local ESCALA = { 0, 4, 7, 11, 12, 16, 19, 23, 24, 28, 31, 35, 36, 36, 36 }
	for i, l in ligar(pontos) do
		local a, b = pontos[l[1]], pontos[l[2]]
		local t = p:Peca("bloco", V3(0.2, 0.2, 0.1), mira(a, b), iris(i / #pontos, 0.45), { Mat = NEON })
		p:Anima(t, 0.14, { Size = V3(0.2, 0.2, (b - a).Magnitude), CFrame = mira((a + b) / 2, b) })
		table.insert(tracos, t)
		p:Nota(ESCALA[math.min(i, #ESCALA)] - 5, 0.6)
		p:Esperar(0.085)
	end
	p:Esperar(0.35)

	-- 6. ele abre os olhos
	p:Impacto("#FFFFFF", 4)
	p:Som("vitoria", { Vol = 1.3 })
	p:Som("explosao", { Tom = 0.6 })
	p:Tremer(1.6, 0.9)
	for _, t in tracos do
		t:Destroy()
	end
	p:Bicho(7.4)
	p:Por(O)
	p:Cam(O + V3(4, 4, 33), O, 0, 74)
	p:Escalar(p.Raiz, 0.3, 1, 0.45)
	p.PontoHeroi = O
	p.Longe = 2.45
	p.Vigor = 1.8
	p:Rodopio(1, 1.2)
	p:Explodir(O, 4, { p.Cor, p.Cor2, "#FFFFFF" }, { Mat = NEON, N = if p.Leve then 12 else 22 })
	local fitas = p:Fitas(O, 3, 10.4, 2.8, { iris(0), iris(0.33), iris(0.66) }, { Larg = 0.22, Passos = 12, Voltas = 0.4, Vel = 1.3, Malha = "fitasiris", RaioMalha = 10.4 })
	p:Escalar(fitas, 0.05, 1, 0.8)
	local coroa, c = p:Grupo(CF(p.S + O))
	if not p:Vestir(coroa, "iris", { Sombra = false }) then
		for i = 0, 35 do
			c("bloco", V3(1.75, 0.35, 0.35), ANG(0, rad(i * 10), 0) * CF(0, 0, -10.6), iris(i / 36), { Mat = NEON })
		end
	end
	local volta = 0
	p:Sempre(function(dt, t)
		volta += dt
		coroa.CFrame = CF(p.S + O) * ANG(math.sin(t * 0.8) * 0.18 + 0.34, volta * 0.9, math.cos(t * 0.7) * 0.2) -- a frente do anel passa sempre por baixo do animal
	end)
	p:Escalar(coroa, 0.05, 1, 0.9)
	p:Cam(O + V3(-7, 3, 27), O, 1.2, 60)
	-- título em arco-íris, ondulando
	local titulo = Letras.Nova({ Texto = "PRIMORDIAL!", Cor = Color3.new(1, 1, 1), Max = 100, Esp = 6, Pos = UDim2.fromScale(0.5, 0.17), Z = 9, Pai = p.Gui })
	Letras.Bater(titulo, 0.06, true)
	Letras.Onda(titulo, 6, function(t, i)
		return iris(t * 0.4 - i * 0.07, 0.6)
	end)
	for i = 0, 8 do
		p:Anel(O, 3, 22 + i * 3, 0.8, iris(i / 9), { Giro = ANG(rad(90), 0, 0), N = 34, Larg = 0.8 })
		p:Nota(({ 0, 4, 7, 12, 16, 19, 24, 28, 31 })[i + 1], 0.7)
		p:Esperar(0.15)
	end
	p:Esperar(0.6)
end
