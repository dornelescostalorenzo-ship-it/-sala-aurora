--!nonstrict
-- Música, efeitos, cinemáticas e venda automática. Tudo fica salvo na conta do jogador.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Raridades = require(C.Raridades)
local Rede = require(C.Rede)
local Avisos = require(script.Parent.Parent.Avisos)
local Estado = require(script.Parent.Parent.Estado)
local Kit = require(script.Parent.Parent.Kit)
local Sons = require(script.Parent.Parent.Sons)

local Cor = Kit.Cor
local CINEMATICAS = { [0] = { "Desligadas", Cor.Cinza }, [1] = { "Só lendário ou melhor", Cor.Laranja }, [2] = { "Todas", Cor.Verde } }

return function()
	local janela
	local botoes = {}

	local function atualizar()
		local a = Estado.Dados.Ajustes
		Sons.Musica(a.Musica)
		Sons.Efeitos(a.Efeitos)
		if not botoes.Musica then
			return
		end
		Kit.Vestir(botoes.Musica, if a.Musica then "Ligada" else "Desligada", if a.Musica then Cor.Verde else Cor.Cinza)
		Kit.Vestir(botoes.Efeitos, if a.Efeitos then "Ligados" else "Desligados", if a.Efeitos then Cor.Verde else Cor.Cinza)
		Kit.Vestir(botoes.Cinematicas, CINEMATICAS[a.Cinematicas][1], CINEMATICAS[a.Cinematicas][2])
		Kit.Vestir(botoes.AutoVenda, if a.AutoVenda == 0 then "Desligada" else "Até " .. Raridades.Lista[a.AutoVenda].Nome, if a.AutoVenda == 0 then Cor.Cinza else Raridades.Lista[a.AutoVenda].Cor)
	end

	local function mudar(chave: string, valor)
		local ok, msg = Rede.Pedir("Ajustar", chave, valor)
		if not ok then
			Avisos.Mostrar(msg, "erro")
		end
	end

	local function construir()
		local lista = Kit.Rolagem({ Pai = janela.Conteudo, Vao = 13 })
		local function linha(ordem: number, chave: string, icone: string, nome: string, texto: string, proximo: (any) -> any)
			local q = Kit.Painel({ Nome = chave, Acento = Cor.Linha:Lerp(Cor.Ciano, 0.35), Luz = 0, Tam = UDim2.new(1, -8, 0, 80), Ordem = ordem, Pai = lista })
			Kit.Icone(icone, { Tam = UDim2.fromOffset(80, 80), Pos = UDim2.new(0, 6, 0.5, 0), Ancora = Vector2.new(0, 0.5), Pai = q })
			Kit.Texto({ Texto = nome, Max = 26, Alinhar = "Esq", Tam = UDim2.new(1, -358, 0, 34), Pos = UDim2.fromOffset(94, 9), Pai = q })
			Kit.Texto({ Texto = texto, Max = 17, Fina = true, Cor = Cor.Texto2, Alinhar = "Esq", Tam = UDim2.new(1, -358, 0, 28), Pos = UDim2.fromOffset(95, 42), Pai = q })
			botoes[chave] = Kit.Botao({ Texto = "", Tam = UDim2.fromOffset(240, 56), Pos = UDim2.new(1, -14, 0.5, 0), Ancora = Vector2.new(1, 0.5), Max = 22, Pai = q, Ao = function()
				mudar(chave, proximo(Estado.Dados.Ajustes[chave]))
			end })
		end
		linha(1, "Musica", "musica", "Música", "A trilha da fazenda.", function(v)
			return not v
		end)
		linha(2, "Efeitos", "som", "Efeitos sonoros", "Splash, moedas e explosões.", function(v)
			return not v
		end)
		linha(3, "Cinematicas", "filme", "Cinemáticas", "As animações de cada raridade.", function(v)
			return (v + 2) % 3
		end)
		linha(4, "AutoVenda", "moeda", "Venda automática", "Vende o que não couber no cercado.", function(v)
			return (v + 1) % 5
		end)
	end

	janela = Kit.Janela({ Nome = "Ajustes", Titulo = "Ajustes", Frase = "Fica salvo na sua conta.", Icone3D = "engrenagem", Cor = Cor.Azul, Tam = Vector2.new(800, 452), Ao = function()
		if not botoes.Musica then
			construir()
		end
		atualizar()
	end })
	Estado.Quando({ "Ajustes" }, atualizar)
end
