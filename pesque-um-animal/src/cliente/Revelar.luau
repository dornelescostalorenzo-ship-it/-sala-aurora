--!nonstrict
-- Junta tudo que acontece depois de puxar: escada da sorte → cinemática da raridade → ficha do animal.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Raridades = require(C.Raridades)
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

-- r = resposta de "Puxar"; auto = segundos para fechar a ficha sozinha (pesca automática)
function Revelar.Tocar(r, auto: number?)
	Revelar.Ativa = true
	local animal = Animais.PorId[r.Animal]
	local rar = Raridades.PorId[animal.Raridade]
	local modo = Estado.Dados.Ajustes and Estado.Dados.Ajustes.Cinematicas or 2
	local completa = modo == 2 or (modo == 1 and rar.Ordem >= 5)
	if auto and rar.Ordem < 5 then
		completa = false
	end

	-- a tela inteira vira botão: o toque acelera, pula ou fecha
	local toques, inicio = 0, os.clock()
	local captura = Kit.Novo("TextButton", { Name = "Captura", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 1, Parent = Kit.Topo })
	captura.Visible = completa or not auto -- na pesca automática o menu continua usável
	captura.Activated:Connect(function()
		if os.clock() - inicio > 0.4 then -- ignora o resto dos toques em "PUXAR!"
			toques += 1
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
	if raiz then
		local p = raiz.Position
		Camera.Ir(CFrame.lookAt(p + Vector3.new(5, 5.5, 11), palco.S + Vector3.new(0, 4, 0)), 0.55, 66, Enum.EasingStyle.Sine)
	end
	Sons.Abafar(if rar.Ordem >= 5 then 0.15 else 0.5, 0.4)
	Escada.Subir({ Animal = r.Animal, Area = r.Area, Ponto = palco.S, Rapida = not completa, Pular = tocou() })

	if completa then
		-- do lendário para cima são dois toques: ninguém perde um primordial por dedo nervoso
		local n = if rar.Ordem >= 5 then 2 else 1
		local dica = Kit.Texto({ Nome = "Dica", Texto = if n == 1 then "toque para pular" else "toque 2x para pular", Max = 20, Tam = UDim2.fromOffset(260, 28), Pos = UDim2.new(0.5, 0, 1, -14), Ancora = Vector2.new(0.5, 1), Z = 2, Pai = Kit.Topo })
		dica.TextTransparency = 0.35
		if not rodar(palco, CENAS[rar.Id], tocou(n)) then
			palco:Cortar()
		end
		dica:Destroy()
	else
		palco:Bicho(5.6)
		palco:Por(Vector3.new(0, -8, 0))
		palco:Respingo(Vector3.new(0, 0.1, 0), 1.6)
		palco:Som("agua")
	end
	palco:Heroi(0.45)
	Cartao.Mostrar(r, tocou(), auto)
	captura:Destroy()
	palco:Limpar()
	Sons.Abafar(1, 0.8)
	Revelar.Ativa = false
end

return Revelar
