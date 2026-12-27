--!nonstrict
--[[
	Poses dos braços (segurar vara, arremessar, levantar peso, carregar animal).
	Mexe no Transform das juntas depois da animação padrão, então não precisa de Animation nem de upload.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local ConstrutorAnimal = require(C.ConstrutorAnimal)
local ConstrutorTreino = require(C.ConstrutorTreino)
local Animador = require(script.Parent.Animador)
local Fx = require(script.Parent.Fx)
local Linhas = require(script.Parent.Linhas)

local V3, CF, ANG, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
local Corpo = {}
local estados: { [Player]: any } = {}
local eu = Players.LocalPlayer

-- quanto o jogador local está puxando o braço para trás (0..1), nil = não está mirando
Corpo.Mira = nil :: number?
-- impulso visual de cada toque no treino
local impulso = 0
function Corpo.Toque()
	impulso = 1
end

local function juntas(e, char)
	if e.Char == char and e.Dir and e.Dir.Parent then
		return
	end
	e.Char = char
	e.Dir, e.Esq = nil, nil
	for _, d in char:GetDescendants() do
		if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then
			if d.Name == "RightShoulder" or d.Name == "Right Shoulder" then
				e.Dir, e.R6 = d, d.Name == "Right Shoulder"
			elseif d.Name == "LeftShoulder" or d.Name == "Left Shoulder" then
				e.Esq = d
			end
		end
	end
end

-- graus: 0 = braço solto, 90 = para a frente, 180 = para cima; abre = afasta do corpo
local function braco(e, lado: string, graus: number, abre: number?)
	local j = e[lado]
	if not j then
		return
	end
	local s = if lado == "Dir" then 1 else -1
	if e.R6 then
		j.Transform = ANG(rad(abre or 0) * -s, 0, rad(graus) * s)
	else
		j.Transform = ANG(rad(graus), 0, 0) * ANG(0, 0, rad(abre or 0) * s)
	end
end

local function trocarCarga(e, chave: string?, criar)
	if e.Chave == chave then
		return
	end
	if e.Carga then
		e.Carga:Destroy()
		e.Carga, e.Anim = nil, nil
	end
	e.Chave = chave
	if chave then
		e.Carga, e.Anim = criar()
		e.Carga.Parent = Fx.Pasta
	end
end

local function passo(dt: number)
	local agora = os.clock()
	impulso = math.max(0, impulso - dt * 5)
	local cam = workspace.CurrentCamera.CFrame.Position
	for _, jogador in Players:GetPlayers() do
		local e = estados[jogador]
		if not e then
			e = { Fase = math.random() * 6 }
			estados[jogador] = e
		end
		local char = jogador.Character
		local raiz = char and char:FindFirstChild("HumanoidRootPart")
		if not raiz or (raiz.Position - cam).Magnitude > 420 then
			trocarCarga(e, nil)
			continue
		end
		juntas(e, char)
		local treino = jogador:GetAttribute("Treinando")
		local carregando = jogador:GetAttribute("Carregando")
		if treino then
			trocarCarga(e, "treino" .. treino, function()
				return ConstrutorTreino.Carga(treino, raiz.CFrame)
			end)
			-- sobe e desce; o jogador local acelera a cada toque
			local ritmo = agora * 3.2 + e.Fase
			local alto = 0.5 + 0.5 * math.sin(ritmo)
			if jogador == eu then
				alto = math.min(1, alto + impulso * 0.7)
			end
			local g = 116 + alto * 60
			braco(e, "Dir", g, 10 - alto * 6)
			braco(e, "Esq", g, 10 - alto * 6)
			-- a carga acompanha as mãos (ombro a 0,9 do centro, braço de 2,2)
			e.Carga.PrimaryPart.CFrame = raiz.CFrame * CF(0, 0.9 - 2.2 * math.cos(rad(g)), -2.2 * math.sin(rad(g)))
		elseif carregando then
			trocarCarga(e, "animal" .. carregando, function()
				local id, mut, fator = string.match(carregando, "^(.-);(.-);(.+)$")
				local raio = ConstrutorAnimal.RaioBase(id)
				local m = ConstrutorAnimal.Criar(id, if mut ~= "" then mut else nil, { Escala = 3.4 / raio * math.clamp(tonumber(fator) or 1, 0.8, 1.5), SemParticulas = true, Detalhe = 2 })
				return m, Animador.Novo(m)
			end)
			braco(e, "Dir", 172, 6)
			braco(e, "Esq", 172, 6)
			e.Anim:Passo(agora, 3) -- esperneando
			e.Carga.PrimaryPart.CFrame = raiz.CFrame * CF(0, 2.6 + e.Carga:GetAttribute("Chao") + math.abs(math.sin(agora * 9)) * 0.25, 0) * ANG(0, 0, math.sin(agora * 9) * 0.06)
		else
			trocarCarga(e, nil)
			local mira = if jogador == eu then Corpo.Mira else nil
			local t = Linhas.DesdeLance(jogador)
			if mira then
				braco(e, "Dir", 80 + mira * 78, 4)
			elseif t < 0.6 and Linhas.Fase(jogador) then
				-- arremesso: vem de trás, chicoteia e volta à posição de espera
				local g = if t < 0.16 then 158 - t / 0.16 * 112 elseif t < 0.26 then 46 else 46 + (t - 0.26) / 0.34 * 26
				braco(e, "Dir", g, 4)
			elseif Linhas.NaMao(jogador) then
				local fase = Linhas.Fase(jogador)
				local g = 66 + math.sin(agora * 1.6 + e.Fase) * 2
				if fase == "mordeu" then
					g = 82 + math.sin(agora * 34) * 7
				elseif fase == "puxando" then
					g = 120
				end
				braco(e, "Dir", g, 3)
				if fase then
					braco(e, "Esq", g - 8, -14)
				end
			end
		end
	end
end

function Corpo.Iniciar()
	RunService.PreSimulation:Connect(passo)
	Players.PlayerRemoving:Connect(function(jogador)
		local e = estados[jogador]
		if e then
			trocarCarga(e, nil)
			estados[jogador] = nil
		end
	end)
end

return Corpo
