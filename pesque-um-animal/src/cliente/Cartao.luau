--!nonstrict
-- Ficha do animal fisgado: nome, raridade, chance, peso, renda e para onde ele foi.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Mutacoes = require(C.Mutacoes)
local Raridades = require(C.Raridades)
local Estado = require(script.Parent.Estado)
local Kit = require(script.Parent.Kit)
local Sons = require(script.Parent.Sons)

local Cartao = {}
local Novo = Kit.Novo

local function linha(pai, ordem: number, icone: string, texto: string, cor: Color3?)
	local f = Novo("Frame", { Name = "Linha", Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, LayoutOrder = ordem, Parent = pai })
	Kit.Texto({ Texto = icone, Max = 26, Borda = false, Tam = UDim2.fromOffset(40, 36), Pai = f })
	Kit.Texto({ Texto = texto, Max = 24, Cor = cor or Kit.Cor.Texto, Borda = false, Alinhar = "Esq", Tam = UDim2.new(1, -48, 1, 0), Pos = UDim2.fromOffset(46, 0), Pai = f })
	return f
end

local function selo(pai, texto: string, cor: Color3, x: number, y: number, giro: number)
	local s = Kit.Caixa({ Nome = "Selo", Tam = UDim2.fromOffset(132, 42), Pos = UDim2.new(x, 0, y, 0), Ancora = Vector2.new(0.5, 0.5), Cor = cor, Canto = 12, Z = 6, Pai = pai })
	s.Rotation = giro
	Kit.Texto({ Texto = texto, Max = 26, Tam = UDim2.new(1, -12, 0.84, 0), Pos = UDim2.new(0, 6, 0.08, 0), Z = 6, Pai = s })
	local e = Novo("UIScale", { Scale = 2.4, Parent = s })
	Kit.Anima(e, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	return s
end

--[[ r = resposta do servidor (Animal, Mutacao, Fator, Novo, Recorde, Perfeito, NoCercado, Vendido).
	fechar: função que devolve true quando o jogador tocou; auto: segundos para fechar sozinho. ]]
function Cartao.Mostrar(r, fechar: () -> boolean, auto: number?)
	local continuar = false
	local a = Animais.PorId[r.Animal]
	local rar = Raridades.PorId[a.Raridade]
	local cor = Raridades.CorTexto(rar.Id)
	local mut = r.Mutacao and Mutacoes.PorId[r.Mutacao]
	local fora = UDim2.new(1, 460, 0.52, 0)
	local dentro = UDim2.new(1, -30, 0.52, 0)
	local alto = 398 + (if mut then 36 else 0)
	local f = Kit.Caixa({ Nome = "Cartao", Tam = UDim2.fromOffset(410, alto), Pos = fora, Ancora = Vector2.new(1, 0.5), Cor = Kit.Cor.Creme, Canto = 24, Esp = 5, Borda = cor, Z = 3, Pai = Kit.Topo })
	local faixa = Kit.Caixa({ Nome = "Faixa", Tam = UDim2.new(1, -56, 0, 50), Pos = UDim2.new(0.5, 0, 0, -24), Ancora = Vector2.new(0.5, 0), Cor = rar.Cor, Canto = 16, Esp = 4, Z = 4, Pai = f })
	Novo("UIGradient", { Color = ColorSequence.new(rar.Cor2:Lerp(Color3.new(1, 1, 1), 0.2), Color3.new(1, 1, 1)), Rotation = 90, Parent = faixa })
	Kit.Texto({ Texto = Formatar.Maiusculas(rar.Nome), Max = 32, Esp = 3, Tam = UDim2.new(1, -20, 0.84, 0), Pos = UDim2.new(0, 10, 0.08, 0), Z = 5, Pai = faixa })
	Kit.Texto({ Nome = "NomeAnimal", Texto = a.Nome, Max = 38, Cor = Kit.Cor.Branco, Esp = 3.5, Tam = UDim2.new(1, -40, 0, 52), Pos = UDim2.fromOffset(20, 34), Pai = f })
	Kit.Texto({ Texto = a.Texto, Max = 19, Cor = Kit.Cor.Texto, Borda = false, Tam = UDim2.new(1, -48, 0, 50), Pos = UDim2.fromOffset(24, 88), Pai = f })

	local corpo = Novo("Frame", { Name = "Dados", BackgroundTransparency = 1, Position = UDim2.fromOffset(34, 146), Size = UDim2.new(1, -60, 0, 190), Parent = f }, { Novo("UIListLayout", { Padding = UDim.new(0, 0), SortOrder = Enum.SortOrder.LayoutOrder }) })
	linha(corpo, 1, "🎲", Formatar.Chance(a.Chance), cor:Lerp(Color3.new(0, 0, 0), 0.25))
	linha(corpo, 2, "⚖️", Formatar.Peso(Formulas.Peso(a.Id, r.Fator)) .. (if r.Recorde and not r.Novo then "  (recorde!)" else ""))
	if mut then
		linha(corpo, 3, mut.Icone, `{mut.Nome}: rende {Formatar.Numero(mut.Mult)}x`, mut.Cor:Lerp(Color3.new(0, 0, 0), 0.3))
	end
	local renda = Formulas.Renda(a.Id, r.Mutacao, r.Fator) * (Estado.Dados.MultDinheiro or 1)
	linha(corpo, 4, "💵", Formatar.Dinheiro(renda) .. " por segundo", Color3.fromRGB(38, 140, 60))
	local destino = if r.Vendido then `Vendido por {Formatar.Dinheiro(r.Vendido)}` elseif r.NoCercado then "Já está no seu cercado" else "Guardado na mochila"
	linha(corpo, 5, if r.Vendido then "🪙" elseif r.NoCercado then "🏡" else "🎒", destino)

	local bt = Kit.Botao({ Texto = if auto then "Pesca automática" else "Continuar", Cor = if auto then Kit.Cor.Azul else Kit.Cor.Verde, Tam = UDim2.new(1, -110, 0, 54), Pos = UDim2.new(0.5, 0, 1, -18), Ancora = Vector2.new(0.5, 1), Max = 28, Z = 4, Pai = f, Ao = function()
		continuar = true
	end })
	bt.Name = "Continuar"

	Kit.Anima(f, 0.4, { Position = dentro }, Enum.EasingStyle.Back)
	Sons.Tocar("abrir")
	task.wait(0.34)
	if r.Novo then
		selo(f, "NOVO!", Kit.Cor.Vermelho, 0.03, 0.1, -14)
		Sons.Acorde({ 0, 4, 7, 12 }, 0.07, 0.7)
	end
	if r.Fator >= 2 then
		selo(f, "GIGANTE!", Kit.Cor.Laranja, 0.97, 0.36, 10)
		Sons.Tocar("batida", { Tom = 0.8 })
	end
	if r.Perfeito then
		selo(f, "PERFEITO!", Kit.Cor.Roxo, 0.9, 0.02, 9)
	end
	local fim = if auto then os.clock() + auto else math.huge
	while not continuar and not fechar() and os.clock() < fim do
		task.wait()
	end
	Kit.Anima(f, 0.2, { Position = fora }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(0.22, function()
		f:Destroy()
	end)
end

return Cartao
