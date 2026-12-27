--!nonstrict
-- Bestiário: 9 áreas + origem, silhueta de quem falta, ficha de quem você já pescou e metas com bônus permanente.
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

local Cor = Kit.Cor

return function()
	local janela
	local ui = { Abas = {} }
	local aba = "praia"
	local escolhido: string? = nil
	local rodada = 0

	local paginas = {}
	for _, a in Areas.Lista do
		table.insert(paginas, { Id = a.Id, Nome = a.Nome, Icone = a.Icone, Cor = a.Cor })
	end
	table.insert(paginas, { Id = "origem", Nome = "Origem", Icone = "✨", Cor = Raridades.PorId.primordial.Cor })

	local function contar(areaId: string): (number, number)
		local n = 0
		for _, a in Animais.PorArea[areaId] do
			if Estado.Dados.Bestiario[a.Id] then
				n += 1
			end
		end
		return n, #Animais.PorArea[areaId]
	end

	-- meta pronta para resgatar em alguma área?
	local function pendente(areaId: string): boolean
		if areaId == "origem" then
			return false
		end
		local n = contar(areaId)
		for i, m in Formulas.MetasBestiario do
			if n >= m.Quantidade and not Estado.Dados.Metas[areaId .. ":" .. i] then
				return true
			end
		end
		return false
	end

	local function ficha()
		local f = ui.Ficha
		f:ClearAllChildren()
		Kit.Canto(20).Parent = f
		Kit.Borda(nil, 3).Parent = f
		local a = escolhido and Animais.PorId[escolhido]
		if not a then
			Kit.Texto({ Texto = "Toque em um animal.", Max = 22, Cor = Cor.Texto, Borda = false, Tam = UDim2.new(1, -30, 1, -30), Pos = UDim2.fromOffset(15, 15), Pai = f })
			return
		end
		local r = Estado.Dados.Bestiario[a.Id]
		local rar = Raridades.PorId[a.Raridade]
		local palco = Kit.Caixa({ Nome = "Palco", Tam = UDim2.new(1, -20, 0, 190), Pos = UDim2.fromOffset(10, 10), Cor = Raridades.CorTexto(rar.Id):Lerp(Color3.new(1, 1, 1), if r then 0.6 else 0.3), Canto = 16, Esp = 2.5, Pai = f })
		Vitrine.Animal(a.Id, { Girar = true, Silhueta = r == nil, Pai = palco })
		Kit.Texto({ Texto = if r then a.Nome else "???", Max = 27, Tam = UDim2.new(1, -20, 0, 36), Pos = UDim2.fromOffset(10, 204), Pai = f })
		Kit.Texto({ Texto = `{rar.Nome} · {Formatar.Chance(a.Chance)}`, Max = 19, Cor = Raridades.CorTexto(rar.Id), Esp = 2, Tam = UDim2.new(1, -20, 0, 26), Pos = UDim2.fromOffset(10, 240), Pai = f })
		Kit.Texto({ Texto = if r then a.Texto else "Ainda não foi pescado. Dica: jogue a isca nesta área e tenha paciência.", Max = 18, Cor = Cor.Texto, Borda = false, Tam = UDim2.new(1, -28, 0, 78), Pos = UDim2.fromOffset(14, 268), Pai = f })
		if r then
			local muts = {}
			for _, m in Mutacoes.Lista do
				if table.find(r.M, m.Id) then
					table.insert(muts, m.Icone)
				end
			end
			Kit.Texto({ Texto = `Pescado {r.N}x · recorde {Formatar.Peso(Formulas.Peso(a.Id, r.F))}`, Max = 18, Cor = Cor.Texto, Borda = false, Tam = UDim2.new(1, -20, 0, 26), Pos = UDim2.fromOffset(10, 348), Pai = f })
			Kit.Texto({ Texto = if #muts > 0 then "Mutações: " .. table.concat(muts, " ") else "Nenhuma mutação ainda", Max = 18, Cor = Cor.Texto, Borda = false, Tam = UDim2.new(1, -20, 0, 26), Pos = UDim2.fromOffset(10, 374), Pai = f })
			Kit.Texto({ Texto = Formatar.Dinheiro(Formulas.Renda(a.Id, nil, 1) * Estado.Dados.MultDinheiro) .. "/s", Max = 24, Cor = Cor.Dinheiro, Tam = UDim2.new(1, -20, 0, 32), Pos = UDim2.fromOffset(10, 400), Pai = f })
		end
	end

	local function metas()
		ui.Metas:ClearAllChildren()
		Kit.Novo("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = ui.Metas })
		if aba == "origem" then
			Kit.Texto({ Texto = "Os primordiais podem morder em qualquer área.", Max = 20, Cor = Cor.Texto, Borda = false, Tam = UDim2.new(1, 0, 1, 0), Pai = ui.Metas })
			return
		end
		local n = contar(aba)
		for i, m in Formulas.MetasBestiario do
			local pego = Estado.Dados.Metas[aba .. ":" .. i]
			local pronto = n >= m.Quantidade
			Kit.Botao({ Texto = if pego then `✓ {m.Texto}` elseif pronto then `Pegar {m.Texto}` else `{n}/{m.Quantidade}: {m.Texto}`, Cor = if pego then Cor.Azul elseif pronto then Cor.Verde else Cor.Cinza, Tam = UDim2.fromOffset(172, 46), Max = 19, Ordem = i, Pai = ui.Metas, Ao = function()
				if pego then
					return
				end
				local ok, msg = Rede.Pedir("Meta", aba, i)
				Avisos.Mostrar(if ok then `Bônus permanente: {msg}!` else msg, if ok then "ok" else "erro")
				if ok then
					Sons.Tocar("vitoria")
				end
			end })
		end
	end

	local function abas()
		local total = 0
		for _, p in paginas do
			local n, de = contar(p.Id)
			total += n
			local b = ui.Abas[p.Id]
			b.Botao.BackgroundColor3 = if p.Id == aba then p.Cor else p.Cor:Lerp(Color3.fromRGB(120, 112, 104), 0.62)
			b.Conta.Text = `{n}/{de}`
			b.Alerta.Visible = pendente(p.Id)
		end
		ui.Total.Text = `{total}/{Animais.Total} descobertos`
	end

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
			local rar = Raridades.PorId[a.Raridade]
			local cor = Raridades.CorTexto(rar.Id)
			local c = Kit.Novo("TextButton", { Name = a.Id, Text = "", AutoButtonColor = false, LayoutOrder = i, BackgroundColor3 = if r then cor:Lerp(Color3.new(1, 1, 1), 0.66) else Color3.fromRGB(150, 146, 160), Parent = ui.Grade }, { Kit.Canto(16), Kit.Borda(cor:Lerp(Cor.Tinta, 0.25), 3.5) })
			Vitrine.Animal(a.Id, { Silhueta = r == nil, Maximo = 60, Tam = UDim2.new(1, -8, 0, 94), Pos = UDim2.fromOffset(4, 0), Pai = c })
			Kit.Texto({ Texto = if r then a.Nome else "???", Max = 17, Esp = 2, Tam = UDim2.new(1, -10, 0, 22), Pos = UDim2.fromOffset(5, 92), Pai = c })
			Kit.Texto({ Texto = Formatar.Chance(a.Chance), Max = 14, Esp = 2, Cor = cor, Tam = UDim2.new(1, -10, 0, 17), Pos = UDim2.fromOffset(5, 113), Pai = c })
			c.Activated:Connect(function()
				Sons.Tocar("clique")
				escolhido = a.Id
				ficha()
			end)
			if i % 3 == 0 then
				task.wait()
				if rodada ~= minha then
					return
				end
			end
		end
	end

	local function mudarAba(id: string)
		aba = id
		escolhido = nil
		for _, a in Animais.PorArea[id] do -- já abre com o mais raro que você tem
			if Estado.Dados.Bestiario[a.Id] then
				escolhido = a.Id
			end
		end
		abas()
		metas()
		ficha()
		grade()
	end

	local function construir()
		local esq = Kit.Novo("Frame", { Name = "Abas", BackgroundTransparency = 1, Size = UDim2.new(0, 214, 1, 0), Parent = janela.Conteudo }, { Kit.Novo("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }) })
		ui.Total = Kit.Texto({ Max = 20, Tam = UDim2.new(1, 0, 0, 28), Ordem = 0, Pai = esq })
		for i, p in paginas do
			local b = Kit.Novo("TextButton", { Name = p.Id, Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 41), LayoutOrder = i, Parent = esq }, { Kit.Canto(12), Kit.Borda(nil, 2.5) })
			Kit.Texto({ Texto = `{p.Icone} {p.Nome}`, Max = 19, Esp = 2, Alinhar = "Esq", Tam = UDim2.new(1, -62, 0.84, 0), Pos = UDim2.new(0, 10, 0.08, 0), Pai = b })
			local conta = Kit.Texto({ Texto = "", Max = 17, Esp = 2, Alinhar = "Dir", Tam = UDim2.fromOffset(44, 34), Pos = UDim2.new(1, -52, 0, 4), Pai = b })
			local alerta = Kit.Caixa({ Nome = "Alerta", Tam = UDim2.fromOffset(20, 20), Pos = UDim2.new(1, -2, 0, 2), Ancora = Vector2.new(0.5, 0.5), Cor = Cor.Vermelho, Canto = 10, Esp = 2, Z = 3, Visivel = false, Pai = b })
			b.Activated:Connect(function()
				Sons.Tocar("clique")
				mudarAba(p.Id)
			end)
			ui.Abas[p.Id] = { Botao = b, Conta = conta, Alerta = alerta }
		end
		local meio = Kit.Novo("Frame", { Name = "Meio", BackgroundTransparency = 1, Size = UDim2.new(1, -510, 1, 0), Position = UDim2.fromOffset(226, 0), Parent = janela.Conteudo })
		ui.Grade = Kit.Novo("Frame", { Name = "Grade", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -56), Parent = meio }, { Kit.Novo("UIGridLayout", { CellSize = UDim2.fromOffset(164, 135), CellPadding = UDim2.fromOffset(12, 11), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center, FillDirectionMaxCells = 3 }) })
		ui.Metas = Kit.Novo("Frame", { Name = "Metas", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 46), Position = UDim2.new(0, 0, 1, -46), Parent = meio })
		ui.Ficha = Kit.Novo("Frame", { Name = "Ficha", Size = UDim2.new(0, 272, 1, 0), Position = UDim2.new(1, 0, 0, 0), AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = Cor.Creme2, Parent = janela.Conteudo })
	end

	janela = Kit.Janela({ Nome = "Bestiario", Titulo = "Bestiário", Icone = "📖", Cor = Cor.Roxo, Tam = Vector2.new(1080, 570), Ao = function()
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
	end })
	Estado.Quando({ "Bestiario", "Metas" }, function()
		local alerta = false
		for _, p in paginas do
			alerta = alerta or pendente(p.Id)
		end
		Hud.Alerta("Bestiário", alerta)
		if Kit.Aberta() == "Bestiario" and ui.Grade then
			abas()
			metas()
			grade()
		end
	end)
end
