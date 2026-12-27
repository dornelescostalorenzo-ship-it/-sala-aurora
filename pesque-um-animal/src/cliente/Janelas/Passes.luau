--!nonstrict
-- Passes de Robux. Só aparecem os que tiverem ID em Config.Passes.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(C.Config)
local Estado = require(script.Parent.Parent.Estado)
local Kit = require(script.Parent.Parent.Kit)

local Cor = Kit.Cor

return function()
	local janela
	local linhas = {}

	local function atualizar()
		for _, l in linhas do
			local tem = Estado.Dados.Passes[l.Passe.Chave]
			Kit.Vestir(l.Botao, if tem then "ATIVO" else "COMPRAR", if tem then Cor.Verde else Cor.Comprar)
		end
	end

	local function construir()
		local lista = Kit.Rolagem({ Pai = janela.Conteudo, Vao = 14 })
		for i, p in Config.Passes do
			if p.Id > 0 then
				local q = Kit.Painel({ Nome = p.Chave, Acento = Cor.Roxo, Luz = 0.35, Tam = UDim2.new(1, -8, 0, 98), Ordem = i, Pai = lista })
				Kit.Halo(q, Cor.Roxo, 96, UDim2.new(0, 56, 0.5, 0))
				Kit.Icone(p.Icone, { Tam = UDim2.fromOffset(98, 98), Pos = UDim2.new(0, 56, 0.5, 0), Ancora = Vector2.new(0.5, 0.5), Pai = q })
				Kit.Texto({ Texto = p.Nome, Max = 30, Esp = 2.5, Cor = Cor.Amarelo, Alinhar = "Esq", Tam = UDim2.new(1, -326, 0, 42), Pos = UDim2.fromOffset(114, 9), Pai = q })
				Kit.Texto({ Texto = p.Descricao, Max = 18, Fina = true, Cor = Cor.Texto2, Alinhar = "Esq", Tam = UDim2.new(1, -326, 0, 40), Pos = UDim2.fromOffset(115, 48), Pai = q })
				local b = Kit.Botao({ Texto = "", Tam = UDim2.fromOffset(180, 62), Pos = UDim2.new(1, -14, 0.5, 0), Ancora = Vector2.new(1, 0.5), Max = 26, Pai = q, Ao = function()
					if not Estado.Dados.Passes[p.Chave] then
						MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, p.Id)
					end
				end })
				table.insert(linhas, { Passe = p, Botao = b })
			end
		end
	end

	janela = Kit.Janela({ Nome = "Passes", Titulo = "Passes", Frase = "Valem para sempre, em qualquer servidor.", Icone3D = "diamante", Cor = Cor.Roxo, Tam = Vector2.new(800, 484), Ao = function()
		if #linhas == 0 then
			construir()
		end
		atualizar()
	end })
	Estado.Quando({ "Passes" }, atualizar)
end
