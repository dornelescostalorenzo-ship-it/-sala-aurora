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
		janela.Fundo.Titulo.Text = `Renascimento {d.Renasc + 1}`
		local r = d.Renasc
		for n, f in { Dinheiro = Formulas.MultDinheiro, Forca = Formulas.MultForca, Sorte = Formulas.MultSorte } do
			ui[n].Antes.Text = vezes(f(r))
			ui[n].Depois.Text = vezes(f(r + 1))
		end
		ui.Auto.Text = if r == 0 then "Libera a pesca automática" else "Pesca automática já liberada"
		ui.Barra(d.Dinheiro / custo, 0.2)
		ui.Progresso.Text = `{Formatar.Dinheiro(d.Dinheiro)} / {Formatar.Dinheiro(custo)}`
		local pode = d.Dinheiro >= custo
		if not pode then
			certeza = false
		end
		Kit.Vestir(ui.Botao, if not pode then "JUNTE MAIS DINHEIRO" elseif certeza then "TENHO CERTEZA!" else "RENASCER", if not pode then Cor.Cinza elseif certeza then Cor.Laranja else Cor.Rosa)
	end

	local function construir()
		local pai = janela.Conteudo
		local ganha = Kit.Painel({ Nome = "Ganha", Acento = Cor.Dinheiro, Luz = 0.4, Tam = UDim2.new(0.58, -8, 0, 236), Pai = pai })
		Kit.Texto({ Texto = "VOCÊ GANHA PARA SEMPRE", Max = 23, Cor = Cor.Dinheiro, Tam = UDim2.new(1, -20, 0, 32), Pos = UDim2.fromOffset(10, 7), Pai = ganha })
		-- uma linha por bônus: ícone, nome, como está e como fica
		for i, l in { { "Dinheiro", "dinheiro", "Dinheiro", Cor.Dinheiro }, { "Forca", "halter", "Força", Cor.Laranja }, { "Sorte", "trevo", "Sorte", Cor.Ciano } } do
			local q = Kit.Caixa({ Nome = l[1], Cor = Cor.Fundo, Transp = 0.35, Canto = 12, Borda = false, Tam = UDim2.new(1, -24, 0, 42), Pos = UDim2.fromOffset(12, 43 + (i - 1) * 47), Pai = ganha })
			Kit.Icone(l[2], { Tam = UDim2.fromOffset(48, 48), Pos = UDim2.new(0, 2, 0.5, 0), Ancora = Vector2.new(0, 0.5), Pai = q })
			Kit.Texto({ Texto = l[3], Max = 22, Alinhar = "Esq", Tam = UDim2.new(0.5, -56, 0.86, 0), Pos = UDim2.new(0, 56, 0.07, 0), Pai = q })
			local antes = Kit.Texto({ Nome = "Antes", Max = 21, Cor = Cor.Texto2, Alinhar = "Dir", Tam = UDim2.new(0, 72, 0.86, 0), Pos = UDim2.new(1, -196, 0.07, 0), Pai = q })
			Kit.Texto({ Texto = ">", Max = 22, Cor = l[4], Tam = UDim2.new(0, 30, 0.86, 0), Pos = UDim2.new(1, -120, 0.07, 0), Pai = q })
			local depois = Kit.Texto({ Nome = "Depois", Max = 25, Esp = 2.5, Cor = l[4], Alinhar = "Esq", Tam = UDim2.new(0, 80, 0.86, 0), Pos = UDim2.new(1, -88, 0.07, 0), Pai = q })
			ui[l[1]] = { Antes = antes, Depois = depois }
		end
		local auto = Kit.Caixa({ Nome = "Auto", Cor = Cor.Fundo, Transp = 0.35, Canto = 12, Borda = false, Tam = UDim2.new(1, -24, 0, 42), Pos = UDim2.fromOffset(12, 184), Pai = ganha })
		Kit.Icone("robo", { Tam = UDim2.fromOffset(48, 48), Pos = UDim2.new(0, 2, 0.5, 0), Ancora = Vector2.new(0, 0.5), Pai = auto })
		ui.Auto = Kit.Texto({ Max = 21, Alinhar = "Esq", Cor = Cor.Amarelo, Tam = UDim2.new(1, -68, 0.86, 0), Pos = UDim2.new(0, 56, 0.07, 0), Pai = auto })

		local function bloco(nome: string, titulo: string, texto: string, cor: Color3, y: number, alt: number)
			local q = Kit.Painel({ Nome = nome, Acento = cor, Luz = 0.3, Tam = UDim2.new(0.42, -8, 0, alt), Pos = UDim2.new(0.58, 8, 0, y), Pai = pai })
			Kit.Texto({ Texto = titulo, Max = 21, Cor = cor, Tam = UDim2.new(1, -20, 0, 30), Pos = UDim2.fromOffset(10, 7), Pai = q })
			Kit.Texto({ Texto = texto, Max = 18, Fina = true, Tam = UDim2.new(1, -28, 1, -48), Pos = UDim2.fromOffset(14, 38), Pai = q })
		end
		bloco("Perde", "RECOMEÇA DO ZERO", "Dinheiro, força e varas", Cor.Vermelho, 0, 86)
		bloco("Fica", "CONTINUA SEU", "Animais, cercado, local de treino, bestiário e bônus", Cor.Ciano, 102, 134)
		local barra, definir = Kit.Barra({ Tam = UDim2.new(1, 0, 0, 40), Pos = UDim2.fromOffset(0, 254), Cor = Cor.Rosa, Borda = Color3.new(1, 1, 1), Esp = 3, Canto = 14, Pai = pai })
		ui.Barra = definir
		ui.Progresso = Kit.Texto({ Max = 25, Esp = 2.5, Z = 3, Pai = barra })
		ui.Botao = Kit.Botao({ Texto = "", Tam = UDim2.fromOffset(380, 66), Pos = UDim2.new(0.5, 0, 1, -2), Ancora = Vector2.new(0.5, 1), Canto = 18, Max = 34, EspTexto = 3, Pai = pai, Ao = function()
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
				Avisos.Mostrar("Você renasceu! Agora tudo rende mais.", "sorte")
			else
				Avisos.Mostrar(r, "erro")
			end
		end })
	end

	janela = Kit.Janela({ Nome = "Renascer", Titulo = "Renascer", Frase = "Troque o que tem agora por bônus que nunca acabam.", Saldo = true, Icone3D = "estrela", Cor = Cor.Rosa, Tam = Vector2.new(860, 474), Ao = function()
		if not ui.Botao then
			construir()
		end
		certeza = false
		atualizar()
	end })
	Estado.Quando({ "Dinheiro", "Renasc" }, atualizar)
end
