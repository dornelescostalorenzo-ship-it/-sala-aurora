--!nonstrict
-- Prêmio diário (sequência de 7 dias) e códigos promocionais.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local Rede = require(C.Rede)
local Avisos = require(script.Parent.Parent.Avisos)
local Estado = require(script.Parent.Parent.Estado)
local Hud = require(script.Parent.Parent.Hud)
local Kit = require(script.Parent.Parent.Kit)
local Sons = require(script.Parent.Parent.Sons)
local Vitrine = require(script.Parent.Parent.Vitrine)

local Cor = Kit.Cor
local ESPERA, PERDE = 20 * 3600, 48 * 3600
local ICONES = { Dinheiro = "dinheiro", ["Força"] = "halter" }
local hex = Color3.fromHex

return function()
	local janela
	local ui = { Dias = {} }

	local function situacao(): (number, number)
		local d = Estado.Dados.Diario
		local passou = os.time() - d.Ultimo
		local dia = if passou > PERDE then 0 else d.Dia
		return dia % #Config.Diario + 1, math.max(0, ESPERA - passou)
	end

	local function atualizar()
		if not Estado.Pronto then
			return
		end
		local dia, falta = situacao()
		Hud.Alerta("Prêmios", falta <= 0)
		if Kit.Aberta() ~= "Premios" or not ui.Pegar then
			return
		end
		for i, c in ui.Dias do
			local pego = i < dia
			local hoje = i == dia and falta <= 0
			c.Marca.Visible = hoje
			c.Brilho.Visible = hoje
			c.Escuro.Visible = pego
			c.Feito.Visible = pego
		end
		Kit.Vestir(ui.Pegar, if falta <= 0 then `PEGAR O PRÊMIO DO DIA {dia}` else `Volte em {Formatar.Tempo(falta)}`, if falta <= 0 then Cor.Verde else Cor.Cinza)
	end

	local function construir()
		local pai = janela.Conteudo
		local fila = Kit.Novo("Frame", { Name = "Dias", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 186), Parent = pai }, { Kit.Novo("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }) })
		for i, p in Config.Diario do
			local grande = i == #Config.Diario
			-- cartões dourados; o último dia mistura rosa, roxo e ciano
			local c = Kit.Caixa({ Nome = "Dia" .. i, Tam = UDim2.fromOffset(if grande then 150 else 108, 186), Cor = Color3.new(1, 1, 1), Borda = if grande then hex("#FFD9F6") else hex("#FFF3B0"), Esp = 3, Canto = 16, Ordem = i, Pai = fila })
			local cores = if grande then { "#FF7AD8", "#A855FF", "#3FC8FF" } else { "#FFEFA0", "#FFC42E", "#E08A08" }
			Kit.Novo("UIGradient", { Name = "Cores", Rotation = if grande then 60 else 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, hex(cores[1])), ColorSequenceKeypoint.new(0.5, hex(cores[2])), ColorSequenceKeypoint.new(1, hex(cores[3])) }), Parent = c })
			Kit.Brilho(c, if grande then Cor.Rosa else Cor.Amarelo, 16, 3, 1.3)
			Kit.Texto({ Texto = "DIA " .. i, Max = 24, Esp = 2.5, Tam = UDim2.new(1, -8, 0, 32), Pos = UDim2.fromOffset(4, 6), Pai = c })
			Kit.Halo(c, Color3.new(1, 1, 1), 96, UDim2.new(0.5, 0, 0, 84))
			Vitrine.Icone(if grande then "trofeu" else (ICONES[p.Texto] or "trevo"), { Tam = UDim2.new(1, -4, 0, 100), Pos = UDim2.fromOffset(2, 34), Pai = c })
			Kit.Texto({ Texto = string.gsub(p.Texto, " · ", "\n"), Max = 21, Esp = 2.5, Tam = UDim2.new(1, -10, 0, 48), Pos = UDim2.new(0, 5, 1, -53), Pai = c })
			Kit.Novo("Frame", { Name = "Escuro", BackgroundColor3 = Cor.Fundo, BackgroundTransparency = 0.35, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = c }, { Kit.Canto(16) })
			Kit.Novo("Frame", { Name = "Marca", BackgroundTransparency = 1, Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), ZIndex = 2, Parent = c }, { Kit.Canto(12), Kit.Borda(Color3.new(1, 1, 1), 4) })
			local certo = Kit.Icone("certo", { Tam = UDim2.fromOffset(92, 92), Pos = UDim2.fromScale(0.5, 0.5), Ancora = Vector2.new(0.5, 0.5), Z = 3, Pai = c })
			certo.Name = "Feito"
			table.insert(ui.Dias, c)
		end
		ui.Pegar = Kit.Botao({ Texto = "", Tam = UDim2.fromOffset(440, 62), Pos = UDim2.new(0.5, 0, 0, 206), Ancora = Vector2.new(0.5, 0), Canto = 18, Max = 30, Pai = pai, Ao = function()
			local ok, r = Rede.Pedir("Diario")
			if ok then
				Sons.Tocar("vitoria")
				Avisos.Mostrar(`Dia {r.Dia}: {r.Texto}!`, "ok")
			else
				Avisos.Mostrar(r, "erro")
			end
			atualizar()
		end })
		local cod = Kit.Painel({ Nome = "Codigos", Acento = Cor.Ciano, Luz = 0.35, Tam = UDim2.new(1, 0, 0, 112), Pos = UDim2.new(0, 0, 1, 0), Ancora = Vector2.new(0, 1), Pai = pai })
		Kit.Texto({ Texto = "TEM UM CÓDIGO?", Max = 22, Cor = Cor.Ciano, Alinhar = "Esq", Tam = UDim2.new(1, -40, 0, 30), Pos = UDim2.fromOffset(20, 8), Pai = cod })
		local campo = Kit.Novo("TextBox", { Name = "Campo", Size = UDim2.new(1, -244, 0, 52), Position = UDim2.fromOffset(20, 44), BackgroundColor3 = Cor.Fundo, FontFace = Kit.Fonte, PlaceholderText = "Digite aqui", Text = "", TextColor3 = Cor.Texto, PlaceholderColor3 = Cor.Linha, TextSize = 25, ClearTextOnFocus = false, Parent = cod }, { Kit.Canto(13), Kit.Borda(nil, 3) })
		Kit.Botao({ Texto = "USAR", Cor = Cor.Azul, Tam = UDim2.fromOffset(184, 54), Pos = UDim2.new(1, -20, 0, 43), Ancora = Vector2.new(1, 0), Max = 26, Pai = cod, Ao = function()
			if campo.Text == "" then
				return
			end
			local ok, r = Rede.Pedir("Codigo", campo.Text)
			if ok then
				campo.Text = ""
				Sons.Tocar("vitoria")
				Avisos.Mostrar("Você ganhou " .. r .. "!", "ok")
			else
				Avisos.Mostrar(r, "erro")
			end
		end })
	end

	janela = Kit.Janela({ Nome = "Premios", Titulo = "Prêmios", Frase = "Sete dias seguidos. Faltou um, recomeça do primeiro.", Icone3D = "presente", Cor = Cor.Amarelo, Tam = Vector2.new(930, 492), Ao = function()
		if not ui.Pegar then
			construir()
		end
		atualizar()
	end })
	Estado.Quando({ "Diario" }, atualizar)
	task.spawn(function()
		while true do
			task.wait(1)
			atualizar()
		end
	end)
end
