--!nonstrict
-- SECRETO · o jogo "quebra": terminal de erro, apagão, olhos no escuro, um rasgo no mundo e a tela se estilhaça.
local Kit = require(script.Parent.Parent.Kit)

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local rgb = Color3.fromRGB
local NEON = Enum.Material.Neon
local VERMELHO = rgb(255, 24, 72)
local RUIDO = { "#", "%", "&", "@", "$", "?", "/", "0", "1", "X", "=", "+" }

local function embaralhar(texto: string, certo: number): string
	local saida = {}
	for i = 1, #texto do
		saida[i] = if i <= certo then string.sub(texto, i, i) else RUIDO[math.random(#RUIDO)]
	end
	return table.concat(saida)
end

return function(p)
	local gui = p.Gui
	-- chiado: faixas que piscam em lugares aleatórios
	local faixas = {}
	for _ = 1, 16 do
		table.insert(faixas, Kit.Novo("Frame", { Name = "Faixa", BorderSizePixel = 0, ZIndex = 9, Visible = false, Parent = gui }))
	end
	local ruido, conta = 0.35, 0
	p:Sempre(function(dt)
		conta += dt
		if conta < 0.05 then
			return
		end
		conta = 0
		for i, f in faixas do
			f.Visible = math.random() < ruido
			f.Position = UDim2.fromScale(math.random() * 0.9 - 0.1, math.random())
			f.Size = UDim2.fromScale(0.15 + math.random() * 0.9, 0.006 + math.random() * 0.035)
			f.BackgroundColor3 = if i % 4 == 0 then VERMELHO elseif i % 4 == 1 then rgb(0, 255, 230) elseif i % 4 == 2 then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
			f.BackgroundTransparency = 0.15 + math.random() * 0.5
		end
	end)
	p:Som("estatica")
	p:Tremer(0.5, 0.5)
	p:Cam(V3(2, 9, 25), V3(0, 3, 0), 0.08, 50, Enum.EasingStyle.Linear)
	p:Esperar(0.25)

	-- terminal de erro
	ruido = 0.12
	local preto = p:Cobrir("#050308", 0.12, 7)
	local console = Kit.Novo("Frame", { Name = "Console", BackgroundTransparency = 1, Position = UDim2.fromScale(0.08, 0.16), Size = UDim2.fromScale(0.84, 0.66), ZIndex = 8, Parent = gui }, { Kit.Novo("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local LINHAS = {
		{ "> puxar_linha()", "#9BFFB0", 0.3 },
		{ "> identificando animal...", "#9BFFB0", 0.5 },
		{ "ERRO: este animal não consta no bestiário", "#FF184A", 0.55 },
		{ "ERRO: este animal não consta no planeta", "#FF184A", 0.5 },
		{ "> devolver_ao_mar()", "#9BFFB0", 0.5 },
		{ "ele não quer voltar.", "#FFFFFF", 0.75 },
	}
	for i, l in LINHAS do
		local t = Kit.Texto({ Nome = "Linha", Texto = l[1], Cor = Color3.fromHex(l[2]), Max = 34, Borda = false, Alinhar = "Esq", Tam = UDim2.new(1, 0, 0, 42), Ordem = i, Z = 8, Pai = console })
		t.FontFace = Font.fromEnum(Enum.Font.Code)
		p:Som("ping", { Tom = if l[2] == "#FF184A" then 0.4 else 1.6, Vol = 0.5 })
		if l[2] == "#FF184A" then
			p:Tremer(0.3, 0.2)
			ruido = 0.4
			p:Esperar(0.1)
			ruido = 0.12
		end
		p:Esperar(l[3])
	end

	-- apagão e olhos
	console:Destroy()
	ruido = 0
	p:Som("batida", { Tom = 0.5, Vol = 1.2 })
	p:Esperar(0.5)
	local olhos = {}
	for _, l in { -1, 1 } do
		local o = Kit.Novo("Frame", { Name = "Olho", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + l * 0.13, 0.46), Size = UDim2.fromOffset(170, 3), Rotation = l * -12, BackgroundColor3 = VERMELHO, BorderSizePixel = 0, ZIndex = 8, Parent = gui }, { Kit.Redondo(), Kit.Novo("UIGradient", { Color = ColorSequence.new(rgb(255, 120, 140), rgb(190, 0, 40)), Rotation = 90 }) })
		local pupila = Kit.Novo("Frame", { Name = "Pupila", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 16, 1.02, 0), BackgroundColor3 = rgb(10, 0, 4), BorderSizePixel = 0, ZIndex = 8, Parent = o }, { Kit.Redondo() })
		table.insert(olhos, { O = o, P = pupila })
	end
	local function olhar(alt: number, x: number, t: number)
		for _, o in olhos do
			p:Anima(o.O, t, { Size = UDim2.fromOffset(170, alt) }, Enum.EasingStyle.Back)
			p:Anima(o.P, t, { Position = UDim2.fromScale(x, 0.5) })
		end
	end
	p:Som("grave", { Tom = 0.6, Vol = 0.8 })
	olhar(64, 0.5, 0.3)
	p:Esperar(0.45)
	olhar(64, 0.22, 0.18)
	p:Esperar(0.3)
	olhar(64, 0.78, 0.2)
	p:Esperar(0.32)
	olhar(4, 0.5, 0.08)
	p:Esperar(0.12)
	olhar(96, 0.5, 0.1)
	p:Som("alarme", { Tom = 0.4, Vol = 1.4 })
	p:Esperar(0.28)

	-- o mundo volta... errado
	for _, o in olhos do
		o.O:Destroy()
	end
	p:Ceu({
		Hora = 0, Ambiente = rgb(126, 70, 84), Externo = rgb(120, 56, 72), Brilho = 1.2, Ar = rgb(46, 0, 14), ArFundo = rgb(150, 0, 34), Densidade = 0.46, Nevoa = 2.6,
		Agua = rgb(74, 0, 16), AguaTransp = 0.2, Nuvens = 0, Tinta = rgb(255, 214, 220), Saturacao = -0.1, Contraste = 0.2,
	}, 0.05)
	-- cubos soltos do cenário
	local cubos = {}
	for i = 1, 30 do
		local k = 1 + (i * 7 % 5) * 0.8
		local a = i * 2.4
		local pos = V3(math.sin(a) * (12 + i % 6 * 3.5), 1 + (i * 5 % 19), -4 + math.cos(a) * (6 + i % 7 * 3))
		if pos.Z > 9 then
			pos = V3(pos.X, pos.Y, -pos.Z)
		end
		local g, por = p:Grupo(CF(p.S + pos) * ANG(i, i * 2, 0))
		por("bloco", V3(k, k, k), CF(), "#07040B")
		for _, e in { V3(1, 1, 0), V3(-1, 1, 0), V3(1, -1, 0), V3(-1, -1, 0) } do
			por("bloco", V3(0.12, 0.12, k), CF(e * k / 2), if i % 5 == 0 then "#00FFE6" else VERMELHO, { Mat = NEON })
		end
		table.insert(cubos, { G = g, B = g.CFrame, F = i })
	end
	local passoCubo = 0
	p:Sempre(function(dt, t)
		passoCubo += dt
		if passoCubo > 0.07 then
			passoCubo = 0
			for _, c in cubos do
				-- alguns "teleportam" um tiquinho, como um jogo com defeito
				local pulo = if math.random() < 0.12 then V3(math.random(-3, 3), math.random(-2, 2), 0) else Vector3.zero
				c.G.CFrame = (c.B + V3(0, math.sin(t * 0.9 + c.F) * 0.8, 0) + pulo) * ANG(t * 0.3, t * 0.4 + c.F, 0)
			end
		end
	end)
	-- rasgo no meio do ar
	local rasgo = Instance.new("Folder")
	rasgo.Name = "Rasgo"
	rasgo.Parent = p.Pasta
	local pontos = {}
	for i = 0, 9 do
		table.insert(pontos, V3((i % 2 * 2 - 1) * (1.4 + (i * 3 % 4) * 0.4), 20 - i * 2.3, -9))
	end
	local barras = {}
	for i = 1, #pontos - 1 do
		local a, b = p.S + pontos[i], p.S + pontos[i + 1]
		local cf = CFrame.lookAt((a + b) / 2, b, V3(0, 0, 1))
		local comp = (b - a).Magnitude
		table.insert(barras, { P = p:Peca("bloco", V3(0.2, 0.3, comp * 1.12), cf, VERMELHO, { Mat = NEON, Pai = rasgo }), L = comp, W = 9 - math.abs(i - 5) * 1.6 })
		table.insert(barras, { P = p:Peca("bloco", V3(0.05, 0.5, comp * 1.16), cf * CF(0, -0.35, 0), "#000000", { Mat = NEON, Pai = rasgo }), L = comp, W = 7.6 - math.abs(i - 5) * 1.5 })
	end
	p:Cam(V3(5, 6, 29), V3(0, 8, -4), 0, 62)
	p:Cam(V3(-4, 7, 26), V3(0, 7, -3), 3.2, 56, Enum.EasingStyle.Sine)
	preto:Destroy()
	ruido = 0.3
	p:Som("estatica", { Tom = 0.8 })
	p:Clarao(VERMELHO, 0.4, 0.1)
	p:Tremer(1, 0.5)
	p:Esperar(0.22)
	ruido = 0.05
	p:Som("espada", { Tom = 0.5, Vol = 1.3 })
	for _, b in barras do
		p:Anima(b.P, 0.55, { Size = V3(math.max(b.W, 0.6), b.P.Size.Y, b.P.Size.Z) }, Enum.EasingStyle.Back)
	end
	p:Tremer(0.35, 1.6)
	p:Esperar(0.45)

	-- a silhueta atravessa o rasgo
	p:Bicho(6.6, true)
	p:Por(V3(0, 7, -13))
	p.Vigor = 2.6
	p:Voar(V3(0, 7, 0), 1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	p:Som("grave", { Tom = 0.9 })
	p:Esperar(0.75)
	for i = 1, 3 do -- pisca entre sombra e animal
		ruido = 0.7
		p:Som("estatica", { Tom = 1.4, Vol = 0.6, Dura = 0.2 })
		p:Bicho(6.6, i % 2 == 0)
		p:Esperar(0.07)
		p:Bicho(6.6, i % 2 == 1)
		ruido = 0.1
		p:Esperar(0.09)
	end

	-- a tela se estilhaça
	p:Bicho(6.6)
	p:Clarao("#FFFFFF", 0.5, 0)
	p:Som("explosao", { Tom = 1.4 })
	p:Som("estouro", { Tom = 0.7, Vol = 1.6 })
	p:Tremer(1.7, 0.7)
	p:Explodir(V3(0, 7, -2), 4.5, { VERMELHO, "#FFFFFF", "#07040B", "#00FFE6" }, { Mat = NEON, N = 24 })
	for i = 1, 34 do
		local x, y = (i * 0.381966) % 1, ((i * 0.7548) % 1)
		local w = 60 + (i * 37 % 110)
		local caco = Kit.Novo("Frame", { Name = "Caco", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), Size = UDim2.fromOffset(w, w * (0.35 + i % 4 * 0.2)), Rotation = i * 47, BackgroundColor3 = if i % 3 == 0 then rgb(255, 190, 205) else rgb(235, 245, 255), BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 9, Parent = gui }, { Kit.Novo("UIStroke", { Color = if i % 4 == 0 then VERMELHO else Color3.new(1, 1, 1), Thickness = 2, Transparency = 0.2 }) })
		p:Anima(caco, 0.7 + (i % 5) * 0.12, { Position = UDim2.fromScale(x + (x - 0.5) * 0.6, 1.4), Rotation = i * 47 + 220, BackgroundTransparency = 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		p:Sumir(caco, 1.3)
	end
	ruido = 0.04
	p.Vigor = 1.8
	p.PontoHeroi = V3(0, 7, 0)
	p:Rodopio(1, 0.8)
	local titulo = p:Titulo({ Y = 0.17 })
	titulo.FontFace = Font.fromEnum(Enum.Font.Code)
	for certo = 0, 8 do
		titulo.Text = embaralhar("SECRETO!", certo)
		p:Nota(certo * 2 - 12, 0.6)
		p:Esperar(0.09)
	end
	titulo.TextColor3 = VERMELHO
	p:Esperar(0.9)
end
