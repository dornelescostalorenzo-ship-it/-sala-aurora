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
			Kit.Vestir(l.Botao, if tem then "Ativo ✓" else "Comprar", if tem then Cor.Azul else Cor.Verde)
		end
	end

	local function construir()
		local lista = Kit.Rolagem({ Pai = janela.Conteudo, Vao = 12 })
		for i, p in Config.Passes do
			if p.Id > 0 then
				local q = Kit.Caixa({ Nome = p.Chave, Tam = UDim2.new(1, -8, 0, 96), Cor = Cor.Creme2, Canto = 18, Ordem = i, Pai = lista })
				Kit.Texto({ Texto = p.Icone, Max = 54, Borda = false, Tam = UDim2.fromOffset(76, 76), Pos = UDim2.fromOffset(12, 10), Pai = q })
				Kit.Texto({ Texto = p.Nome, Max = 30, Alinhar = "Esq", Tam = UDim2.new(1, -310, 0, 42), Pos = UDim2.fromOffset(100, 8), Pai = q })
				Kit.Texto({ Texto = p.Descricao, Max = 18, Cor = Cor.Texto, Borda = false, Alinhar = "Esq", Tam = UDim2.new(1, -310, 0, 40), Pos = UDim2.fromOffset(100, 48), Pai = q })
				local b = Kit.Botao({ Texto = "", Tam = UDim2.fromOffset(180, 62), Pos = UDim2.new(1, -14, 0.5, 0), Ancora = Vector2.new(1, 0.5), Max = 26, Pai = q, Ao = function()
					if not Estado.Dados.Passes[p.Chave] then
						MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, p.Id)
					end
				end })
				table.insert(linhas, { Passe = p, Botao = b })
			end
		end
	end

	janela = Kit.Janela({ Nome = "Passes", Titulo = "Passes", Icone = "💎", Cor = Cor.Verde, Tam = Vector2.new(780, 480), Ao = function()
		if #linhas == 0 then
			construir()
		end
		atualizar()
	end })
	Estado.Quando({ "Passes" }, atualizar)
end
