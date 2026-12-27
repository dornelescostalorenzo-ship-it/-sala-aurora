--!nonstrict
--[[
	Títulos letra por letra. Cada letra é um texto próprio dentro de uma fila, então dá para
	fazer cair, bater e balançar uma de cada vez.
]]
local RunService = game:GetService("RunService")
local Kit = require(script.Parent.Kit)
local Sons = require(script.Parent.Sons)

local Letras = {}
local Novo = Kit.Novo

-- largura de cada letra na Fredoka One, em centésimos do tamanho do texto
local LARGURA = {}
for larg, letras in {
	[17] = "'", [20] = ".,:;·", [21] = "Iijí ", [22] = "Í!", [27] = "l", [32] = "()", [34] = "1", [36] = "-º", [37] = "ftª", [38] = "r", [39] = "$",
	[40] = "s“”", [42] = "?*", [43] = "cç×/", [44] = "k5+", [45] = "J", [46] = "679", [47] = "exéê", [48] = "Sgpqz8", [49] = "Labd4áàâã",
	[50] = "hnouy023óôõúüñ", [52] = "PR<>", [53] = "BEFKZvÉÊ", [56] = "CÇ", [57] = "Y", [58] = "DH", [59] = "G", [60] = "NTUÚÜÑ", [61] = "X",
	[63] = "AÁÀÂÃ", [64] = "OÓÔÕ", [65] = "V", [66] = "w", [69] = "Q%", [70] = "m", [72] = "M", [83] = "W",
} do
	for _, c in utf8.codes(letras) do
		LARGURA[utf8.char(c)] = larg / 100 + 0.03 -- a folga é do contorno grosso
	end
end

local function larguraDe(letra: string, tam: number): number
	return (LARGURA[letra] or 0.58) * tam
end

--[[ Cria o título (invisível até Bater/Cair). o: Texto, Cor, Cor2 (degradê), Max, Esp, Pos, Ancora, Larg (máxima), Z, Pai ]]
function Letras.Nova(o): Frame
	local letras = {}
	for _, c in utf8.codes(o.Texto) do
		table.insert(letras, utf8.char(c))
	end
	local tam = o.Max or 80
	local total = 0
	for _, l in letras do
		total += larguraDe(l, tam)
	end
	-- encolhe para caber
	local limite = o.Larg or 1040
	if total > limite then
		tam = math.floor(tam * limite / total)
	end
	local fila = Novo("Frame", { Name = "Letras", BackgroundTransparency = 1, AnchorPoint = o.Ancora or Vector2.new(0.5, 0.5), Position = o.Pos or UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(limite, math.round(tam * 1.2)), ZIndex = o.Z or 5 }, {
		Novo("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }),
		Novo("UIScale", {}),
	})
	for i, l in letras do
		-- a casa guarda o lugar; a letra fica solta dentro dela, livre para pular
		local casa = Novo("Frame", { Name = "Casa", BackgroundTransparency = 1, LayoutOrder = i, Size = UDim2.new(0, math.round(larguraDe(l, tam)), 1, 0), ZIndex = o.Z or 5, Parent = fila })
		if l ~= " " then
			local t = Novo("TextLabel", { Name = "Letra", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, math.round(tam), 1, 0), FontFace = Kit.Fonte, Text = l, TextSize = tam, TextColor3 = o.Cor or Color3.new(1, 1, 1), Visible = false, ZIndex = o.Z or 5, Parent = casa }, {
				Novo("UIScale", {}), Kit.Borda(o.Borda, o.Esp or 5, true),
			})
			if o.Cor2 then
				t.TextColor3 = Color3.new(1, 1, 1)
				Novo("UIGradient", { Rotation = 90, Color = ColorSequence.new(o.Cor2:Lerp(Color3.new(1, 1, 1), 0.35), o.Cor), Parent = t })
			end
		end
	end
	fila.Parent = o.Pai
	return fila
end

-- Percorre as letras visíveis em ordem.
function Letras.Lista(fila: Frame): { TextLabel }
	local casas = {}
	for _, c in fila:GetChildren() do
		if c:IsA("Frame") and c:FindFirstChild("Letra") then
			table.insert(casas, c)
		end
	end
	table.sort(casas, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	local lista = {}
	for i, c in casas do
		lista[i] = c.Letra
	end
	return lista
end

-- Cada letra aparece enorme e bate no lugar. Não espera terminar.
function Letras.Bater(fila: Frame, passo: number, som: boolean?): number
	local lista = Letras.Lista(fila)
	task.spawn(function()
		for i, t in lista do
			if not fila.Parent then
				return
			end
			t.Visible = true
			t.UIScale.Scale = 2.6
			t.Rotation = if i % 2 == 0 then 14 else -14
			Kit.Anima(t.UIScale, 0.16, { Scale = 1 }, Enum.EasingStyle.Quad)
			Kit.Anima(t, 0.2, { Rotation = 0 }, Enum.EasingStyle.Back)
			if som then
				Sons.Nota(i * 1.5 - 5, 0.35)
			end
			task.wait(passo)
		end
	end)
	return #lista * passo
end

-- Cada letra cai de cima e quica. Não espera terminar.
function Letras.Cair(fila: Frame, passo: number, som: boolean?): number
	local lista = Letras.Lista(fila)
	task.spawn(function()
		for i, t in lista do
			if not fila.Parent then
				return
			end
			t.Visible = true
			t.Position = UDim2.new(0.5, 0, -1.6, 0)
			t.Rotation = if i % 2 == 0 then 26 else -26
			Kit.Anima(t, 0.34, { Position = UDim2.fromScale(0.5, 0.5), Rotation = 0 }, Enum.EasingStyle.Bounce)
			if som and i % 2 == 1 then
				Sons.Tocar("peso", { Tom = 1.4 + i * 0.05, Vol = 0.35 })
			end
			task.wait(passo)
		end
	end)
	return #lista * passo + 0.3
end

-- Onda que passa pelas letras para sempre (até o título sumir).
function Letras.Onda(fila: Frame, altura: number?, cor: ((number, number) -> Color3)?)
	local lista = Letras.Lista(fila)
	local t0 = os.clock()
	local fio
	fio = RunService.RenderStepped:Connect(function()
		if not fila.Parent then
			fio:Disconnect()
			return
		end
		local t = os.clock() - t0
		for i, l in lista do
			l.Position = UDim2.new(0.5, 0, 0.5, math.round(math.sin(t * 5 - i * 0.55) * (altura or 4)))
			if cor then
				l.TextColor3 = cor(t, i)
			end
		end
	end)
end

return Letras
