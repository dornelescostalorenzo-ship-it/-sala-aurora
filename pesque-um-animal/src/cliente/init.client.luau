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

local Adereco = require(script.Adereco)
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

-- cortina enquanto os dados chegam: noite índigo, letreiro dourado e barra de progresso
local Cor = Kit.Cor
local cortina = Kit.Novo("Frame", { Name = "Cortina", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 100, Parent = Kit.Cortina }, { Kit.Gradiente(Cor.Painel:Lerp(Cor.Ciano, 0.2), Cor.Fundo) })
local palco = Kit.Novo("Frame", { Name = "Palco", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(900, 520), ZIndex = 100, Parent = cortina })
Kit.Halo(palco, Cor.Rosa, 460, UDim2.new(0.5, 0, 0, 150), 100)
Kit.Icone("anzol", { Tam = UDim2.fromOffset(250, 250), Pos = UDim2.new(0.5, 0, 0, 150), Ancora = Vector2.new(0.5, 0.5), Z = 101, Pai = palco })
local letreiro = Kit.Texto({ Texto = Formatar.Maiusculas(Config.NomeDoJogo), Max = 96, Esp = 7, Cor = Color3.new(1, 1, 1), Tam = UDim2.new(1, 0, 0, 110), Pos = UDim2.fromOffset(0, 276), Z = 102, Pai = palco })
Kit.Gradiente(Color3.fromRGB(255, 240, 150), Color3.fromRGB(255, 170, 24)).Parent = letreiro
local barra, encher = Kit.Barra({ Tam = UDim2.fromOffset(520, 40), Pos = UDim2.new(0.5, 0, 0, 408), Ancora = Vector2.new(0.5, 0), Cor = Cor.Ciano, Borda = Color3.new(1, 1, 1), Esp = 3, Canto = 16, Z = 101, Pai = palco })
Kit.Brilho(barra, Cor.Ciano, 16, 3, 1.2)
local situacao = Kit.Texto({ Texto = "Alimentando os bichos...", Max = 26, Esp = 2.5, Tam = UDim2.new(1, -20, 0.86, 0), Pos = UDim2.new(0, 10, 0.07, 0), Z = 102, Pai = barra })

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
Adereco.Iniciar()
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
local comeco = os.clock()
Fabrica.Folga = 5
repeat
	task.wait(0.1)
	-- o que cerca a base precisa estar pronto; o caminho até a praia ganha alguns segundos a mais
	local perto, caminho = Cenario.Progresso(110), Cenario.Progresso(260)
	local k = perto * 0.6 + caminho * 0.4
	local passou = os.clock() - comeco
	situacao.Text = `Montando a fazenda... {math.floor(k * 100)}%`
	encher(math.max(k, 0.03), 0.1)
until (perto >= 0.99 and (caminho >= 0.9 or passou > 7)) or passou > 11
Fabrica.Folga = 1
task.wait(0.2)
-- abre crescendo e sumindo
local zoom = Kit.Novo("UIScale", { Parent = palco })
Kit.Anima(zoom, 0.3, { Scale = 0.01 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
Kit.Anima(cortina, 0.55, { BackgroundTransparency = 1 })
task.delay(0.6, Kit.TelaCortina.Destroy, Kit.TelaCortina)
if Estado.Dados.SemSalvar then
	Avisos.Mostrar("Modo de teste: o progresso não será salvo aqui.", "info")
end
