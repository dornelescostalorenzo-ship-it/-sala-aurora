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
			Kit.Canto(16).Parent = ui.Foto
			Kit.Borda(nil, 2.5).Parent = ui.Foto
			ui.Foto.BackgroundColor3 = mostra.Cor:Lerp(Color3.new(1, 1, 1), 0.66)
			Vitrine.Carga(mostra.Nivel, { Pai = ui.Foto })
		end
		ui.TreinoAntes.Text = `{atual.Nome}: +{Formatar.Numero(atual.Ganho * d.MultForca)}/s`
		ui.TreinoDepois.Text = if prox then `{prox.Nome}: +{Formatar.Numero(prox.Ganho * d.MultForca)}/s` else "Não existe nada mais pesado."
		ui.TreinoTexto.Text = mostra.Descricao
		preco(ui.BotaoTreino, prox and prox.Preco)

		local vagas = Formulas.Vagas(d.Cercado)
		local custo = Formulas.CustoCercado(d.Cercado)
		ui.VagasAntes.Text = `{vagas} vagas`
		ui.VagasDepois.Text = if custo then `{Formulas.Vagas(d.Cercado + 1)} vagas` else "Cercado completo!"
		for i, p in ui.Pontos do
			p.BackgroundColor3 = if i <= vagas then Color3.fromRGB(243, 213, 138) elseif custo and i <= vagas + Config.VagasPorNivel then Cor.Verde else Color3.fromRGB(196, 184, 160)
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
			local q = Kit.Caixa({ Nome = titulo, Tam = UDim2.new(0.5, -8, 1, 0), Pos = UDim2.new(x, if x > 0 then 8 else 0, 0, 0), Cor = Cor.Creme2, Canto = 20, Pai = janela.Conteudo })
			Kit.Texto({ Texto = titulo, Max = 28, Cor = cor, Esp = 3, Tam = UDim2.new(1, -20, 0, 38), Pos = UDim2.fromOffset(10, 8), Pai = q })
			return q
		end
		local t = lado(0, "LOCAL DE TREINO", Cor.Laranja)
		ui.Foto = Kit.Novo("Frame", { Name = "Foto", Size = UDim2.new(1, -32, 0, 168), Position = UDim2.fromOffset(16, 52), Parent = t })
		ui.TreinoAntes = Kit.Texto({ Max = 21, Cor = Cor.Texto, Borda = false, Tam = UDim2.new(1, -24, 0, 26), Pos = UDim2.fromOffset(12, 226), Pai = t })
		Kit.Texto({ Texto = "⬇", Max = 20, Cor = Cor.Verde, Borda = false, Tam = UDim2.new(1, 0, 0, 20), Pos = UDim2.fromOffset(0, 252), Pai = t })
		ui.TreinoDepois = Kit.Texto({ Max = 25, Tam = UDim2.new(1, -24, 0, 32), Pos = UDim2.fromOffset(12, 272), Pai = t })
		ui.TreinoTexto = Kit.Texto({ Max = 17, Cor = Cor.Texto, Borda = false, Tam = UDim2.new(1, -24, 0, 24), Pos = UDim2.fromOffset(12, 304), Pai = t })
		ui.BotaoTreino = Kit.Botao({ Texto = "", Tam = UDim2.new(1, -40, 0, 62), Pos = UDim2.new(0.5, 0, 1, -14), Ancora = Vector2.new(0.5, 1), Max = 28, Pai = t, Ao = comprar("MelhorarTreino") })

		local c = lado(0.5, "CERCADO", Cor.Azul)
		local grade = Kit.Novo("Frame", { Name = "Grade", BackgroundTransparency = 1, Size = UDim2.new(1, -56, 0, 168), Position = UDim2.fromOffset(28, 56), Parent = c }, { Kit.Novo("UIGridLayout", { CellSize = UDim2.fromOffset(32, 22), CellPadding = UDim2.fromOffset(20, 7), HorizontalAlignment = Enum.HorizontalAlignment.Center, FillDirectionMaxCells = 5, SortOrder = Enum.SortOrder.LayoutOrder }) })
		ui.Pontos = {}
		for i = 1, Config.VagasMaximas do
			table.insert(ui.Pontos, Kit.Caixa({ Nome = "Vaga", Tam = UDim2.fromOffset(32, 22), Canto = 11, Esp = 2.5, Ordem = i, Pai = grade }))
		end
		ui.VagasAntes = Kit.Texto({ Max = 21, Cor = Cor.Texto, Borda = false, Tam = UDim2.new(1, -24, 0, 26), Pos = UDim2.fromOffset(12, 226), Pai = c })
		Kit.Texto({ Texto = "⬇", Max = 20, Cor = Cor.Verde, Borda = false, Tam = UDim2.new(1, 0, 0, 20), Pos = UDim2.fromOffset(0, 252), Pai = c })
		ui.VagasDepois = Kit.Texto({ Max = 25, Tam = UDim2.new(1, -24, 0, 32), Pos = UDim2.fromOffset(12, 272), Pai = c })
		Kit.Texto({ Texto = "Mais vagas, mais animais rendendo ao mesmo tempo.", Max = 17, Cor = Cor.Texto, Borda = false, Tam = UDim2.new(1, -24, 0, 24), Pos = UDim2.fromOffset(12, 304), Pai = c })
		ui.BotaoCercado = Kit.Botao({ Texto = "", Tam = UDim2.new(1, -40, 0, 62), Pos = UDim2.new(0.5, 0, 1, -14), Ancora = Vector2.new(0.5, 1), Max = 28, Pai = c, Ao = comprar("MelhorarCercado") })
	end

	janela = Kit.Janela({ Nome = "Melhorias", Titulo = "Melhorias da Base", Icone = "🔨", Cor = Cor.Verde, Tam = Vector2.new(880, 500), Ao = function()
		if not ui.Foto then
			construir()
		end
		atualizar()
	end })
	Estado.Quando({ "Dinheiro", "Treino", "Cercado", "MultForca" }, atualizar)
end
