--!nonstrict
-- Melhorias da base: local de treino e cercado, lado a lado.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Rede = require(C.Rede)
local Treinos = require(C.Treinos)
local Avisos = require(script.Parent.Parent.Avisos)
local Estado = require(script.Parent.Parent.Estado)
local Kit = require(script.Parent.Parent.Kit)
local Sons = require(script.Parent.Parent.Sons)
local Vitrine = require(script.Parent.Parent.Vitrine)

local Cor = Kit.Cor

return function()
	local ui = {}
	local nivelVisto = 0
	local janela

	local function preco(botao, valor: number?)
		if valor then
			Kit.Vestir(botao, "Melhorar  " .. Formatar.Dinheiro(valor), if Estado.Dados.Dinheiro >= valor then Cor.Verde else Cor.Vermelho)
		else
			Kit.Vestir(botao, "No máximo!", Cor.Cinza)
		end
	end

	local function atualizar()
		if Kit.Aberta() ~= "Melhorias" or not ui.Foto then
			return
		end
		local d = Estado.Dados
		local atual, prox = Treinos.Lista[d.Treino], Treinos.Lista[d.Treino + 1]
		local mostra = prox or atual
		if nivelVisto ~= mostra.Nivel then
			nivelVisto = mostra.Nivel
			ui.Foto:ClearAllChildren()
			Kit.Canto(8).Parent = ui.Foto
			Kit.Borda(nil, 3).Parent = ui.Foto
			Kit.Gradiente(Color3.new(1, 1, 1), Color3.fromRGB(98, 100, 130)).Parent = ui.Foto
			ui.Foto.BackgroundColor3 = mostra.Cor
			Kit.Vidro(ui.Foto, 8, 1, 0.14)
			Kit.Filete(ui.Foto, 8, 1, 0.5)
			Vitrine.Carga(mostra.Nivel, { Pai = ui.Foto })
		end
		ui.TreinoNivel.Text = if prox then `Nível {atual.Nivel} > Nível {prox.Nivel}` else `Nível {atual.Nivel}`
		ui.TreinoNome.Text = mostra.Nome
		ui.TreinoGanho.Text = if prox then `+{Formatar.Numero(atual.Ganho * d.MultForca)}/s  >  +{Formatar.Numero(prox.Ganho * d.MultForca)}/s` else `+{Formatar.Numero(atual.Ganho * d.MultForca)}/s`
		ui.TreinoTexto.Text = if prox then mostra.Descricao else "Não existe nada mais pesado."
		preco(ui.BotaoTreino, prox and prox.Preco)

		local vagas = Formulas.Vagas(d.Cercado)
		local custo = Formulas.CustoCercado(d.Cercado)
		ui.VagasNivel.Text = if custo then `Nível {d.Cercado} > Nível {d.Cercado + 1}` else `Nível {d.Cercado}`
		ui.VagasGanho.Text = if custo then `{vagas} vagas  >  {Formulas.Vagas(d.Cercado + 1)} vagas` else `{vagas} vagas · cercado completo!`
		for i, p in ui.Pontos do
			p.BackgroundColor3 = if i <= vagas then Cor.Amarelo elseif custo and i <= vagas + Config.VagasPorNivel then Cor.Verde else Cor.Fundo
		end
		preco(ui.BotaoCercado, custo)
	end

	local function comprar(acao: string)
		return function()
			local ok, msg = Rede.Pedir(acao)
			Avisos.Mostrar(msg, if ok then "ok" else "erro")
			if ok then
				Sons.Tocar("compra")
			end
		end
	end

	local function construir()
		local function lado(x: number, titulo: string, cor: Color3)
			local q = Kit.Painel({ Nome = titulo, Tam = UDim2.new(0.5, -8, 1, 0), Pos = UDim2.new(x, if x > 0 then 8 else 0, 0, 0), Pai = janela.Conteudo })
			Kit.Texto({ Texto = titulo, Max = 29, Ital = true, Cor = cor, Esp = 3, Tam = UDim2.new(1, -20, 0, 38), Pos = UDim2.fromOffset(10, 6), Pai = q })
			local nivel = Kit.Texto({ Nome = "Nivel", Max = 26, Esp = 3, Tam = UDim2.new(1, -24, 0, 32), Pos = UDim2.fromOffset(12, 252), Pai = q })
			local ganho = Kit.Texto({ Nome = "Ganho", Max = 23, Ital = true, Esp = 2.5, Cor = Cor.Dinheiro, Tam = UDim2.new(1, -24, 0, 28), Pos = UDim2.fromOffset(12, 285), Pai = q })
			local texto = Kit.Texto({ Nome = "Detalhe", Fina = true, Max = 17, Cor = Cor.Texto2, Tam = UDim2.new(1, -24, 0, 24), Pos = UDim2.fromOffset(12, 318), Pai = q })
			return q, nivel, ganho, texto
		end
		local t
		t, ui.TreinoNivel, ui.TreinoGanho, ui.TreinoTexto = lado(0, "LOCAL DE TREINO", Cor.Laranja)
		ui.Foto = Kit.Novo("Frame", { Name = "Foto", BorderSizePixel = 0, Size = UDim2.new(1, -28, 0, 200), Position = UDim2.fromOffset(14, 48), Parent = t })
		ui.TreinoNome = Kit.Texto({ Max = 24, Ital = true, Esp = 3, Z = 3, Tam = UDim2.new(1, -44, 0, 30), Pos = UDim2.fromOffset(22, 212), Pai = t })
		ui.BotaoTreino = Kit.Botao({ Texto = "", Tam = UDim2.new(1, -28, 0, 62), Pos = UDim2.new(0.5, 0, 1, -14), Ancora = Vector2.new(0.5, 1), Max = 29, Pai = t, Ao = comprar("MelhorarTreino") })

		local c, detalhe
		c, ui.VagasNivel, ui.VagasGanho, detalhe = lado(0.5, "CERCADO", Cor.Ciano)
		detalhe.Text = "Mais vagas, mais animais rendendo ao mesmo tempo."
		local curral = Kit.Caixa({ Nome = "Curral", Cor = Color3.fromRGB(112, 200, 66), Canto = 8, Tam = UDim2.new(1, -28, 0, 200), Pos = UDim2.fromOffset(14, 48), Pai = c })
		Kit.Gradiente(Color3.new(1, 1, 1), Color3.fromRGB(130, 150, 130)).Parent = curral
		Kit.Filete(curral, 8, 1, 0.5)
		local grade = Kit.Novo("Frame", { Name = "Grade", BackgroundTransparency = 1, Size = UDim2.new(1, -24, 1, -16), Position = UDim2.fromOffset(12, 8), Parent = curral }, { Kit.Novo("UIGridLayout", { CellSize = UDim2.new(1 / 6, -8, 1 / 5, -7), CellPadding = UDim2.fromOffset(9, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, FillDirectionMaxCells = 6, SortOrder = Enum.SortOrder.LayoutOrder }) })
		ui.Pontos = {}
		for i = 1, Config.VagasMaximas do
			table.insert(ui.Pontos, Kit.Caixa({ Nome = "Vaga", Canto = 5, Esp = 2.5, Ordem = i, Pai = grade }))
		end
		ui.BotaoCercado = Kit.Botao({ Texto = "", Tam = UDim2.new(1, -28, 0, 62), Pos = UDim2.new(0.5, 0, 1, -14), Ancora = Vector2.new(0.5, 1), Max = 29, Pai = c, Ao = comprar("MelhorarCercado") })
	end

	janela = Kit.Janela({ Nome = "Melhorias", Titulo = "Melhorias da Base", Icone3D = "halter", Cor = Cor.Verde, Tam = Vector2.new(880, 500), Ao = function()
		if not ui.Foto then
			construir()
		end
		atualizar()
	end })
	Estado.Quando({ "Dinheiro", "Treino", "Cercado", "MultForca" }, atualizar)
end
