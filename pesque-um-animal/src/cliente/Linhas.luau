--!nonstrict
--[[
	Varas, linhas e boias de TODOS os jogadores. O servidor só publica atributos no Player
	(Vara, Fase, Isca, Voo); cada cliente desenha tudo localmente, bem suave.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(C.Config)
local ConstrutorVara = require(C.ConstrutorVara)
local Peca = require(C.Peca)
local Varas = require(C.Varas)
local Fx = require(script.Parent.Fx)
local Sons = require(script.Parent.Sons)

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local Linhas = {}
local estados: { [Player]: any } = {}
local eu = Players.LocalPlayer

local function criarBoia()
	local m, raiz = Peca.Modelo("Boia", CF(0, -300, 0), Fx.Pasta)
	local function por(forma, tam, cf, cor, o)
		o = o or {}
		o.Pai = m
		o.Solda = raiz
		return Peca.Nova(forma, tam, cf, cor, o)
	end
	por("elip", V3(1.9, 1.9, 1.9), CF(0, 0.1, 0), "#F2503F")
	por("elip", V3(2, 1.2, 2), CF(0, -0.42, 0), "#FFFFFF")
	por("cil", V3(1.98, 0.2, 1.98), CF(0, 0.02, 0), "#3A2414")
	por("cil", V3(0.28, 1.1, 0.28), CF(0, 1.4, 0), "#FFE27A")
	por("bola", V3(0.5, 0.5, 0.5), CF(0, 2, 0), "#F2503F")
	local topo = Instance.new("Attachment")
	topo.Name = "Topo"
	topo.Position = V3(0, 2.1, 0)
	topo.Parent = raiz
	return m, raiz, topo
end

local function largarVara(e)
	if e.Vara then
		e.Vara:Destroy()
		e.Vara, e.Solda, e.Ponta = nil, nil, nil
	end
end

local function montarVara(e)
	largarVara(e)
	local char = e.Jogador.Character
	local id = e.Jogador:GetAttribute("Vara")
	if not char or not id or not Varas.PorId[id] then
		return
	end
	local mao = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
	local tronco = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not mao or not tronco then
		return
	end
	local vara = ConstrutorVara.Criar(id)
	local solda = Instance.new("Weld")
	solda.Name = "Punho"
	solda.Part1 = vara.PrimaryPart
	solda.Parent = vara.PrimaryPart
	e.Vara, e.Solda, e.Mao, e.Tronco, e.R6 = vara, solda, mao, tronco, mao.Name == "Right Arm"
	e.Ponta = vara.PrimaryPart:FindFirstChild("Ponta")
	e.NaMao = nil
	vara.Parent = char
end

-- Na praia a vara fica na mão; no resto da fazenda, nas costas.
local function posicionarVara(e, naMao: boolean)
	if not e.Solda or e.NaMao == naMao then
		return
	end
	e.NaMao = naMao
	if naMao then
		e.Solda.Part0 = e.Mao
		e.Solda.C0 = (if e.R6 then CF(0, -0.95, -0.1) else CF(0, -0.15, -0.1)) * ANG(rad(-118), 0, 0)
	else
		e.Solda.Part0 = e.Tronco
		e.Solda.C0 = CF(-0.9, -1.2, 0.85) * ANG(0, 0, rad(-27)) * ANG(rad(4), 0, 0) * CF(0, -1.2, 0)
	end
end

local function criar(jogador: Player)
	if estados[jogador] then
		return
	end
	local boia, raizBoia, topo = criarBoia()
	local fio = Instance.new("Beam")
	fio.Name = "Fio"
	fio.Width0, fio.Width1 = 0.07, 0.07
	fio.Color = ColorSequence.new(Color3.fromRGB(245, 250, 255))
	fio.Transparency = NumberSequence.new(0.15)
	fio.LightEmission = 0.3
	fio.FaceCamera = true
	fio.Segments = 16
	fio.Enabled = false
	fio.Attachment1 = topo
	fio.Parent = boia
	local e = { Jogador = jogador, Boia = raizBoia, Modelo = boia, Topo = topo, Fio = fio, Conexoes = {} }
	estados[jogador] = e
	local function ligar(sinal, fn)
		table.insert(e.Conexoes, sinal:Connect(fn))
	end
	ligar(jogador.CharacterAdded, function(char)
		char:WaitForChild("HumanoidRootPart", 10)
		char:WaitForChild(if char:FindFirstChild("Torso") then "Right Arm" else "RightHand", 10)
		montarVara(e)
	end)
	ligar(jogador.CharacterAppearanceLoaded, function()
		montarVara(e) -- a roupa nova pode trocar as mãos
	end)
	ligar(jogador:GetAttributeChangedSignal("Vara"), function()
		montarVara(e)
	end)
	ligar(jogador:GetAttributeChangedSignal("Fase"), function()
		local fase = jogador:GetAttribute("Fase")
		if fase == "voo" then
			e.Lance = os.clock()
			e.Ate = jogador:GetAttribute("Isca")
			e.Dura = jogador:GetAttribute("Voo") or 1
			e.De = nil
			e.Caiu = false
		elseif fase == "mordeu" then
			e.Mordeu = os.clock()
		elseif fase == "puxando" then
			e.Volta = os.clock()
			e.PosVolta = e.Boia.Position
		end
		e.Fase = fase
	end)
	if jogador.Character then
		task.spawn(montarVara, e)
	end
end

local function remover(jogador: Player)
	local e = estados[jogador]
	if e then
		estados[jogador] = nil
		for _, c in e.Conexoes do
			c:Disconnect()
		end
		largarVara(e)
		e.Modelo:Destroy()
	end
end

-- Onde está a boia agora (nil se a linha não está na água).
function Linhas.Boia(jogador: Player): Vector3?
	local e = estados[jogador]
	return if e and e.Visivel then e.Boia.Position else nil
end
function Linhas.Caiu(jogador: Player): boolean
	local e = estados[jogador]
	return e ~= nil and e.Caiu == true
end
function Linhas.Fase(jogador: Player): string?
	local e = estados[jogador]
	return e and e.Fase
end
-- segundos desde o começo do lance (para a pose do arremesso)
function Linhas.DesdeLance(jogador: Player): number
	local e = estados[jogador]
	return if e and e.Lance then os.clock() - e.Lance else math.huge
end
function Linhas.NaMao(jogador: Player): boolean
	local e = estados[jogador]
	return e ~= nil and e.NaMao == true
end

local ATRASO = 0.18 -- a boia só sai quando o braço chega na frente

local function passo()
	local agora = os.clock()
	local cam = workspace.CurrentCamera.CFrame.Position
	for jogador, e in estados do
		local char = jogador.Character
		local raiz = char and char:FindFirstChild("HumanoidRootPart")
		local fase = e.Fase
		if raiz then
			local ocupado = jogador:GetAttribute("Carregando") ~= nil or jogador:GetAttribute("Treinando") ~= nil
			posicionarVara(e, fase ~= nil or (raiz.Position.Z < Config.PraiaFimZ + 5 and not ocupado))
		end
		local ver = false
		if fase and e.Ate and raiz and e.Ponta then
			local ponta = e.Ponta.WorldPosition
			local meu = jogador == eu
			if fase == "puxando" then
				local s = math.clamp((agora - (e.Volta or agora)) / 0.45, 0, 1)
				local de = e.PosVolta or e.Ate
				e.Boia.CFrame = CF(de:Lerp(ponta, s * s) + V3(0, math.sin(s * math.pi) * 14, 0))
				ver = s < 1
			else
				local t = agora - (e.Lance or agora) - ATRASO
				if t < 0 then
					e.Boia.CFrame = CF(ponta - V3(0, 1.5, 0))
					ver = true
				else
					e.De = e.De or ponta
					local s = math.clamp(t / math.max(e.Dura - ATRASO, 0.2), 0, 1)
					if s < 1 then
						local d = (e.Ate - e.De).Magnitude
						local alto = math.min(6 + d * 0.14, 95)
						local p = e.De:Lerp(e.Ate, s) + V3(0, 4 * alto * s * (1 - s), 0)
						e.Boia.CFrame = CF(p) * ANG(s * 14, 0, 0)
					else
						if not e.Caiu then
							e.Caiu = true
							if (e.Ate - cam).Magnitude < 260 then
								Fx.Respingo(e.Ate, 1.3)
								Sons.Tocar("agua", { Em = e.Boia, Vol = if meu then 1 else 0.6 })
							end
						end
						local y = math.sin(agora * 2.4) * 0.18
						if fase == "mordeu" then
							y = -1.1 + math.sin(agora * 26) * 0.5
						end
						e.Boia.CFrame = CF(e.Ate + V3(0, y + 0.3, 0)) * ANG(math.sin(agora * 1.7) * 0.12, 0, math.cos(agora * 2.1) * 0.12)
					end
					ver = true
				end
			end
			-- a linha: esticada quando puxa, com barriga quando espera
			local comp = (e.Boia.Position - ponta).Magnitude
			local folga = if fase == "mordeu" or fase == "puxando" then 0 else math.min(comp * 0.12, 26)
			e.Fio.Attachment0 = e.Ponta
			e.Fio.CurveSize0 = folga
			e.Fio.CurveSize1 = -folga
			e.Ponta.WorldCFrame = CFrame.lookAt(ponta, ponta - V3(0, 1, 0), V3(0, 0, 1)) * ANG(0, rad(90), 0)
			e.Topo.WorldCFrame = CFrame.lookAt(e.Topo.WorldPosition, e.Topo.WorldPosition - V3(0, 1, 0), V3(0, 0, 1)) * ANG(0, rad(90), 0)
		end
		if ver ~= e.Visivel then
			e.Visivel = ver
			e.Fio.Enabled = ver
			if not ver then
				e.Boia.CFrame = CF(0, -300, 0)
			end
		end
	end
end

function Linhas.Iniciar()
	for _, j in Players:GetPlayers() do
		criar(j)
	end
	Players.PlayerAdded:Connect(criar)
	Players.PlayerRemoving:Connect(remover)
	RunService.RenderStepped:Connect(passo)
end

return Linhas
