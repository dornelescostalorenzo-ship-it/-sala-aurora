--!nonstrict
-- Junta tudo que acontece depois de puxar: escada da sorte → cinemática da raridade → letreiro final.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local ConstrutorAnimal = require(C.ConstrutorAnimal)
local Raridades = require(C.Raridades)
local Adereco = require(script.Parent.Adereco)
local Camera = require(script.Parent.Camera)
local Cartao = require(script.Parent.Cartao)
local Escada = require(script.Parent.Escada)
local Estado = require(script.Parent.Estado)
local Kit = require(script.Parent.Kit)
local Palco = require(script.Parent.Palco)
local Sons = require(script.Parent.Sons)

local Revelar = { Ativa = false }

local CENAS = {}
for _, r in Raridades.Lista do
	CENAS[r.Id] = require(script.Parent.Cinematicas:WaitForChild(r.Cinematica))
end

-- Roda uma cinemática até o fim, até dar erro ou até o jogador pular. Devolve true se terminou inteira.
local function rodar(palco, cena, pular: () -> boolean): boolean
	local fim, certo = false, false
	local fio = task.spawn(function()
		local ok, erro = xpcall(cena, debug.traceback, palco)
		if not ok then
			warn("[Cinemática] " .. tostring(erro))
		end
		certo, fim = ok, true
	end)
	while not fim and not pular() do
		task.wait()
	end
	if not fim then
		task.cancel(fio)
	end
	return certo
end

local TECLAS = { [Enum.KeyCode.Space] = true, [Enum.KeyCode.Return] = true, [Enum.KeyCode.F] = true, [Enum.KeyCode.ButtonA] = true, [Enum.KeyCode.ButtonR2] = true }

-- r = resposta de "Puxar"; auto = segundos para fechar o letreiro sozinho (pesca automática)
function Revelar.Tocar(r, auto: number?)
	Revelar.Ativa = true
	local animal = Animais.PorId[r.Animal]
	local rar = Raridades.PorId[animal.Raridade]
	ConstrutorAnimal.Preparar(r.Animal, r.Mutacao, Palco.Detalhe, 1) -- começa a esculpir já, durante a escada
	local modo = Estado.Dados.Ajustes and Estado.Dados.Ajustes.Cinematicas or 2
	local completa = modo == 2 or (modo == 1 and rar.Ordem >= 5)
	if auto and rar.Ordem < 5 then
		completa = false
	end

	if completa then
		Adereco.Aquecer(rar.Id, 1)
	end

	-- a tela inteira vira botão: o toque acelera, pula ou fecha (espaço e botão A também)
	local toques, inicio = 0, os.clock()
	local function toque()
		if os.clock() - inicio > 0.4 then -- ignora o resto dos toques em "PUXAR!"
			toques += 1
		end
	end
	local captura = Kit.Novo("TextButton", { Name = "Captura", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 1, Parent = Kit.Topo })
	captura.Visible = completa or not auto -- na pesca automática o menu continua usável
	captura.Activated:Connect(toque)
	local teclado = UserInputService.InputBegan:Connect(function(i, usado)
		if not usado and TECLAS[i.KeyCode] then
			toque()
		end
	end)
	local function tocou(n: number?): () -> boolean
		local meta = toques + (n or 1)
		return function()
			return toques >= meta
		end
	end

	local char = Players.LocalPlayer.Character
	local raiz = char and char:FindFirstChild("HumanoidRootPart")
	local palco = Palco.Novo({ Animal = r.Animal, Mutacao = r.Mutacao, Fator = r.Fator, X = raiz and raiz.Position.X or 0 })
	Camera.Tomar()
	Sons.Abafar(if rar.Ordem >= 5 then 0.15 else 0.5, 0.4)
	-- do lendário para cima são dois toques: ninguém perde um primordial por dedo nervoso
	local vezes = if rar.Ordem >= 5 then 2 else 1
	local dica
	if completa then
		dica = Kit.Texto({ Nome = "Pular", Texto = if vezes == 1 then "PULAR >>" else "TOQUE 2X PARA PULAR >>", Max = 26, Esp = 3.5, Alinhar = "Dir", Tam = UDim2.fromOffset(420, 34), Pos = UDim2.new(1, -20, 1, -16), Ancora = Vector2.new(1, 1), Z = 2, Pai = Kit.Topo })
	end
	Escada.Subir(palco, { Area = r.Area, Rapida = not completa, Pular = tocou() })

	if completa then
		if not rodar(palco, CENAS[rar.Id], tocou(vezes)) then
			palco:Cortar()
		end
		dica:Destroy()
	else
		palco:Prato()
	end
	palco:Heroi(0.45)
	Cartao.Mostrar(r, tocou, auto)
	teclado:Disconnect()
	captura:Destroy()
	palco:Limpar()
	Sons.Abafar(1, 0.8)
	Revelar.Ativa = false
end

return Revelar
