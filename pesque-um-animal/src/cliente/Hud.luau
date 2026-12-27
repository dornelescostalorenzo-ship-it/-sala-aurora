--!nonstrict
--[[
	Tela principal. À esquerda, os botões grandes; embaixo, força, alcance e dinheiro em letra pesada;
	à direita, os quadradinhos; no alto, a próxima área e os chips de clima e sorte; e no centro o
	botão de ação, que muda conforme o lugar (lançar, treinar, trancar).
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
local pecas: any = { Botoes = {} }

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
-- número grande em itálico com ícone 3D, solto sobre a paisagem
local function numero(nome: string, icone: string, cor: Color3, y: number, alt: number, max: number)
	local f = Novo("Frame", { Name = nome, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, y), Size = UDim2.fromOffset(330, alt), Parent = pecas.Raiz }, { Novo("UIScale", {}) })
	local lado = math.round(alt * 1.12)
	Kit.Icone(icone, { Tam = UDim2.fromOffset(lado, lado), Pos = UDim2.new(0, 0, 0.5, 0), Ancora = Vector2.new(0, 0.5), Pai = f })
	local t = Kit.Texto({ Nome = "Valor", Texto = "0", Max = max, Ital = true, Cor = Color3.new(1, 1, 1), Esp = 3.5, Alinhar = "Esq", Tam = UDim2.new(1, -lado - 8, 1, 0), Pos = UDim2.fromOffset(lado + 6, 0), Pai = f })
	Novo("UIGradient", { Rotation = 90, Color = ColorSequence.new(cor:Lerp(Color3.new(1, 1, 1), 0.45), cor), Parent = t })
	return f, t
end

-- botão grande da esquerda: ícone 3D saindo da moldura e o nome ao lado
local function botaoGrande(ordem: number, icone: string, nome: string, cor: Color3, ao)
	local b = Kit.Botao({ Nome = nome, Texto = nome, Icone3D = icone, Cor = cor, Tam = UDim2.fromOffset(184, 58), Max = 24, Esp = 4, Ordem = ordem, Ao = ao, Pai = pecas.Menu })
	pecas.Botoes[nome] = b
	return b
end

-- quadradinho da direita
local function botaoPequeno(ordem: number, icone: string, nome: string, cor: Color3, ao)
	local b = Kit.Botao({ Nome = nome, Texto = nome, Cor = cor, Tam = UDim2.fromOffset(64, 64), Max = 14, Esp = 3.5, Ordem = ordem, Ao = ao, Pai = pecas.Lado })
	b.Rotulo.Size = UDim2.new(1, 8, 0, 18)
	b.Rotulo.Position = UDim2.new(0, -4, 1, -17)
	Kit.Icone(icone, { Tam = UDim2.fromOffset(58, 58), Pos = UDim2.new(0.5, 0, 0, -5), Ancora = Vector2.new(0.5, 0), Pai = b })
	b.Rotulo.ZIndex = 2
	pecas.Botoes[nome] = b
	return b
end

-- Bolinha vermelha de "tem coisa nova aqui".
function Hud.Alerta(nome: string, ligado: boolean)
	local b = pecas.Botoes[nome]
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
	pecas.Renda.Visible = d.Renda > 0
	pecas.Forca.Text = Formatar.Numero(d.Forca)
	local alcance = Formulas.Alcance(d.Vara, d.Forca)
	pecas.Alcance.Text = `{math.floor(alcance)} m`
	local prox = Hud.ProximaArea(alcance)
	if prox then
		pecas.Meta.Text = `{prox.Icone} {prox.Nome}  {math.floor(alcance)}/{prox.Inicio} m`
		pecas.CorMeta.BackgroundColor3 = prox.Cor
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
	pecas.Raiz = raiz
	-- números, embaixo à esquerda
	local _, f = numero("Forca", "halter", Cor.Laranja, -100, 34, 30)
	pecas.Forca = f
	local _, a = numero("Alcance", "vara", Cor.Ciano, -62, 34, 30)
	pecas.Alcance = a
	local cx, valor = numero("Dinheiro", "dinheiro", Cor.Dinheiro, -8, 50, 46)
	pecas.CaixaDinheiro, pecas.Dinheiro = cx, valor
	pecas.Renda = Kit.Texto({ Nome = "Renda", Texto = "", Cor = Color3.fromRGB(206, 255, 196), Max = 19, Ital = true, Esp = 2.5, Alinhar = "Esq", Tam = UDim2.fromOffset(170, 22), Pos = UDim2.new(0, 172, 1, -72), Pai = raiz })

	-- botões grandes, à esquerda
	pecas.Menu = Novo("Frame", { Name = "Menu", Size = UDim2.fromOffset(184, 280), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.42, 0), BackgroundTransparency = 1, Parent = raiz }, {
		Novo("UIListLayout", { Padding = UDim.new(0, 13), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }),
	})
	local function abre(nome)
		return function()
			Kit.Alternar(nome)
		end
	end
	botaoGrande(1, "vara", "Varas", Cor.Verde, abre("Varas"))
	botaoGrande(2, "livro", "Bestiário", Cor.Ciano, abre("Bestiario"))
	botaoGrande(3, "mochila", "Mochila", Cor.Laranja, abre("Mochila"))
	botaoGrande(4, "estrela", "Renascer", Cor.Roxo, abre("Renascer"))

	-- quadradinhos, à direita
	pecas.Lado = Novo("Frame", { Name = "Lado", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 52), Size = UDim2.fromOffset(142, 330), BackgroundTransparency = 1, Parent = raiz }, {
		Novo("UIGridLayout", { CellSize = UDim2.fromOffset(64, 64), CellPadding = UDim2.fromOffset(13, 16), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right, StartCorner = Enum.StartCorner.TopRight, FillDirectionMaxCells = 2 }),
	})
	botaoPequeno(1, "praia", "Praia", Cor.Ciano, function()
		Hud.Ir("praia")
	end)
	botaoPequeno(2, "casa", "Base", Cor.Verde, function()
		Hud.Ir("base")
	end)
	botaoPequeno(3, "presente", "Prêmios", Cor.Rosa, abre("Premios"))
	botaoPequeno(4, "engrenagem", "Ajustes", Cor.Cinza, abre("Ajustes"))
	local temPasse = false
	for _, p in Config.Passes do
		temPasse = temPasse or p.Id > 0
	end
	if temPasse then
		botaoPequeno(5, "diamante", "Passes", Cor.Ciano, abre("Passes"))
	end
	Estado.Quando({ "Criador" }, function()
		if Estado.Dados.Criador and not pecas.Botoes.Criador then
			botaoPequeno(6, "ferramenta", "Criador", Cor.Roxo, abre("Criador"))
		end
	end)

	-- próxima área e chips, no alto
	local barra, definir = Kit.Barra({ Nome = "BarraMeta", Tam = UDim2.fromOffset(400, 30), Pos = UDim2.new(0.5, 0, 0, 6), Ancora = Vector2.new(0.5, 0), Cor = Cor.Azul, Canto = 7, Esp = 4, Pai = raiz })
	Kit.Filete(barra, 7, 1, 0.6)
	pecas.BarraMeta = definir
	pecas.CorMeta = barra.Cheio
	pecas.Meta = Kit.Texto({ Nome = "Meta", Texto = "", Max = 20, Esp = 2.5, Tam = UDim2.new(1, -16, 0.92, 0), Pos = UDim2.new(0, 8, 0.04, 0), Z = 2, Pai = barra })
	local topo = Novo("Frame", { Name = "Chips", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 44), Size = UDim2.fromOffset(560, 30), BackgroundTransparency = 1, Parent = raiz }, { Novo("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center }) })
	for _, n in { "ChipClima", "ChipSorte" } do
		local chip = Kit.Caixa({ Nome = n, Tam = UDim2.fromOffset(238, 30), Cor = Color3.fromRGB(38, 150, 60), Canto = 7, Esp = 3, Visivel = false, Pai = topo })
		Kit.Filete(chip, 7, 1, 0.6)
		Kit.Texto({ Texto = "", Max = 18, Tam = UDim2.new(1, -16, 0.88, 0), Pos = UDim2.new(0, 8, 0.06, 0), Pai = chip })
		pecas[n] = chip
	end

	pecas.Acao = Kit.Botao({ Nome = "Acao", Texto = "", Cor = Cor.Verde, Tam = UDim2.fromOffset(350, 82), Pos = UDim2.new(0.5, 0, 1, -18), Ancora = Vector2.new(0.5, 1), Max = 35, Canto = 12, Esp = 5, Pai = raiz })
	pecas.Acao.Visible = false
	pecas.Acao.InputBegan:Connect(function(i)
		if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and Hud.AoApertar then
			Hud.AoApertar(i)
		end
	end)
	pecas.Dica = Kit.Texto({ Nome = "DicaAcao", Texto = "", Max = 21, Tam = UDim2.fromOffset(620, 28), Pos = UDim2.new(0.5, 0, 1, -108), Ancora = Vector2.new(0.5, 1), Pai = raiz })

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
