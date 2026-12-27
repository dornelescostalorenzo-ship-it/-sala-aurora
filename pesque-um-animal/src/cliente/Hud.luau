--!nonstrict
--[[
	Tela principal: dinheiro, força, alcance, menu, atalhos, chips de clima/sorte
	e o botão de ação que muda conforme o lugar (lançar, treinar, trancar).
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Areas = require(C.Areas)
local Climas = require(C.Climas)
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Rede = require(C.Rede)
local Avisos = require(script.Parent.Avisos)
local Estado = require(script.Parent.Estado)
local Fx = require(script.Parent.Fx)
local Kit = require(script.Parent.Kit)
local Sons = require(script.Parent.Sons)

local Hud = {}
local Novo, Cor = Kit.Novo, Kit.Cor
local eu = Players.LocalPlayer
local pecas: any = {}

-- LUGARES --------------------------------------------------------------------------------------
function Hud.Raiz(): BasePart?
	local char = eu.Character
	local raiz = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	return if raiz and hum and hum.Health > 0 then raiz else nil
end

function Hud.NaPraia(): boolean
	local raiz = Hud.Raiz()
	if not raiz then
		return false
	end
	local p = raiz.Position
	return p.Z >= Config.LinhaVermelhaZ - 3 and p.Z <= Config.PraiaFimZ + 2 and math.abs(p.X) <= Config.LarguraPraia + 6 and p.Y < 35
end

-- Viagem rápida (o servidor confere e move o personagem).
function Hud.Ir(destino: string)
	local ok, msg = Rede.Pedir("Ir", destino)
	if ok then
		Kit.Fechar(true)
		local v = Novo("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.15, BorderSizePixel = 0, ZIndex = 50, Parent = Kit.Efeitos })
		Kit.Anima(v, 0.5, { BackgroundTransparency = 1 })
		task.delay(0.5, v.Destroy, v)
		Sons.Tocar("lancar", { Tom = 1.4, Vol = 0.6 })
		task.wait(0.05)
		local raiz = Hud.Raiz()
		if raiz then -- câmera atrás do personagem
			local frente = raiz.CFrame.LookVector
			workspace.CurrentCamera.CFrame = CFrame.lookAt(raiz.Position - frente * 16 + Vector3.new(0, 9, 0), raiz.Position + frente * 4)
		end
	else
		Avisos.Mostrar(msg, "erro")
	end
end

-- PEÇAS DA TELA -----------------------------------------------------------------------------------
local function pilula(nome: string, icone: string, corIcone: Color3, y: number, larg: number, alt: number, max: number)
	local f = Kit.Caixa({ Nome = nome, Tam = UDim2.fromOffset(larg, alt), Pos = UDim2.fromOffset(12, y), Cor = Cor.Noite, Transp = 0.18, Canto = alt // 2, Esp = 3, Pai = pecas.Esquerda })
	local bola = Kit.Caixa({ Nome = "Icone", Tam = UDim2.fromOffset(alt - 8, alt - 8), Pos = UDim2.new(0, 4, 0.5, 0), Ancora = Vector2.new(0, 0.5), Cor = corIcone, Canto = alt, Esp = 2.5, Pai = f })
	Kit.Texto({ Texto = icone, Max = alt * 0.55, Borda = if icone == "$" then nil else false, Tam = UDim2.fromScale(0.8, 0.8), Pos = UDim2.fromScale(0.1, 0.1), Pai = bola })
	local t = Kit.Texto({ Nome = "Valor", Texto = "0", Max = max, Alinhar = "Esq", Tam = UDim2.new(1, -alt - 18, 0.86, 0), Pos = UDim2.new(0, alt + 6, 0.07, 0), Pai = f })
	return f, t
end

local function botaoMenu(pai, ordem: number, icone: string, nome: string, cor: Color3, ao)
	local b = Kit.Botao({ Nome = nome, Icone = icone, Cor = cor, Tam = UDim2.fromOffset(74, 74), Max = 36, Canto = 18, Ordem = ordem, Ao = ao, Pai = pai })
	b.Rotulo.Size = UDim2.fromScale(0.8, 0.56)
	b.Rotulo.Position = UDim2.fromScale(0.1, 0.08)
	Kit.Texto({ Nome = "Nome", Texto = nome, Max = 17, Esp = 2, Tam = UDim2.new(1, 4, 0.32, 0), Pos = UDim2.new(0, -2, 0.65, 0), Pai = b })
	return b
end

-- Bolinha vermelha de "tem coisa nova aqui".
function Hud.Alerta(nome: string, ligado: boolean)
	local b = pecas.Menu and pecas.Menu:FindFirstChild(nome)
	if not b then
		return
	end
	local a = b:FindFirstChild("Alerta")
	if ligado and not a then
		a = Kit.Caixa({ Nome = "Alerta", Tam = UDim2.fromOffset(26, 26), Pos = UDim2.new(1, -4, 0, 4), Ancora = Vector2.new(0.5, 0.5), Cor = Cor.Vermelho, Canto = 13, Esp = 2.5, Z = 3, Pai = b })
		Kit.Texto({ Texto = "!", Max = 22, Esp = 2, Z = 3, Pai = a })
	elseif not ligado and a then
		a:Destroy()
	end
end

function Hud.Visivel(sim: boolean)
	Kit.Principal.Visible = sim
end

-- BOTÃO DE AÇÃO ---------------------------------------------------------------------------------------
Hud.AoApertar = nil :: ((InputObject?) -> ())?
local acao = ""
function Hud.Acao(nome: string, texto: string?, cor: Color3?, dica: string?)
	if acao ~= nome then
		acao = nome
		pecas.Acao.Visible = nome ~= ""
		if nome ~= "" then
			local e = pecas.Acao.UIScale
			e.Scale = 0.7
			Kit.Anima(e, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end
	if nome ~= "" then
		Kit.Vestir(pecas.Acao, texto or "", cor)
	end
	pecas.Dica.Text = dica or ""
	pecas.Dica.Visible = dica ~= nil
end
function Hud.AcaoAtual(): string
	return acao
end
function Hud.Botao()
	return pecas.Acao
end

-- NÚMEROS -----------------------------------------------------------------------------------------------
local mostrado, alvo = 0, 0
local function contar(dt: number)
	if mostrado ~= alvo then
		mostrado += (alvo - mostrado) * math.min(1, dt * 9)
		if math.abs(alvo - mostrado) < math.max(1, alvo * 0.002) then
			mostrado = alvo
		end
		pecas.Dinheiro.Text = Formatar.Dinheiro(math.floor(mostrado))
	end
end

function Hud.ProximaArea(alcance: number)
	for _, a in Areas.Lista do
		if alcance < a.Inicio then
			return a
		end
	end
	return nil
end

local function atualizar()
	local d = Estado.Dados
	if d.Dinheiro > alvo and alvo > 0 then
		Kit.Anima(pecas.CaixaDinheiro.UIScale, 0.08, { Scale = 1.07 })
		task.delay(0.08, function()
			Kit.Anima(pecas.CaixaDinheiro.UIScale, 0.2, { Scale = 1 })
		end)
	end
	alvo = d.Dinheiro
	pecas.Renda.Text = "+" .. Formatar.Dinheiro(d.Renda) .. "/s"
	pecas.Forca.Text = Formatar.Numero(d.Forca)
	local alcance = Formulas.Alcance(d.Vara, d.Forca)
	pecas.Alcance.Text = `{math.floor(alcance)} m`
	local prox = Hud.ProximaArea(alcance)
	if prox then
		pecas.Meta.Text = `{prox.Icone} {prox.Nome}: {prox.Inicio} m`
		local antes = Areas.Lista[prox.Ordem - 1].Inicio
		pecas.BarraMeta(math.clamp((alcance - antes) / (prox.Inicio - antes), 0.02, 1), 0.3)
	else
		pecas.Meta.Text = "🌌 Todas as áreas alcançadas!"
		pecas.BarraMeta(1)
	end
end

local function chips()
	local id = workspace:GetAttribute("Clima")
	local clima = id and Climas.PorId[id]
	local falta = (workspace:GetAttribute("ClimaFim") or 0) - workspace:GetServerTimeNow()
	local c = pecas.ChipClima
	c.Visible = clima ~= nil and falta > 0
	if c.Visible then
		c.Texto.Text = `{clima.Icone} {clima.Nome} {Formatar.Tempo(falta)}`
		c.BackgroundColor3 = clima.Cor:Lerp(Color3.new(0, 0, 0), 0.35)
	end
	local s = (Estado.Dados.SorteAte or 0) - os.time()
	pecas.ChipSorte.Visible = s > 0
	if s > 0 then
		pecas.ChipSorte.Texto.Text = `🍀 Sorte 2x {Formatar.Tempo(s)}`
	end
end

-- Moedas e texto subindo quando o cofre é coletado.
function Hud.Coletou(valor: number)
	local raiz = Hud.Raiz()
	Sons.Tocar("moeda")
	Sons.Acorde({ 12, 16, 19 }, 0.05, 0.5)
	if raiz then
		Fx.Texto(raiz.Position + Vector3.new(0, 4, 0), "+" .. Formatar.Dinheiro(valor), Cor.Dinheiro, { Larg = 12, Alt = 3 })
		Fx.Pedacos(raiz.Position - Vector3.new(0, 1, 0), 14, 7, 0.9, { "#FFC021", "#FFE27A" }, { Tempo = 0.8, Mat = Enum.Material.Metal })
	end
end

function Hud.Iniciar()
	local raiz = Kit.Principal
	pecas.Esquerda = Novo("Frame", { Name = "Esquerda", Size = UDim2.new(0, 300, 1, 0), BackgroundTransparency = 1, Parent = raiz })
	local cx, valor = pilula("Dinheiro", "$", Cor.Verde, 8, 264, 56, 34)
	Novo("UIScale", { Parent = cx })
	pecas.CaixaDinheiro, pecas.Dinheiro = cx, valor
	valor.Size = UDim2.new(1, -78, 0.6, 0)
	valor.TextColor3 = Cor.Dinheiro
	pecas.Renda = Kit.Texto({ Nome = "Renda", Texto = "", Cor = Color3.fromRGB(214, 255, 205), Max = 17, Esp = 2, Alinhar = "Esq", Tam = UDim2.new(1, -78, 0.32, 0), Pos = UDim2.new(0, 63, 0.62, 0), Pai = cx })
	local _, f = pilula("Forca", "💪", Cor.Laranja, 70, 150, 42, 26)
	pecas.Forca = f
	local _, a = pilula("Alcance", "🎣", Cor.Azul, 70, 150, 42, 26)
	a.Parent.Position = UDim2.fromOffset(168, 70)
	a.Parent.Size = UDim2.fromOffset(128, 42)
	pecas.Alcance = a
	pecas.Meta = Kit.Texto({ Nome = "Meta", Texto = "", Max = 17, Esp = 2, Alinhar = "Esq", Tam = UDim2.fromOffset(280, 20), Pos = UDim2.fromOffset(18, 117), Pai = pecas.Esquerda })
	local barra, definir = Kit.Barra({ Nome = "BarraMeta", Tam = UDim2.fromOffset(284, 14), Pos = UDim2.fromOffset(12, 139), Cor = Cor.Azul, Canto = 7, Pai = pecas.Esquerda })
	pecas.BarraMeta = definir
	_ = barra

	pecas.Menu = Novo("Frame", { Name = "Menu", Size = UDim2.fromOffset(166, 340), Position = UDim2.fromOffset(12, 168), BackgroundTransparency = 1, Parent = pecas.Esquerda }, {
		Novo("UIGridLayout", { CellSize = UDim2.fromOffset(74, 74), CellPadding = UDim2.fromOffset(12, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local function abre(nome)
		return function()
			Kit.Alternar(nome)
		end
	end
	botaoMenu(pecas.Menu, 1, "🎒", "Mochila", Cor.Laranja, abre("Mochila"))
	botaoMenu(pecas.Menu, 2, "📖", "Bestiário", Cor.Roxo, abre("Bestiario"))
	botaoMenu(pecas.Menu, 3, "🎣", "Varas", Cor.Azul, abre("Varas"))
	botaoMenu(pecas.Menu, 4, "🌟", "Renascer", Cor.Rosa, abre("Renascer"))
	botaoMenu(pecas.Menu, 5, "🎁", "Prêmios", Cor.Vermelho, abre("Premios"))
	botaoMenu(pecas.Menu, 6, "⚙️", "Ajustes", Cor.Cinza, abre("Ajustes"))
	local temPasse = false
	for _, p in Config.Passes do
		temPasse = temPasse or p.Id > 0
	end
	if temPasse then
		botaoMenu(pecas.Menu, 7, "💎", "Passes", Cor.Verde, abre("Passes"))
	end
	Estado.Quando({ "Criador" }, function()
		if Estado.Dados.Criador and not pecas.Menu:FindFirstChild("Criador") then
			botaoMenu(pecas.Menu, 8, "🛠️", "Criador", Cor.Tinta, abre("Criador"))
		end
	end)

	local dir = Novo("Frame", { Name = "Direita", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.46, 0), Size = UDim2.fromOffset(74, 166), BackgroundTransparency = 1, Parent = raiz }, { Novo("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }) })
	botaoMenu(dir, 1, "🏖️", "Praia", Cor.Amarelo, function()
		Hud.Ir("praia")
	end)
	botaoMenu(dir, 2, "🏡", "Base", Cor.Verde, function()
		Hud.Ir("base")
	end)

	local topo = Novo("Frame", { Name = "Chips", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(560, 36), BackgroundTransparency = 1, Parent = raiz }, { Novo("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), HorizontalAlignment = Enum.HorizontalAlignment.Center }) })
	for _, n in { "ChipClima", "ChipSorte" } do
		local chip = Kit.Caixa({ Nome = n, Tam = UDim2.fromOffset(250, 36), Cor = Color3.fromRGB(40, 130, 60), Canto = 18, Esp = 2.5, Visivel = false, Pai = topo })
		Kit.Texto({ Texto = "", Max = 20, Tam = UDim2.new(1, -24, 0.84, 0), Pos = UDim2.new(0, 12, 0.08, 0), Pai = chip })
		pecas[n] = chip
	end

	pecas.Acao = Kit.Botao({ Nome = "Acao", Texto = "", Cor = Cor.Verde, Tam = UDim2.fromOffset(360, 84), Pos = UDim2.new(0.5, 0, 1, -18), Ancora = Vector2.new(0.5, 1), Max = 34, Canto = 24, Esp = 4, Pai = raiz })
	pecas.Acao.Visible = false
	pecas.Acao.InputBegan:Connect(function(i)
		if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and Hud.AoApertar then
			Hud.AoApertar(i)
		end
	end)
	pecas.Dica = Kit.Texto({ Nome = "DicaAcao", Texto = "", Max = 21, Tam = UDim2.fromOffset(620, 28), Pos = UDim2.new(0.5, 0, 1, -110), Ancora = Vector2.new(0.5, 1), Pai = raiz })

	Estado.Quando({ "Dinheiro", "Renda", "Forca", "Vara" }, atualizar)
	local conta = 0
	RunService.Heartbeat:Connect(function(dt)
		contar(dt)
		conta += dt
		if conta > 0.5 then
			conta = 0
			if Estado.Pronto then
				chips()
			end
		end
	end)
end

return Hud
