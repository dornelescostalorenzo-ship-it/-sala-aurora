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

local Cor = Kit.Cor
local ESPERA, PERDE = 20 * 3600, 48 * 3600
local ICONES = { Dinheiro = "💵", ["Força"] = "💪" }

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
			c.BackgroundColor3 = if i == dia and falta <= 0 then Color3.fromRGB(255, 226, 120) elseif pego then Color3.fromRGB(196, 236, 190) else Cor.Creme2
			c.Feito.Visible = pego
		end
		Kit.Vestir(ui.Pegar, if falta <= 0 then `Pegar o prêmio do dia {dia}` else `Volte em {Formatar.Tempo(falta)}`, if falta <= 0 then Cor.Verde else Cor.Cinza)
	end

	local function construir()
		local pai = janela.Conteudo
		local fila = Kit.Novo("Frame", { Name = "Dias", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 176), Parent = pai }, { Kit.Novo("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }) })
		for i, p in Config.Diario do
			local grande = i == #Config.Diario
			local c = Kit.Caixa({ Nome = "Dia" .. i, Tam = UDim2.fromOffset(if grande then 140 else 104, 172), Canto = 16, Ordem = i, Pai = fila })
			Kit.Texto({ Texto = "Dia " .. i, Max = 21, Tam = UDim2.new(1, -8, 0, 30), Pos = UDim2.fromOffset(4, 4), Pai = c })
			Kit.Texto({ Texto = if grande then "👑" else (ICONES[p.Texto] or "🍀"), Max = 58, Borda = false, Tam = UDim2.new(1, -8, 0, 66), Pos = UDim2.fromOffset(4, 38), Pai = c })
			Kit.Texto({ Texto = p.Texto, Max = 18, Cor = Cor.Texto, Borda = false, Tam = UDim2.new(1, -10, 0, 52), Pos = UDim2.fromOffset(5, 112), Pai = c })
			Kit.Texto({ Nome = "Feito", Texto = "✓", Max = 90, Cor = Cor.Verde, Esp = 5, Z = 3, Pai = c })
			table.insert(ui.Dias, c)
		end
		ui.Pegar = Kit.Botao({ Texto = "", Tam = UDim2.fromOffset(420, 64), Pos = UDim2.new(0.5, 0, 0, 188), Ancora = Vector2.new(0.5, 0), Max = 28, Pai = pai, Ao = function()
			local ok, r = Rede.Pedir("Diario")
			if ok then
				Sons.Tocar("vitoria")
				Avisos.Mostrar(`Dia {r.Dia}: {r.Texto}!`, "ok")
			else
				Avisos.Mostrar(r, "erro")
			end
			atualizar()
		end })
		local cod = Kit.Caixa({ Nome = "Codigos", Tam = UDim2.new(1, 0, 0, 118), Pos = UDim2.new(0, 0, 1, 0), Ancora = Vector2.new(0, 1), Cor = Cor.Creme2, Canto = 18, Pai = pai })
		Kit.Texto({ Texto = "Tem um código?", Max = 24, Tam = UDim2.new(1, 0, 0, 34), Pos = UDim2.fromOffset(0, 8), Pai = cod })
		local campo = Kit.Novo("TextBox", { Name = "Campo", Size = UDim2.new(1, -240, 0, 54), Position = UDim2.fromOffset(20, 50), BackgroundColor3 = Color3.new(1, 1, 1), FontFace = Kit.Fonte, PlaceholderText = "Digite aqui", Text = "", TextColor3 = Cor.Texto, PlaceholderColor3 = Cor.Cinza, TextSize = 24, ClearTextOnFocus = false, Parent = cod }, { Kit.Canto(14), Kit.Borda(nil, 3) })
		Kit.Botao({ Texto = "Usar", Cor = Cor.Azul, Tam = UDim2.fromOffset(180, 54), Pos = UDim2.new(1, -20, 0, 50), Ancora = Vector2.new(1, 0), Max = 26, Pai = cod, Ao = function()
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

	janela = Kit.Janela({ Nome = "Premios", Titulo = "Prêmios", Icone = "🎁", Cor = Cor.Vermelho, Tam = Vector2.new(900, 480), Ao = function()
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
