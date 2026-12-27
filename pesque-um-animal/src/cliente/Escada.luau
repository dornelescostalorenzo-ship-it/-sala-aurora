--!nonstrict
--[[
	A ESCADA DA SORTE: "1 em 2", "1 em 3", "1 em 5"... sobe degrau por degrau, muda de cor a cada
	raridade e trava no animal sorteado. Quanto mais raro, mais tempo ela continua subindo.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Formatar = require(C.Formatar)
local Raridades = require(C.Raridades)
local Fx = require(script.Parent.Fx)
local Kit = require(script.Parent.Kit)
local Sons = require(script.Parent.Sons)
local Vitrine = require(script.Parent.Vitrine)

local Escada = {}
local Novo = Kit.Novo

-- Menor "1 em X" de cada raridade: sai do bestiário, então acompanha qualquer mudança nas chances.
local MINIMA: { [string]: number } = {}
for _, a in Animais.Lista do
	MINIMA[a.Raridade] = math.min(MINIMA[a.Raridade] or math.huge, a.Chance)
end

local DEGRAUS = { 2, 3, 5, 9, 18, 40, 80, 160, 300, 550, 1200, 2700, 5500, 14000, 35000, 80000, 200000, 500000, 1.1e6, 3e6, 1e7, 2.5e7, 6e7 }

function Escada.Faixa(chance: number)
	local melhor = Raridades.Lista[1]
	for _, r in Raridades.Lista do
		if chance >= (MINIMA[r.Id] or math.huge) then
			melhor = r
		end
	end
	return melhor
end

-- Degraus até o animal: todos abaixo da chance dele e, no fim, a chance exata.
function Escada.Degraus(chance: number): { number }
	local lista = {}
	for _, d in DEGRAUS do
		if d < chance then
			table.insert(lista, d)
		end
	end
	table.insert(lista, chance)
	return lista
end

local function sombra(areaId: string, raridade: string): string?
	local opcoes = {}
	for _, a in Animais.Sorteio[areaId] do
		if a.Raridade == raridade then
			table.insert(opcoes, a.Id)
		end
	end
	return if #opcoes > 0 then opcoes[math.random(#opcoes)] else nil
end

--[[ o: Animal (id), Area (id), Ponto (Vector3 na água), Rapida (bool), Pular (função → true se o jogador tocou) ]]
function Escada.Subir(o)
	local animal = Animais.PorId[o.Animal]
	local final = Raridades.PorId[animal.Raridade]
	local degraus = Escada.Degraus(animal.Chance)
	local quadro = Novo("Frame", { Name = "Escada", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = Kit.Efeitos })
	local fundo = Novo("Frame", { Name = "Fundo", Size = UDim2.fromScale(1, 0.62), Position = UDim2.fromScale(0, 0.03), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.25, BorderSizePixel = 0, Parent = quadro }, {
		Novo("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(0.7, 0.35), NumberSequenceKeypoint.new(1, 1) }) }),
	})

	-- raios girando atrás do número
	local raios = Novo("Frame", { Name = "Raios", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.31), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, Parent = quadro })
	local feixes = {}
	for i = 1, 7 do
		table.insert(feixes, Novo("Frame", { Name = "Raio", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(46, 760), Rotation = i * 180 / 7, BackgroundTransparency = 0.45, BorderSizePixel = 0, Parent = raios }, {
			Novo("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.25), NumberSequenceKeypoint.new(1, 1) }) }),
		}))
	end
	Kit.Anima(raios, 14, { Rotation = 200 }, Enum.EasingStyle.Linear)

	local janela = Novo("Frame", { Name = "Sombra", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.31), Size = UDim2.fromOffset(300, 300), BackgroundTransparency = 1, Parent = quadro }, { Novo("UIScale", {}) })
	local numero = Kit.Texto({ Nome = "Numero", Texto = "", Max = 104, Esp = 7, Tam = UDim2.fromScale(0.8, 0.17), Pos = UDim2.fromScale(0.5, 0.31), Ancora = Vector2.new(0.5, 0.5), Z = 3, Pai = quadro })
	local pulsa = Novo("UIScale", { Parent = numero })
	local nome = Kit.Texto({ Nome = "Raridade", Texto = "", Max = 44, Esp = 4, Tam = UDim2.fromScale(0.6, 0.075), Pos = UDim2.fromScale(0.5, 0.435), Ancora = Vector2.new(0.5, 0.5), Z = 3, Pai = quadro })

	-- bolinhas: uma por raridade
	local trilha = Novo("Frame", { Name = "Trilha", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.525), Size = UDim2.fromOffset(9 * 44, 34), BackgroundTransparency = 1, Parent = quadro })
	local bolas = {}
	for i, r in Raridades.Lista do
		local b = Novo("Frame", { Name = r.Id, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, i * 44 - 22, 0.5, 0), Size = UDim2.fromOffset(22, 22), BackgroundColor3 = Color3.fromRGB(70, 70, 84), BorderSizePixel = 0, ZIndex = 2, Parent = trilha }, { Kit.Redondo(), Kit.Borda(Color3.fromRGB(24, 22, 34), 3) })
		table.insert(bolas, b)
	end

	local atual = 0
	local function pular(): boolean
		return o.Pular ~= nil and o.Pular()
	end
	local function esperar(t: number)
		local fim = os.clock() + t
		while os.clock() < fim and not pular() do
			task.wait()
		end
	end

	for i, chance in degraus do
		local ultimo = i == #degraus
		if not ultimo and pular() then
			continue
		end
		local r = if ultimo then final else Escada.Faixa(chance)
		local cor = Raridades.CorTexto(r.Id)
		local subiu = r.Ordem > atual
		numero.Text = if ultimo and r.Id == "secreto" then "1 em ????" else Formatar.Chance(chance)
		numero.TextColor3 = cor
		pulsa.Scale = if subiu then 1.5 else 1.25
		Kit.Anima(pulsa, 0.16, { Scale = 1 })
		Sons.Nota(i * 1.25 - 4, 0.8)
		if subiu then
			atual = r.Ordem
			nome.Text = Formatar.Maiusculas(r.Nome)
			nome.TextColor3 = cor
			for k, b in bolas do
				b.BackgroundColor3 = if k <= atual then Raridades.Lista[k].Cor else Color3.fromRGB(70, 70, 84)
				b.Size = if k == atual then UDim2.fromOffset(34, 34) else UDim2.fromOffset(22, 22)
			end
			for _, f in feixes do
				f.BackgroundColor3 = cor
			end
			janela:ClearAllChildren()
			local id = if ultimo then animal.Id else sombra(o.Area, r.Id)
			if id then
				Vitrine.Animal(id, { Silhueta = true, Pai = janela, Maximo = 30 })
			end
			if atual >= 3 then
				Sons.Tocar("espada", { Tom = 1 + atual * 0.08, Vol = 0.5 })
			end
			Fx.Anel(o.Ponto + Vector3.new(0, 0.2, 0), 1, 6 + atual * 1.6, 0.55, cor, { Larg = 0.7 })
			Fx.Pedacos(o.Ponto, 6 + atual * 2, 4 + atual * 0.8, 0.5, { cor, "#FFFFFF" }, { Tempo = 0.7 })
		end
		if not ultimo then
			local proxima = Escada.Faixa(degraus[i + 1])
			-- segura um instante antes de trocar de raridade
			esperar(if o.Rapida then 0.05 elseif proxima.Ordem > r.Ordem and r.Ordem >= 2 then 0.3 else 0.13)
		end
	end

	-- travou!
	Kit.Anima(pulsa, 0.12, { Scale = 1.22 })
	Sons.Tocar("batida", { Tom = 1.4 })
	Kit.Tremer(numero)
	esperar(if o.Rapida then 0.25 else 0.35 + math.min(final.Ordem, 6) * 0.07)
	Kit.Anima(pulsa, 0.2, { Scale = 0.2 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	Kit.Anima(fundo, 0.2, { BackgroundTransparency = 1 })
	task.wait(0.14)
	quadro:Destroy()
end

return Escada
