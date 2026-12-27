--!nonstrict
-- Renascimento: troca dinheiro, força e varas por bônus permanentes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Rede = require(C.Rede)
local Avisos = require(script.Parent.Parent.Avisos)
local Estado = require(script.Parent.Parent.Estado)
local Hud = require(script.Parent.Parent.Hud)
local Kit = require(script.Parent.Parent.Kit)

local Cor = Kit.Cor

local function vezes(n: number): string
	return (string.gsub(string.format("%.2f", n), "%.", ",")) .. "x"
end

return function()
	local janela
	local ui = {}
	local certeza = false

	local function atualizar()
		local d = Estado.Dados
		local custo = Formulas.CustoRenascer(d.Renasc)
		Hud.Alerta("Renascer", d.Dinheiro >= custo)
		if Kit.Aberta() ~= "Renascer" or not ui.Botao then
			return
		end
		ui.Titulo.Text = `Renascimento {d.Renasc + 1}`
		local r = d.Renasc
		ui.Dinheiro.Text = `💵 Dinheiro: {vezes(Formulas.MultDinheiro(r))}  >  {vezes(Formulas.MultDinheiro(r + 1))}`
		ui.Forca.Text = `💪 Força: {vezes(Formulas.MultForca(r))}  >  {vezes(Formulas.MultForca(r + 1))}`
		ui.Sorte.Text = `🍀 Sorte: {vezes(Formulas.MultSorte(r))}  >  {vezes(Formulas.MultSorte(r + 1))}`
		ui.Auto.Text = if r == 0 then "🤖 Libera a PESCA AUTOMÁTICA" else "🤖 Pesca automática já liberada"
		ui.Barra(d.Dinheiro / custo, 0.2)
		ui.Progresso.Text = `{Formatar.Dinheiro(d.Dinheiro)} / {Formatar.Dinheiro(custo)}`
		local pode = d.Dinheiro >= custo
		if not pode then
			certeza = false
		end
		Kit.Vestir(ui.Botao, if not pode then "Junte mais dinheiro" elseif certeza then "TENHO CERTEZA!" else "RENASCER", if not pode then Cor.Cinza elseif certeza then Cor.Laranja else Cor.Rosa)
	end

	local function construir()
		local pai = janela.Conteudo
		ui.Titulo = Kit.Texto({ Max = 36, Ital = true, Cor = Cor.Rosa, Esp = 4, Tam = UDim2.new(1, 0, 0, 44), Pai = pai })
		local ganha = Kit.Caixa({ Nome = "Ganha", Tam = UDim2.new(0.56, -8, 0, 196), Pos = UDim2.fromOffset(0, 52), Cor = Color3.fromRGB(24, 100, 44), Canto = 8, Pai = pai })
		Kit.Texto({ Texto = "VOCÊ GANHA PARA SEMPRE", Max = 21, Ital = true, Cor = Cor.Dinheiro, Tam = UDim2.new(1, -20, 0, 28), Pos = UDim2.fromOffset(10, 8), Pai = ganha })
		for i, n in { "Dinheiro", "Forca", "Sorte", "Auto" } do
			ui[n] = Kit.Texto({ Max = 22, Esp = 2.5, Alinhar = "Esq", Tam = UDim2.new(1, -30, 0, 32), Pos = UDim2.fromOffset(18, 42 + (i - 1) * 36), Pai = ganha })
		end
		local perde = Kit.Caixa({ Nome = "Perde", Tam = UDim2.new(0.44, -8, 0, 196), Pos = UDim2.new(0.56, 8, 0, 52), Cor = Color3.fromRGB(104, 30, 40), Canto = 8, Pai = pai })
		Kit.Texto({ Texto = "RECOMEÇA DO ZERO", Max = 21, Ital = true, Cor = Color3.fromRGB(255, 120, 110), Tam = UDim2.new(1, -20, 0, 28), Pos = UDim2.fromOffset(10, 8), Pai = perde })
		Kit.Texto({ Texto = "Dinheiro, força e varas", Max = 19, Fina = true, Cor = Cor.Texto, Tam = UDim2.new(1, -24, 0, 30), Pos = UDim2.fromOffset(12, 40), Pai = perde })
		Kit.Texto({ Texto = "CONTINUA SEU", Max = 21, Ital = true, Cor = Cor.Ciano, Tam = UDim2.new(1, -20, 0, 28), Pos = UDim2.fromOffset(10, 84), Pai = perde })
		Kit.Texto({ Texto = "Animais, cercado, local de treino, bestiário e bônus", Max = 19, Fina = true, Cor = Cor.Texto, Tam = UDim2.new(1, -24, 0, 66), Pos = UDim2.fromOffset(12, 116), Pai = perde })
		local barra, definir = Kit.Barra({ Tam = UDim2.new(1, 0, 0, 40), Pos = UDim2.fromOffset(0, 262), Cor = Cor.Rosa, Canto = 8, Pai = pai })
		ui.Barra = definir
		ui.Progresso = Kit.Texto({ Max = 24, Z = 3, Pai = barra })
		ui.Botao = Kit.Botao({ Texto = "", Tam = UDim2.fromOffset(360, 68), Pos = UDim2.new(0.5, 0, 1, -4), Ancora = Vector2.new(0.5, 1), Max = 32, Pai = pai, Ao = function()
			local d = Estado.Dados
			if d.Dinheiro < Formulas.CustoRenascer(d.Renasc) then
				return Avisos.Mostrar(`Faltam {Formatar.Dinheiro(Formulas.CustoRenascer(d.Renasc) - d.Dinheiro)}.`, "erro")
			end
			if not certeza then
				certeza = true
				return atualizar()
			end
			certeza = false
			local ok, r = Rede.Pedir("Renascer")
			if ok then
				Kit.Fechar(true)
				Avisos.Mostrar(`🌟 Você renasceu! Agora tudo rende mais.`, "sorte")
			else
				Avisos.Mostrar(r, "erro")
			end
		end })
	end

	janela = Kit.Janela({ Nome = "Renascer", Titulo = "Renascer", Icone3D = "estrela", Cor = Cor.Rosa, Tam = Vector2.new(780, 470), Ao = function()
		if not ui.Botao then
			construir()
		end
		certeza = false
		atualizar()
	end })
	Estado.Quando({ "Dinheiro", "Renasc" }, atualizar)
end
