--!nonstrict
-- O que você vê quando OUTRO jogador pesca, é roubado ou leva um tapa.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Config = require(C.Config)
local ConstrutorAnimal = require(C.ConstrutorAnimal)
local Raridades = require(C.Raridades)
local Rede = require(C.Rede)
local Avisos = require(script.Parent.Avisos)
local Estado = require(script.Parent.Estado)
local Fx = require(script.Parent.Fx)
local Kit = require(script.Parent.Kit)
local Revelar = require(script.Parent.Revelar)
local Sons = require(script.Parent.Sons)

local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local Vizinhos = {}

-- Mini versão da pescaria: o animal salta da água, gira sobre a cabeça do pescador e some.
local function pesca(d)
	local jogador = Players:GetPlayerByUserId(d.Quem)
	local char = jogador and jogador.Character
	local raiz = char and char:FindFirstChild("HumanoidRootPart")
	local a = Animais.PorId[d.Animal]
	if not raiz or not a or Revelar.Ativa or (raiz.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 260 then
		return
	end
	local rar = Raridades.PorId[a.Raridade]
	local cor = Raridades.CorTexto(rar.Id)
	local tam = 2.4 + rar.Ordem * 0.28
	local m = ConstrutorAnimal.Criar(a.Id, d.Mutacao, { Escala = tam / ConstrutorAnimal.RaioBase(a.Id), SemParticulas = true, Detalhe = 1 })
	local de = V3(raiz.Position.X, Config.NivelAgua, Config.LinhaVermelhaZ - 9)
	Fx.Respingo(de, 1.2 + rar.Ordem * 0.12)
	if rar.Ordem >= 3 then
		Fx.Anel(de + V3(0, 0.3, 0), 1, 6 + rar.Ordem * 2, 0.8, cor, { Larg = 0.8 })
	end
	m.Parent = Fx.Pasta
	-- nome em cima
	local g = Kit.Novo("BillboardGui", { Size = UDim2.fromScale(11, 3.2), StudsOffsetWorldSpace = V3(0, m:GetAttribute("Topo") + 2, 0), MaxDistance = 200, DistanceLowerLimit = 30, LightInfluence = 0, Parent = m.PrimaryPart })
	Kit.Texto({ Texto = a.Nome, Max = 60, Tam = UDim2.fromScale(1, 0.56), Pai = g })
	Kit.Texto({ Texto = rar.Nome, Cor = cor, Max = 50, Tam = UDim2.fromScale(1, 0.42), Pos = UDim2.fromScale(0, 0.57), Pai = g })
	local inicio = os.clock()
	local passo
	passo = RunService.RenderStepped:Connect(function()
		local t = os.clock() - inicio
		if t > 3.2 or not raiz.Parent then
			passo:Disconnect()
			m:Destroy()
			return
		end
		local cima = raiz.Position + V3(0, 5.5 + m:GetAttribute("Chao"), 0)
		if t < 0.7 then
			local s = t / 0.7
			m.PrimaryPart.CFrame = CF(de:Lerp(cima, s) + V3(0, 28 * s * (1 - s), 0)) * ANG(0, math.pi, 0) * ANG(-s * math.pi * 2, 0, 0)
		else
			m.PrimaryPart.CFrame = CF(cima + V3(0, math.sin(t * 3) * 0.3, 0)) * ANG(0, math.pi + (t - 0.7) * 2.4, 0)
		end
	end)
end

-- Ladrão à vista: contorno vermelho no bandido até resolver.
local function alarme(d)
	Avisos.Mostrar(`{d.Nome} está levando seu animal: {Animais.PorId[d.Animal].Nome}!`, "erro")
	for i = 0, 3 do
		task.delay(i * 0.22, Sons.Tocar, "alarme", { Tom = if i % 2 == 0 then 1 else 1.3 })
	end
	local ladrao = Players:GetPlayerByUserId(d.Ladrao)
	local char = ladrao and ladrao.Character
	if not char then
		return
	end
	local h = Kit.Novo("Highlight", { Name = "Ladrao", FillColor = Color3.fromRGB(255, 40, 40), FillTransparency = 0.55, OutlineColor = Color3.new(1, 1, 1), Adornee = char, Parent = char })
	task.spawn(function()
		local fim = os.clock() + 75
		while h.Parent and os.clock() < fim and ladrao:GetAttribute("Carregando") do
			task.wait(0.3)
		end
		h:Destroy()
	end)
end

local function tapa(d)
	local jogador = Players:GetPlayerByUserId(d.Quem)
	local raiz = jogador and jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
	if raiz then
		Fx.Pedacos(raiz.Position + V3(0, 2, 0), 12, 7, 0.8, { "#FFE27A", "#FFFFFF" }, { Forma = "bloco", Mat = Enum.Material.Neon })
		Fx.Anel(raiz.Position, 1, 8, 0.5, "#FFE27A")
		Sons.Tocar("estouro", { Em = raiz })
	end
end

local function renasceu(d)
	local jogador = Players:GetPlayerByUserId(d.Quem)
	local raiz = jogador and jogador.Character and jogador.Character:FindFirstChild("HumanoidRootPart")
	if raiz then
		for i = 0, 4 do
			Fx.Anel(raiz.Position + V3(0, i * 2 - 2, 0), 2, 9 + i * 2, 1 + i * 0.15, Color3.fromHSV(i / 5, 0.55, 1), { Sobe = 5 })
		end
		Fx.Pedacos(raiz.Position, 26, 14, 0.9, { "#FF7AD9", "#7AF0FF", "#FFE27A", "#FFFFFF" }, { Forma = "bloco", Mat = Enum.Material.Neon, Tempo = 1.4 })
		Sons.Tocar("vitoria", { Em = if jogador == Players.LocalPlayer then nil else raiz })
	end
	if jogador ~= Players.LocalPlayer then
		Avisos.Mostrar(`{d.Nome} renasceu pela {d.Vezes}ª vez!`, "sorte")
	end
end

function Vizinhos.Iniciar()
	Rede.Ouvir("PescaDeOutro", function(d)
		if Estado.Pronto then
			pesca(d)
		end
	end)
	Rede.Ouvir("Alarme", alarme)
	Rede.Ouvir("Tapa", tapa)
	Rede.Ouvir("Renasceu", renasceu)
end

return Vizinhos
