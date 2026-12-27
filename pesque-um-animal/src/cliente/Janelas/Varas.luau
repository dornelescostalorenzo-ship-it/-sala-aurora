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
local ALTURA, COLUNAS = 206, 3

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
				Kit.Vestir(l.Botao, "EM USO", Cor.Cinza)
			elseif tem then
				Kit.Vestir(l.Botao, "USAR", Cor.Azul)
			elseif not liberada then
				Kit.Vestir(l.Botao, "🔒 " .. Formatar.Dinheiro(v.Preco), Cor.Cinza)
			else
				Kit.Vestir(l.Botao, Formatar.Dinheiro(v.Preco), if d.Dinheiro >= v.Preco then Cor.Verde else Cor.Vermelho)
			end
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
		lista = Kit.Rolagem({ Pai = janela.Conteudo, Grade = UDim2.new(1 / COLUNAS, -8, 0, ALTURA), Vao = UDim2.fromOffset(11, 12) })
		for i, v in Varas.Lista do
			local cor = v.Haste:Lerp(Color3.fromRGB(70, 90, 140), 0.12)
			local q = Kit.Caixa({ Nome = v.Id, Cor = cor, Canto = 8, Ordem = i, Pai = lista })
			Kit.Gradiente(Color3.new(1, 1, 1), Color3.fromRGB(92, 94, 124)).Parent = q
			Kit.Vidro(q, 8, 1, 0.12)
			Kit.Filete(q, 8, 1, 0.5)
			Vitrine.Vara(v.Id, { Inclina = 52, Longe = 14.6, Tam = UDim2.new(0.62, 0, 0, 128), Pos = UDim2.fromOffset(2, 30), Pai = q })
			local escuro = Novo("Frame", { Name = "Escuro", BackgroundColor3 = Cor.Noite, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = q }, { Kit.Canto(8) })
			local marca = Novo("Frame", { Name = "Marca", BackgroundTransparency = 1, Size = UDim2.new(1, -6, 1, -6), Position = UDim2.fromOffset(3, 3), Visible = false, Parent = q }, { Kit.Canto(6), Kit.Borda(Cor.Amarelo, 4) })
			Kit.Texto({ Texto = v.Nome, Max = 24, Ital = true, Esp = 3, Alinhar = "Esq", Tam = UDim2.new(1, -20, 0, 32), Pos = UDim2.fromOffset(12, 5), Pai = q })
			local function dado(n: number, texto: string, corTexto: Color3)
				local e = Kit.Caixa({ Nome = "Dado", Tam = UDim2.new(0.4, 0, 0, 30), Pos = UDim2.new(0.57, 0, 0, 42 + (n - 1) * 36), Cor = Cor.Noite, Transp = 0.25, Canto = 6, Borda = false, Pai = q })
				return Kit.Texto({ Texto = texto, Max = 19, Esp = 2, Cor = corTexto, Tam = UDim2.new(1, -8, 0.88, 0), Pos = UDim2.new(0, 4, 0.06, 0), Pai = e })
			end
			local alcance = dado(1, "", Color3.fromRGB(150, 226, 255))
			dado(2, `🍀 {string.gsub(tostring(v.Sorte), "%.", ",")}x`, Color3.fromRGB(170, 255, 140))
			dado(3, `⚡ {string.gsub(string.format("%.2f", v.Velocidade), "%.", ",")}x`, Color3.fromRGB(255, 226, 110))
			local b = Kit.Botao({ Texto = "", Tam = UDim2.new(1, -20, 0, 42), Pos = UDim2.new(0.5, 0, 1, -9), Ancora = Vector2.new(0.5, 1), Max = 25, Pai = q, Ao = function()
				clicar(v)
			end })
			table.insert(linhas, { Vara = v, Alcance = alcance, Botao = b, Marca = marca, Escuro = escuro })
			if i % 3 == 0 then
				task.wait()
			end
		end
	end

	janela = Kit.Janela({ Nome = "Varas", Titulo = "Loja de Varas", Icone3D = "vara", Cor = Cor.Azul, Tam = Vector2.new(960, 560), Ao = function()
		if not lista then
			construir()
			-- começa mostrando a vara atual
			local ordem = (Varas.PorId[Estado.Dados.Vara] or Varas.Lista[1]).Ordem
			lista.CanvasPosition = Vector2.new(0, math.max(0, (ordem - 1) // COLUNAS) * (ALTURA + 12))
		end
		atualizar()
	end })
	Estado.Quando({ "Dinheiro", "Vara", "Varas", "Forca" }, atualizar)
end
