--!nonstrict
--[[
	Bestiário: nove áreas + origem. Foto da área com a barra de progresso, grade com a cor de cada
	raridade (silhueta de quem falta), ficha do animal e recompensas permanentes por área.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Areas = require(C.Areas)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Mutacoes = require(C.Mutacoes)
local Raridades = require(C.Raridades)
local Rede = require(C.Rede)
local Avisos = require(script.Parent.Parent.Avisos)
local Estado = require(script.Parent.Parent.Estado)
local Hud = require(script.Parent.Parent.Hud)
local Kit = require(script.Parent.Parent.Kit)
local Sons = require(script.Parent.Parent.Sons)
local Vitrine = require(script.Parent.Parent.Vitrine)

local Cor, Novo = Kit.Cor, Kit.Novo
local BRANCO, PRETO = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

return function()
	local janela
	local ui = { Abas = {}, Celulas = {}, Metas = {} }
	local aba = "praia"
	local escolhido: string? = nil
	local rodada = 0

	local paginas = {}
	for _, a in Areas.Lista do
		table.insert(paginas, { Id = a.Id, Nome = a.Nome, Icone = a.Icone, Cor = a.Cor, Area = a })
	end
	-- cor boa para borda e letra sobre o índigo
	for _, p in paginas do
		p.Cor = p.Cor:Lerp(BRANCO, 0.18)
	end
	table.insert(paginas, { Id = "origem", Nome = "Origem", Icone = "origem", Cor = Raridades.PorId.primordial.Cor })
	local porId = {}
	for _, p in paginas do
		porId[p.Id] = p
	end

	local function contar(areaId: string): (number, number)
		local n = 0
		for _, a in Animais.PorArea[areaId] do
			if Estado.Dados.Bestiario[a.Id] then
				n += 1
			end
		end
		return n, #Animais.PorArea[areaId]
	end
	-- índices das metas prontas para resgatar em uma área
	local function pendentes(areaId: string): { number }
		local lista = {}
		if areaId ~= "origem" then
			local n = contar(areaId)
			for i, m in Formulas.MetasBestiario do
				if n >= m.Quantidade and not Estado.Dados.Metas[areaId .. ":" .. i] then
					table.insert(lista, i)
				end
			end
		end
		return lista
	end
	local function todasPendentes(): { any }
		local lista = {}
		for _, p in paginas do
			for _, i in pendentes(p.Id) do
				table.insert(lista, { p.Id, i })
			end
		end
		return lista
	end
	local function resgatar(lista)
		local ganhos = 0
		for _, x in lista do
			local ok, msg = Rede.Pedir("Meta", x[1], x[2])
			if ok then
				ganhos += 1
				Avisos.Mostrar(`Bônus permanente: {msg}!`, "ok")
			else
				Avisos.Mostrar(msg, "erro")
				break
			end
		end
		if ganhos > 0 then
			Sons.Tocar("vitoria")
		end
	end

	-------------------------------------------------------------------------------- FICHA
	local function ficha()
		ui.Ficha:ClearAllChildren()
		local a = escolhido and Animais.PorId[escolhido]
		local cor = if a then Raridades.CorTexto(a.Raridade) else Cor.Linha
		local f = Kit.Painel({ Nome = "Cartao", Acento = cor, Esp = 3, Pai = ui.Ficha })
		if not a then
			Kit.Texto({ Texto = "Toque em um animal", Max = 24, Tam = UDim2.new(1, -30, 1, -30), Pos = UDim2.fromOffset(15, 15), Pai = f })
			return
		end
		local r = Estado.Dados.Bestiario[a.Id]
		local rar = Raridades.PorId[a.Raridade]
		Kit.Halo(f, cor, 168, UDim2.new(0.5, 0, 0, 80))
		Vitrine.Animal(a.Id, { Girar = true, Silhueta = r == nil, Tam = UDim2.new(1, -8, 0, 158), Pos = UDim2.fromOffset(4, 2), Pai = f })
		Kit.Texto({ Texto = if r then a.Nome else "???", Max = 28, Esp = 2.5, Cor = cor:Lerp(BRANCO, 0.3), Tam = UDim2.new(1, -16, 0, 32), Pos = UDim2.fromOffset(8, 158), Pai = f })
		Kit.Selo(f, rar, Formatar.Chance(a.Chance), UDim2.new(1, -36, 0, 30), UDim2.fromOffset(18, 194))
		if not r then
			Kit.Texto({ Texto = "Ainda não foi pescado. Lance a isca nesta área e tenha paciência.", Fina = true, Max = 18, Cor = Cor.Texto2, Tam = UDim2.new(1, -28, 1, -240), Pos = UDim2.fromOffset(14, 232), Pai = f })
			return
		end
		Kit.Texto({ Texto = a.Texto, Fina = true, Max = 16, Cor = Cor.Texto2, Tam = UDim2.new(1, -24, 0, 42), Pos = UDim2.fromOffset(12, 228), Pai = f })
		Kit.Texto({ Texto = `Pescado {r.N}x · recorde {Formatar.Peso(Formulas.Peso(a.Id, r.F))}`, Max = 16, Tam = UDim2.new(1, -16, 0, 20), Pos = UDim2.fromOffset(8, 271), Pai = f })
		Kit.Texto({ Texto = Formatar.Dinheiro(Formulas.Renda(a.Id, nil, 1) * Estado.Dados.MultDinheiro) .. "/s", Max = 28, Esp = 2.5, Cor = Cor.Dinheiro, Tam = UDim2.new(1, -16, 0, 30), Pos = UDim2.fromOffset(8, 290), Pai = f })
		-- mutações já pescadas, em pé na beirada
		local n = 0
		for _, m in Mutacoes.Lista do
			if table.find(r.M, m.Id) then
				Kit.Icone(m.Icone, { Tam = UDim2.fromOffset(32, 32), Pos = UDim2.fromOffset(6 + (n // 5) * 226, 6 + n % 5 * 30), Z = 2, Pai = f })
				n += 1
			end
		end
	end

	-------------------------------------------------------------------------------- RECOMPENSAS
	local function metas()
		local n = contar(aba)
		local origem = aba == "origem"
		ui.SemMeta.Visible = origem
		local prontas = pendentes(aba)
		for i, m in Formulas.MetasBestiario do
			local l = ui.Metas[i]
			local pego = Estado.Dados.Metas[aba .. ":" .. i]
			l.Quadro.Visible = not origem
			l.Texto.Text = m.Texto
			l.Conta.Text = `{math.min(n, m.Quantidade)}/{m.Quantidade}`
			l.Conta.TextColor3 = if n >= m.Quantidade then Cor.Amarelo else Cor.Texto2
			l.Conta.Visible = not pego
			l.Feito.Visible = pego == true
			l.Texto.TextColor3 = if pego then Cor.Dinheiro else Cor.Texto
		end
		Kit.Vestir(ui.Resgatar, if origem then "SURPRESA" elseif #prontas > 0 then "RESGATAR!" else "CONTINUE PESCANDO", if #prontas > 0 then Cor.Verde else Cor.Cinza)
		local todas = #todasPendentes()
		Kit.Vestir(ui.Todas, if todas > 0 then `RESGATAR TODOS ({todas})!` else "NENHUMA RECOMPENSA PENDENTE", if todas > 0 then Cor.Rosa else Cor.Cinza)
	end

	local function abas()
		local total = 0
		for _, p in paginas do
			local n, de = contar(p.Id)
			total += n
			local b = ui.Abas[p.Id]
			local ativa = p.Id == aba
			b.Botao.Cores.Color = if ativa then ColorSequence.new(p.Cor:Lerp(Cor.Fundo, 0.3), p.Cor:Lerp(Cor.Fundo, 0.72)) else ColorSequence.new(Cor.Cartao:Lerp(Cor.Noite, 0.35), Cor.Noite)
			b.Botao.Borda.Color = if ativa then p.Cor else Cor.Linha
			b.Botao.Brilho.Visible = ativa
			b.Nome.TextColor3 = if ativa then BRANCO else p.Cor:Lerp(BRANCO, 0.35)
			b.Conta.Text = `{n}/{de}`
			b.Conta.TextColor3 = if n == de then Cor.Dinheiro else Cor.Texto
			b.Alerta.Visible = #pendentes(p.Id) > 0
		end
		ui.Total.Text = `{total}/{Animais.Total}`
		local n, de = contar(aba)
		ui.Barra(n / de, 0.25)
		ui.Progresso.Text = `{n}/{de}`
	end

	-------------------------------------------------------------------------------- GRADE
	local function grade()
		rodada += 1
		local minha = rodada
		for _, x in ui.Grade:GetChildren() do
			if x:IsA("TextButton") then
				x:Destroy()
			end
		end
		for i, a in Animais.PorArea[aba] do
			local r = Estado.Dados.Bestiario[a.Id]
			local cor = Raridades.CorTexto(a.Raridade)
			local c = Kit.Celula({ Nome = a.Id, Cor = if r then cor else cor:Lerp(Cor.Linha, 0.5), Halo = 96, HaloY = 44, Ordem = i, Pai = ui.Grade, Ao = function()
				escolhido = a.Id
				ficha()
			end })
			Vitrine.Animal(a.Id, { Silhueta = r == nil, Folga = 0.7, Tam = UDim2.new(1, -8, 1, -20), Pos = UDim2.fromOffset(4, -2), Pai = c })
			Kit.Texto({ Texto = if r then a.Nome else "???", Max = 20, Tam = UDim2.new(1, -10, 0, 22), Pos = UDim2.new(0, 5, 1, -24), Pai = c })
			Kit.Texto({ Texto = Formatar.Chance(a.Chance), Max = 15, Cor = cor:Lerp(BRANCO, 0.3), Alinhar = "Esq", Tam = UDim2.new(1, -16, 0, 17), Pos = UDim2.fromOffset(9, 4), Z = 2, Pai = c })
			if i % 3 == 0 then
				task.wait()
				if rodada ~= minha then
					return
				end
			end
		end
	end

	local function capa()
		ui.Foto:ClearAllChildren()
		local p = porId[aba]
		local a = p.Area
		ui.Foto.BackgroundColor3 = BRANCO
		Kit.Canto(14).Parent = ui.Foto
		if a then
			Novo("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, a.CorCeu:Lerp(a.Cor, 0.35)), ColorSequenceKeypoint.new(0.45, a.CorCeu), ColorSequenceKeypoint.new(1, a.CorAgua) }), Parent = ui.Foto })
			Vitrine.Area(a, { Pai = ui.Foto })
		else
			local o = Raridades.PorId.primordial
			Novo("UIGradient", { Rotation = 20, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, o.Cor:Lerp(PRETO, 0.4)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(36, 14, 70)), ColorSequenceKeypoint.new(1, o.Cor2:Lerp(PRETO, 0.45)) }), Parent = ui.Foto })
		end
		ui.Titulo.Text = p.Nome
		ui.Emblema:ClearAllChildren()
		Kit.Icone(p.Icone, { Tam = UDim2.fromScale(1, 1), Z = 3, Pai = ui.Emblema })
		ui.Capa.Borda.Color = p.Cor
		ui.Frase.Text = if a then a.Frase else "Os primordiais podem morder em qualquer área."
	end

	local function mudarAba(id: string)
		aba = id
		escolhido = Animais.PorArea[id][1].Id
		for _, a in Animais.PorArea[id] do -- já abre com o mais raro que você tem
			if Estado.Dados.Bestiario[a.Id] then
				escolhido = a.Id
			end
		end
		abas()
		metas()
		capa()
		ficha()
		grade()
	end

	-------------------------------------------------------------------------------- MONTAGEM
	local function construir()
		local pai = janela.Conteudo
		local esq = Novo("Frame", { Name = "Abas", BackgroundTransparency = 1, Size = UDim2.new(0, 204, 1, 0), Parent = pai }, { Novo("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }) })
		for i, p in paginas do
			local b = Novo("TextButton", { Name = p.Id, Text = "", AutoButtonColor = false, BackgroundColor3 = BRANCO, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 44), LayoutOrder = i, Parent = esq }, { Kit.Canto(13), Kit.Borda(nil, 2.5), Kit.Gradiente(BRANCO, BRANCO, 0) })
			Kit.Brilho(b, p.Cor, 13)
			Kit.Icone(p.Icone, { Tam = UDim2.fromOffset(48, 48), Pos = UDim2.new(0, 0, 0.5, 0), Ancora = Vector2.new(0, 0.5), Pai = b })
			local nome = Kit.Texto({ Texto = p.Nome, Max = 18, Alinhar = "Esq", Tam = UDim2.new(1, -98, 0.86, 0), Pos = UDim2.new(0, 50, 0.07, 0), Pai = b })
			local conta = Kit.Texto({ Texto = "", Max = 18, Alinhar = "Dir", Tam = UDim2.fromOffset(40, 34), Pos = UDim2.new(1, -50, 0, 5), Pai = b })
			local alerta = Kit.Alerta(b, 3, false)
			b.Activated:Connect(function()
				Sons.Tocar("clique")
				mudarAba(p.Id)
			end)
			ui.Abas[p.Id] = { Botao = b, Conta = conta, Alerta = alerta, Nome = nome }
		end

		-- foto da área com emblema, nome, frase e progresso
		local capaFrame = Kit.Caixa({ Nome = "Capa", Tam = UDim2.new(1, -512, 0, 116), Pos = UDim2.fromOffset(222, 0), Canto = 16, Esp = 3, Pai = pai })
		ui.Capa = capaFrame
		ui.Foto = Novo("Frame", { Name = "Foto", BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = capaFrame })
		Novo("Frame", { Name = "Sombra", BackgroundColor3 = Cor.Fundo, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = capaFrame }, { Kit.Canto(14), Novo("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.45, 1), NumberSequenceKeypoint.new(1, 0.2) }) }) })
		ui.Emblema = Novo("Frame", { Name = "Emblema", BackgroundTransparency = 1, Size = UDim2.fromOffset(76, 76), Position = UDim2.fromOffset(4, 2), ZIndex = 3, Parent = capaFrame })
		ui.Titulo = Kit.Texto({ Texto = "", Max = 36, Esp = 3.5, Alinhar = "Esq", Z = 3, Tam = UDim2.new(1, -100, 0, 38), Pos = UDim2.fromOffset(82, 8), Pai = capaFrame })
		ui.Frase = Kit.Texto({ Texto = "", Max = 19, Esp = 2.5, Alinhar = "Esq", Z = 3, Tam = UDim2.new(1, -100, 0, 23), Pos = UDim2.fromOffset(83, 48), Pai = capaFrame })
		local barra, definir = Kit.Barra({ Tam = UDim2.new(1, -28, 0, 26), Pos = UDim2.new(0, 14, 1, -11), Ancora = Vector2.new(0, 1), Z = 3, Cor = Cor.Verde, Borda = BRANCO, Pai = capaFrame })
		ui.Barra = definir
		ui.Progresso = Kit.Texto({ Texto = "", Max = 22, Esp = 2.5, Z = 3, Pai = barra })

		ui.Grade = Novo("Frame", { Name = "Grade", BackgroundTransparency = 1, Size = UDim2.new(1, -512, 1, -194), Position = UDim2.fromOffset(222, 131), Parent = pai }, { Novo("UIGridLayout", { CellSize = UDim2.new(1 / 3, -8, 1 / 3, -8), CellPadding = UDim2.fromOffset(12, 12), SortOrder = Enum.SortOrder.LayoutOrder, FillDirectionMaxCells = 3 }) })
		ui.Todas = Kit.Botao({ Nome = "Todas", Texto = "", Tam = UDim2.new(1, -512, 0, 48), Pos = UDim2.new(0, 222, 1, 0), Ancora = Vector2.new(0, 1), Max = 25, Pai = pai, Ao = function()
			resgatar(todasPendentes())
		end })

		ui.Ficha = Novo("Frame", { Name = "Ficha", BackgroundTransparency = 1, Size = UDim2.new(0, 270, 1, -186), Position = UDim2.new(1, 0, 0, 0), AnchorPoint = Vector2.new(1, 0), Parent = pai })
		local rec = Kit.Painel({ Nome = "Recompensas", Tam = UDim2.fromOffset(270, 170), Pos = UDim2.fromScale(1, 1), Ancora = Vector2.new(1, 1), Acento = Cor.Dinheiro, Luz = 0.3, Pai = pai })
		Kit.Texto({ Texto = "RECOMPENSAS", Max = 20, Cor = Cor.Dinheiro, Alinhar = "Esq", Tam = UDim2.new(1, -90, 0, 24), Pos = UDim2.fromOffset(14, 7), Pai = rec })
		ui.Total = Kit.Texto({ Texto = "", Max = 20, Alinhar = "Dir", Cor = Cor.Amarelo, Tam = UDim2.fromOffset(70, 24), Pos = UDim2.new(1, -84, 0, 7), Pai = rec })
		for i = 1, #Formulas.MetasBestiario do
			local q = Kit.Caixa({ Nome = "Meta" .. i, Tam = UDim2.new(1, -20, 0, 25), Pos = UDim2.fromOffset(10, 33 + (i - 1) * 28), Cor = Cor.Fundo, Transp = 0.35, Canto = 9, Borda = false, Pai = rec })
			local t = Kit.Texto({ Texto = "", Max = 18, Esp = 1.5, Alinhar = "Esq", Tam = UDim2.new(1, -70, 0.9, 0), Pos = UDim2.new(0, 11, 0.05, 0), Pai = q })
			local c = Kit.Texto({ Texto = "", Max = 18, Esp = 1.5, Alinhar = "Dir", Tam = UDim2.new(0, 54, 0.9, 0), Pos = UDim2.new(1, -65, 0.05, 0), Pai = q })
			local certo = Kit.Icone("certo", { Tam = UDim2.fromOffset(30, 30), Pos = UDim2.new(1, -6, 0.5, 0), Ancora = Vector2.new(1, 0.5), Pai = q })
			ui.Metas[i] = { Quadro = q, Texto = t, Conta = c, Feito = certo }
		end
		ui.SemMeta = Kit.Texto({ Texto = "Três animais existem desde antes do mar. Boa sorte.", Fina = true, Max = 18, Cor = Cor.Texto2, Tam = UDim2.new(1, -28, 0, 76), Pos = UDim2.fromOffset(14, 36), Visivel = false, Pai = rec })
		ui.Resgatar = Kit.Botao({ Nome = "Resgatar", Texto = "", Tam = UDim2.new(1, -24, 0, 42), Pos = UDim2.new(0.5, 0, 1, -10), Ancora = Vector2.new(0.5, 1), Max = 22, Pai = rec, Ao = function()
			local lista = {}
			for _, i in pendentes(aba) do
				table.insert(lista, { aba, i })
			end
			resgatar(lista)
		end })
	end

	janela = Kit.Janela({ Nome = "Bestiario", Titulo = "Bestiário", Frase = `{Animais.Total} animais. Cada área completa vale um bônus para sempre.`, Icone3D = "livro", Cor = Cor.Ciano, Tam = Vector2.new(1100, 574), Ao = function()
		if not ui.Grade then
			construir()
		end
		mudarAba(aba)
	end, AoFechar = function()
		rodada += 1
		for _, x in ui.Grade:GetChildren() do
			if x:IsA("TextButton") then
				x:Destroy()
			end
		end
		ui.Ficha:ClearAllChildren()
		ui.Foto:ClearAllChildren()
	end })
	Estado.Quando({ "Bestiario", "Metas" }, function()
		Hud.Alerta("Bestiário", #todasPendentes() > 0)
		if Kit.Aberta() == "Bestiario" and ui.Grade then
			abas()
			metas()
			grade()
		end
	end)
end
