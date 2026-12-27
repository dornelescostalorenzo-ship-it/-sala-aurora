--!nonstrict
--[[
	PESQUE UM ANIMAL — cliente. Liga interface, câmera, pescaria e tudo que é visual.
	As regras do jogo ficam no servidor; aqui é só o espetáculo.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(C.Config)
local Fabrica = require(C.Fabrica)
local Formatar = require(C.Formatar)
local Rede = require(C.Rede)

local Kit = require(script.Kit)
local Sons = require(script.Sons)
local Estado = require(script.Estado)
local Avisos = require(script.Avisos)
local Hud = require(script.Hud)
local Fazenda = require(script.Fazenda)
local Gramado = require(script.Gramado)
local Ambiente = require(script.Ambiente)
local Cenario = require(script.Cenario)
local Linhas = require(script.Linhas)
local Corpo = require(script.Corpo)
local Pescaria = require(script.Pescaria)
local Contexto = require(script.Contexto)
local Vizinhos = require(script.Vizinhos)
local Guia = require(script.Guia)

local eu = Players.LocalPlayer

Fabrica.Iniciar()
Kit.Iniciar()
Sons.Iniciar()
Avisos.Iniciar()

-- cortina enquanto os dados chegam
local cortina = Kit.Novo("Frame", { Name = "Cortina", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(60, 190, 215), BorderSizePixel = 0, ZIndex = 100, Parent = Kit.Efeitos }, { Kit.Novo("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(170, 235, 255), Color3.fromRGB(60, 170, 220)), Rotation = 90 }) })
Kit.Texto({ Texto = Config.NomeDoJogo, Max = 90, Esp = 7, Cor = Color3.fromRGB(255, 214, 77), Tam = UDim2.fromScale(0.8, 0.2), Pos = UDim2.fromScale(0.5, 0.42), Ancora = Vector2.new(0.5, 0.5), Z = 101, Pai = cortina })
local situacao = Kit.Texto({ Texto = "Alimentando os bichos...", Max = 30, Tam = UDim2.fromScale(0.7, 0.07), Pos = UDim2.fromScale(0.5, 0.58), Ancora = Vector2.new(0.5, 0.5), Z = 101, Pai = cortina })

Hud.Iniciar()
Cenario.Iniciar()
Ambiente.Iniciar()
Linhas.Iniciar()
Corpo.Iniciar()
Fazenda.Iniciar()
for _, modulo in script.Janelas:GetChildren() do
	require(modulo)()
end
Pescaria.Iniciar()
Contexto.Iniciar()
Vizinhos.Iniciar()
Guia.Iniciar()
Cenario.Comecar()
Gramado.Iniciar()

Rede.Ouvir("Aviso", function(d)
	Avisos.Mostrar(d.Texto, d.Tipo)
end)
Rede.Ouvir("Anuncio", Avisos.Anunciar)
Rede.Ouvir("Coletou", function(valor)
	Guia.Coletou()
	Hud.Coletou(valor)
end)
Rede.Ouvir("Offline", function(d)
	Avisos.Mostrar(`Enquanto você esteve fora ({Formatar.Tempo(d.Tempo)}) a fazenda rendeu {Formatar.Dinheiro(d.Valor)}!`, "ok")
	Sons.Tocar("moeda")
end)

if not Estado.Iniciar() then
	situacao.Text = "Não consegui carregar seus dados. Saia e entre de novo."
	return
end
if not eu.Character then
	eu.CharacterAdded:Wait()
end
-- a cortina só sobe com a vizinhança montada (ou depois de alguns segundos); enquanto isso a Fábrica trabalha mais
local fim = os.clock() + 9
Fabrica.Folga = 5
repeat
	task.wait(0.1)
	local k = Cenario.Progresso(110)
	situacao.Text = `Montando a fazenda... {math.floor(k * 100)}%`
until k >= 0.99 or os.clock() > fim
Fabrica.Folga = 1
task.wait(0.2)
Kit.Anima(cortina, 0.5, { BackgroundTransparency = 1 })
for _, t in cortina:GetChildren() do
	if t:IsA("TextLabel") then
		Kit.Anima(t, 0.35, { TextTransparency = 1 })
		Kit.Anima(t:FindFirstChildOfClass("UIStroke"), 0.35, { Transparency = 1 })
	end
end
task.delay(0.55, cortina.Destroy, cortina)
if Estado.Dados.SemSalvar then
	Avisos.Mostrar("Modo de teste: o progresso não será salvo aqui.", "info")
end
