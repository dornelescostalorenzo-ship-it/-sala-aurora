--!nonstrict
-- SECRETO · o jogo "quebra": terminal de erro, apagão, olhos de pixel no escuro, um rasgo no mundo e a tela se estilhaça.
local Kit = require(script.Parent.Parent.Kit)

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rgb = Color3.fromRGB
local NEON = Enum.Material.Neon
local VERMELHO, CIANO, PRETO = rgb(255, 24, 72), rgb(0, 255, 230), rgb(7, 4, 11)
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
			f.Size = UDim2.fromScale(0.1 + math.random() * 0.7, 0.005 + math.random() * 0.026)
			f.BackgroundColor3 = if i % 4 == 0 then VERMELHO elseif i % 4 == 1 then CIANO elseif i % 4 == 2 then Color3.new(1, 1, 1) else Color3.new(0, 0, 0)
			f.BackgroundTransparency = 0.15 + math.random() * 0.5
		end
	end)
	p:Som("estatica")
	p:Tremer(0.5, 0.5)
	p:Cam(V3(2, 9, 25), V3(0, 3, 0), 0.08, 50, Enum.EasingStyle.Linear)
	p:Esperar(0.25)

	-- terminal de erro
	ruido = 0.1
	local preto = p:Cobrir("#050308", 0.12, 7)
	local console = Kit.Novo("Frame", { Name = "Console", BackgroundTransparency = 1, Position = UDim2.fromScale(0.08, 0.16), Size = UDim2.fromScale(0.84, 0.66), ZIndex = 8, Parent = gui }, { Kit.Novo("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
	for i, l in {
		{ "> puxar_linha()", "#9BFFB0", 0.28 },
		{ "> identificando animal...", "#9BFFB0", 0.45 },
		{ "ERRO: este animal não consta no bestiário", "#FF184A", 0.5 },
		{ "ERRO: este animal não consta no planeta", "#FF184A", 0.45 },
		{ "> devolver_ao_mar()", "#9BFFB0", 0.45 },
		{ "ele não quer voltar.", "#FFFFFF", 0.7 },
	} do
		local t = Kit.Texto({ Nome = "Linha", Texto = l[1], Cor = Color3.fromHex(l[2]), Max = 36, Borda = false, Alinhar = "Esq", Tam = UDim2.new(1, 0, 0, 44), Ordem = i, Z = 8, Pai = console })
		t.FontFace = Font.fromEnum(Enum.Font.Code)
		p:Som("ping", { Tom = if l[2] == "#FF184A" then 0.4 else 1.6, Vol = 0.5 })
		if l[2] == "#FF184A" then
			p:Tremer(0.3, 0.2)
			ruido = 0.4
			p:Esperar(0.1)
			ruido = 0.1
		end
		p:Esperar(l[3])
	end

	-- apagão e olhos de pixel
	console:Destroy()
	ruido = 0
	p:Som("batida", { Tom = 0.5, Vol = 1.2 })
	p:Esperar(0.45)
	local PX = 24
	local LINHAS = { { 3, 4 }, { 1, 7 }, { 0, 9 }, { 1, 8 }, { 2, 6 } } -- { onde começa, quantos pixels }
	local olhos = {}
	for _, l in { -1, 1 } do
		local caixa = Kit.Novo("Frame", { Name = "Olho", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + l * 0.15, 0.46), Size = UDim2.fromOffset(9 * PX, 5 * PX), BackgroundTransparency = 1, ZIndex = 8, Parent = gui })
		local linhas = {}
		for i, d in LINHAS do
			local x = if l < 0 then d[1] else 9 - d[1] - d[2] -- o olho direito é espelhado: ficam bravos
			linhas[i] = Kit.Novo("Frame", { Name = "Pixels", Position = UDim2.fromOffset(x * PX, (i - 1) * PX), Size = UDim2.fromOffset(d[2] * PX, PX + 1), BackgroundColor3 = if i <= 2 then rgb(255, 84, 112) else VERMELHO, BorderSizePixel = 0, Visible = false, ZIndex = 8, Parent = caixa })
		end
		local pupila = Kit.Novo("Frame", { Name = "Pupila", Position = UDim2.fromOffset(4 * PX, PX), Size = UDim2.fromOffset(PX, 3 * PX), BackgroundColor3 = rgb(10, 0, 4), BorderSizePixel = 0, Visible = false, ZIndex = 9, Parent = caixa })
		table.insert(olhos, { Caixa = caixa, L = linhas, P = pupila })
	end
	-- abertura: 0 (fechado) a 3 (escancarado); x: para onde olha, em pixels
	local function olhar(abertura: number, x: number)
		for _, o in olhos do
			for i, f in o.L do
				f.Visible = math.abs(i - 3) < abertura
			end
			o.P.Visible = abertura >= 2
			o.P.Position = UDim2.fromOffset((4 + x) * PX, PX)
		end
		p:Som("ping", { Tom = 0.3, Vol = 0.25 })
	end
	p:Som("grave", { Tom = 0.6, Vol = 0.8 })
	for _, q in { { 1, 0, 0.07 }, { 2, 0, 0.07 }, { 3, 0, 0.4 }, { 3, -2, 0.28 }, { 3, 2, 0.3 }, { 1, 0, 0.06 }, { 0, 0, 0.08 } } do
		olhar(q[1], q[2])
		p:Esperar(q[3])
	end
	olhar(3, 0)
	ruido = 0.3
	for _, o in olhos do
		p:Anima(Kit.Novo("UIScale", { Parent = o.Caixa }), 0.3, { Scale = 2.1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	p:Som("alarme", { Tom = 0.4, Vol = 1.4 })
	p:Tremer(0.8, 0.4)
	p:Esperar(0.3)

	-- o mundo volta... errado
	for _, o in olhos do
		o.Caixa:Destroy()
	end
	p:Ceu({
		Hora = 0, Ambiente = rgb(126, 70, 84), Externo = rgb(120, 56, 72), Brilho = 1.2, Ar = rgb(46, 0, 14), ArFundo = rgb(150, 0, 34), Densidade = 0.5, Nevoa = 2.8,
		Agua = rgb(74, 0, 16), Nuvens = 0, Tinta = rgb(255, 214, 220), Saturacao = -0.1, Contraste = 0.2,
	}, 0.05)
	local chao, grade = p:Grupo(p:CF(0, 0.25, 0)) -- a água vira uma grade de computador
	for i = -5, 5 do
		grade("bloco", V3(0.22, 0.1, 76), CF(i * 7.6, 0, -10), VERMELHO, { Mat = NEON, Transp = 0.25 })
		grade("bloco", V3(76, 0.1, 0.22), CF(0, 0, i * 7.6 - 10), VERMELHO, { Mat = NEON, Transp = 0.25 })
	end
	-- cubos soltos do cenário
	local cubos = {}
	for i = 1, (if p.Leve then 14 else 26) do
		local k = 1.2 + (i * 7 % 5) * 0.9
		local a = i * 2.4
		local pos = V3(math.sin(a) * (13 + i % 6 * 3.5), 1 + (i * 5 % 19), -5 - math.abs(math.cos(a)) * (6 + i % 7 * 3))
		local g, por = p:Grupo(CF(p.S + pos) * ANG(i, i * 2, 0))
		por("bloco", V3(k, k, k), CF(), PRETO)
		for _, e in { V3(1, 1, 0), V3(-1, 1, 0), V3(1, -1, 0), V3(-1, -1, 0) } do
			por("bloco", V3(0.14, 0.14, k * 1.02), CF(e * k / 2), if i % 4 == 0 then CIANO else VERMELHO, { Mat = NEON })
		end
		table.insert(cubos, { G = g, B = g.CFrame, F = i })
	end
	local passo = 0
	p:Sempre(function(dt, t)
		passo += dt
		if passo > 0.07 then
			passo = 0
			for _, c in cubos do
				-- alguns "teleportam" um tiquinho, como um jogo com defeito
				local pulo = if math.random() < 0.12 then V3(math.random(-3, 3), math.random(-2, 2), 0) else Vector3.zero
				c.G.CFrame = (c.B + V3(0, math.sin(t * 0.9 + c.F) * 0.8, 0) + pulo) * ANG(t * 0.3, t * 0.4 + c.F, 0)
			end
			chao.CFrame = p:CF(if math.random() < 0.06 then math.random(-2, 2) else 0, 0.25, 0)
		end
	end)
	-- rasgo no meio do ar: miolo preto, borda vermelha e um fantasma ciano deslocado
	local barras = {}
	local pontos = {}
	local rasgo = p:Solto("rasgo", p:CF(0, 0, -9), { Sombra = false })
	for _, c in rasgo or {} do
		table.insert(barras, { P = c, W = c.Size.X })
		c.Size = V3(0.06, c.Size.Y, c.Size.Z)
	end
	for i = 0, 9 do
		pontos[i + 1] = V3((i % 2 * 2 - 1) * (1.4 + (i * 3 % 4) * 0.4), 21 - i * 2.4, -9)
	end
	if not rasgo then
		for i = 1, #pontos - 1 do
			local a, b = p.S + pontos[i], p.S + pontos[i + 1]
			local cf = CFrame.lookAt((a + b) / 2, b, V3(0, 0, 1))
			local comp, larg = (b - a).Magnitude, 10 - math.abs(i - 5) * 1.8
			for _, d in { { larg, CIANO, 0.9, -1.1 }, { larg, VERMELHO, 0, 0 }, { larg * 0.8, Color3.new(1, 1, 1), 0.3, 0 }, { larg * 0.72, PRETO, 0.6, 0 }, { larg * 0.6, rgb(150, 0, 44), 0.9, 0 } } do
				table.insert(barras, { P = p:Peca("bloco", V3(0.1, 0.4, comp * 1.14), cf * CF(d[4], if d[2] == CIANO then -d[3] else d[3], 0), d[2], { Mat = if d[2] == PRETO then nil else NEON }), W = d[1] })
			end
		end
	end
	p:Cam(V3(5, 6, 27), V3(0, 8, -4), 0, 64)
	p:Cam(V3(-4, 7, 24), V3(0, 7.5, -3), 3, 56, Enum.EasingStyle.Sine)
	preto:Destroy()
	p:Som("estatica", { Tom = 0.8 })
	p:Clarao(VERMELHO, 0.4, 0.1)
	p:Tremer(1, 0.5)
	p:Esperar(0.22)
	ruido = 0.05
	p:Som("espada", { Tom = 0.5, Vol = 1.3 })
	for _, b in barras do
		p:Anima(b.P, 0.5, { Size = V3(math.max(b.W, 0.5), b.P.Size.Y, b.P.Size.Z) }, Enum.EasingStyle.Back)
	end
	p:Tremer(0.35, 1.6)
	p:Esperar(0.42)

	-- a silhueta atravessa o rasgo
	p:Bicho(6.6, true)
	p:Contorno(VERMELHO)
	p.Vigor = 2.6
	p:Por(V3(0, 7, -13))
	p:Voar(V3(0, 7, 0), 1.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	p:Som("grave", { Tom = 0.9 })
	local parar = p:Linhas("#FF184A", { N = 24, Forca = 0.5, Dura = 1.4 })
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
	parar()

	-- a tela se estilhaça
	local vidro = p:Vidro(0.5, 0.48, "#FFFFFF", { N = 13, Raio = 0.9 })
	p:Som("estouro", { Tom = 0.7, Vol = 1.6 })
	p:Impacto(nil, 3)
	vidro:Destroy()
	p:Bicho(6.6)
	p:Clarao("#FFFFFF", 0.5, 0)
	p:Som("explosao", { Tom = 1.4 })
	p:Tremer(1.7, 0.7)
	p:Explodir(V3(0, 7, -2), 4.5, { VERMELHO, "#FFFFFF", PRETO, CIANO }, { Mat = NEON, Forma = "pixel", N = if p.Leve then 12 else 24 })
	for i = 1, (if p.Leve then 18 else 32) do
		local x, y = (i * 0.381966) % 1, ((i * 0.7548) % 1)
		local w = 60 + (i * 37 % 110)
		local caco = Kit.Novo("Frame", { Name = "Caco", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), Size = UDim2.fromOffset(w, math.round(w * (0.35 + i % 4 * 0.2))), Rotation = i * 47, BackgroundColor3 = if i % 3 == 0 then rgb(255, 190, 205) else rgb(235, 245, 255), BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 9, Parent = gui }, { Kit.Novo("UIStroke", { Color = if i % 4 == 0 then VERMELHO else Color3.new(1, 1, 1), Thickness = 2, Transparency = 0.2 }) })
		p:Anima(caco, 0.7 + (i % 5) * 0.12, { Position = UDim2.fromScale(x + (x - 0.5) * 0.6, 1.4), Rotation = i * 47 + 220, BackgroundTransparency = 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		p:Sumir(caco, 1.3)
	end
	ruido = 0.04
	p.Vigor = 1.8
	p.PontoHeroi = V3(0, 7, 0)
	p:Rodopio(1, 0.8)
	local disco = p:Disco(V3(0, 7 - p.Chao - 0.4, 0), 6, VERMELHO, rgb(255, 130, 160))
	p:Escalar(disco, 0.05, 1, 0.35)
	-- o nome da raridade se decifra sozinho
	local fantasma = p:Letreiro("????????", CIANO, { Y = 0.17, Max = 92, De = 1, Borda = false })
	fantasma.Position = UDim2.new(0.5, -5, 0.17, 3)
	local titulo = p:Letreiro("????????", VERMELHO, { Y = 0.17, Max = 92, De = 1 })
	for certo = 0, 8 do
		titulo.Text = embaralhar("SECRETO!", certo)
		fantasma.Text = titulo.Text
		p:Nota(certo * 2 - 12, 0.6)
		p:Tremer(0.12, 0.08)
		p:Esperar(0.09)
	end
	p:Esperar(0.55)
	titulo:Destroy()
	fantasma:Destroy()
end
