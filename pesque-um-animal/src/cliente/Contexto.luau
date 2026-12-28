--!nonstrict
--[[
	Percebe onde o jogador está e oferece a ação certa: lançar na praia, treinar no tapete,
	trancar a base, e abre a janela da loja quando ele pisa no círculo dela.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Rede = require(C.Rede)
local Avisos = require(script.Parent.Avisos)
local Corpo = require(script.Parent.Corpo)
local Estado = require(script.Parent.Estado)
local Fazenda = require(script.Parent.Fazenda)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Pescaria = require(script.Parent.Pescaria)
local Sons = require(script.Parent.Sons)

local Contexto = {}
local eu = Players.LocalPlayer
local Cor = Kit.Cor

-- círculos do mapa que abrem janelas
local pontos: { { P: BasePart, Raio: number, Janela: string, Arg: any?, Meu: boolean? } } = {}
local dentroDe: any = nil

local function perto(raiz: BasePart, p: BasePart, raio: number): boolean
	local d = raiz.Position - p.Position
	return Vector2.new(d.X, d.Z).Magnitude <= raio and math.abs(d.Y) < 9
end

local function janelas(raiz: BasePart)
	if Pescaria.Fase ~= "livre" then
		return
	end
	if dentroDe then
		if not perto(raiz, dentroDe.P, dentroDe.Raio * 1.35) then
			if Kit.Aberta() == dentroDe.Janela then
				Kit.Fechar()
			end
			dentroDe = nil
		end
		return
	end
	local base = Fazenda.Minha()
	for _, p in pontos do
		if (not p.Meu or (base and p.P:IsDescendantOf(base.Modelo))) and perto(raiz, p.P, p.Raio) then
			dentroDe = p
			Kit.Abrir(p.Janela, p.Arg)
			return
		end
	end
end

local ganhoMostrado = 0
local function treinar()
	Rede.Tocar()
	Corpo.Toque()
	Sons.Tocar("peso", { Tom = 1.1, Varia = 0.25, Vol = 0.8 })
	Kit.Anima(Hud.Botao().UIScale, 0.05, { Scale = 0.93 })
	task.delay(0.05, function()
		Kit.Anima(Hud.Botao().UIScale, 0.14, { Scale = 1 }, Enum.EasingStyle.Back)
	end)
	local agora = os.clock()
	local raiz = Hud.Raiz()
	if raiz and agora - ganhoMostrado > 1 / Config.ToquesPorSegundo then
		ganhoMostrado = agora
		local d = Estado.Dados
		local ganho = Formulas.GanhoTreino(d.Treino) * d.MultForca * Config.BonusToque
		Fx.Texto(raiz.Position + Vector3.new(math.random(-30, 30) / 10, 3 + math.random(), 0), "+" .. Formatar.Numero(math.max(ganho, 0.1)), Color3.fromRGB(255, 190, 90), { Larg = 5, Alt = 1.7, Sobe = 3, Tempo = 0.7 })
	end
end

local function trancar()
	local ok, msg = Rede.Pedir("Trancar")
	Avisos.Mostrar(msg, if ok then "ok" else "erro")
	if ok then
		Sons.Tocar("espada")
	end
end

local function decidir()
	local raiz = Hud.Raiz()
	if not raiz then
		return Hud.Acao("")
	end
	janelas(raiz)
	if Pescaria.Fase == "mirando" then
		return Hud.Acao("lancar", "SOLTE!", Cor.Laranja, nil, "anzol")
	elseif Pescaria.Fase ~= "livre" then
		return Hud.Acao("")
	end
	local d = Estado.Dados
	if eu:GetAttribute("Treinando") then
		local ganho = Formulas.GanhoTreino(d.Treino) * d.MultForca
		return Hud.Acao("treinar", "TOQUE RÁPIDO!", Cor.Laranja, `Treinando: +{Formatar.Numero(ganho)} força/s · toque para acelerar`, "halter")
	end
	local base = Fazenda.Minha()
	if Config.RouboAtivo and base and perto(raiz, base.Modelo.Tranca.PrimaryPart, 6.5) then
		local f, falta = Fazenda.Tranca()
		return Hud.Acao("trancar", if f == "livre" then "TRANCAR BASE" elseif f == "trancada" then `Trancada {Formatar.Tempo(falta)}` else `Recarrega {Formatar.Tempo(falta)}`, if f == "livre" then Cor.Roxo else Cor.Cinza, nil, "cadeado")
	end
	if Hud.NaPraia() then
		if eu:GetAttribute("Carregando") then
			return Hud.Acao("")
		end
		return Hud.Acao("lancar", if Pescaria.Auto then "PESCANDO..." else "SEGURE E SOLTE", Cor.Verde, "Segure para mirar a distância e solte para lançar", "anzol")
	end
	Hud.Acao("")
end

local function apertou(i: InputObject?)
	local a = Hud.AcaoAtual()
	if a == "lancar" then
		Pescaria.Apertar(i)
	elseif a == "treinar" then
		treinar()
	elseif a == "trancar" then
		trancar()
	end
end

function Contexto.Iniciar()
	local lojas = workspace:WaitForChild("Mapa"):WaitForChild("Lojas")
	for _, d in { { "LojaVaras", "Varas" }, { "Mercador", "Mochila" }, { "Bau", "Premios" }, { "Bestiario", "Bestiario" }, { "Altar", "Renascer" } } do
		local m = lojas:WaitForChild(d[1])
		local pad = m:WaitForChild("Ponto")
		table.insert(pontos, { P = pad, Raio = pad:GetAttribute("Raio") or 6, Janela = d[2], Arg = if d[1] == "Mercador" then "vender" else nil })
	end
	for i = 1, 8 do
		local b = workspace.Mapa.Bases:WaitForChild("Base" .. i)
		for _, pad in { b:WaitForChild("MelhoriaCercado"), b:WaitForChild("Treino"):WaitForChild("MelhoriaTreino") } do
			table.insert(pontos, { P = pad, Raio = pad:GetAttribute("Raio") or 4, Janela = "Melhorias", Meu = true })
		end
	end

	Hud.AoApertar = apertou
	UserInputService.InputBegan:Connect(function(i, tratado)
		if Pescaria.Fase == "mordeu" and (Pescaria.EhAcao(i) or i.KeyCode == Enum.KeyCode.Space or i.KeyCode == Enum.KeyCode.ButtonA) then
			return Pescaria.Puxar()
		end
		if tratado or Kit.Aberta() or not Pescaria.EhAcao(i) then
			return
		end
		apertou(i)
	end)

	local conta = 0
	RunService.Heartbeat:Connect(function(dt)
		conta += dt
		if conta > 0.12 then
			conta = 0
			if Estado.Pronto then
				decidir()
			end
		end
	end)
	-- fechar a janela no X não reabre enquanto o jogador continuar em cima do círculo
	eu.CharacterAdded:Connect(function()
		dentroDe = nil
	end)
end

return Contexto
