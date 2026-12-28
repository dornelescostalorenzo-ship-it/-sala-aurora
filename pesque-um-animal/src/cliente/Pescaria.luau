--!nonstrict
--[[
	A pescaria vista pelo jogador: segurar → barra de força → soltar → a câmera segue a isca pelas
	áreas → morde → puxar → Revelar (escada, cinemática e ficha). O servidor decide tudo que importa.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Areas = require(C.Areas)
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Peca = require(C.Peca)
local Raridades = require(C.Raridades)
local Rede = require(C.Rede)
local Varas = require(C.Varas)
local Ambiente = require(script.Parent.Ambiente)
local Avisos = require(script.Parent.Avisos)
local Camera = require(script.Parent.Camera)
local Cenario = require(script.Parent.Cenario)
local Corpo = require(script.Parent.Corpo)
local Escada = require(script.Parent.Escada)
local Estado = require(script.Parent.Estado)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Linhas = require(script.Parent.Linhas)
local Ondas = require(script.Parent.Ondas)
local Revelar = require(script.Parent.Revelar)
local Sons = require(script.Parent.Sons)
local Voo = require(script.Parent.Voo)

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local Novo, Cor = Kit.Novo, Kit.Cor
local eu = Players.LocalPlayer

-- fases: livre → mirando → lancando → voando → esperando → mordeu → puxando → revelando → livre
local Pescaria = { Fase = "livre", Auto = false }
local ui: any = {}
local lance: any = nil
local mirandoDesde = 0
local ultimaBarra = 1

-- BARRA DE FORÇA --------------------------------------------------------------------------------
local function barraDaDistancia(alcance: number, d: number): number
	return (d / alcance - 0.35) / 0.65
end

local function pintarBarra(alcance: number)
	ui.Faixas:ClearAllChildren()
	for _, a in Areas.Lista do
		ui.Emblemas[a.Id].Visible = false
		local b0 = math.clamp(barraDaDistancia(alcance, a.Inicio), 0, 1)
		local b1 = math.clamp(barraDaDistancia(alcance, a.Fim), 0, 1)
		if b1 > b0 then
			Novo("Frame", { Name = a.Id, Position = UDim2.fromScale(b0, 0), Size = UDim2.fromScale(b1 - b0, 1), BackgroundColor3 = a.Cor, BorderSizePixel = 0, Parent = ui.Faixas }, { Novo("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 200)), Rotation = 90 }) })
			if b1 - b0 > 0.09 then
				ui.Emblemas[a.Id].Visible = true
				ui.Emblemas[a.Id].Position = UDim2.fromScale((b0 + b1) / 2, 0.5)
			end
		end
	end
	local d, prox = Estado.Dados, Hud.ProximaArea(alcance)
	ui.Vara.Text = `{Varas.PorId[d.Vara].Alcance} m`
	ui.Forca.Text = `x{Formatar.Numero(Formulas.FatorForca(d.Forca))}`
	ui.Total.Text = `{math.floor(alcance)} m`
	ui.Proxima.Text = if prox then `Treine ou troque de vara para chegar em {prox.Nome} ({prox.Inicio} m)` else "Você alcança o oceano inteiro!"
end

local function valorBarra(): number
	-- vai e volta; mais lento nas pontas, para dar para acertar o máximo
	return (1 - math.cos((os.clock() - mirandoDesde) * math.pi * 0.85)) / 2
end

-- CORPO DO JOGADOR --------------------------------------------------------------------------------
local function travar(sim: boolean)
	local raiz = Hud.Raiz()
	local hum = raiz and (raiz.Parent :: Instance):FindFirstChildOfClass("Humanoid")
	if not raiz or not hum then
		return
	end
	hum.AutoRotate = not sim
	hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, not sim)
	if sim then
		hum.WalkSpeed = 0
		raiz.AssemblyLinearVelocity = V3(0, raiz.AssemblyLinearVelocity.Y, 0)
		raiz.CFrame = CFrame.lookAt(raiz.Position, raiz.Position + V3(0, 0, -1))
	else
		hum.WalkSpeed = Config.VelocidadeAndar * (if eu:GetAttribute("Carregando") then Config.RouboVelocidade else 1)
	end
end

-- SOMBRA rondando a isca antes de morder ----------------------------------------------------------------
local function criarSombra(pos: Vector3)
	local m, raiz = Peca.Modelo("Sombra", CF(pos), Fx.Pasta)
	local function por(sx: number, sz: number, cf: CFrame)
		Peca.Nova("bloco", V3(sx, 0.08, sz), cf, "#06182A", { Transp = 0.35, Pai = m, Solda = raiz })
	end
	if Peca.Buscar and Peca.Buscar("peixe") then
		Peca.Nova("peixe", V3(6.2, 0.1, 10.6), CF(), "#06182A", { Transp = 0.3, Pai = m, Solda = raiz })
	else
		por(1.6, 6.6, CF())
		por(2.8, 4.6, CF(0, 0.01, -0.3))
		por(3.8, 2.4, CF(0, 0.02, -0.6))
		por(5.6, 0.9, CF(0, 0.01, -0.2)) -- nadadeiras
		por(0.9, 1.6, CF(0, 0, 3.8))
		por(1.1, 2.4, CF(0.8, 0.01, 4.9) * ANG(0, 0.6, 0))
		por(1.1, 2.4, CF(-0.8, 0.02, 4.9) * ANG(0, -0.6, 0))
	end
	local inicio = os.clock()
	local passo
	passo = RunService.RenderStepped:Connect(function()
		if not m.Parent then
			passo:Disconnect()
			return
		end
		local t = os.clock() - inicio
		local r = math.max(1.4, 15 - t * 4)
		local a = t * 1.7
		local x, z = pos.X + math.sin(a) * r, pos.Z + math.cos(a) * r
		raiz.CFrame = CF(x, Ondas.Altura(x, z) + 0.22, z) * ANG(0, a - math.pi / 2 + math.sin(t * 7) * 0.12, 0)
	end)
	return m
end

-- INTERFACE DA PESCA ---------------------------------------------------------------------------------------
local function fase(nova: string)
	Pescaria.Fase = nova
	ui.Mira.Visible = nova == "mirando"
	ui.Espera.Visible = nova == "voando" or nova == "esperando"
	ui.Puxar.Visible = nova == "mordeu"
	Hud.Visivel(nova == "livre" or nova == "mirando" or Pescaria.Auto)
	ui.AutoHud.Visible = not Pescaria.Auto and Pescaria.PodeAuto()
end

local function limparLance()
	if lance and lance.Sombra then
		lance.Sombra:Destroy()
	end
	lance = nil
	Voo.Esconder()
	Ondas.Calmar(nil)
	Cenario.Foco(nil)
end

local function terminar(rapido: boolean?)
	limparLance()
	Corpo.Mira = nil
	Ambiente.Area(nil)
	Camera.Soltar(if rapido then 0 else 0.55)
	travar(false)
	fase("livre")
end

-- FLUXO ------------------------------------------------------------------------------------------------------
local function puxar()
	if Pescaria.Fase ~= "mordeu" then
		return
	end
	fase("puxando")
	Sons.Tocar("lancar", { Tom = 0.8 })
	Camera.Tremer(0.6, 0.3)
	local meu = lance
	local ok, r = Rede.Pedir("Puxar")
	if not ok then
		Avisos.Mostrar(r, "erro")
		terminar()
		return
	end
	if meu.Sombra then
		meu.Sombra:Destroy()
	end
	Voo.Esconder()
	fase("revelando")
	if Raridades.PorId[Animais.PorId[r.Animal].Raridade].Ordem >= 5 then
		Hud.Visivel(false)
		Kit.Fechar(true)
	end
	Sons.Tocar("aguaGrande", { Vol = 0.6, Tom = 1.2 })
	Ambiente.Area(nil)
	local certo, erro = xpcall(Revelar.Tocar, debug.traceback, r, if Pescaria.Auto then 1.5 else nil)
	if not certo then
		warn("[Pescaria] " .. tostring(erro))
		Revelar.Ativa = false
	end
	if r.Vendido then
		Sons.Tocar("moeda")
	end
	terminar()
end
Pescaria.Puxar = puxar

local function lancar(barra: number)
	if Pescaria.Fase ~= "livre" and Pescaria.Fase ~= "mirando" then
		return
	end
	ultimaBarra = barra
	fase("lancando")
	travar(true)
	Corpo.Mira = nil
	Sons.Tocar("lancar")
	Voo.Soltar(barra)
	local ok, r = Rede.Pedir("Lancar", barra)
	if not ok then
		Avisos.Mostrar(r, "erro")
		terminar(true)
		return
	end
	local meu = { Id = r.Id, Distancia = r.Distancia, Area = r.Area, Fim = os.clock() + r.Voo }
	lance = meu
	Cenario.Foco(V3(r.X, 0, Config.LinhaVermelhaZ - r.Distancia)) -- o lugar da queda já vai sendo montado
	fase("voando")
	Escada.Aquecer(r.Area)
	local dados = Estado.Dados
	Voo.Comecar({ Distancia = r.Distancia, Voo = r.Voo, Barra = barra, Sorte = Formulas.Sorte(dados.Vara, dados.MultSorte or 1, dados.SorteAte or 0, workspace:GetAttribute("Clima")) })

	-- a câmera corre atrás da isca
	Camera.Tomar()
	local inicio = os.clock()
	local raiz = Hud.Raiz()
	local origem = if raiz then raiz.Position else V3(0, 3, 10)
	local areaVista = nil
	Camera.Seguir(function()
		local b = Linhas.Boia(eu)
		if not b or os.clock() - inicio < 0.3 then
			return CFrame.lookAt(origem + V3(5, 6, 14), origem + V3(0, 3, -12))
		end
		local agua = V3(b.X, Config.NivelAgua, b.Z)
		if Linhas.Caiu(eu) then
			return CFrame.lookAt(agua + V3(4.5, 8, 15), agua + V3(0, 1.5, 0))
		end
		local d = math.max(Config.LinhaVermelhaZ - b.Z, 0)
		local a = Areas.NaDistancia(d)
		if a ~= areaVista then
			if areaVista then -- atravessou um portal
				Fx.Anel(b, 2, 17, 0.55, a.Cor, { Giro = ANG(math.pi / 2, 0, 0), Larg = 1.2, N = 24 })
			end
			areaVista = a
			Ambiente.Area(a.Id)
		end
		Voo.Passo(math.min(d, r.Distancia), a)
		return CFrame.lookAt(b + V3(3, 6 + d * 0.012, 19), b + V3(0, -1, -8))
	end, 6.5, 74)
	Camera.Campo(96, 0.3)
	task.delay(0.35, function()
		if lance == meu and Pescaria.Fase == "voando" then
			Camera.Campo(78, 0.7)
		end
	end)

	task.wait(r.Voo)
	if lance ~= meu or Pescaria.Fase ~= "voando" then
		return
	end
	fase("esperando")
	Voo.Caiu(r.Distancia, Areas.PorId[r.Area])
	Camera.Campo(66, 0.6)
	local onde = V3(r.X, Config.NivelAgua, Config.LinhaVermelhaZ - r.Distancia)
	Ondas.Calmar(onde, 30)
	meu.Sombra = criarSombra(onde)
	task.spawn(function() -- reticências vivas
		local n = 0
		while lance == meu and Pescaria.Fase == "esperando" do
			ui.Espera.Texto.Text = "Esperando morder" .. string.rep(".", n % 4)
			n += 1
			task.wait(0.35)
		end
	end)
end

local function mordeu(d)
	if not lance or d.Id ~= lance.Id or (Pescaria.Fase ~= "esperando" and Pescaria.Fase ~= "voando") then
		return
	end
	fase("mordeu")
	Voo.Mordeu()
	Sons.Tocar("fisgou")
	Sons.Nota(12, 0.8)
	Camera.Tremer(0.35, 0.5)
	Camera.Campo(56, 0.25)
	local b = Linhas.Boia(eu)
	if b then
		Fx.Texto(b + V3(0, 3, 0), "!", Color3.fromRGB(255, 70, 60), { Larg = 5, Alt = 6, Sobe = 2.5, Tempo = 1.2 })
		Fx.Respingo(b * V3(1, 0, 1) + V3(0, Config.NivelAgua, 0), 1)
	end
	-- anel que fecha: puxou antes de fechar = PERFEITO
	ui.Anel.Size = UDim2.fromScale(1.7, 1.7)
	ui.Anel.UIStroke.Color = Cor.Rosa
	ui.Anel.UIStroke.Transparency = 0
	Kit.Anima(ui.Anel, Config.JanelaPerfeita, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Linear)
	Kit.Vestir(ui.BotaoPuxar, "PERFEITO!", Cor.Rosa)
	local meu = lance
	task.delay(Config.JanelaPerfeita, function()
		if lance == meu and Pescaria.Fase == "mordeu" then
			ui.Anel.UIStroke.Transparency = 1
			Kit.Vestir(ui.BotaoPuxar, "PUXAR!", Cor.Verde)
		end
	end)
	-- a pesca automática puxa sozinha
	if Pescaria.Auto then
		task.wait(0.25 + math.random() * 0.3)
		if lance == meu then
			puxar()
		end
	end
end

-- segurar / soltar (dedo = o toque que começou, para não confundir com o do direcional)
local dedo: InputObject? = nil
function Pescaria.Apertar(i: InputObject?)
	if Pescaria.Fase == "mordeu" then
		return puxar()
	end
	if Pescaria.Fase ~= "livre" or Pescaria.Auto or not Hud.NaPraia() or Camera.Ativa then
		return
	end
	if eu:GetAttribute("Carregando") then
		return Avisos.Mostrar("Suas mãos estão ocupadas com um animal!", "erro")
	end
	Kit.Fechar(true)
	dedo = i
	mirandoDesde = os.clock()
	fase("mirando")
	travar(true)
	pintarBarra(Formulas.Alcance(Estado.Dados.Vara, Estado.Dados.Forca))
	Sons.Tocar("peso", { Tom = 1.4 })
end

function Pescaria.Soltar()
	if Pescaria.Fase == "mirando" then
		lancar(valorBarra())
	end
end

function Pescaria.Cancelar()
	if Pescaria.Fase == "voando" or Pescaria.Fase == "esperando" or Pescaria.Fase == "mirando" then
		task.spawn(Rede.Pedir, "Cancelar")
		terminar()
	end
end

-- PESCA AUTOMÁTICA ------------------------------------------------------------------------------------------------
function Pescaria.PodeAuto(): boolean
	local d = Estado.Dados
	return (d.Renasc or 0) >= 1 or (d.Passes ~= nil and d.Passes.AutoPesca == true)
end

local function vestirAuto()
	for _, b in { ui.Auto, ui.AutoHud } do
		b.Rotulo.Text = if Pescaria.Auto then "PARAR" else "AUTO"
	end
	ui.Auto.Visible = Pescaria.Auto
	ui.AutoHud.Visible = not Pescaria.Auto and Pescaria.PodeAuto()
end

function Pescaria.AlternarAuto()
	if not Pescaria.Auto and not Pescaria.PodeAuto() then
		return Avisos.Mostrar("A pesca automática libera no 1º renascimento.", "info")
	end
	Pescaria.Auto = not Pescaria.Auto
	vestirAuto()
	if not Pescaria.Auto then
		if Pescaria.Fase == "esperando" or Pescaria.Fase == "voando" then
			Pescaria.Cancelar()
		end
		return
	end
	task.spawn(function()
		while Pescaria.Auto do
			-- com uma janela aberta, espera o jogador terminar de mexer
			if Pescaria.Fase == "livre" and not Camera.Ativa and not Kit.Aberta() then
				if not Hud.NaPraia() then
					Avisos.Mostrar("Vá até a praia para a pesca automática.", "info")
					Pescaria.Auto = false
					vestirAuto()
					break
				end
				lancar(ultimaBarra)
				if Pescaria.Fase == "livre" then
					-- o servidor recusou (mochila cheia, por exemplo): espera um pouco
					task.wait(2)
				end
			end
			task.wait(0.15)
		end
	end)
end

-- MONTAGEM -----------------------------------------------------------------------------------------------------------
local function montar()
	-- barra de força
	ui.Mira = Novo("Frame", { Name = "Mira", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -112), Size = UDim2.fromOffset(660, 196), BackgroundTransparency = 1, Visible = false, Parent = Kit.Topo })
	ui.Metros = Kit.Texto({ Nome = "Metros", Texto = "", Max = 54, Esp = 4.5, Tam = UDim2.new(1, 0, 0, 58), Pai = ui.Mira })
	local caixa = Kit.Caixa({ Nome = "Barra", Tam = UDim2.new(1, 0, 0, 54), Pos = UDim2.fromOffset(0, 62), Cor = Cor.Noite, Borda = Cor.Branco, Canto = 18, Esp = 4, Pai = ui.Mira })
	Kit.Brilho(caixa, Cor.Ciano, 18, 4, 1.2)
	ui.Faixas = Novo("CanvasGroup", { Name = "Faixas", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = caixa }, { Kit.Canto(18) })
	ui.Emblemas = {}
	for _, a in Areas.Lista do
		ui.Emblemas[a.Id] = Kit.Icone(a.Icone, { Tam = UDim2.fromOffset(56, 56), Ancora = Vector2.new(0.5, 0.5), Z = 2, Pai = caixa })
		ui.Emblemas[a.Id].Visible = false
	end
	ui.Marca = Kit.Caixa({ Nome = "Marca", Tam = UDim2.new(0, 14, 1, 24), Pos = UDim2.fromScale(0, 0.5), Ancora = Vector2.new(0.5, 0.5), Cor = Cor.Branco, Borda = Cor.Rosa, Canto = 7, Esp = 4, Z = 3, Pai = caixa })
	-- a conta do alcance: vara x força = metros
	local conta = Novo("Frame", { Name = "Conta", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38), Position = UDim2.fromOffset(0, 127), Parent = ui.Mira }, {
		Novo("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	for i, q in { { "Vara", "vara", Cor.Dinheiro, 134 }, { "Forca", "halter", Cor.Laranja, 134 }, { "Total", "anzol", Cor.Ciano, 146 } } do
		if i == 3 then
			Kit.Texto({ Nome = "Igual", Texto = "=", Max = 32, Tam = UDim2.fromOffset(22, 38), Ordem = 5, Pai = conta })
		end
		local _, t = Kit.Pilula({ Nome = q[1], Icone3D = q[2], Cor = q[3], Tam = UDim2.fromOffset(q[4], 36), Max = 24, Ordem = i * 2, Pai = conta })
		ui[q[1]] = t
	end
	ui.Proxima = Kit.Texto({ Nome = "Proxima", Texto = "", Max = 20, Esp = 2, Tam = UDim2.new(1, 0, 0, 26), Pos = UDim2.fromOffset(0, 170), Pai = ui.Mira })

	-- espera
	ui.Espera = Novo("Frame", { Name = "Espera", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.fromOffset(460, 110), BackgroundTransparency = 1, Visible = false, Parent = Kit.Topo })
	Kit.Texto({ Texto = "", Max = 28, Tam = UDim2.new(1, 0, 0, 40), Pai = ui.Espera })
	Kit.Botao({ Nome = "Recolher", Texto = "Recolher a linha", Cor = Cor.Roxo, Tam = UDim2.fromOffset(250, 54), Pos = UDim2.new(0.5, 0, 1, 0), Ancora = Vector2.new(0.5, 1), Max = 25, Pai = ui.Espera, Ao = function()
		if Pescaria.Auto then
			Pescaria.AlternarAuto()
		else
			Pescaria.Cancelar()
		end
	end })

	-- puxar: a tela inteira é botão
	ui.Puxar = Novo("TextButton", { Name = "Puxar", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false, Parent = Kit.Topo })
	local bt = Kit.Botao({ Nome = "BotaoPuxar", Texto = "PUXAR!", Cor = Cor.Verde, Tam = UDim2.fromOffset(220, 220), Pos = UDim2.new(0.5, 0, 1, -34), Ancora = Vector2.new(0.5, 1), Canto = 110, Max = 52, Esp = 6, EspTexto = 4, Beirada = 12, Luz = 1.4, Pai = ui.Puxar })
	ui.BotaoPuxar = bt
	ui.Anel = Novo("Frame", { Name = "Anel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.7, 1.7), BackgroundTransparency = 1, Parent = bt }, { Kit.Redondo(), Novo("UIStroke", { Thickness = 9, Color = Cor.Rosa }) })
	ui.Puxar.MouseButton1Down:Connect(puxar)
	bt.MouseButton1Down:Connect(puxar)

	-- botão da pesca automática: um no painel normal, outro durante a pescaria
	local function auto(pai, pos)
		return Kit.Quadrado({ Nome = "Auto", Icone3D = "robo", Cor = if pai == Kit.Topo then Cor.Rosa else Cor.Ciano, Lado = 78, Pos = pos, Ancora = Vector2.new(0, 1), Z = 5, Pai = pai, Ao = Pescaria.AlternarAuto })
	end
	ui.AutoHud = auto(Kit.Principal, UDim2.new(0.5, 208, 1, -22))
	ui.Auto = auto(Kit.Topo, UDim2.new(0.5, 250, 1, -22))
	ui.AutoHud.Visible = false
	ui.Auto.Visible = false
end

local function ehAcao(i: InputObject): boolean
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.KeyCode == Enum.KeyCode.F or i.KeyCode == Enum.KeyCode.ButtonR2
end

function Pescaria.Iniciar()
	montar()
	Voo.Iniciar()
	Rede.Ouvir("Mordeu", mordeu)
	Rede.Ouvir("Escapou", function(d)
		if lance and d.Id == lance.Id then
			Avisos.Mostrar("Escapou! Toque assim que aparecer o !", "erro")
			terminar()
		end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if ehAcao(i) or (i.UserInputType == Enum.UserInputType.Touch and i == dedo) then
			Pescaria.Soltar()
		end
	end)
	RunService.RenderStepped:Connect(function()
		if Pescaria.Fase == "mirando" then
			local v = valorBarra()
			Corpo.Mira = v
			ui.Marca.Position = UDim2.fromScale(v, 0.5)
			local d = Formulas.Distancia(Formulas.Alcance(Estado.Dados.Vara, Estado.Dados.Forca), v)
			local a = Areas.NaDistancia(d)
			ui.Metros.Text = `{math.floor(d)} m · {a.Nome}`
			ui.Metros.TextColor3 = a.Cor:Lerp(Color3.new(1, 1, 1), 0.45)
			if not Hud.Raiz() then
				terminar(true)
			end
		end
	end)
	-- morreu ou renasceu no meio: volta tudo ao normal
	eu.CharacterAdded:Connect(function()
		if Pescaria.Fase ~= "livre" and Pescaria.Fase ~= "revelando" then
			terminar(true)
		end
	end)
	Estado.Quando({ "Renasc", "Passes" }, function()
		ui.AutoHud.Visible = not Pescaria.Auto and Pescaria.PodeAuto()
	end)
end

Pescaria.EhAcao = ehAcao
return Pescaria
