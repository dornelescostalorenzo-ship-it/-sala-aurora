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
	table.insert(paginas, { Id = "origem", Nome = "Origem", Icone = "✨", Cor = Raridades.PorId.primordial.Cor })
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
		local f = ui.Ficha
		f:ClearAllChildren()
		local a = escolhido and Animais.PorId[escolhido]
		local corFundo = if a then Raridades.CorTexto(a.Raridade) else Cor.Cinza
		f.BackgroundColor3 = corFundo
		Kit.Canto(8).Parent = f
		Kit.Borda(nil, 3).Parent = f
		Kit.Gradiente(BRANCO, Color3.fromRGB(84, 86, 116)).Parent = f
		Kit.Filete(f, 8, nil, 0.5)
		if not a then
			Kit.Texto({ Texto = "Toque em um animal", Max = 24, Tam = UDim2.new(1, -30, 1, -30), Pos = UDim2.fromOffset(15, 15), Pai = f })
			return
		end
		local r = Estado.Dados.Bestiario[a.Id]
		local rar = Raridades.PorId[a.Raridade]
		Vitrine.Animal(a.Id, { Girar = true, Silhueta = r == nil, Tam = UDim2.new(1, -8, 0, 150), Pos = UDim2.fromOffset(4, 4), Pai = f })
		Kit.Texto({ Texto = if r then a.Nome else "???", Max = 25, Ital = true, Esp = 3, Tam = UDim2.new(1, -16, 0, 34), Pos = UDim2.fromOffset(8, 150), Pai = f })
		local selo = Kit.Caixa({ Nome = "Selo", Tam = UDim2.new(1, -40, 0, 26), Pos = UDim2.fromOffset(20, 186), Cor = Cor.Noite, Canto = 6, Esp = 2, Pai = f })
		Kit.Texto({ Texto = `{Formatar.Maiusculas(rar.Nome)}  ·  {Formatar.Chance(a.Chance)}`, Max = 17, Esp = 2, Cor = corFundo:Lerp(BRANCO, 0.25), Tam = UDim2.new(1, -12, 0.84, 0), Pos = UDim2.new(0, 6, 0.08, 0), Pai = selo })
		local caixa = Kit.Caixa({ Nome = "Texto", Tam = UDim2.new(1, -20, 0, 112), Pos = UDim2.new(0, 10, 1, -10), Ancora = Vector2.new(0, 1), Cor = Cor.Noite, Transp = 0.25, Canto = 6, Borda = false, Pai = f })
		if not r then
			Kit.Texto({ Texto = "Ainda não foi pescado. Lance a isca nesta área e tenha paciência.", Fina = true, Max = 17, Cor = Cor.Texto, Tam = UDim2.new(1, -20, 1, -16), Pos = UDim2.fromOffset(10, 8), Pai = caixa })
			return
		end
		Kit.Texto({ Texto = a.Texto, Fina = true, Max = 15, Cor = Cor.Texto, Tam = UDim2.new(1, -16, 0, 50), Pos = UDim2.fromOffset(8, 5), Pai = caixa })
		local muts = {}
		for _, m in Mutacoes.Lista do
			if table.find(r.M, m.Id) then
				table.insert(muts, m.Icone)
			end
		end
		Kit.Texto({ Texto = `Pescado {r.N}x · recorde {Formatar.Peso(Formulas.Peso(a.Id, r.F))}{if #muts > 0 then "  " .. table.concat(muts, "") else ""}`, Max = 15, Esp = 2, Cor = Cor.Branco, Tam = UDim2.new(1, -12, 0, 20), Pos = UDim2.fromOffset(6, 58), Pai = caixa })
		Kit.Texto({ Texto = Formatar.Dinheiro(Formulas.Renda(a.Id, nil, 1) * Estado.Dados.MultDinheiro) .. "/s", Max = 27, Ital = true, Esp = 3, Cor = Cor.Dinheiro, Tam = UDim2.new(1, -12, 0, 30), Pos = UDim2.fromOffset(6, 78), Pai = caixa })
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
			l.Conta.Text = if pego then "✓" else `{math.min(n, m.Quantidade)}/{m.Quantidade}`
			l.Conta.TextColor3 = if pego then Cor.Dinheiro elseif n >= m.Quantidade then Cor.Amarelo else Cor.Branco
			l.Quadro.BackgroundTransparency = if pego then 0.75 else 0.5
		end
		Kit.Vestir(ui.Resgatar, if origem then "SURPRESA" elseif #prontas > 0 then "RESGATAR!" else "CONTINUE PESCANDO", if #prontas > 0 then Color3.fromRGB(150, 232, 36) else Cor.Cinza)
		local todas = #todasPendentes()
		Kit.Vestir(ui.Todas, if todas > 0 then `RESGATAR TODOS ({todas})!` else "NENHUMA RECOMPENSA PENDENTE", if todas > 0 then Cor.Azul else Cor.Cinza)
	end

	local function abas()
		local total = 0
		for _, p in paginas do
			local n, de = contar(p.Id)
			total += n
			local b = ui.Abas[p.Id]
			local ativa = p.Id == aba
			b.Botao.BackgroundColor3 = if ativa then p.Cor else p.Cor:Lerp(Color3.fromRGB(52, 57, 76), 0.8)
			b.Marca.Visible = ativa
			b.Conta.Text = `{n}/{de}`
			b.Conta.TextColor3 = if n == de then Cor.Dinheiro else Cor.Branco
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
			local c = Kit.Celula({ Nome = a.Id, Cor = if r then cor else cor:Lerp(Color3.fromRGB(72, 76, 96), 0.45), Ordem = i, Pai = ui.Grade, Ao = function()
				escolhido = a.Id
				ficha()
			end })
			Vitrine.Animal(a.Id, { Silhueta = r == nil, Maximo = 60, Folga = 0.7, Tam = UDim2.new(1, -8, 0, 80), Pos = UDim2.fromOffset(4, -4), Pai = c })
			Kit.Texto({ Texto = if r then a.Nome else "???", Max = 17, Esp = 2.5, Tam = UDim2.new(1, -10, 0, 20), Pos = UDim2.new(0, 5, 1, -39), Pai = c })
			Kit.Texto({ Texto = Formatar.Chance(a.Chance), Max = 14, Ital = true, Esp = 2, Cor = cor:Lerp(BRANCO, 0.45), Tam = UDim2.new(1, -10, 0, 16), Pos = UDim2.new(0, 5, 1, -20), Pai = c })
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
		Kit.Canto(8).Parent = ui.Foto
		if a then
			Novo("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, a.CorCeu:Lerp(a.Cor, 0.35)), ColorSequenceKeypoint.new(0.45, a.CorCeu), ColorSequenceKeypoint.new(1, a.CorAgua) }), Parent = ui.Foto })
			Vitrine.Area(a, { Pai = ui.Foto })
		else
			local o = Raridades.PorId.primordial
			Novo("UIGradient", { Rotation = 20, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, o.Cor:Lerp(PRETO, 0.4)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(36, 14, 70)), ColorSequenceKeypoint.new(1, o.Cor2:Lerp(PRETO, 0.45)) }), Parent = ui.Foto })
		end
		ui.Titulo.Text = `{p.Icone} {p.Nome}`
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
		local esq = Novo("Frame", { Name = "Abas", BackgroundTransparency = 1, Size = UDim2.new(0, 196, 1, 0), Parent = pai }, { Novo("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }) })
		for i, p in paginas do
			local b = Novo("TextButton", { Name = p.Id, Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 46), LayoutOrder = i, Parent = esq }, { Kit.Canto(8), Kit.Borda(nil, 3), Kit.Gradiente(BRANCO, Color3.fromRGB(150, 154, 178)) })
			Kit.Filete(b, 8, nil, 0.7)
			local marca = Novo("Frame", { Name = "Marca", BackgroundTransparency = 1, Size = UDim2.new(1, -6, 1, -6), Position = UDim2.fromOffset(3, 3), Visible = false, Parent = b }, { Kit.Canto(6), Kit.Borda(BRANCO, 3) })
			Kit.Texto({ Texto = p.Icone, Max = 27, Borda = false, Tam = UDim2.fromOffset(34, 36), Pos = UDim2.fromOffset(6, 5), Pai = b })
			Kit.Texto({ Texto = p.Nome, Max = 17, Esp = 2.5, Alinhar = "Esq", Tam = UDim2.new(1, -92, 0.84, 0), Pos = UDim2.new(0, 44, 0.08, 0), Pai = b })
			local conta = Kit.Texto({ Texto = "", Max = 17, Ital = true, Esp = 2.5, Alinhar = "Dir", Tam = UDim2.fromOffset(42, 34), Pos = UDim2.new(1, -50, 0, 6), Pai = b })
			local alerta = Kit.Caixa({ Nome = "Alerta", Tam = UDim2.fromOffset(20, 20), Pos = UDim2.new(1, -2, 0, 2), Ancora = Vector2.new(0.5, 0.5), Cor = Cor.Vermelho, Canto = 10, Esp = 2, Z = 3, Visivel = false, Pai = b })
			b.Activated:Connect(function()
				Sons.Tocar("clique")
				mudarAba(p.Id)
			end)
			ui.Abas[p.Id] = { Botao = b, Conta = conta, Alerta = alerta, Marca = marca }
		end

		-- foto da área com nome, frase e progresso
		local capaFrame = Kit.Caixa({ Nome = "Capa", Tam = UDim2.new(1, -486, 0, 112), Pos = UDim2.fromOffset(208, 0), Cor = Cor.Noite, Canto = 8, Pai = pai })
		ui.Foto = Novo("Frame", { Name = "Foto", BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = capaFrame })
		local sombra = Novo("Frame", { Name = "Sombra", BackgroundColor3 = PRETO, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = capaFrame }, { Kit.Canto(8), Novo("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.45, 1), NumberSequenceKeypoint.new(1, 0.35) }) }) })
		_ = sombra
		Kit.Filete(capaFrame, 8, 3, 0.45)
		ui.Titulo = Kit.Texto({ Texto = "", Max = 34, Ital = true, Esp = 4, Alinhar = "Esq", Z = 3, Tam = UDim2.new(1, -30, 0, 40), Pos = UDim2.fromOffset(14, 6), Pai = capaFrame })
		ui.Frase = Kit.Texto({ Texto = "", Max = 17, Esp = 2.5, Alinhar = "Esq", Z = 3, Tam = UDim2.new(1, -30, 0, 22), Pos = UDim2.fromOffset(16, 46), Pai = capaFrame })
		local barra, definir = Kit.Barra({ Tam = UDim2.new(1, -24, 0, 26), Pos = UDim2.new(0, 12, 1, -10), Ancora = Vector2.new(0, 1), Z = 3, Cor = Color3.fromRGB(74, 222, 48), Pai = capaFrame })
		ui.Barra = definir
		ui.Progresso = Kit.Texto({ Texto = "", Max = 22, Ital = true, Esp = 3, Z = 3, Pai = barra })

		ui.Grade = Novo("Frame", { Name = "Grade", BackgroundTransparency = 1, Size = UDim2.new(1, -486, 1, -180), Position = UDim2.fromOffset(208, 122), Parent = pai }, { Novo("UIGridLayout", { CellSize = UDim2.new(1 / 3, -7, 1 / 3, -7), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, FillDirectionMaxCells = 3 }) })
		ui.Todas = Kit.Botao({ Nome = "Todas", Texto = "", Cor = Cor.Azul, Tam = UDim2.new(1, -486, 0, 46), Pos = UDim2.new(0, 208, 1, 0), Ancora = Vector2.new(0, 1), Max = 25, Pai = pai, Ao = function()
			resgatar(todasPendentes())
		end })

		ui.Ficha = Novo("Frame", { Name = "Ficha", Size = UDim2.new(0, 266, 1, -182), Position = UDim2.new(1, 0, 0, 0), AnchorPoint = Vector2.new(1, 0), BorderSizePixel = 0, Parent = pai })
		local rec = Kit.Caixa({ Nome = "Recompensas", Tam = UDim2.fromOffset(266, 170), Pos = UDim2.fromScale(1, 1), Ancora = Vector2.new(1, 1), Cor = Color3.fromRGB(22, 96, 40), Canto = 8, Pai = pai })
		Kit.Filete(rec, 8, nil, 0.6)
		Kit.Texto({ Texto = "Recompensas:", Max = 21, Esp = 2.5, Alinhar = "Esq", Tam = UDim2.new(1, -90, 0, 26), Pos = UDim2.fromOffset(12, 6), Pai = rec })
		ui.Total = Kit.Texto({ Texto = "", Max = 20, Ital = true, Esp = 2.5, Alinhar = "Dir", Cor = Cor.Amarelo, Tam = UDim2.fromOffset(70, 26), Pos = UDim2.new(1, -80, 0, 6), Pai = rec })
		for i = 1, #Formulas.MetasBestiario do
			local q = Kit.Caixa({ Nome = "Meta" .. i, Tam = UDim2.new(1, -20, 0, 24), Pos = UDim2.fromOffset(10, 34 + (i - 1) * 27), Cor = Color3.fromRGB(8, 44, 18), Transp = 0.5, Canto = 5, Borda = false, Pai = rec })
			local t = Kit.Texto({ Texto = "", Max = 17, Esp = 2, Alinhar = "Esq", Tam = UDim2.new(1, -70, 0.9, 0), Pos = UDim2.new(0, 10, 0.05, 0), Pai = q })
			local c = Kit.Texto({ Texto = "", Max = 17, Ital = true, Esp = 2, Alinhar = "Dir", Tam = UDim2.new(0, 54, 0.9, 0), Pos = UDim2.new(1, -62, 0.05, 0), Pai = q })
			ui.Metas[i] = { Quadro = q, Texto = t, Conta = c }
		end
		ui.SemMeta = Kit.Texto({ Texto = "Três animais existem desde antes do mar. Boa sorte.", Fina = true, Max = 18, Tam = UDim2.new(1, -28, 0, 76), Pos = UDim2.fromOffset(14, 36), Visivel = false, Pai = rec })
		ui.Resgatar = Kit.Botao({ Nome = "Resgatar", Texto = "", Tam = UDim2.new(1, -20, 0, 44), Pos = UDim2.new(0.5, 0, 1, -9), Ancora = Vector2.new(0.5, 1), Max = 23, Pai = rec, Ao = function()
			local lista = {}
			for _, i in pendentes(aba) do
				table.insert(lista, { aba, i })
			end
			resgatar(lista)
		end })
	end

	janela = Kit.Janela({ Nome = "Bestiario", Titulo = "Bestiário", Icone3D = "livro", Cor = Cor.Ciano, Tam = Vector2.new(1090, 572), Ao = function()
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
