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
	local t = Kit.Texto({ Texto = texto, Max = 58, Ital = true, Esp = 6, Tam = UDim2.fromScale(1, if sub then 0.62 else 1), Z = 6, Pai = s })
	Kit.Gradiente(cor:Lerp(BRANCO, 0.5), cor).Parent = t
	if sub then
		Kit.Texto({ Nome = "Sub", Texto = sub, Max = 32, Ital = true, Esp = 4, Tam = UDim2.fromScale(1, 0.36), Pos = UDim2.fromScale(0, 0.62), Z = 6, Pai = s })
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
	Novo("Frame", { Name = "Sombra", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(1.2, 0, 0, 330), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = f }, {
		Novo("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.6), NumberSequenceKeypoint.new(1, 0.12) }) }),
	})

	-- raridade e nome
	local topo = if mut then -286 else -252
	local titulo = Letras.Nova({ Texto = Formatar.Maiusculas(rar.Nome), Cor = cor, Cor2 = rar.Cor2, Max = 50, Esp = 5, Pos = UDim2.new(0.5, 0, 1, topo), Z = 4, Pai = f })
	local nome = Letras.Nova({ Texto = Formatar.Maiusculas(a.Nome), Max = 84, Esp = 6.5, Pos = UDim2.new(0.5, 0, 1, topo + 64), Z = 5, Pai = f })
	local t1 = Letras.Bater(titulo, if veloz then 0.01 else 0.035, not veloz)
	task.wait(if veloz then 0.02 else math.min(t1 * 0.6, 0.3))
	local t2 = Letras.Cair(nome, if veloz then 0.01 else 0.03, true)
	task.wait(if veloz then 0.05 else math.min(t2 * 0.5, 0.4))
	if mut then
		local m = Kit.Texto({ Nome = "Mutacao", Texto = `{mut.Icone} {Formatar.Maiusculas(mut.Nome)} · RENDE {Formatar.Numero(mut.Mult)}X`, Max = 32, Ital = true, Esp = 4, Z = 5, Pai = f, Tam = embaixo(0, 38).Tam, Pos = UDim2.new(0.5, 0, 1, -164), Ancora = Vector2.new(0.5, 0.5) })
		Kit.Gradiente(mut.Cor:Lerp(BRANCO, 0.6), mut.Cor:Lerp(BRANCO, 0.12)).Parent = m
		Kit.Anima(Novo("UIScale", { Scale = 0.2, Parent = m }), 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	end

	-- chance · peso · renda, contando
	local fila = Novo("Frame", { Name = "Dados", BackgroundTransparency = 1, Size = UDim2.fromOffset(1100, 46), Position = UDim2.new(0.5, 0, 1, -122), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5, Parent = f }, {
		Novo("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local kg = Formulas.Peso(a.Id, r.Fator)
	local renda = Formulas.Renda(a.Id, r.Mutacao, r.Fator) * (Estado.Dados.MultDinheiro or 1)
	local dados = {
		{ Larg = 340, Cor = cor:Lerp(BRANCO, 0.12), Texto = function(s)
			return Formatar.Maiusculas(Formatar.Chance(math.max(1, a.Chance ^ s)))
		end },
		{ Larg = 230, Cor = Kit.Cor.Ciano, Texto = function(s)
			return Formatar.Peso(math.max(0.1, kg * s ^ 2))
		end },
		{ Larg = 300, Cor = Kit.Cor.Dinheiro, Texto = function(s)
			return "+" .. Formatar.Dinheiro(renda * s ^ 2) .. "/S"
		end },
	}
	for i, d in dados do
		d.T = Kit.Texto({ Nome = "Dado" .. i, Texto = d.Texto(0), Max = 38, Ital = true, Esp = 4.5, Cor = d.Cor, Tam = UDim2.new(0, d.Larg, 1, 0), Ordem = i, Z = 5, Pai = fila })
		d.E = Novo("UIScale", { Scale = 0.01, Parent = d.T })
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

	local destino = if r.Vendido then `🪙 Vendido por {Formatar.Dinheiro(r.Vendido)}` elseif r.NoCercado then "🏡 Já está no seu cercado" else "🎒 Guardado na mochila"
	local linha = embaixo(-80, 28)
	linha.Texto, linha.Max, linha.Fina, linha.Cor, linha.Z, linha.Pai, linha.Nome = `{destino}   ·   “{a.Texto}”`, 21, true, Color3.fromRGB(226, 232, 246), 5, f, "Destino"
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
	dica.Texto, dica.Max, dica.Ital, dica.Esp, dica.Z, dica.Pai, dica.Nome = if auto then "PESCA AUTOMÁTICA..." else "TOQUE PARA CONTINUAR", 25, true, 3.5, 5, f, "Continuar"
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
