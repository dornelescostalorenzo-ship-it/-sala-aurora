--!nonstrict
-- Loja de varas: doze modelos em cartões, cada um comprado depois do anterior.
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

local Cor, Novo = Kit.Cor, Kit.Novo
local ALTURA, COLUNAS = 220, 3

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
			l.Alcance.Text = `{math.floor(Formulas.Alcance(v.Id, d.Forca))} m`
			if d.Vara == v.Id then
				Kit.Vestir(l.Botao, "EM USO", Cor.Verde)
			elseif tem then
				Kit.Vestir(l.Botao, "USAR", Cor.Azul)
			elseif not liberada then
				Kit.Vestir(l.Botao, Formatar.Dinheiro(v.Preco), Cor.Cinza)
			else
				Kit.Vestir(l.Botao, Formatar.Dinheiro(v.Preco), if d.Dinheiro >= v.Preco then Cor.Comprar else Cor.Falta)
			end
			l.Cadeado.Visible = not tem and not liberada
			l.Marca.Visible = d.Vara == v.Id
			l.Escuro.BackgroundTransparency = if tem or liberada then 1 else 0.45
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
		lista = Kit.Rolagem({ Pai = janela.Conteudo, Grade = UDim2.new(1 / COLUNAS, -10, 0, ALTURA), Vao = UDim2.fromOffset(14, 14) })
		for i, v in Varas.Lista do
			local h, sat = v.Haste:ToHSV()
			local cor = Color3.fromHSV(h, math.min(sat, 0.62), 1) -- a cor da vara, clara o bastante para a borda
			local q = Kit.Painel({ Nome = v.Id, Acento = cor, Esp = 3, Ordem = i, Pai = lista })
			Kit.Halo(q, cor, 150, UDim2.new(0.31, 0, 0, 92))
			Vitrine.Vara(v.Id, { Inclina = 52, Longe = 14.6, Tam = UDim2.new(0.62, 0, 0, 132), Pos = UDim2.fromOffset(2, 28), Pai = q })
			local escuro = Novo("Frame", { Name = "Escuro", BackgroundColor3 = Cor.Fundo, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = q }, { Kit.Canto(16) })
			local marca = Novo("Frame", { Name = "Marca", BackgroundTransparency = 1, Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), Visible = false, Parent = q }, { Kit.Canto(12), Kit.Borda(Cor.Dinheiro, 3) })
			local cadeado = Kit.Icone("cadeado", { Tam = UDim2.fromOffset(74, 74), Pos = UDim2.new(0.31, 0, 0, 94), Ancora = Vector2.new(0.5, 0.5), Pai = q })
			Kit.Texto({ Texto = v.Nome, Max = 25, Esp = 2.5, Cor = cor:Lerp(Color3.new(1, 1, 1), 0.2), Alinhar = "Esq", Tam = UDim2.new(1, -24, 0, 30), Pos = UDim2.fromOffset(14, 6), Pai = q })
			local function dado(n: number, icone: string, texto: string, corDado: Color3)
				local _, t = Kit.Pilula({ Nome = "Dado", Icone3D = icone, Texto = texto, Cor = corDado, Esp = 2, Tam = UDim2.new(0.39, 0, 0, 32), Pos = UDim2.new(0.575, 0, 0, 42 + (n - 1) * 39), Max = 20, Pai = q })
				return t
			end
			local alcance = dado(1, "anzol", "", Cor.Ciano)
			dado(2, "trevo", `{string.gsub(tostring(v.Sorte), "%.", ",")}x`, Cor.Dinheiro)
			dado(3, "raio", `{string.gsub(string.format("%.2f", v.Velocidade), "%.", ",")}x`, Cor.Amarelo)
			local b = Kit.Botao({ Texto = "", Tam = UDim2.new(1, -24, 0, 44), Pos = UDim2.new(0.5, 0, 1, -11), Ancora = Vector2.new(0.5, 1), Max = 26, Pai = q, Ao = function()
				clicar(v)
			end })
			table.insert(linhas, { Vara = v, Alcance = alcance, Botao = b, Marca = marca, Escuro = escuro, Cadeado = cadeado })
			if i % 3 == 0 then
				task.wait()
			end
		end
	end

	janela = Kit.Janela({ Nome = "Varas", Titulo = "Loja de Varas", Frase = "Vara melhor: mais longe, mais sorte, mais rápido.", Saldo = true, Icone3D = "vara", Cor = Cor.Dinheiro, Tam = Vector2.new(990, 570), Ao = function()
		if not lista then
			construir()
			-- começa mostrando a vara atual
			local ordem = (Varas.PorId[Estado.Dados.Vara] or Varas.Lista[1]).Ordem
			lista.CanvasPosition = Vector2.new(0, math.max(0, (ordem - 1) // COLUNAS) * (ALTURA + 14))
		end
		atualizar()
	end })
	Estado.Quando({ "Dinheiro", "Vara", "Varas", "Forca" }, atualizar)
end
