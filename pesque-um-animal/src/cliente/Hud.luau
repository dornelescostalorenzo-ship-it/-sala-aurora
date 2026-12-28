--!nonstrict
--[[
	Tela principal. À esquerda, dinheiro, força e alcance em pílulas e os quadrados do menu; à direita, as viagens;
	no alto, a barra da próxima área e as pílulas de clima e sorte; embaixo, o botão de ação, que muda conforme o
	lugar (lançar, treinar, trancar).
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
local function quadrado(pai, ordem: number, icone: string, nome: string, cor: Color3, ao)
	local b = Kit.Quadrado({ Nome = nome, Icone3D = icone, Cor = cor, Ordem = ordem, Ao = ao, Pai = pai })
	pecas.Botoes[nome] = b
	return b
end

-- Bolinha rosa de "tem coisa nova aqui".
function Hud.Alerta(nome: string, ligado: boolean)
	local b = pecas.Botoes[nome]
	if not b then
		return
	end
	local a = b:FindFirstChild("Alerta")
	if ligado and not a then
		a = Kit.Alerta(b, 3)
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
function Hud.Acao(nome: string, texto: string?, cor: Color3?, dica: string?, icone: string?)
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
		if pecas.Acao.Rotulo.Text ~= texto or pecas.CorAcao ~= cor then
			pecas.CorAcao = cor
			Kit.Vestir(pecas.Acao, texto or "", cor)
		end
		for n, i in pecas.IconesAcao do
			i.Visible = n == icone
		end
		if icone and not pecas.IconesAcao[icone] then
			pecas.IconesAcao[icone] = Kit.Icone(icone, { Tam = UDim2.fromOffset(96, 96), Pos = UDim2.new(0, 8, 0.5, -8), Ancora = Vector2.new(0, 0.5), Z = 2, Pai = pecas.Acao })
		end
		pecas.Acao.Rotulo.Position = UDim2.new(0, if icone then 100 else 18, 0.07, 0)
		pecas.Acao.Rotulo.Size = UDim2.new(1, if icone then -120 else -36, 0.76, 0)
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
		local texto = Formatar.Dinheiro(math.floor(mostrado))
		pecas.Dinheiro.Text = texto
		for _, t in Kit.Saldos do
			t.Text = texto
		end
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
	pecas.CaixaRenda.Visible = d.Renda > 0
	pecas.Forca.Text = Formatar.Numero(d.Forca)
	local alcance = Formulas.Alcance(d.Vara, d.Forca)
	pecas.Alcance.Text = `{math.floor(alcance)} m`
	local prox = Hud.ProximaArea(alcance)
	if prox then
		pecas.Meta.Text = Formatar.Maiusculas(prox.Nome)
		pecas.MetaConta.Text = `{math.floor(alcance)} / {prox.Inicio} m`
		pecas.CorMeta.BackgroundColor3 = prox.Cor
		local antes = Areas.Lista[prox.Ordem - 1].Inicio
		pecas.BarraMeta(math.clamp((alcance - antes) / (prox.Inicio - antes), 0.02, 1), 0.3)
	else
		pecas.Meta.Text = "TODAS AS ÁREAS ALCANÇADAS"
		pecas.MetaConta.Text = `{math.floor(alcance)} m`
		pecas.BarraMeta(1)
	end
	local icone = if prox then prox.Icone else "cosmico"
	if pecas.IconeMeta ~= icone then
		pecas.IconeMeta = icone
		pecas.CaixaMeta:ClearAllChildren()
		Kit.Icone(icone, { Tam = UDim2.fromScale(1, 1), Z = 3, Pai = pecas.CaixaMeta })
	end
end

local function chips()
	local id = workspace:GetAttribute("Clima")
	local clima = id and Climas.PorId[id]
	local falta = (workspace:GetAttribute("ClimaFim") or 0) - workspace:GetServerTimeNow()
	local ha = clima ~= nil and falta > 0
	pecas.ChipClima.Visible = ha
	if ha then
		if pecas.ClimaVisto ~= id then
			pecas.ClimaVisto = id
			pecas.ChipClima:ClearAllChildren()
			local _, t = Kit.Pilula({ Nome = "Clima", Icone3D = clima.Icone, Cor = clima.Cor:Lerp(Color3.new(1, 1, 1), 0.2), Tam = UDim2.fromScale(1, 0) + UDim2.fromOffset(0, 36), Max = 20, Pai = pecas.ChipClima })
			pecas.TextoClima = t
		end
		pecas.TextoClima.Text = `{clima.Nome} {Formatar.Tempo(falta)}`
	end
	local s = (Estado.Dados.SorteAte or 0) - os.time()
	pecas.ChipSorte.Visible = s > 0
	if s > 0 then
		pecas.TextoSorte.Text = `Sorte 2x {Formatar.Tempo(s)}`
	end
end

-- Altura livre logo abaixo da barra da próxima área (os avisos de clima e sorte ficam ali no computador).
function Hud.Livre(): number
	return if not Kit.Celular and (pecas.ChipClima.Visible or pecas.ChipSorte.Visible) then 102 else 58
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
	-- números, no alto à esquerda
	local cx, valor = Kit.Pilula({ Nome = "Dinheiro", Texto = "$0", Icone3D = "dinheiro", Cor = Cor.Dinheiro, Tam = UDim2.fromOffset(232, 52), Pos = UDim2.fromOffset(16, 8), Canto = 16, Esp = 3, Max = 38, Pai = raiz })
	Novo("UIScale", { Parent = cx })
	pecas.CaixaDinheiro, pecas.Dinheiro = cx, valor
	pecas.CaixaRenda, pecas.Renda = Kit.Pilula({ Nome = "Renda", Cor = Cor.Dinheiro, CorTexto = Color3.fromRGB(214, 255, 206), Alinhar = "Meio", Tam = UDim2.fromOffset(122, 32), Pos = UDim2.fromOffset(256, 18), Max = 20, Pai = raiz })
	local _, f = Kit.Pilula({ Nome = "Forca", Icone3D = "halter", Cor = Cor.Laranja, Tam = UDim2.fromOffset(112, 36), Pos = UDim2.fromOffset(16, 70), Max = 24, Pai = raiz })
	pecas.Forca = f
	local _, a = Kit.Pilula({ Nome = "Alcance", Icone3D = "anzol", Cor = Cor.Ciano, Tam = UDim2.fromOffset(112, 36), Pos = UDim2.fromOffset(136, 70), Max = 24, Pai = raiz })
	pecas.Alcance = a

	-- quadrados do menu, à esquerda; viagens, à direita
	local function grade(nome: string, colunas: number, pos: UDim2, ancora: Vector2)
		return Novo("Frame", { Name = nome, Size = UDim2.fromOffset(colunas * 86, 340), AnchorPoint = ancora, Position = pos, BackgroundTransparency = 1, Parent = raiz }, {
			Novo("UIGridLayout", { CellSize = UDim2.fromOffset(74, 74), CellPadding = UDim2.fromOffset(12, 13), SortOrder = Enum.SortOrder.LayoutOrder, FillDirectionMaxCells = colunas, HorizontalAlignment = if ancora.X == 0 then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Right }),
		})
	end
	pecas.Menu = grade("Menu", 2, UDim2.fromOffset(18, 124), Vector2.new(0, 0))
	-- no computador o canto de cima à direita é da lista de jogadores do Roblox: os botões descem e os avisos vão para o meio
	pecas.Lado = grade("Lado", 1, if Kit.Celular then UDim2.new(1, -18, 0, 214) else UDim2.new(1, -18, 0.5, 40), Vector2.new(1, 0))
	local function abre(nome)
		return function()
			Kit.Alternar(nome)
		end
	end
	quadrado(pecas.Menu, 1, "vara", "Varas", Cor.Dinheiro, abre("Varas"))
	quadrado(pecas.Menu, 2, "livro", "Bestiário", Cor.Ciano, abre("Bestiario"))
	quadrado(pecas.Menu, 3, "mochila", "Mochila", Cor.Laranja, abre("Mochila"))
	quadrado(pecas.Menu, 4, "estrela", "Renascer", Cor.Rosa, abre("Renascer"))
	quadrado(pecas.Menu, 5, "presente", "Prêmios", Cor.Amarelo, abre("Premios"))
	quadrado(pecas.Menu, 6, "engrenagem", "Ajustes", Cor.Texto2, abre("Ajustes"))
	quadrado(pecas.Lado, 1, "praia", "Praia", Cor.Ciano, function()
		Hud.Ir("praia")
	end)
	quadrado(pecas.Lado, 2, "casa", "Base", Cor.Dinheiro, function()
		Hud.Ir("base")
	end)
	for _, p in Config.Passes do
		if p.Id > 0 then
			quadrado(pecas.Menu, 7, "diamante", "Passes", Cor.Roxo, abre("Passes"))
			break
		end
	end
	Estado.Quando({ "Criador" }, function()
		if Estado.Dados.Criador and not pecas.Botoes.Criador then
			quadrado(pecas.Menu, 8, "ferramenta", "Criador", Cor.Roxo, abre("Criador"))
		end
	end)

	-- próxima área, no alto: barra de borda branca com o emblema saindo pelo canto
	local barra, definir = Kit.Barra({ Nome = "BarraMeta", Tam = UDim2.fromOffset(420, 36), Pos = UDim2.new(0.5, 14, 0, 8), Ancora = Vector2.new(0.5, 0), Cor = Cor.Azul, Borda = Color3.new(1, 1, 1), Esp = 3, Canto = 13, Pai = raiz })
	Kit.Brilho(barra, Cor.Ciano, 13, 3, 0.8)
	pecas.BarraMeta = definir
	pecas.CorMeta = barra.Cheio
	pecas.Meta = Kit.Texto({ Nome = "Meta", Texto = "", Max = 22, Esp = 2.5, Alinhar = "Esq", Tam = UDim2.new(1, -168, 0.86, 0), Pos = UDim2.new(0, 36, 0.07, 0), Z = 2, Pai = barra })
	pecas.MetaConta = Kit.Texto({ Nome = "Conta", Texto = "", Max = 22, Esp = 2.5, Alinhar = "Dir", Tam = UDim2.new(0, 122, 0.86, 0), Pos = UDim2.new(1, -134, 0.07, 0), Z = 2, Pai = barra })
	pecas.CaixaMeta = Novo("Frame", { Name = "Emblema", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(62, 62), ZIndex = 3, Parent = barra })
	local lado = Enum.HorizontalAlignment.Right
	local topo = Novo("Frame", { Name = "Chips", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 8), Size = UDim2.fromOffset(250, 90), BackgroundTransparency = 1, Parent = raiz })
	if not Kit.Celular then
		lado = Enum.HorizontalAlignment.Center
		topo.AnchorPoint, topo.Position, topo.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 14, 0, 56), UDim2.fromOffset(460, 36)
	end
	Novo("UIListLayout", { Padding = UDim.new(0, 10), FillDirection = if Kit.Celular then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal, HorizontalAlignment = lado, SortOrder = Enum.SortOrder.LayoutOrder, Parent = topo })
	pecas.ChipClima = Novo("Frame", { Name = "ChipClima", BackgroundTransparency = 1, LayoutOrder = 1, Size = UDim2.fromOffset(250, 36), Visible = false, Parent = topo })
	pecas.ChipSorte, pecas.TextoSorte = Kit.Pilula({ Nome = "ChipSorte", Icone3D = "trevo", Cor = Cor.Dinheiro, Ordem = 2, Tam = UDim2.fromOffset(188, 36), Max = 20, Visivel = false, Pai = topo })

	pecas.IconesAcao = {}
	pecas.Acao = Kit.Botao({ Nome = "Acao", Texto = "", Cor = Cor.Verde, Tam = UDim2.fromOffset(380, 84), Pos = UDim2.new(0.5, 0, 1, -20), Ancora = Vector2.new(0.5, 1), Max = 38, EspTexto = 3, Canto = 24, Esp = 4, Beirada = 8, Luz = 1.2, Pai = raiz })
	pecas.Acao.Visible = false
	pecas.Acao.InputBegan:Connect(function(i)
		if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and Hud.AoApertar then
			Hud.AoApertar(i)
		end
	end)
	pecas.Dica = Kit.Texto({ Nome = "DicaAcao", Texto = "", Max = 22, Esp = 2.5, Tam = UDim2.fromOffset(620, 28), Pos = UDim2.new(0.5, 0, 1, -114), Ancora = Vector2.new(0.5, 1), Pai = raiz })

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
