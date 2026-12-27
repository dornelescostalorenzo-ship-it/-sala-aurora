--!nonstrict
--[[
	O letreiro final da pescaria: raridade batendo letra por letra, o nome caindo na tela, a chance,
	o peso e a renda contando até o valor certo. Fica embaixo, com o animal inteiro em cima.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Mutacoes = require(C.Mutacoes)
local Raridades = require(C.Raridades)
local Estado = require(script.Parent.Estado)
local Kit = require(script.Parent.Kit)
local Letras = require(script.Parent.Letras)
local Sons = require(script.Parent.Sons)

local Cartao = {}
local Novo = Kit.Novo
local BRANCO = Color3.new(1, 1, 1)

local function embaixo(y: number, alt: number, larg: number?)
	return { Tam = UDim2.fromOffset(larg or 1000, alt), Pos = UDim2.new(0.5, 0, 1, y), Ancora = Vector2.new(0.5, 0.5) }
end

-- Palavra grande e torta ao lado do animal ("NOVO!", "GIGANTE!"...).
local function selo(pai, texto: string, sub: string?, cor: Color3, x: number, y: number, giro: number)
	local s = Novo("Frame", { Name = "Selo", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), Size = UDim2.fromOffset(300, 100), Rotation = giro, ZIndex = 6, Parent = pai }, { Novo("UIScale", { Scale = 2.6 }) })
	local t = Kit.Texto({ Texto = texto, Max = 58, Esp = 5.5, Tam = UDim2.fromScale(1, if sub then 0.62 else 1), Z = 6, Pai = s })
	Kit.Gradiente(cor:Lerp(BRANCO, 0.5), cor).Parent = t
	if sub then
		Kit.Texto({ Nome = "Sub", Texto = sub, Max = 32, Esp = 3.5, Tam = UDim2.fromScale(1, 0.36), Pos = UDim2.fromScale(0, 0.62), Z = 6, Pai = s })
	end
	Kit.Anima(s.UIScale, 0.24, { Scale = 1 }, Enum.EasingStyle.Quad)
	Sons.Tocar("batida", { Tom = 1.5, Vol = 0.6 })
	return s
end

--[[ r = resposta do servidor (Animal, Mutacao, Fator, Novo, Recorde, Perfeito, NoCercado, Vendido).
	novoToque: cria uma função que devolve true quando o jogador tocar de novo; auto: segundos para fechar sozinho. ]]
function Cartao.Mostrar(r, novoToque: () -> () -> boolean, auto: number?)
	local a = Animais.PorId[r.Animal]
	local rar = Raridades.PorId[a.Raridade]
	local cor = Raridades.CorTexto(rar.Id)
	local mut = r.Mutacao and Mutacoes.PorId[r.Mutacao]
	local veloz = auto ~= nil and rar.Ordem < 5
	local f = Novo("Frame", { Name = "Cartao", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3, Parent = Kit.Topo })
	Novo("Frame", { Name = "Sombra", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(1.2, 0, 0, 330), BackgroundColor3 = Kit.Cor.Fundo, BorderSizePixel = 0, Parent = f }, {
		Novo("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.6), NumberSequenceKeypoint.new(1, 0.12) }) }),
	})

	-- raridade e nome
	local topo = if mut then -302 else -254
	local titulo = Letras.Nova({ Texto = Formatar.Maiusculas(rar.Nome), Cor = cor, Cor2 = rar.Cor2, Max = 52, Esp = 4.5, Pos = UDim2.new(0.5, 0, 1, topo), Z = 4, Pai = f })
	local nome = Letras.Nova({ Texto = Formatar.Maiusculas(a.Nome), Max = 90, Esp = 6, Pos = UDim2.new(0.5, 0, 1, topo + 64), Z = 5, Pai = f })
	local t1 = Letras.Bater(titulo, if veloz then 0.01 else 0.035, not veloz)
	task.wait(if veloz then 0.02 else math.min(t1 * 0.6, 0.3))
	local t2 = Letras.Cair(nome, if veloz then 0.01 else 0.03, true)
	task.wait(if veloz then 0.05 else math.min(t2 * 0.5, 0.4))
	if mut then
		local clara = mut.Cor:Lerp(BRANCO, 0.35)
		local m = Kit.Pilula({ Nome = "Mutacao", Icone3D = mut.Icone, Texto = `{Formatar.Maiusculas(mut.Nome)} · RENDE {Formatar.Numero(mut.Mult)}X`, Cor = clara, Tam = UDim2.fromOffset(430, 44), Pos = UDim2.new(0.5, 0, 1, -182), Ancora = Vector2.new(0.5, 0.5), Max = 27, Alinhar = "Meio", Z = 5, Pai = f })
		Kit.Anima(Novo("UIScale", { Scale = 0.2, Parent = m }), 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	end

	-- chance · peso · renda, contando
	local fila = Novo("Frame", { Name = "Dados", BackgroundTransparency = 1, Size = UDim2.fromOffset(1100, 54), Position = UDim2.new(0.5, 0, 1, -124), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5, Parent = f }, {
		Novo("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 18), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local kg = Formulas.Peso(a.Id, r.Fator)
	local renda = Formulas.Renda(a.Id, r.Mutacao, r.Fator) * (Estado.Dados.MultDinheiro or 1)
	local dados = {
		{ Larg = 316, Icone = "trevo", Cor = cor:Lerp(BRANCO, 0.25), Texto = function(s)
			return Formatar.Maiusculas(Formatar.Chance(math.max(1, a.Chance ^ s)))
		end },
		{ Larg = 234, Icone = "anzol", Cor = Kit.Cor.Ciano, Texto = function(s)
			return Formatar.Peso(math.max(0.1, kg * s ^ 2))
		end },
		{ Larg = 286, Icone = "dinheiro", Cor = Kit.Cor.Dinheiro, Texto = function(s)
			return "+" .. Formatar.Dinheiro(renda * s ^ 2) .. "/S"
		end },
	}
	for i, d in dados do
		local pilula
		pilula, d.T = Kit.Pilula({ Nome = "Dado" .. i, Icone3D = d.Icone, Texto = d.Texto(0), Max = 34, Cor = d.Cor, Alinhar = "Meio", Tam = UDim2.fromOffset(d.Larg, 50), Canto = 16, Esp = 3, Ordem = i, Z = 5, Pai = fila })
		d.E = Novo("UIScale", { Scale = 0.01, Parent = pilula })
		Kit.Anima(d.E, 0.26 + i * 0.07, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	local inicio, dura = os.clock(), if veloz then 0.2 else 0.65
	local contar
	contar = RunService.RenderStepped:Connect(function()
		local s = math.clamp((os.clock() - inicio) / dura, 0, 1)
		for _, d in dados do
			d.T.Text = d.Texto(1 - (1 - s) ^ 2)
		end
		if s >= 1 or not f.Parent then
			contar:Disconnect()
			for _, d in dados do
				d.T.Text = d.Texto(1)
			end
		end
	end)

	local destino = if r.Vendido then `Vendido por {Formatar.Dinheiro(r.Vendido)}` elseif r.NoCercado then "Já está no seu cercado" else "Guardado na mochila"
	local linha = embaixo(-78, 28)
	linha.Texto, linha.Max, linha.Fina, linha.Cor, linha.Z, linha.Pai, linha.Nome = `{destino}   ·   “{a.Texto}”`, 21, true, Kit.Cor.Texto2:Lerp(BRANCO, 0.45), 5, f, "Destino"
	Kit.Texto(linha)

	-- selos em volta do animal
	task.wait(if veloz then 0.05 else 0.22)
	if r.Novo then
		selo(f, "NOVO!", "no bestiário", Color3.fromRGB(255, 210, 50), 0.2, 0.3, -12)
		Sons.Acorde({ 0, 4, 7, 12 }, 0.07, 0.7)
	elseif r.Recorde then
		selo(f, "RECORDE!", Formatar.Peso(kg), Color3.fromRGB(80, 230, 255), 0.2, 0.3, -12)
	end
	if r.Fator >= 2 then
		selo(f, "GIGANTE!", `{Formatar.Numero(r.Fator)}x o tamanho`, Color3.fromRGB(255, 120, 40), 0.8, 0.3, 11)
	end
	if r.Perfeito then
		selo(f, "PUXADA PERFEITA!", nil, Color3.fromRGB(214, 120, 255), if r.Fator >= 2 then 0.82 else 0.8, if r.Fator >= 2 then 0.5 else 0.3, if r.Fator >= 2 then 6 else 10)
	end

	local dica = embaixo(-34, 30, 520)
	dica.Texto, dica.Max, dica.Esp, dica.Z, dica.Pai, dica.Nome = if auto then "PESCA AUTOMÁTICA..." else "TOQUE PARA CONTINUAR", 25, 3, 5, f, "Continuar"
	local pisca = Novo("UIScale", { Parent = Kit.Texto(dica) })

	-- só vale o toque dado depois que tudo apareceu
	local fechar = novoToque()
	local fim = if auto then os.clock() + auto else math.huge
	local t0 = os.clock()
	while not fechar() and os.clock() < fim do
		pisca.Scale = 1 + math.sin((os.clock() - t0) * 5) * 0.045
		task.wait()
	end
	contar:Disconnect()
	Sons.Tocar("abrir", { Tom = 0.9 })
	f:Destroy()
end

return Cartao
