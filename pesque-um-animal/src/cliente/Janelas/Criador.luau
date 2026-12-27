--!nonstrict
-- Painel do Criador: testa cada cinemática, mutação e clima sem esperar a sorte ajudar.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Climas = require(C.Climas)
local Mutacoes = require(C.Mutacoes)
local Raridades = require(C.Raridades)
local Rede = require(C.Rede)
local Avisos = require(script.Parent.Parent.Avisos)
local Kit = require(script.Parent.Parent.Kit)

local Cor = Kit.Cor

return function()
	local janela
	local feito = false

	local function agir(acao: string, valor: any?)
		local ok, msg = Rede.Pedir("Criador", acao, valor)
		Avisos.Mostrar(msg, if ok then "ok" else "erro")
	end

	local function construir()
		feito = true
		local lista = Kit.Rolagem({ Pai = janela.Conteudo, Vao = 8 })
		local ordem = 0
		local function secao(titulo: string, itens)
			ordem += 1
			Kit.Texto({ Texto = Kit.Maiusculas(titulo), Max = 21, Cor = Cor.Amarelo, Alinhar = "Esq", Tam = UDim2.new(1, -20, 0, 30), Ordem = ordem, Pai = lista })
			ordem += 1
			local f = Kit.Novo("Frame", { Name = "Secao", BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, math.ceil(#itens / 5) * 62), LayoutOrder = ordem, Parent = lista }, { Kit.Novo("UIGridLayout", { CellSize = UDim2.new(0.2, -10, 0, 50), CellPadding = UDim2.fromOffset(12, 12), SortOrder = Enum.SortOrder.LayoutOrder }) })
			for i, it in itens do
				Kit.Botao({ Texto = it[1], Icone3D = it[4], Cor = it[2], Tam = UDim2.fromOffset(160, 42), Max = 20, Ordem = i, Pai = f, Ao = it[3] })
			end
		end
		local r, m, c = {}, {}, {}
		for _, x in Raridades.Lista do
			table.insert(r, { x.Nome, if x.Id == "secreto" then x.Cor2 else x.Cor, function()
				agir("Raridade", x.Id)
			end })
		end
		for _, x in Mutacoes.Lista do
			table.insert(m, { x.Nome, x.Cor, function()
				agir("Mutacao", x.Id)
			end, x.Icone })
		end
		for _, x in Climas.Lista do
			table.insert(c, { x.Nome, x.Cor, function()
				agir("Clima", x.Id)
			end, x.Icone })
		end
		secao("Raridade da próxima pescaria", r)
		secao("Mutação da próxima pescaria", m)
		secao("Clima do servidor", c)
		local zerar = false
		secao("Atalhos", {
			{ "+Dinheiro", Cor.Verde, function()
				agir("Dinheiro")
			end },
			{ "+Força", Cor.Laranja, function()
				agir("Forca")
			end },
			{ "Todas as varas", Cor.Azul, function()
				agir("Varas")
			end },
			{ "Sorte 2x", Cor.Roxo, function()
				agir("Sorte")
			end },
			{ "Zerar tudo", Cor.Vermelho, function(b)
				if not zerar then
					zerar = true
					Kit.Vestir(b, "Certeza?", Cor.Vermelho)
					task.delay(3, function()
						zerar = false
						Kit.Vestir(b, "Zerar tudo", Cor.Vermelho)
					end)
					return
				end
				agir("Zerar")
			end },
		})
	end

	janela = Kit.Janela({ Nome = "Criador", Titulo = "Painel do Criador", Frase = "Só aparece para quem criou o jogo.", Icone3D = "ferramenta", Cor = Cor.Roxo, Tam = Vector2.new(930, 560), Ao = function()
		if not feito then
			construir()
		end
	end })
end
