--!nonstrict
-- Primeiros passos: uma seta aponta o caminho e um balão explica, um passo de cada vez.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Areas = require(C.Areas)
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Rede = require(C.Rede)
local Varas = require(C.Varas)
local Estado = require(script.Parent.Estado)
local Fazenda = require(script.Parent.Fazenda)
local Hud = require(script.Parent.Hud)
local Kit = require(script.Parent.Kit)
local Pescaria = require(script.Parent.Pescaria)
local Sons = require(script.Parent.Sons)

local Guia = {}
local eu = Players.LocalPlayer
local inicioForca, coletou = nil, false

local function praia(): Vector3
	local raiz = Hud.Raiz()
	return Vector3.new(math.clamp(if raiz then raiz.Position.X else 0, -20, 20), 0.5, Config.LinhaVermelhaZ + 12)
end
local function daBase(nome: string): Vector3?
	local b = Fazenda.Minha()
	if not b then
		return nil
	end
	return if nome == "Treino" then b.Modelo.Treino.Ancora.Position else b.Modelo[nome].Position
end

-- Texto, Alvo (onde a seta aponta), Feito (quando passa para o próximo)
local PASSOS = {
	[1] = { Texto = "Siga a seta até a praia. O mar está cheio de bicho!", Alvo = praia, Feito = Hud.NaPraia },
	[2] = { Texto = "Segure o botão verde e solte para lançar a isca. A linha vermelha é o limite!", Alvo = praia, Feito = function()
		return Pescaria.Fase == "voando" or Pescaria.Fase == "esperando" or Estado.Dados.Pescas > 0
	end },
	[3] = { Texto = "Quando aparecer o ❗, toque na hora para puxar!", Alvo = nil, Feito = function()
		return Estado.Dados.Pescas > 0 and Pescaria.Fase == "livre"
	end },
	[4] = { Texto = "Seu animal já trabalha para você. Volte à base e pise no COFRE dourado.", Alvo = function()
		return daBase("Cofre")
	end, Feito = function()
		return coletou
	end },
	[5] = { Texto = "Agora o treino, ao lado do cercado: quanto mais força, mais longe vai a isca. Toque rápido!", Alvo = function()
		return daBase("Treino")
	end, Feito = function()
		if eu:GetAttribute("Treinando") then
			inicioForca = inicioForca or Estado.Dados.Forca
			return Estado.Dados.Forca >= inicioForca + 15
		end
		return false
	end },
	[6] = { Texto = function()
		local v = Varas.Lista[2]
		return if Estado.Dados.Dinheiro >= v.Preco then `Você já pode comprar a {v.Nome}! Vá à loja na praia.` else `Junte {Formatar.Dinheiro(v.Preco)} pescando e coletando o cofre: a próxima vara vai mais longe.`
	end, Alvo = function()
		return if Estado.Dados.Dinheiro >= Varas.Lista[2].Preco then workspace.Mapa.Lojas.LojaVaras.Ponto.Position else nil
	end, Feito = function()
		return Estado.Dados.Varas[Varas.Lista[2].Id] == true
	end },
	[7] = { Texto = function()
		local d = Estado.Dados
		return `Meta: chegar no {Areas.Lista[2].Nome} ({Areas.Lista[2].Inicio} m). Você alcança {math.floor(Formulas.Alcance(d.Vara, d.Forca))} m. Treine e troque de vara!`
	end, Alvo = nil, Feito = function()
		local d = Estado.Dados
		return Formulas.Alcance(d.Vara, d.Forca) >= Areas.Lista[2].Inicio
	end },
}

function Guia.Coletou()
	coletou = true
end

function Guia.Iniciar()
	local balao = Kit.Caixa({ Nome = "Guia", Tam = UDim2.fromOffset(600, 58), Pos = UDim2.new(0.5, 0, 0, 78), Ancora = Vector2.new(0.5, 0), Cor = Kit.Cor.Noite, Transp = 0.22, Canto = 10, Esp = 3, Visivel = false, Pai = Kit.Principal })
	Kit.Filete(balao, 10, 1, 0.7)
	local texto = Kit.Texto({ Max = 22, Esp = 2.5, Cor = Color3.fromRGB(255, 236, 150), Tam = UDim2.new(1, -28, 1, -10), Pos = UDim2.fromOffset(14, 5), Pai = balao })

	-- seta: feixe no chão + indicador pulando em cima do destino
	local pasta = Instance.new("Folder")
	pasta.Name = "PescaGuia"
	pasta.Parent = workspace
	local ancora = Kit.Novo("Part", { Name = "Destino", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(1, 1, 1), Parent = pasta })
	local a1 = Kit.Novo("Attachment", { Name = "Fim", Parent = ancora })
	local saida = Kit.Novo("Part", { Name = "Origem", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(1, 1, 1), Parent = pasta })
	local a0 = Kit.Novo("Attachment", { Name = "Inicio", Parent = saida })
	for _, a in { a0, a1 } do
		a.CFrame = CFrame.Angles(0, 0, math.rad(90)) -- deita a faixa no chão
	end
	local feixe = Kit.Novo("Beam", { Name = "Caminho", Attachment0 = a0, Attachment1 = a1, Width0 = 2.6, Width1 = 1.2, FaceCamera = false, Color = ColorSequence.new(Color3.fromRGB(255, 214, 60)), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0.1) }), LightEmission = 0.6, LightInfluence = 0, Segments = 1, Enabled = false, Parent = pasta })
	local placa = Kit.Novo("BillboardGui", { Name = "Seta", Size = UDim2.fromScale(6, 6), AlwaysOnTop = true, LightInfluence = 0, Enabled = false, Adornee = ancora, Parent = ancora })
	Kit.Texto({ Texto = "⬇", Cor = Color3.fromRGB(255, 214, 60), Max = 100, Esp = 5, Pai = placa })

	local conta, visto, esperaEnvio = 0, 0, 0
	RunService.Heartbeat:Connect(function(dt)
		local raiz = Hud.Raiz()
		if feixe.Enabled and raiz then
			saida.CFrame = CFrame.new(raiz.Position - Vector3.new(0, 2.6, 0))
			placa.StudsOffsetWorldSpace = Vector3.new(0, 9 + math.abs(math.sin(os.clock() * 4)) * 2.5, 0)
		end
		conta += dt
		if conta < 0.2 or not Estado.Pronto then
			return
		end
		conta = 0
		local n = Estado.Dados.Tutorial or 1
		local p = PASSOS[n]
		local livre = Pescaria.Fase == "livre" and not Kit.Aberta()
		if not p then
			balao.Visible, feixe.Enabled, placa.Enabled = false, false, false
			return
		end
		if visto ~= n then
			visto = n
			balao.Size = UDim2.fromOffset(530, 50)
			Kit.Anima(balao, 0.35, { Size = UDim2.fromOffset(600, 58) }, Enum.EasingStyle.Back)
		end
		balao.Visible = true
		texto.Text = if type(p.Texto) == "function" then p.Texto() else p.Texto
		local alvo = p.Alvo and p.Alvo()
		local mostrar = alvo ~= nil and livre and raiz ~= nil and (alvo - raiz.Position).Magnitude > 9
		if mostrar then
			ancora.CFrame = CFrame.new(alvo.X, 0.8, alvo.Z)
		end
		feixe.Enabled = mostrar
		placa.Enabled = mostrar
		if p.Feito() and os.clock() > esperaEnvio then
			esperaEnvio = os.clock() + 1
			Sons.Acorde({ 0, 4, 7 }, 0.08, 0.7)
			task.spawn(Rede.Pedir, "Tutorial", n + 1)
		end
	end)
end

return Guia
