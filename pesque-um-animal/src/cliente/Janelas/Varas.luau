--!nonstrict
-- Loja de varas: doze modelos, cada um comprado depois do anterior.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Rede = require(C.Rede)
local Varas = require(C.Varas)
local Avisos = require(script.Parent.Parent.Avisos)
local Estado = require(script.Parent.Parent.Estado)
local Kit = require(script.Parent.Parent.Kit)
local Sons = require(script.Parent.Parent.Sons)
local Vitrine = require(script.Parent.Parent.Vitrine)

local Cor = Kit.Cor

return function()
	local linhas, lista = {}, nil
	local janela

	local function atualizar()
		if not lista or Kit.Aberta() ~= "Varas" then
			return
		end
		local d = Estado.Dados
		for _, l in linhas do
			local v = l.Vara
			local tem = d.Varas[v.Id] == true
			local anterior = Varas.Lista[v.Ordem - 1]
			local liberada = anterior == nil or d.Varas[anterior.Id] == true
			l.Alcance.Text = `🎣 {math.floor(Formulas.Alcance(v.Id, d.Forca))} m`
			if d.Vara == v.Id then
				Kit.Vestir(l.Botao, "Em uso", Cor.Cinza)
			elseif tem then
				Kit.Vestir(l.Botao, "Usar", Cor.Azul)
			elseif not liberada then
				Kit.Vestir(l.Botao, "🔒 " .. Formatar.Dinheiro(v.Preco), Cor.Cinza)
			else
				Kit.Vestir(l.Botao, Formatar.Dinheiro(v.Preco), if d.Dinheiro >= v.Preco then Cor.Verde else Cor.Vermelho)
			end
			l.Quadro.BackgroundColor3 = if d.Vara == v.Id then Color3.fromRGB(212, 240, 255) else Cor.Creme2
		end
	end

	local function clicar(v)
		local d = Estado.Dados
		if d.Vara == v.Id then
			return
		end
		local tinha = d.Varas[v.Id]
		local ok, msg = Rede.Pedir(if tinha then "EquiparVara" else "ComprarVara", v.Id)
		if ok then
			Sons.Tocar(if tinha then "clique" else "compra")
			if not tinha then
				Avisos.Mostrar(msg, "ok")
			end
		else
			Avisos.Mostrar(msg, "erro")
		end
	end

	local function construir()
		lista = Kit.Rolagem({ Pai = janela.Conteudo, Vao = 10 })
		for i, v in Varas.Lista do
			local q = Kit.Caixa({ Nome = v.Id, Tam = UDim2.new(1, -8, 0, 104), Cor = Cor.Creme2, Canto = 18, Ordem = i, Pai = lista })
			local foto = Kit.Caixa({ Tam = UDim2.fromOffset(120, 88), Pos = UDim2.fromOffset(8, 8), Cor = v.Haste:Lerp(Color3.new(1, 1, 1), 0.72), Canto = 14, Esp = 2.5, Pai = q })
			Vitrine.Vara(v.Id, { Inclina = 56, Longe = 15.5, Pai = foto })
			Kit.Texto({ Texto = v.Nome, Max = 28, Alinhar = "Esq", Tam = UDim2.new(1, -350, 0, 34), Pos = UDim2.fromOffset(142, 8), Pai = q })
			Kit.Texto({ Texto = v.Descricao, Max = 17, Cor = Cor.Texto, Borda = false, Alinhar = "Esq", Tam = UDim2.new(1, -350, 0, 22), Pos = UDim2.fromOffset(142, 42), Pai = q })
			local dados = Kit.Novo("Frame", { Name = "Dados", BackgroundTransparency = 1, Position = UDim2.fromOffset(142, 66), Size = UDim2.new(1, -350, 0, 30), Parent = q }, { Kit.Novo("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
			local function etiqueta(ordem, texto, cor)
				local e = Kit.Caixa({ Nome = "Dado", Tam = UDim2.fromOffset(128, 28), Cor = cor, Canto = 10, Esp = 2, Ordem = ordem, Pai = dados })
				return Kit.Texto({ Texto = texto, Max = 18, Esp = 2, Tam = UDim2.new(1, -8, 0.88, 0), Pos = UDim2.new(0, 4, 0.06, 0), Pai = e })
			end
			local alcance = etiqueta(1, "", Cor.Azul)
			etiqueta(2, `🍀 {Formatar.Numero(v.Sorte)}x`, Cor.Verde)
			etiqueta(3, `⚡ {string.gsub(string.format("%.2f", v.Velocidade), "%.", ",")}x`, Cor.Laranja)
			local b = Kit.Botao({ Texto = "", Tam = UDim2.fromOffset(170, 62), Pos = UDim2.new(1, -14, 0.5, 0), Ancora = Vector2.new(1, 0.5), Max = 26, Pai = q, Ao = function()
				clicar(v)
			end })
			table.insert(linhas, { Vara = v, Quadro = q, Alcance = alcance, Botao = b })
			if i % 3 == 0 then
				task.wait()
			end
		end
	end

	janela = Kit.Janela({ Nome = "Varas", Titulo = "Loja de Varas", Icone = "🎣", Cor = Cor.Azul, Tam = Vector2.new(900, 540), Ao = function()
		if not lista then
			construir()
			-- começa mostrando a vara atual
			local ordem = (Varas.PorId[Estado.Dados.Vara] or Varas.Lista[1]).Ordem
			lista.CanvasPosition = Vector2.new(0, math.max(0, ordem - 2) * 114)
		end
		atualizar()
	end })
	Estado.Quando({ "Dinheiro", "Vara", "Varas", "Forca" }, atualizar)
end
