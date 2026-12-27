--!nonstrict
--[[
	Kit de interface: cores, textos, botões e janelas. Painéis cor de ardósia, contorno preto por fora
	e filete claro por dentro, faixa com reflexo de vidro e letra pesada.
	Tudo é desenhado para uma tela de 1180 x 640 e escalado para caber no aparelho.
]]
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Sons = require(script.Parent.Sons)

local Kit = {}

local hex = Color3.fromHex
Kit.Cor = {
	Tinta = hex("#0A0C12"), -- contornos
	Creme = hex("#2C2F3D"), -- fundo das janelas
	Creme2 = hex("#3A3F52"), -- quadros dentro das janelas
	Fundo = hex("#1C1F2A"), -- poços e barras vazias
	Branco = hex("#FFFFFF"),
	Ciano = hex("#22C7FF"),
	Azul = hex("#1E8CFF"),
	Verde = hex("#3FCB3A"),
	Amarelo = hex("#FFC928"),
	Laranja = hex("#FF8A1F"),
	Vermelho = hex("#F2373B"),
	Roxo = hex("#9A4DFF"),
	Rosa = hex("#FF4FA8"),
	Cinza = hex("#737A92"),
	Texto = hex("#EEF2FB"),
	Texto2 = hex("#A9B2C8"),
	Dinheiro = hex("#5CFF4D"),
	Noite = hex("#141723"),
}
local FAMILIA = "rbxasset://fonts/families/Montserrat.json"
Kit.Fonte = Font.new(FAMILIA, Enum.FontWeight.Heavy)
Kit.Italica = Font.new(FAMILIA, Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
Kit.Fina = Font.new(FAMILIA, Enum.FontWeight.Bold) -- textos corridos

-- Cria uma instância com propriedades e filhos.
function Kit.Novo(classe: string, props, filhos): any
	local i = Instance.new(classe) :: any
	for k, v in props do
		if k ~= "Parent" then
			i[k] = v
		end
	end
	for _, f in filhos or {} do
		f.Parent = i
	end
	if props.Parent then
		i.Parent = props.Parent
	end
	return i
end
local Novo = Kit.Novo

function Kit.Canto(r: number)
	return Novo("UICorner", { CornerRadius = UDim.new(0, r) })
end
function Kit.Redondo()
	return Novo("UICorner", { CornerRadius = UDim.new(1, 0) })
end
function Kit.Borda(cor: Color3?, esp: number?, deTexto: boolean?)
	return Novo("UIStroke", {
		Color = cor or Kit.Cor.Tinta,
		Thickness = esp or 3,
		ApplyStrokeMode = if deTexto then Enum.ApplyStrokeMode.Contextual else Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	})
end
function Kit.Gradiente(c1: Color3, c2: Color3, giro: number?)
	return Novo("UIGradient", { Color = ColorSequence.new(c1, c2), Rotation = giro or 90 })
end
-- Filete claro logo por dentro do contorno preto.
function Kit.Filete(pai: Instance, canto: number?, z: number?, transp: number?)
	return Novo("Frame", { Name = "Filete", BackgroundTransparency = 1, Size = UDim2.new(1, -6, 1, -6), Position = UDim2.fromOffset(3, 3), ZIndex = z or 1, Parent = pai }, {
		Kit.Canto(math.max((canto or 8) - 3, 2)),
		Novo("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Transparency = transp or 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
	})
end
-- Reflexo de vidro: faixas claras na diagonal.
function Kit.Vidro(pai: Instance, canto: number?, z: number?, forca: number?)
	local claro, k = 1 - (forca or 0.26), NumberSequenceKeypoint.new
	return Novo("Frame", { Name = "Vidro", BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = z or 1, Parent = pai }, {
		Kit.Canto(canto or 8),
		Novo("UIGradient", {
			Rotation = 24,
			Transparency = NumberSequence.new({
				k(0, 1), k(0.1, 1), k(0.101, claro), k(0.2, claro), k(0.201, 1), k(0.235, 1), k(0.236, claro), k(0.27, claro), k(0.271, 1),
				k(0.64, 1), k(0.641, claro + 0.08), k(0.8, claro + 0.08), k(0.801, 1), k(1, 1),
			}),
		}),
	})
end
function Kit.Margem(e: number, c: number?, d: number?, b: number?)
	return Novo("UIPadding", { PaddingLeft = UDim.new(0, e), PaddingTop = UDim.new(0, c or e), PaddingRight = UDim.new(0, d or e), PaddingBottom = UDim.new(0, b or c or e) })
end

function Kit.Anima(i: Instance, t: number, props, estilo: Enum.EasingStyle?, dir: Enum.EasingDirection?): Tween
	local tw = TweenService:Create(i, TweenInfo.new(t, estilo or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

--[[ Texto que sempre cabe na caixa. o: Texto, Max (tamanho máximo), Cor, Borda (false = sem), Esp, Tam, Pos, Ancora, Alinhar ("Esq"/"Dir"), Ital, Fina (texto corrido, sem contorno), Pai ]]
function Kit.Texto(o): TextLabel
	local alinhar = if o.Alinhar == "Esq" then Enum.TextXAlignment.Left elseif o.Alinhar == "Dir" then Enum.TextXAlignment.Right else Enum.TextXAlignment.Center
	local t = Novo("TextLabel", {
		Name = o.Nome or "Texto",
		BackgroundTransparency = 1,
		Size = o.Tam or UDim2.fromScale(1, 1),
		Position = o.Pos or UDim2.new(),
		AnchorPoint = o.Ancora or Vector2.zero,
		FontFace = if o.Ital then Kit.Italica elseif o.Fina then Kit.Fina else Kit.Fonte,
		Text = o.Texto or "",
		TextColor3 = o.Cor or Kit.Cor.Branco,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = alinhar,
		TextYAlignment = if o.Topo then Enum.TextYAlignment.Top else Enum.TextYAlignment.Center,
		ZIndex = o.Z or 1,
		RichText = o.Rico == true,
		LayoutOrder = o.Ordem or 0,
	}, { Novo("UITextSizeConstraint", { MaxTextSize = o.Max or 24, MinTextSize = 6 }) })
	if o.Borda ~= false and not o.Fina then
		Kit.Borda(o.Borda, o.Esp or 2.5, true).Parent = t
	end
	t.Parent = o.Pai
	return t
end

--[[ Botão. o: Texto, Icone (emoji), Icone3D (nome em Icones), Cor, Tam, Pos, Ancora, Max, Ao (função), Canto, Pai, Som ]]
function Kit.Botao(o)
	local cor = o.Cor or Kit.Cor.Verde
	local canto = o.Canto or 8
	local b = Novo("TextButton", {
		Name = o.Nome or "Botao",
		Size = o.Tam or UDim2.fromOffset(160, 52),
		Position = o.Pos or UDim2.new(),
		AnchorPoint = o.Ancora or Vector2.zero,
		BackgroundColor3 = cor,
		AutoButtonColor = false,
		Text = "",
		ZIndex = o.Z or 1,
		LayoutOrder = o.Ordem or 0,
	}, {
		Kit.Canto(canto),
		Kit.Borda(o.CorBorda, o.Esp or 3),
		Novo("UIScale", {}),
		Novo("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(186, 190, 206)), Rotation = 90 }),
	})
	Novo("Frame", {
		Name = "Brilho", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.8, BorderSizePixel = 0,
		Size = UDim2.new(1, -8, 0.46, 0), Position = UDim2.fromOffset(4, 4), ZIndex = o.Z or 1, Parent = b,
	}, { Kit.Canto(math.max(canto - 3, 2)) })
	Kit.Filete(b, canto, o.Z)
	local rotulo
	if o.Icone3D and o.Texto then
		-- ícone grande, um pouco maior que o botão, e o texto ao lado
		local alt = o.Tam and o.Tam.Y.Offset or 52
		local lado = math.round(alt * 1.24)
		Kit.Icone(o.Icone3D, { Tam = UDim2.fromOffset(lado, lado), Pos = UDim2.new(0, -4, 0.5, -3), Ancora = Vector2.new(0, 0.5), Z = o.Z, Pai = b })
		rotulo = Kit.Texto({ Nome = "Rotulo", Texto = o.Texto, Max = o.Max or 24, Tam = UDim2.new(1, -lado - 8, 0.78, 0), Pos = UDim2.new(0, lado - 4, 0.11, 0), Z = o.Z, Pai = b })
	elseif o.Icone and o.Texto then
		Kit.Texto({ Nome = "Icone", Texto = o.Icone, Max = (o.Max or 24) * 1.3, Tam = UDim2.new(0.26, 0, 0.8, 0), Pos = UDim2.fromScale(0.03, 0.1), Borda = false, Z = o.Z, Pai = b })
		rotulo = Kit.Texto({ Nome = "Rotulo", Texto = o.Texto, Max = o.Max or 24, Tam = UDim2.new(0.68, 0, 0.82, 0), Pos = UDim2.fromScale(0.28, 0.09), Z = o.Z, Pai = b })
	else
		rotulo = Kit.Texto({ Nome = "Rotulo", Texto = o.Texto or o.Icone or "", Max = o.Max or 24, Tam = UDim2.new(0.9, 0, 0.78, 0), Pos = UDim2.fromScale(0.05, 0.11), Borda = if o.Texto then nil else false, Z = o.Z, Pai = b })
	end
	local escala = b:FindFirstChildOfClass("UIScale")
	b.MouseEnter:Connect(function()
		Kit.Anima(escala, 0.1, { Scale = 1.04 })
	end)
	b.MouseLeave:Connect(function()
		Kit.Anima(escala, 0.12, { Scale = 1 })
	end)
	b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			Kit.Anima(escala, 0.06, { Scale = 0.92 })
		end
	end)
	b.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			Kit.Anima(escala, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end)
	if o.Ao then
		local ocupado = false
		b.Activated:Connect(function()
			if ocupado then
				return
			end
			ocupado = true
			if o.Som ~= false then
				Sons.Tocar(o.Som or "clique")
			end
			local ok, erro = pcall(o.Ao, b)
			ocupado = false
			if not ok then
				warn("[Botão " .. b.Name .. "] " .. tostring(erro))
			end
		end)
	end
	b.Parent = o.Pai
	return b, rotulo
end

-- Muda cor e texto de um botão (ex.: "Comprar" verde / "Sem dinheiro" cinza).
function Kit.Vestir(b, texto: string, cor: Color3?)
	b.Rotulo.Text = texto
	if cor then
		b.BackgroundColor3 = cor
	end
end

function Kit.Caixa(o)
	local f = Novo("Frame", {
		Name = o.Nome or "Caixa", Size = o.Tam or UDim2.fromScale(1, 1), Position = o.Pos or UDim2.new(), AnchorPoint = o.Ancora or Vector2.zero,
		BackgroundColor3 = o.Cor or Kit.Cor.Creme, BackgroundTransparency = o.Transp or 0, BorderSizePixel = 0, ZIndex = o.Z or 1, LayoutOrder = o.Ordem or 0,
		ClipsDescendants = o.Corta == true, Visible = o.Visivel ~= false,
	}, o.Filhos)
	if o.Canto ~= 0 then
		Kit.Canto(o.Canto or 8).Parent = f
	end
	if o.Borda ~= false then
		Kit.Borda(o.Borda, o.Esp or 3).Parent = f
	end
	f.Parent = o.Pai
	return f
end

-- Quadro embutido dentro das janelas.
function Kit.Painel(o)
	o.Cor = o.Cor or Kit.Cor.Creme2
	local f = Kit.Caixa(o)
	Kit.Gradiente(Color3.new(1, 1, 1), Color3.fromRGB(196, 200, 220)).Parent = f
	Kit.Filete(f, o.Canto, o.Z, 0.84)
	return f
end

-- Célula clicável na cor da raridade, escurecendo para baixo. o: Nome, Cor, Tam, Pos, Ordem, Ao, Pai
function Kit.Celula(o): TextButton
	local c = Novo("TextButton", {
		Name = o.Nome or "Celula", Text = "", AutoButtonColor = false, BackgroundColor3 = o.Cor, BorderSizePixel = 0,
		Size = o.Tam or UDim2.fromScale(1, 1), Position = o.Pos or UDim2.new(), LayoutOrder = o.Ordem or 0,
	}, { Kit.Canto(o.Canto or 8), Kit.Borda(o.Borda, 3), Kit.Gradiente(Color3.new(1, 1, 1), Color3.fromRGB(104, 106, 134)) })
	Kit.Filete(c, o.Canto or 8, nil, 0.55)
	if o.Ao then
		c.Activated:Connect(function()
			Sons.Tocar("clique")
			o.Ao(c)
		end)
	end
	c.Parent = o.Pai
	return c
end

-- Barra de progresso: devolve o quadro e uma função(0..1).
function Kit.Barra(o)
	local f = Kit.Caixa({ Nome = o.Nome or "Barra", Tam = o.Tam, Pos = o.Pos, Ancora = o.Ancora, Cor = o.Fundo or Kit.Cor.Fundo, Canto = o.Canto or 6, Esp = o.Esp or 3, Z = o.Z, Pai = o.Pai })
	local d = Kit.Caixa({ Nome = "Cheio", Tam = UDim2.fromScale(0, 1), Cor = o.Cor or Kit.Cor.Verde, Canto = o.Canto or 6, Borda = false, Z = o.Z, Pai = f })
	Novo("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.49, Color3.fromRGB(232, 236, 244)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(196, 200, 214)), ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 184, 200)) }), Rotation = 90, Parent = d })
	return f, function(v: number, t: number?)
		v = math.clamp(v, 0, 1)
		d.Visible = v > 0.01
		if t then
			Kit.Anima(d, t, { Size = UDim2.fromScale(v, 1) })
		else
			d.Size = UDim2.fromScale(v, 1)
		end
	end
end

function Kit.Rolagem(o)
	local r = Novo("ScrollingFrame", {
		Name = o.Nome or "Rolagem", Size = o.Tam or UDim2.fromScale(1, 1), Position = o.Pos or UDim2.new(), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 8, ScrollBarImageColor3 = Kit.Cor.Ciano, ScrollBarImageTransparency = 0.1, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
	}, { Kit.Margem(6, 6, 14, 10) })
	if o.Grade then
		Novo("UIGridLayout", { CellSize = o.Grade, CellPadding = o.Vao or UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = r })
	else
		Novo("UIListLayout", { Padding = UDim.new(0, o.Vao or 10), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = r })
	end
	r.Parent = o.Pai
	return r
end

-- TELAS ------------------------------------------------------------------------------------
local function tela(nome: string, ordem: number, cheia: boolean): (ScreenGui, Frame)
	local g = Novo("ScreenGui", { Name = nome, DisplayOrder = ordem, ResetOnSpawn = false, IgnoreGuiInset = cheia, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	local raiz = Novo("Frame", { Name = "Raiz", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Parent = g }, { Novo("UIScale", {}) })
	g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return g, raiz
end

function Kit.Iniciar()
	Kit.TelaFundo, Kit.Efeitos = tela("PescaEfeitos", 1, true)
	Kit.Tela, Kit.Principal = tela("PescaPrincipal", 5, false)
	Kit.TelaJanelas, Kit.Janelas = tela("PescaJanelas", 10, false)
	Kit.TelaTopo, Kit.Topo = tela("PescaTopo", 20, false)
	local function ajustar()
		local cam = workspace.CurrentCamera
		local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
		if v.X < 50 or v.Y < 50 then
			return
		end
		local inset = GuiService:GetGuiInset()
		local e = math.clamp(math.min(v.X / 1180, (v.Y - inset.Y) / 640), 0.42, 1.6)
		Kit.Escala = e
		for _, raiz in { Kit.Efeitos, Kit.Principal, Kit.Janelas, Kit.Topo } do
			raiz.Size = UDim2.fromScale(1 / e, 1 / e)
			raiz.UIScale.Scale = e
		end
	end
	ajustar()
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar)
end

-- Largura e altura da tela inteira na medida da interface (para desenhar linhas de ponta a ponta).
function Kit.Medida(): (number, number)
	local cam = workspace.CurrentCamera
	local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local e = Kit.Escala or 1
	return math.max(v.X / e, 640), math.max(v.Y / e, 360)
end

-- JANELAS ----------------------------------------------------------------------------------------
local janelas = {}
local aberta: any = nil
Kit.AoAbrir = nil :: ((string?) -> ())?

--[[ Janela. o: Nome, Titulo, Icone3D (nome em Icones), Cor, Tam (Vector2), Ao (chamado ao abrir), AoFechar ]]
local FAIXA = 58
function Kit.Janela(o)
	local cor = o.Cor or Kit.Cor.Azul
	local fundo = Novo("Frame", { Name = o.Nome, Size = UDim2.fromOffset(o.Tam.X, o.Tam.Y + 30), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Kit.Cor.Creme, Visible = false, Active = true }, {
		Kit.Canto(10), Kit.Borda(nil, 5), Novo("UIScale", {}), Kit.Gradiente(Color3.new(1, 1, 1), Color3.fromRGB(196, 202, 222)),
	})
	Novo("Frame", { Name = "FileteFora", BackgroundTransparency = 1, Size = UDim2.new(1, -4, 1, -4), Position = UDim2.fromOffset(2, 2), Parent = fundo }, { Kit.Canto(8), Novo("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.82, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })
	local faixa = Novo("Frame", { Name = "Faixa", Size = UDim2.new(1, 0, 0, FAIXA), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 3, Parent = fundo }, {
		Kit.Canto(10), Kit.Gradiente(cor:Lerp(Color3.new(1, 1, 1), 0.22), cor:Lerp(hex("#1420A0"), 0.18), 0),
	})
	Novo("Frame", { Name = "Base", Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -12), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 3, Parent = faixa }, { Kit.Gradiente(cor:Lerp(Color3.new(1, 1, 1), 0.22), cor:Lerp(hex("#1420A0"), 0.18), 0) })
	Novo("Frame", { Name = "Risco", Size = UDim2.new(1, 0, 0, 5), Position = UDim2.fromScale(0, 1), BackgroundColor3 = Kit.Cor.Tinta, BorderSizePixel = 0, ZIndex = 3, Parent = faixa })
	Kit.Vidro(faixa, 10, 3)
	Kit.Filete(faixa, 10, 3, 0.55)
	if o.Icone3D and Kit.Icone then
		Kit.Icone(o.Icone3D, { Tam = UDim2.fromOffset(74, 74), Pos = UDim2.new(0, 6, 0.5, -4), Ancora = Vector2.new(0, 0.5), Z = 4, Pai = faixa })
	end
	Kit.Texto({ Nome = "Titulo", Texto = o.Titulo, Max = 36, Esp = 3.5, Alinhar = "Esq", Tam = UDim2.new(1, -170, 0.72, 0), Pos = UDim2.new(0, if o.Icone3D then 86 else 20, 0.14, 0), Z = 4, Pai = faixa })
	Kit.Botao({ Nome = "Fechar", Texto = "X", Cor = Kit.Cor.Vermelho, Tam = UDim2.fromOffset(48, 48), Pos = UDim2.new(1, -8, 0.5, 0), Ancora = Vector2.new(1, 0.5), Canto = 8, Max = 30, Z = 4, Pai = faixa, Ao = function()
		Kit.Fechar()
	end })
	local conteudo = Novo("Frame", { Name = "Conteudo", BackgroundTransparency = 1, Position = UDim2.fromOffset(18, FAIXA + 16), Size = UDim2.new(1, -36, 1, -FAIXA - 32), Parent = fundo })
	fundo.Parent = Kit.Janelas
	local j = { Nome = o.Nome, Fundo = fundo, Conteudo = conteudo, Ao = o.Ao, AoFechar = o.AoFechar }
	janelas[o.Nome] = j
	return j
end

function Kit.Aberta(): string?
	return aberta and aberta.Nome
end

function Kit.Fechar(semSom: boolean?)
	local j = aberta
	if not j then
		return
	end
	aberta = nil
	if not semSom then
		Sons.Tocar("abrir", { Tom = 0.8 })
	end
	if j.AoFechar then
		task.spawn(j.AoFechar)
	end
	Kit.Anima(j.Fundo.UIScale, 0.14, { Scale = 0.6 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	task.delay(0.14, function()
		if aberta ~= j then
			j.Fundo.Visible = false
		end
	end)
	if Kit.AoAbrir then
		Kit.AoAbrir(nil)
	end
end

function Kit.Abrir(nome: string, ...)
	local j = janelas[nome]
	if not j or aberta == j then
		return
	end
	if aberta then
		aberta.Fundo.Visible = false
		if aberta.AoFechar then
			task.spawn(aberta.AoFechar)
		end
	end
	aberta = j
	j.Fundo.Visible = true
	j.Fundo.UIScale.Scale = 0.6
	Kit.Anima(j.Fundo.UIScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
	Sons.Tocar("abrir")
	if j.Ao then
		task.spawn(j.Ao, ...)
	end
	if Kit.AoAbrir then
		Kit.AoAbrir(nome)
	end
end

function Kit.Alternar(nome: string, ...)
	if aberta and aberta.Nome == nome then
		Kit.Fechar()
	else
		Kit.Abrir(nome, ...)
	end
end

-- Balanço para chamar atenção.
function Kit.Tremer(i: GuiObject)
	task.spawn(function()
		for _, g in { 6, -6, 4, -4, 0 } do
			Kit.Anima(i, 0.05, { Rotation = g })
			task.wait(0.05)
		end
	end)
end

return Kit
