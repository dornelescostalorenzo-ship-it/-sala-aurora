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
local Formulas = require(C.Formulas)
local Peca = require(C.Peca)
local Raridades = require(C.Raridades)
local Rede = require(C.Rede)
local Ambiente = require(script.Parent.Ambiente)
local Avisos = require(script.Parent.Avisos)
local Camera = require(script.Parent.Camera)
local Corpo = require(script.Parent.Corpo)
local Estado = require(script.Parent.Estado)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Linhas = require(script.Parent.Linhas)
local Revelar = require(script.Parent.Revelar)
local Sons = require(script.Parent.Sons)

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
		local b0 = math.clamp(barraDaDistancia(alcance, a.Inicio), 0, 1)
		local b1 = math.clamp(barraDaDistancia(alcance, a.Fim), 0, 1)
		if b1 > b0 then
			local f = Novo("Frame", { Name = a.Id, Position = UDim2.fromScale(b0, 0), Size = UDim2.fromScale(b1 - b0, 1), BackgroundColor3 = a.Cor, BorderSizePixel = 0, Parent = ui.Faixas }, { Novo("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(190, 190, 205)), Rotation = 90 }) })
			if b1 - b0 > 0.1 then
				Kit.Texto({ Texto = a.Icone, Max = 26, Borda = false, Tam = UDim2.fromScale(1, 0.8), Pos = UDim2.fromScale(0, 0.1), Pai = f })
			end
		end
	end
	local prox = Hud.ProximaArea(alcance)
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
	local function por(tam, cf)
		Peca.Nova("elip", tam, cf, "#0B2233", { Transp = 0.45, Pai = m, Solda = raiz })
	end
	por(V3(2.6, 0.3, 6.4), CF())
	por(V3(3.4, 0.3, 1.6), CF(0, 0, -0.6))
	por(V3(2.6, 0.3, 1.4), CF(0, 0, 3.6))
	local inicio = os.clock()
	local passo
	passo = RunService.RenderStepped:Connect(function()
		if not m.Parent then
			passo:Disconnect()
			return
		end
		local t = os.clock() - inicio
		local r = math.max(1.2, 13 - t * 3)
		local a = t * 1.7
		raiz.CFrame = CF(pos + V3(math.sin(a) * r, -0.9, math.cos(a) * r)) * ANG(0, a - math.pi / 2, math.sin(t * 8) * 0.05)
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
	local ok, r = Rede.Pedir("Lancar", barra)
	if not ok then
		Avisos.Mostrar(r, "erro")
		terminar(true)
		return
	end
	local meu = { Id = r.Id, Distancia = r.Distancia, Area = r.Area, Fim = os.clock() + r.Voo }
	lance = meu
	fase("voando")
	ui.Espera.Texto.Text = ""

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
		local d = Config.LinhaVermelhaZ - b.Z
		local a = Areas.NaDistancia(math.max(d, 0))
		if a.Id ~= areaVista then
			areaVista = a.Id
			Ambiente.Area(a.Id)
			Avisos.Area(a)
		end
		if Linhas.Caiu(eu) then
			return CFrame.lookAt(b * V3(1, 0, 1) + V3(4.5, Config.NivelAgua + 7, 15), b * V3(1, 0, 1) + V3(0, Config.NivelAgua + 1.5, 0))
		end
		return CFrame.lookAt(b + V3(3, 6 + d * 0.012, 19), b + V3(0, -1, -8))
	end, 6.5, 74)

	task.wait(r.Voo)
	if lance ~= meu or Pescaria.Fase ~= "voando" then
		return
	end
	fase("esperando")
	ui.Espera.Texto.Text = `{math.floor(r.Distancia)} m · esperando morder...`
	Camera.Campo(66, 0.6)
	meu.Sombra = criarSombra(V3(r.X, Config.NivelAgua, Config.LinhaVermelhaZ - r.Distancia))
end

local function mordeu(d)
	if not lance or d.Id ~= lance.Id or (Pescaria.Fase ~= "esperando" and Pescaria.Fase ~= "voando") then
		return
	end
	fase("mordeu")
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
	ui.Anel.UIStroke.Color = Cor.Roxo
	ui.Anel.UIStroke.Transparency = 0
	Kit.Anima(ui.Anel, Config.JanelaPerfeita, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Linear)
	Kit.Vestir(ui.BotaoPuxar, "PERFEITO!", Cor.Roxo)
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
		b.BackgroundColor3 = if Pescaria.Auto then Cor.Verde else Cor.Cinza
		b.Nome.Text = if Pescaria.Auto then "Parar" else "Auto"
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
	ui.Mira = Novo("Frame", { Name = "Mira", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -128), Size = UDim2.fromOffset(640, 150), BackgroundTransparency = 1, Visible = false, Parent = Kit.Topo })
	ui.Metros = Kit.Texto({ Nome = "Metros", Texto = "", Max = 44, Esp = 4, Tam = UDim2.new(1, 0, 0, 54), Pai = ui.Mira })
	local caixa = Kit.Caixa({ Nome = "Barra", Tam = UDim2.new(1, 0, 0, 52), Pos = UDim2.fromOffset(0, 58), Cor = Cor.Noite, Canto = 18, Esp = 5, Pai = ui.Mira })
	ui.Faixas = Novo("CanvasGroup", { Name = "Faixas", Size = UDim2.new(1, -12, 1, -12), Position = UDim2.fromOffset(6, 6), BackgroundTransparency = 1, Parent = caixa }, { Kit.Canto(12) })
	ui.Marca = Kit.Caixa({ Nome = "Marca", Tam = UDim2.new(0, 14, 1, 22), Pos = UDim2.fromScale(0, 0.5), Ancora = Vector2.new(0.5, 0.5), Cor = Cor.Branco, Canto = 7, Esp = 4, Z = 3, Pai = caixa })
	ui.Proxima = Kit.Texto({ Nome = "Proxima", Texto = "", Max = 21, Tam = UDim2.new(1, 0, 0, 28), Pos = UDim2.fromOffset(0, 118), Pai = ui.Mira })

	-- espera
	ui.Espera = Novo("Frame", { Name = "Espera", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.fromOffset(460, 110), BackgroundTransparency = 1, Visible = false, Parent = Kit.Topo })
	Kit.Texto({ Texto = "", Max = 28, Tam = UDim2.new(1, 0, 0, 40), Pai = ui.Espera })
	Kit.Botao({ Nome = "Recolher", Texto = "Recolher a linha", Cor = Cor.Cinza, Tam = UDim2.fromOffset(240, 54), Pos = UDim2.new(0.5, 0, 1, 0), Ancora = Vector2.new(0.5, 1), Max = 24, Pai = ui.Espera, Ao = function()
		if Pescaria.Auto then
			Pescaria.AlternarAuto()
		else
			Pescaria.Cancelar()
		end
	end })

	-- puxar: a tela inteira é botão
	ui.Puxar = Novo("TextButton", { Name = "Puxar", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false, Parent = Kit.Topo })
	local bt = Kit.Botao({ Nome = "BotaoPuxar", Texto = "PUXAR!", Cor = Cor.Verde, Tam = UDim2.fromOffset(220, 220), Pos = UDim2.new(0.5, 0, 1, -34), Ancora = Vector2.new(0.5, 1), Canto = 110, Max = 46, Esp = 6, Pai = ui.Puxar })
	bt.Brilho:Destroy()
	ui.BotaoPuxar = bt
	ui.Anel = Novo("Frame", { Name = "Anel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.7, 1.7), BackgroundTransparency = 1, Parent = bt }, { Kit.Redondo(), Novo("UIStroke", { Thickness = 9, Color = Cor.Roxo }) })
	ui.Puxar.MouseButton1Down:Connect(puxar)
	bt.MouseButton1Down:Connect(puxar)

	-- botão da pesca automática: um no painel normal, outro durante a pescaria
	local function auto(pai, pos)
		local b = Kit.Botao({ Nome = "Auto", Icone = "🤖", Cor = Cor.Cinza, Tam = UDim2.fromOffset(78, 78), Pos = pos, Ancora = Vector2.new(0, 1), Max = 36, Canto = 18, Z = 5, Pai = pai, Ao = Pescaria.AlternarAuto })
		b.Rotulo.Size = UDim2.fromScale(0.8, 0.56)
		b.Rotulo.Position = UDim2.fromScale(0.1, 0.08)
		Kit.Texto({ Nome = "Nome", Texto = "Auto", Max = 18, Esp = 2, Tam = UDim2.new(1, 0, 0.3, 0), Pos = UDim2.fromScale(0, 0.66), Z = 5, Pai = b })
		return b
	end
	ui.AutoHud = auto(Kit.Principal, UDim2.new(0.5, 194, 1, -21))
	ui.Auto = auto(Kit.Topo, UDim2.new(0.5, 250, 1, -21))
	ui.AutoHud.Visible = false
	ui.Auto.Visible = false
end

local function ehAcao(i: InputObject): boolean
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.KeyCode == Enum.KeyCode.F or i.KeyCode == Enum.KeyCode.ButtonR2
end

function Pescaria.Iniciar()
	montar()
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
