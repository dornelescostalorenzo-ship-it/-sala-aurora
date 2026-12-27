--!nonstrict
--[[
	Roubo de animais. O ladrão segura o botão, carrega o animal devagar e só ganha quando
	entra na própria base. Enquanto isso o animal continua sendo do dono: se o dono alcançar
	o ladrão, se o tempo acabar ou se alguém sair do jogo, nada é perdido.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Config = require(C.Config)
local Rede = require(C.Rede)
local Bases = require(script.Parent.Bases)
local Nucleo = require(script.Parent.Nucleo)
local Rebanho = require(script.Parent.Rebanho)

local Roubo = {}
local TEMPO_ENTREGA = 70

local function limpar(ladrao)
	local c = ladrao.Carregando
	if not c then
		return
	end
	ladrao.Carregando = nil
	if c.Dono.Roubados[c.Uid] == ladrao then
		c.Dono.Roubados[c.Uid] = nil
	end
	if c.Botao then
		c.Botao:Destroy()
	end
	if ladrao.Jogador.Parent then
		ladrao.Jogador:SetAttribute("Carregando", nil)
		Nucleo.Velocidade(ladrao)
	end
	Bases.Sincronizar(c.Dono)
end

-- Devolve o animal ao cercado do dono.
function Roubo.Devolver(ladrao, motivoLadrao: string?, motivoDono: string?)
	local c = ladrao.Carregando
	if not c then
		return
	end
	limpar(ladrao)
	if motivoLadrao and ladrao.Jogador.Parent then
		Nucleo.Avisar(ladrao.Jogador, motivoLadrao, "erro")
	end
	if motivoDono and c.Dono.Jogador.Parent then
		Nucleo.Avisar(c.Dono.Jogador, motivoDono, "ok")
	end
end

local function protegida(dono): boolean
	return dono.Dados.TempoJogo < Config.ProtecaoNovato and dono.Dados.Renasc == 0
end

local function comecar(jogador: Player, base, vaga: number)
	local ladrao, dono = Nucleo.De(jogador), base.Sessao
	if not ladrao or not dono or ladrao == dono or not Config.RouboAtivo then
		return
	end
	local raiz = Nucleo.Corpo(jogador)
	local peca = base.Modelo.Vagas:FindFirstChild("Vaga" .. vaga)
	if not raiz or not peca or (raiz.Position - peca.Position).Magnitude > 18 then
		return
	end
	if ladrao.Carregando then
		return Nucleo.Avisar(jogador, "Um animal de cada vez!", "erro")
	end
	if Bases.Trancada(base) then
		return Nucleo.Avisar(jogador, "🔒 Essa base está trancada.", "erro")
	end
	if protegida(dono) then
		return Nucleo.Avisar(jogador, "🛡️ Fazendeiro novato: a base dele ainda está protegida.", "erro")
	end
	if not Rebanho.VagaLivre(ladrao) and Rebanho.NaMochila(ladrao) >= Config.LimiteMochila then
		return Nucleo.Avisar(jogador, "Você não tem espaço para mais um animal.", "erro")
	end
	local bicho
	for _, b in dono.Dados.Animais do
		if b.V == vaga then
			bicho = b
			break
		end
	end
	if not bicho or dono.Roubados[bicho.U] then
		return
	end
	-- quem rouba abre mão da proteção de novato
	ladrao.Dados.TempoJogo = math.max(ladrao.Dados.TempoJogo, Config.ProtecaoNovato)
	dono.Roubados[bicho.U] = ladrao
	local botao = Instance.new("ProximityPrompt")
	botao.Name = "Recuperar"
	botao.ActionText = "Recuperar!"
	botao.ObjectText = Animais.PorId[bicho.A].Nome
	botao.HoldDuration = 0.25
	botao.MaxActivationDistance = 14
	botao.RequiresLineOfSight = false
	botao:SetAttribute("SoPara", dono.Jogador.UserId)
	botao.Parent = raiz
	botao.Triggered:Connect(function(quem)
		if quem == dono.Jogador then
			Roubo.Devolver(ladrao, "O dono alcançou você e pegou o animal de volta!", "Você recuperou seu animal!")
			Rede.EnviarTodos("Tapa", { Quem = ladrao.Jogador.UserId })
		end
	end)
	ladrao.Carregando = { Dono = dono, Uid = bicho.U, Animal = bicho.A, Ate = os.clock() + TEMPO_ENTREGA, Botao = botao }
	jogador:SetAttribute("Carregando", `{bicho.A};{bicho.M or ""};{bicho.F}`)
	Nucleo.Velocidade(ladrao)
	Bases.Sincronizar(dono)
	Nucleo.Avisar(jogador, "Corra para a sua base antes que o dono te alcance!", "info")
	Rede.Enviar(dono.Jogador, "Alarme", { Ladrao = jogador.UserId, Nome = jogador.DisplayName, Animal = bicho.A })
end
Bases.AoRoubar = comecar

local function entregar(ladrao)
	local c = ladrao.Carregando
	local dono = c.Dono
	limpar(ladrao)
	local b = Rebanho.Tirar(dono, c.Uid)
	if not b then
		return
	end
	Rebanho.Registrar(ladrao, b.A, b.M, b.F)
	Rebanho.Adicionar(ladrao, b.A, b.M, b.F)
	ladrao.SalvarJa, dono.SalvarJa = true, true
	local nome = Animais.PorId[b.A].Nome
	Nucleo.Avisar(ladrao.Jogador, `{nome} agora mora na sua fazenda!`, "ok")
	Nucleo.Avisar(dono.Jogador, `{ladrao.Jogador.DisplayName} levou seu animal: {nome}. Use a tranca da base!`, "erro")
end

function Roubo.Passo(s)
	local c = s.Carregando
	if not c then
		return
	end
	local raiz = Nucleo.Corpo(s.Jogador)
	if not raiz then
		Roubo.Devolver(s, "Você caiu e o animal voltou para casa.", "Seu animal voltou para o cercado!")
	elseif s.Mesa and Bases.Dentro(s.Mesa, raiz.Position) then
		entregar(s)
	elseif os.clock() > c.Ate then
		Roubo.Devolver(s, "Demorou demais: o animal fugiu de volta.", "Seu animal voltou sozinho para o cercado!")
	end
end

-- Alguém saiu: desfaz roubos em que ele era ladrão ou dono.
function Roubo.Saiu(s)
	Roubo.Devolver(s, nil, "O ladrão saiu do jogo e seu animal voltou!")
	for _, ladrao in table.clone(s.Roubados) do
		Roubo.Devolver(ladrao, "O dono saiu do jogo e levou o animal.", nil)
	end
end

return Roubo
