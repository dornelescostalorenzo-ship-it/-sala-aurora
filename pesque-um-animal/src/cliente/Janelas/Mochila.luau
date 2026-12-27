--!nonstrict
-- Mochila e mercado: todos os seus animais, com vender, guardar e colocar no cercado.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Mutacoes = require(C.Mutacoes)
local Raridades = require(C.Raridades)
local Rede = require(C.Rede)
local Avisos = require(script.Parent.Parent.Avisos)
local Estado = require(script.Parent.Parent.Estado)
local Kit = require(script.Parent.Parent.Kit)
local Sons = require(script.Parent.Parent.Sons)
local Vitrine = require(script.Parent.Parent.Vitrine)

local Cor = Kit.Cor

return function()
	local janela
	local ui = {}
	local celulas = {} -- [U] = { Botao, Casa }
	local escolhido: number? = nil
	local limite = 1 -- vender da mochila até esta raridade
	local rodada = 0

	local function achar(u)
		for _, b in Estado.Dados.Animais do
			if b.U == u then
				return b
			end
		end
		return nil
	end
	local function renda(b): number
		return Formulas.Renda(b.A, b.M, b.F) * Estado.Dados.MultDinheiro
	end

	-- animais fora do cercado, sem mutação, até a raridade escolhida
	local function paraVender(): ({ number }, number)
		local us, total = {}, 0
		for _, b in Estado.Dados.Animais do
			if not b.V and not b.M and Raridades.PorId[Animais.PorId[b.A].Raridade].Ordem <= limite then
				table.insert(us, b.U)
				total += Formulas.PrecoVenda(b.A, b.M, b.F)
			end
		end
		return us, total
	end

	local function detalhes()
		local b = escolhido and achar(escolhido)
		local f = ui.Detalhe
		f:ClearAllChildren()
		local cor = if b then Raridades.CorTexto(Animais.PorId[b.A].Raridade) else Cor.Cinza
		f.BackgroundColor3 = cor
		Kit.Canto(8).Parent = f
		Kit.Borda(nil, 3).Parent = f
		Kit.Gradiente(Color3.new(1, 1, 1), Color3.fromRGB(84, 86, 116)).Parent = f
		Kit.Filete(f, 8, nil, 0.5)
		if not b then
			Kit.Texto({ Texto = "Toque em um animal para ver os detalhes", Max = 24, Tam = UDim2.new(1, -30, 1, -30), Pos = UDim2.fromOffset(15, 15), Pai = f })
			return
		end
		local a = Animais.PorId[b.A]
		local rar = Raridades.PorId[a.Raridade]
		local mut = b.M and Mutacoes.PorId[b.M]
		Vitrine.Animal(b.A, { Mutacao = b.M, Girar = true, Tam = UDim2.new(1, -8, 0, 176), Pos = UDim2.fromOffset(4, 4), Pai = f })
		Kit.Texto({ Texto = a.Nome, Max = 27, Ital = true, Esp = 3, Tam = UDim2.new(1, -16, 0, 36), Pos = UDim2.fromOffset(8, 176), Pai = f })
		local selo = Kit.Caixa({ Nome = "Selo", Tam = UDim2.new(1, -28, 0, 30), Pos = UDim2.fromOffset(14, 214), Cor = Cor.Noite, Canto = 6, Esp = 2, Pai = f })
		Kit.Texto({ Texto = Formatar.Maiusculas(rar.Nome) .. (if mut then `  ·  {mut.Icone} {mut.Nome} {mut.Mult}x` else ""), Max = 18, Esp = 2, Cor = cor:Lerp(Color3.new(1, 1, 1), 0.25), Tam = UDim2.new(1, -12, 0.84, 0), Pos = UDim2.new(0, 6, 0.08, 0), Pai = selo })
		Kit.Texto({ Texto = Formatar.Dinheiro(renda(b)) .. "/s", Max = 31, Ital = true, Esp = 3, Cor = Cor.Dinheiro, Tam = UDim2.new(1, -20, 0, 36), Pos = UDim2.fromOffset(10, 250), Pai = f })
		Kit.Texto({ Texto = Formatar.Peso(Formulas.Peso(b.A, b.F)), Max = 19, Esp = 2.5, Tam = UDim2.new(1, -20, 0, 24), Pos = UDim2.fromOffset(10, 286), Pai = f })
		Kit.Botao({ Texto = if b.V then "Guardar" else "Pôr no cercado", Cor = if b.V then Cor.Cinza else Cor.Azul, Tam = UDim2.new(1, -24, 0, 52), Pos = UDim2.new(0.5, 0, 1, -72), Ancora = Vector2.new(0.5, 1), Max = 24, Pai = ui.Detalhe, Ao = function()
			local ok, msg = Rede.Pedir(if b.V then "Guardar" else "Colocar", b.U)
			if not ok then
				Avisos.Mostrar(msg, "erro")
			end
		end })
		Kit.Botao({ Texto = "Vender " .. Formatar.Dinheiro(Formulas.PrecoVenda(b.A, b.M, b.F)), Cor = Cor.Vermelho, Tam = UDim2.new(1, -24, 0, 52), Pos = UDim2.new(0.5, 0, 1, -12), Ancora = Vector2.new(0.5, 1), Max = 24, Pai = ui.Detalhe, Ao = function(botao)
			-- raridades altas pedem um segundo toque
			if rar.Ordem >= 4 and not botao:GetAttribute("Certeza") then
				botao:SetAttribute("Certeza", true)
				Kit.Vestir(botao, "Tem certeza?", Cor.Laranja)
				return
			end
			local ok, r = Rede.Pedir("Vender", { b.U })
			if ok then
				Sons.Tocar("moeda")
				Avisos.Mostrar("Vendido por " .. Formatar.Dinheiro(r.Total), "ok")
				escolhido = nil
			else
				Avisos.Mostrar(r, "erro")
			end
		end })
	end

	local function celula(b)
		local a = Animais.PorId[b.A]
		local cor = Raridades.CorTexto(a.Raridade)
		local c = Kit.Celula({ Nome = "Animal", Cor = cor, Pai = ui.Grade, Ao = function()
			escolhido = b.U
			detalhes()
		end })
		Vitrine.Animal(b.A, { Mutacao = b.M, Maximo = 26, Tam = UDim2.new(1, -6, 0, 86), Pos = UDim2.fromOffset(3, 0), Pai = c })
		Kit.Texto({ Texto = a.Nome, Max = 15, Esp = 2.5, Tam = UDim2.new(1, -8, 0, 19), Pos = UDim2.new(0, 4, 1, -42), Pai = c })
		Kit.Texto({ Texto = Formatar.Dinheiro(renda(b)) .. "/s", Max = 18, Ital = true, Esp = 2.5, Cor = Cor.Dinheiro, Tam = UDim2.new(1, -8, 0, 21), Pos = UDim2.new(0, 4, 1, -25), Pai = c })
		if b.M then
			Kit.Texto({ Texto = Mutacoes.PorId[b.M].Icone, Max = 24, Borda = false, Tam = UDim2.fromOffset(28, 28), Pos = UDim2.fromOffset(5, 5), Pai = c })
		end
		local casa = Kit.Texto({ Texto = "🏡", Max = 22, Borda = false, Tam = UDim2.fromOffset(26, 26), Pos = UDim2.new(1, -32, 0, 5), Pai = c })
		return { Botao = c, Casa = casa }
	end

	local function atualizar()
		if Kit.Aberta() ~= "Mochila" or not ui.Grade then
			return
		end
		rodada += 1
		local minha = rodada
		local d = Estado.Dados
		local lista = table.clone(d.Animais)
		table.sort(lista, function(x, y)
			local rx, ry = renda(x), renda(y)
			return if rx ~= ry then rx > ry else x.U < y.U
		end)
		local vivos, fora = {}, 0
		for i, b in lista do
			vivos[b.U] = i
			if not b.V then
				fora += 1
			end
		end
		for u, c in celulas do
			if not vivos[u] then
				c.Botao:Destroy()
				celulas[u] = nil
			end
		end
		ui.Resumo.Text = `Cercado {#lista - fora}/{Formulas.Vagas(d.Cercado)} · Mochila {fora}/{Config.LimiteMochila}`
		local us, total = paraVender()
		local nome = Raridades.Lista[limite].Nome
		Kit.Vestir(ui.Ate, "Até: " .. nome, Raridades.Lista[limite].Cor)
		Kit.Vestir(ui.Vender, if #us > 0 then `Vender {#us} por {Formatar.Dinheiro(total)}` else "Nada para vender", if #us > 0 then Cor.Vermelho else Cor.Cinza)
		detalhes()
		-- monta as células novas aos poucos
		local limiteTempo = os.clock() + 0.006
		for i, b in lista do
			if not celulas[b.U] then
				celulas[b.U] = celula(b)
				if os.clock() > limiteTempo then
					task.wait()
					if rodada ~= minha then
						return
					end
					limiteTempo = os.clock() + 0.006
				end
			end
			local c = celulas[b.U]
			c.Botao.LayoutOrder = i
			c.Casa.Visible = b.V ~= nil
		end
	end

	local function construir()
		local topo = Kit.Novo("Frame", { Name = "Topo", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 52), Parent = janela.Conteudo })
		Kit.Botao({ Texto = "Equipar melhores", Cor = Cor.Verde, Tam = UDim2.fromOffset(212, 50), Max = 23, Pai = topo, Ao = function()
			local ok, r = Rede.Pedir("EquiparMelhores")
			if ok then
				Avisos.Mostrar(if r > 0 then "Os melhores estão no cercado!" else "Os melhores já estavam lá.", "ok")
			else
				Avisos.Mostrar(r, "erro")
			end
		end })
		ui.Resumo = Kit.Texto({ Max = 20, Esp = 2.5, Tam = UDim2.fromOffset(280, 50), Pos = UDim2.fromOffset(222, 0), Pai = topo })
		ui.Ate = Kit.Botao({ Texto = "", Tam = UDim2.fromOffset(170, 50), Pos = UDim2.new(1, -258, 0, 0), Ancora = Vector2.new(1, 0), Max = 21, Pai = topo, Ao = function()
			limite = limite % 5 + 1
			atualizar()
		end })
		ui.Vender = Kit.Botao({ Texto = "", Tam = UDim2.fromOffset(250, 50), Pos = UDim2.new(1, 0, 0, 0), Ancora = Vector2.new(1, 0), Max = 21, Pai = topo, Ao = function()
			local us = paraVender()
			if #us == 0 then
				return
			end
			local ok, r = Rede.Pedir("Vender", us)
			if ok then
				Sons.Tocar("moeda")
				Avisos.Mostrar(`Vendeu {r.Quantos} por {Formatar.Dinheiro(r.Total)}`, "ok")
			else
				Avisos.Mostrar(r, "erro")
			end
		end })
		local area = Kit.Caixa({ Nome = "Area", Tam = UDim2.new(1, -286, 1, -62), Pos = UDim2.fromOffset(0, 62), Cor = Cor.Fundo, Canto = 8, Corta = true, Pai = janela.Conteudo })
		ui.Grade = Kit.Rolagem({ Grade = UDim2.fromOffset(119, 130), Pai = area })
		ui.Detalhe = Kit.Novo("Frame", { Name = "Detalhe", Size = UDim2.new(0, 274, 1, -62), Position = UDim2.new(1, 0, 0, 62), AnchorPoint = Vector2.new(1, 0), BorderSizePixel = 0, Parent = janela.Conteudo })
	end

	janela = Kit.Janela({ Nome = "Mochila", Titulo = "Meus Animais", Icone3D = "mochila", Cor = Cor.Laranja, Tam = Vector2.new(980, 560), Ao = function()
		if not ui.Grade then
			construir()
		end
		escolhido = nil
		atualizar()
	end, AoFechar = function()
		-- libera a memória das miniaturas
		rodada += 1
		for u, c in celulas do
			c.Botao:Destroy()
			celulas[u] = nil
		end
		if ui.Detalhe then
			ui.Detalhe:ClearAllChildren()
		end
	end })
	Estado.Quando({ "Animais", "MultDinheiro", "Cercado" }, atualizar)
end
