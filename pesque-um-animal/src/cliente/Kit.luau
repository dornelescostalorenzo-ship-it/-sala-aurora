--!nonstrict
--[[
	Kit de interface: painéis índigo, bordas grossas coloridas que brilham, pílulas, placa dourada e letra redonda.
	Tudo é desenhado para uma tela de 1180 x 640 e escalado para caber no aparelho.
]]
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Formatar = require(game:GetService("ReplicatedStorage"):WaitForChild("Compartilhado").Formatar)
local Sons = require(script.Parent.Sons)

local Kit = { Maiusculas = Formatar.Maiusculas }
local celular = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
Kit.Celular = celular

local hex = Color3.fromHex
local BRANCO = Color3.new(1, 1, 1)
Kit.Cor = {
	Tinta = hex("#12083A"), -- contorno das letras
	Painel = hex("#1F1580"), -- alto das janelas (descem até o Fundo)
	Fundo = hex("#0D0840"), -- fundo das janelas e poços
	Cartao = hex("#33249C"), -- alto dos cartões
	Noite = hex("#0E0A3A"), -- pílulas
	Linha = hex("#5145CC"), -- borda sem destaque
	Branco = BRANCO,
	Ciano = hex("#50DCFF"),
	Azul = hex("#2E8BFF"),
	Verde = hex("#35C94B"),
	Amarelo = hex("#FFD84A"),
	Laranja = hex("#FF962A"),
	Vermelho = hex("#FF4C6E"),
	Roxo = hex("#A855FF"),
	Rosa = hex("#FF46C8"),
	Comprar = hex("#E3A008"), -- botão de compra
	Falta = hex("#3D2A66"), -- botão de compra sem dinheiro
	Cinza = hex("#352B70"), -- botão apagado
	Texto = hex("#F6F4FF"),
	Texto2 = hex("#B8B2F4"),
	Dinheiro = hex("#7DFF6A"),
	Marrom = hex("#3A1A00"), -- letra sobre a placa dourada
}
local Cor = Kit.Cor
Kit.Fonte = Font.new("rbxasset://fonts/families/FredokaOne.json")
Kit.Fina = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold) -- textos corridos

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
		Name = "Borda",
		Color = cor or (if deTexto then Cor.Tinta else Cor.Linha),
		Thickness = esp or 2.5,
		ApplyStrokeMode = if deTexto then Enum.ApplyStrokeMode.Contextual else Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	})
end
function Kit.Gradiente(c1: Color3, c2: Color3, giro: number?)
	return Novo("UIGradient", { Name = "Cores", Color = ColorSequence.new(c1, c2), Rotation = giro or 90 })
end
-- Luz em volta de um quadro: duas bordas transparentes do lado de fora da borda dele.
function Kit.Brilho(pai: Instance, cor: Color3, canto: number, esp: number?, forca: number?)
	local e, k = math.ceil(esp or 2.5), forca or 1
	local g = Novo("Frame", { Name = "Brilho", BackgroundTransparency = 1, Size = UDim2.new(1, e * 2, 1, e * 2), Position = UDim2.fromOffset(-e, -e) })
	for i, q in { { 3, 0.62 }, { 8, 0.84 } } do
		Novo("Frame", { Name = "Luz" .. i, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = g }, {
			Kit.Canto(canto + e),
			Novo("UIStroke", { Color = cor, Thickness = q[1], Transparency = 1 - (1 - q[2]) * k, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
	end
	g.Parent = pai
	return g
end
local function corDoBrilho(g: Instance, cor: Color3)
	for _, l in g:GetChildren() do
		(l :: any).UIStroke.Color = cor
	end
end
-- Clarão redondo atrás de um modelo.
function Kit.Halo(pai: Instance, cor: Color3, lado: number, pos: UDim2?, z: number?)
	for _, q in { { 1, 0.88 }, { 0.74, 0.8 }, { 0.48, 0.7 } } do
		local l = math.round(lado * q[1])
		Novo("Frame", { Name = "Halo", AnchorPoint = Vector2.new(0.5, 0.5), Position = pos or UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(l, l), BackgroundColor3 = cor, BackgroundTransparency = q[2], BorderSizePixel = 0, ZIndex = z or 1, Parent = pai }, { Kit.Redondo() })
	end
end
function Kit.Margem(e: number, c: number?, d: number?, b: number?)
	return Novo("UIPadding", { PaddingLeft = UDim.new(0, e), PaddingTop = UDim.new(0, c or e), PaddingRight = UDim.new(0, d or e), PaddingBottom = UDim.new(0, b or c or e) })
end

function Kit.Anima(i: Instance, t: number, props, estilo: Enum.EasingStyle?, dir: Enum.EasingDirection?): Tween
	local tw = TweenService:Create(i, TweenInfo.new(t, estilo or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

--[[ Texto que sempre cabe na caixa. o: Texto, Max (tamanho máximo), Cor, Borda (false = sem), Esp, Tam, Pos, Ancora, Alinhar ("Esq"/"Dir"), Fina (texto corrido, sem contorno), Pai ]]
function Kit.Texto(o): TextLabel
	local alinhar = if o.Alinhar == "Esq" then Enum.TextXAlignment.Left elseif o.Alinhar == "Dir" then Enum.TextXAlignment.Right else Enum.TextXAlignment.Center
	local t = Novo("TextLabel", {
		Name = o.Nome or "Texto",
		BackgroundTransparency = 1,
		Size = o.Tam or UDim2.fromScale(1, 1),
		Position = o.Pos or UDim2.new(),
		AnchorPoint = o.Ancora or Vector2.zero,
		FontFace = if o.Fina then Kit.Fina else Kit.Fonte,
		Text = o.Texto or "",
		TextColor3 = o.Cor or Cor.Texto,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = alinhar,
		TextYAlignment = if o.Topo then Enum.TextYAlignment.Top else Enum.TextYAlignment.Center,
		ZIndex = o.Z or 1,
		RichText = o.Rico == true,
		LayoutOrder = o.Ordem or 0,
		Visible = o.Visivel ~= false,
	}, { Novo("UITextSizeConstraint", { MaxTextSize = o.Max or 24, MinTextSize = 6 }) })
	if o.Borda ~= false and not o.Fina then
		Kit.Borda(o.Borda, o.Esp or 2, true).Parent = t
	end
	t.Parent = o.Pai
	return t
end

-- BOTÕES ---------------------------------------------------------------------------------------------------------------------
-- troca a cor inteira do botão (face, beirada, borda, luz e letra)
function Kit.Pintar(b, cor: Color3)
	local apagado = cor == Cor.Cinza or cor == Cor.Falta
	b.BackgroundColor3 = cor:Lerp(Cor.Tinta, if apagado then 0.4 else 0.52)
	b.Face.Cores.Color = ColorSequence.new(cor:Lerp(BRANCO, if apagado then 0.07 else 0.24), cor:Lerp(Cor.Tinta, 0.12))
	b.Borda.Color = if apagado then Color3.fromRGB(110, 92, 178) else cor:Lerp(BRANCO, 0.66)
	b.Brilho.Visible = not apagado
	corDoBrilho(b.Brilho, cor)
	b.Rotulo.TextColor3 = if cor == Cor.Falta then Color3.fromRGB(255, 159, 179) elseif apagado then Color3.fromRGB(201, 192, 255) else BRANCO
end

--[[ Botão. o: Texto, Icone3D (nome em Icones), Cor, Tam, Pos, Ancora, Max, Ao (função), Canto, Pai, Som ]]
function Kit.Botao(o)
	local canto = o.Canto or 13
	local esp = o.Esp or 3
	local b = Novo("TextButton", {
		Name = o.Nome or "Botao",
		Size = o.Tam or UDim2.fromOffset(160, 52),
		Position = o.Pos or UDim2.new(),
		AnchorPoint = o.Ancora or Vector2.zero,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Text = "",
		ZIndex = o.Z or 1,
		LayoutOrder = o.Ordem or 0,
	}, { Kit.Canto(canto), Kit.Borda(nil, esp), Novo("UIScale", {}) })
	Kit.Brilho(b, BRANCO, canto, esp, o.Luz or 0.8)
	-- a face é um pouco mais baixa que o botão: a sobra é a beirada escura
	Novo("Frame", { Name = "Face", BackgroundColor3 = BRANCO, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, -(o.Beirada or 5)), ZIndex = o.Z or 1, Parent = b }, { Kit.Canto(canto), Kit.Gradiente(BRANCO, BRANCO) })
	local alt = (o.Tam and o.Tam.Y.Offset > 0) and o.Tam.Y.Offset or 52
	local rotulo
	if o.Icone3D and o.Texto then
		-- ícone um pouco maior que o botão e o texto ao lado
		local lado = math.round(alt * 1.16)
		Kit.Icone(o.Icone3D, { Tam = UDim2.fromOffset(lado, lado), Pos = UDim2.new(0, 4, 0.5, -4), Ancora = Vector2.new(0, 0.5), Z = o.Z, Pai = b })
		rotulo = Kit.Texto({ Nome = "Rotulo", Texto = o.Texto, Max = o.Max or 24, Esp = o.EspTexto or 2.5, Tam = UDim2.new(1, -lado - 16, 0.76, 0), Pos = UDim2.new(0, lado + 2, 0.07, 0), Z = o.Z, Pai = b })
	else
		rotulo = Kit.Texto({ Nome = "Rotulo", Texto = o.Texto or "", Max = o.Max or 24, Esp = o.EspTexto or 2.5, Tam = UDim2.new(0.9, 0, 0.76, 0), Pos = UDim2.fromScale(0.05, 0.07), Z = o.Z, Pai = b })
	end
	Kit.Pintar(b, o.Cor or Cor.Verde)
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

-- Muda texto e cor de um botão.
function Kit.Vestir(b, texto: string, cor: Color3?)
	b.Rotulo.Text = texto
	if cor then
		Kit.Pintar(b, cor)
	end
end

-- Quadrado de menu: fundo índigo, ícone 3D grande e o nome embaixo. o: Nome, Icone3D, Cor, Lado, Ordem, Ao, Pai, Pos, Ancora, Z
function Kit.Quadrado(o)
	local lado, cor = o.Lado or 74, o.Cor or Cor.Ciano
	local b = Kit.Botao({ Nome = o.Nome, Texto = Kit.Maiusculas(o.Nome), Max = 14, EspTexto = 2, Cor = cor, Tam = UDim2.fromOffset(lado, lado), Canto = 16, Beirada = 0, Pos = o.Pos, Ancora = o.Ancora, Z = o.Z, Ordem = o.Ordem, Ao = o.Ao, Pai = o.Pai })
	b.BackgroundColor3 = Cor.Noite
	b.Borda.Color = cor
	b.Face.Cores.Color = ColorSequence.new(cor:Lerp(Cor.Fundo, 0.42), Cor.Noite)
	b.Rotulo.Size = UDim2.new(1, -4, 0, 17)
	b.Rotulo.Position = UDim2.new(0, 2, 1, -20)
	b.Rotulo.ZIndex = (o.Z or 1) + 1
	local i = math.round(lado * 0.84)
	Kit.Icone(o.Icone3D, { Tam = UDim2.fromOffset(i, i), Pos = UDim2.new(0.5, 0, 0, -3), Ancora = Vector2.new(0.5, 0), Z = o.Z, Pai = b })
	return b
end

-- Bolinha rosa de aviso no canto de um botão.
function Kit.Alerta(pai, z: number?, visivel: boolean?)
	local a = Kit.Caixa({ Nome = "Alerta", Tam = UDim2.fromOffset(26, 26), Pos = UDim2.new(1, -3, 0, 3), Ancora = Vector2.new(0.5, 0.5), Cor = Cor.Rosa, Borda = BRANCO, Esp = 2.5, Canto = 13, Z = z or 3, Visivel = visivel, Pai = pai })
	Kit.Brilho(a, Cor.Rosa, 13, 2.5)
	Kit.Texto({ Texto = "!", Max = 24, Z = z or 3, Pai = a })
	return a
end

-- QUADROS ------------------------------------------------------------------------------------------------------------------
function Kit.Caixa(o)
	local canto = o.Canto or 12
	local f = Novo("Frame", {
		Name = o.Nome or "Caixa", Size = o.Tam or UDim2.fromScale(1, 1), Position = o.Pos or UDim2.new(), AnchorPoint = o.Ancora or Vector2.zero,
		BackgroundColor3 = o.Cor or Cor.Noite, BackgroundTransparency = o.Transp or 0, BorderSizePixel = 0, ZIndex = o.Z or 1, LayoutOrder = o.Ordem or 0,
		ClipsDescendants = o.Corta == true, Visible = o.Visivel ~= false,
	}, o.Filhos)
	if canto ~= 0 then
		Kit.Canto(canto).Parent = f
	end
	if o.Borda ~= false then
		Kit.Borda(o.Borda, o.Esp).Parent = f
	end
	f.Parent = o.Pai
	return f
end

-- Cartão: degradê índigo com a borda na cor de destaque. o: os de Caixa + Acento (cor), Luz (0 a 1)
function Kit.Painel(o)
	local a = o.Acento
	o.Canto = o.Canto or 16
	o.Cor, o.Borda = BRANCO, a or o.Borda
	local f = Kit.Caixa(o)
	Kit.Gradiente(if a then Cor.Cartao:Lerp(a, 0.2) else Cor.Cartao, Cor.Noite).Parent = f
	if a and o.Luz ~= 0 then
		Kit.Brilho(f, a, o.Canto, o.Esp, o.Luz or 0.55)
	end
	return f
end

-- Cartão clicável na cor da raridade. o: Nome, Cor, Tam, Pos, Ordem, Ao, Pai, Halo (lado do clarão), HaloY
function Kit.Celula(o): TextButton
	local cor = o.Cor
	local c = Novo("TextButton", {
		Name = o.Nome or "Celula", Text = "", AutoButtonColor = false, BackgroundColor3 = BRANCO, BorderSizePixel = 0,
		Size = o.Tam or UDim2.fromScale(1, 1), Position = o.Pos or UDim2.new(), LayoutOrder = o.Ordem or 0,
	}, { Kit.Canto(14), Kit.Borda(cor, 2.5), Kit.Gradiente(Cor.Cartao:Lerp(cor, 0.34), Cor.Noite) })
	if o.Halo then
		Kit.Halo(c, cor, o.Halo, UDim2.new(0.5, 0, 0, o.HaloY or 40))
	end
	if o.Ao then
		c.Activated:Connect(function()
			Sons.Tocar("clique")
			o.Ao(c)
		end)
	end
	c.Parent = o.Pai
	return c
end

-- Pílula: ícone 3D e texto na cor da borda. Devolve o quadro e o texto. o: Icone3D, Texto, Cor, Max, Tam, Pos, Ancora, Pai...
function Kit.Pilula(o)
	local cor = o.Cor or Cor.Ciano
	local alt = o.Tam.Y.Offset
	local canto = math.min(o.Canto or 13, alt // 2)
	local f = Kit.Caixa({ Nome = o.Nome or "Pilula", Tam = o.Tam, Pos = o.Pos, Ancora = o.Ancora, Cor = Cor.Noite, Transp = 0.12, Canto = canto, Borda = cor, Esp = o.Esp, Z = o.Z, Ordem = o.Ordem, Visivel = o.Visivel, Pai = o.Pai })
	Kit.Brilho(f, cor, canto, o.Esp, 0.7)
	local x = 12
	if o.Icone3D then
		local lado = math.round(alt * 1.2)
		Kit.Icone(o.Icone3D, { Tam = UDim2.fromOffset(lado, lado), Pos = UDim2.new(0, 2, 0.5, 0), Ancora = Vector2.new(0, 0.5), Z = o.Z, Pai = f })
		x = lado + 5
	end
	local t = Kit.Texto({ Nome = "Valor", Texto = o.Texto or "", Max = o.Max or math.round(alt * 0.78), Cor = o.CorTexto or cor, Alinhar = o.Alinhar or "Esq", Tam = UDim2.new(1, -x - 12, 0.86, 0), Pos = UDim2.new(0, x, 0.07, 0), Z = o.Z, Pai = f })
	return f, t
end

-- Placa com o nome da raridade: degradê na cor dela e letra branca. rar = item de Raridades
function Kit.Selo(pai, rar, extra: string?, tam: UDim2, pos: UDim2, z: number?)
	local cor = if rar.Id == "secreto" then rar.Cor2 else rar.Cor
	local f = Kit.Caixa({ Nome = "Selo", Tam = tam, Pos = pos, Cor = BRANCO, Borda = cor:Lerp(Cor.Tinta, 0.5), Esp = 2.5, Canto = 10, Z = z, Pai = pai })
	Kit.Gradiente(cor:Lerp(BRANCO, 0.38), cor).Parent = f
	Kit.Texto({ Texto = Kit.Maiusculas(rar.Nome) .. (if extra then "  ·  " .. extra else ""), Max = 20, Esp = 2, Tam = UDim2.new(1, -14, 0.86, 0), Pos = UDim2.new(0, 7, 0.07, 0), Z = z, Pai = f })
	return f
end

-- Placa dourada de missão: rótulo pequeno, texto e uma barra fina embaixo. Devolve a placa, o texto e a função(0..1).
function Kit.Placa(o)
	local f = Kit.Caixa({ Nome = o.Nome or "Placa", Tam = o.Tam, Pos = o.Pos, Ancora = o.Ancora, Cor = hex("#A86A00"), Borda = hex("#FFF3B0"), Esp = 3, Canto = 14, Visivel = o.Visivel, Z = o.Z, Pai = o.Pai })
	Kit.Brilho(f, Cor.Amarelo, 14, 3)
	local face = Novo("Frame", { Name = "Face", BackgroundColor3 = BRANCO, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, -4), ZIndex = o.Z or 1, Parent = f }, { Kit.Canto(14), Kit.Gradiente(hex("#FFEC94"), hex("#FFBE16")) })
	Kit.Texto({ Nome = "Titulo", Texto = o.Titulo or "MISSÃO", Max = 14, Borda = false, Cor = hex("#A05A00"), Tam = UDim2.new(1, -20, 0, 15), Pos = UDim2.fromOffset(10, 4), Pai = face })
	local t = Kit.Texto({ Nome = "Valor", Texto = "", Max = 22, Borda = false, Cor = Cor.Marrom, Tam = UDim2.new(1, -28, 1, -27), Pos = UDim2.fromOffset(14, 19), Pai = face })
	local trilho = Novo("Frame", { Name = "Trilho", BackgroundColor3 = hex("#C98A00"), BorderSizePixel = 0, Size = UDim2.new(1, -28, 0, 5), Position = UDim2.new(0, 14, 1, -7), Parent = face }, { Kit.Redondo() })
	local cheio = Novo("Frame", { Name = "Cheio", BackgroundColor3 = hex("#FF6A00"), BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), Parent = trilho }, { Kit.Redondo() })
	return f, t, function(v: number)
		Kit.Anima(cheio, 0.25, { Size = UDim2.fromScale(math.clamp(v, 0, 1), 1) })
	end
end

-- Barra de progresso: devolve o quadro e uma função(0..1). o: Cor (enchimento), Borda, Fundo, Tam, Pos, Ancora, Canto, Z, Pai
function Kit.Barra(o)
	local cor = o.Cor or Cor.Verde
	local canto = o.Canto or 10
	local f = Kit.Caixa({ Nome = o.Nome or "Barra", Tam = o.Tam, Pos = o.Pos, Ancora = o.Ancora, Cor = o.Fundo or Cor.Noite, Canto = canto, Borda = o.Borda or cor, Esp = o.Esp, Z = o.Z, Pai = o.Pai })
	local d = Novo("Frame", { Name = "Cheio", Size = UDim2.fromScale(0, 1), BackgroundColor3 = cor, BorderSizePixel = 0, ZIndex = o.Z or 1, Parent = f }, { Kit.Canto(canto), Kit.Gradiente(BRANCO, Color3.fromRGB(150, 150, 214)) })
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
		ScrollBarThickness = 7, ScrollBarImageColor3 = Cor.Ciano, ScrollBarImageTransparency = 0.1, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
	}, { Kit.Margem(8, 8, 15, 12) })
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
	Kit.TelaCortina, Kit.Cortina = tela("PescaCortina", 50, true)
	-- com uma janela aberta, o resto da tela escurece (sem prender o toque: dá para sair andando)
	Kit.Escuro = Novo("Frame", { Name = "Escuro", BackgroundColor3 = Cor.Fundo, BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 300, 1, 300), ZIndex = 0, Parent = Kit.Janelas })
	local function ajustar()
		local cam = workspace.CurrentCamera
		local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
		if v.X < 50 or v.Y < 50 then
			return
		end
		local inset = GuiService:GetGuiInset()
		local e = math.clamp(math.min(v.X / 1180, (v.Y - inset.Y) / 640), 0.42, 1.6)
		Kit.Escala = e
		for _, raiz in { Kit.Efeitos, Kit.Principal, Kit.Janelas, Kit.Topo, Kit.Cortina } do
			-- no toque, os botões da tela principal ficam um pouco maiores
			local k = if raiz == Kit.Principal and celular then e * 1.14 else e
			raiz.Size = UDim2.fromScale(1 / k, 1 / k)
			raiz.UIScale.Scale = k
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

--[[ Janela. o: Nome, Titulo, Frase (embaixo do título), Icone3D, Cor, Tam (Vector2, medida do conteúdo + 88), Saldo (mostra o dinheiro), Ao, AoFechar ]]
local TOPO = 72
Kit.Saldos = {} :: { TextLabel } -- o Hud mantém estes textos com o dinheiro atual
function Kit.Janela(o)
	local cor = o.Cor or Cor.Rosa
	local fundo = Novo("Frame", { Name = o.Nome, Size = UDim2.fromOffset(o.Tam.X, o.Tam.Y + 30), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = BRANCO, BorderSizePixel = 0, Visible = false, Active = true }, {
		Kit.Canto(24), Kit.Borda(cor, 4), Novo("UIScale", {}), Kit.Gradiente(Cor.Painel, Cor.Fundo),
	})
	Kit.Brilho(fundo, cor, 24, 4, 1.2)
	-- medalhão do ícone, saindo pelo canto
	local medalha = Kit.Painel({ Nome = "Medalha", Tam = UDim2.fromOffset(82, 82), Pos = UDim2.fromOffset(-12, -16), Canto = 22, Esp = 4, Acento = cor, Z = 4, Pai = fundo })
	Kit.Halo(medalha, cor, 76, nil, 4)
	Kit.Icone(o.Icone3D or "estrela", { Tam = UDim2.fromOffset(92, 92), Pos = UDim2.fromScale(0.5, 0.48), Ancora = Vector2.new(0.5, 0.5), Z = 4, Pai = medalha })
	Kit.Texto({ Nome = "Titulo", Texto = o.Titulo, Max = 38, Esp = 3, Cor = Cor.Amarelo, Alinhar = "Esq", Tam = UDim2.new(1, -400, 0, 40), Pos = UDim2.fromOffset(84, if o.Frase then 7 else 15), Z = 4, Pai = fundo })
	if o.Frase then
		Kit.Texto({ Nome = "Frase", Texto = o.Frase, Max = 18, Fina = true, Cor = Cor.Texto2, Alinhar = "Esq", Tam = UDim2.new(1, -400, 0, 21), Pos = UDim2.fromOffset(86, 45), Z = 4, Pai = fundo })
	end
	if o.Saldo then
		local _, t = Kit.Pilula({ Nome = "Saldo", Icone3D = "dinheiro", Cor = Cor.Dinheiro, Tam = UDim2.fromOffset(196, 42), Pos = UDim2.new(1, -82, 0, 15), Ancora = Vector2.new(1, 0), Z = 4, Pai = fundo })
		table.insert(Kit.Saldos, t)
	end
	Kit.Botao({ Nome = "Fechar", Texto = "X", Cor = Cor.Rosa, Tam = UDim2.fromOffset(50, 50), Pos = UDim2.new(1, -16, 0, 12), Ancora = Vector2.new(1, 0), Canto = 14, Max = 32, Z = 4, Pai = fundo, Ao = function()
		Kit.Fechar()
	end })
	local conteudo = Novo("Frame", { Name = "Conteudo", BackgroundTransparency = 1, Position = UDim2.fromOffset(20, TOPO + 8), Size = UDim2.new(1, -40, 1, -TOPO - 26), Parent = fundo })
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
	Kit.Anima(Kit.Escuro, 0.2, { BackgroundTransparency = 1 })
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
	Kit.Anima(Kit.Escuro, 0.2, { BackgroundTransparency = 0.42 })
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
