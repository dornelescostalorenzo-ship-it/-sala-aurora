--!nonstrict
--[[
	PESQUE UM ANIMAL — servidor.
	Este arquivo liga os módulos: entrada e saída de jogadores, pedidos do cliente e o relógio do jogo.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(C.Config)
local Rede = require(C.Rede)

local Nucleo = require(script.Nucleo)
local Dados = require(script.Dados)
local Bases = require(script.Bases)
local Rebanho = require(script.Rebanho)
local Pesca = require(script.Pesca)
local Treino = require(script.Treino)
local Loja = require(script.Loja)
local Roubo = require(script.Roubo)
local Clima = require(script.Clima)
local Ranking = require(script.Ranking)
local Recompensas = require(script.Recompensas)
local Passes = require(script.Passes)
local Criador = require(script.Criador)
local Mar = require(script.Mar)

Players.RespawnTime = 3
local fechando = false

-- PEDIDOS -------------------------------------------------------------------------------
local ACOES = {
	Lancar = Pesca.Lancar,
	Puxar = Pesca.Puxar,
	Cancelar = Pesca.Cancelar,
	ComprarVara = Loja.ComprarVara,
	EquiparVara = Loja.EquiparVara,
	MelhorarTreino = Loja.MelhorarTreino,
	MelhorarCercado = Loja.MelhorarCercado,
	Renascer = Loja.Renascer,
	Ajustar = Loja.Ajustar,
	Tutorial = Loja.Tutorial,
	Trancar = Loja.Trancar,
	Colocar = Rebanho.Colocar,
	Guardar = Rebanho.Guardar,
	EquiparMelhores = Rebanho.EquiparMelhores,
	Vender = Rebanho.Vender,
	Diario = Recompensas.Diario,
	Codigo = Recompensas.Codigo,
	Meta = Recompensas.Meta,
	Criador = Criador.Agir,
	Ir = function(s, destino)
		if s.Carregando then
			return false, "Com um animal nas costas, só andando!"
		end
		if s.Pesca then
			Pesca.Encerrar(s)
		end
		Bases.Levar(s, if destino == "praia" then "praia" else "base")
		return true
	end,
}

Rede.Pedido.OnServerInvoke = function(jogador, acao, ...)
	if acao == "Entrar" then
		-- o cliente pede a fotografia assim que termina de carregar
		while jogador.Parent and not (Nucleo.De(jogador) and Nucleo.De(jogador).Pronta) do
			task.wait(0.1)
		end
		local s = Nucleo.De(jogador)
		if not s then
			return false
		end
		s.Entrou = true
		table.clear(s.Sujo)
		table.clear(s.SujoBestiario)
		task.delay(2, Recompensas.Offline, s)
		return true, Nucleo.Fotografia(s)
	end
	local s = Nucleo.De(jogador)
	local fn = type(acao) == "string" and ACOES[acao]
	if not s or not s.Pronta or not fn then
		return false, "Ainda carregando..."
	end
	-- no máximo 25 pedidos por segundo por jogador
	local agora = os.clock()
	if agora - s.JanelaPedidos > 1 then
		s.JanelaPedidos, s.Pedidos = agora, 0
	end
	s.Pedidos += 1
	if s.Pedidos > 25 then
		return false, "Devagar!"
	end
	return fn(s, ...)
end

Rede.Toque.OnServerEvent:Connect(function(jogador)
	local s = Nucleo.De(jogador)
	if s and s.Pronta then
		Treino.Toque(s)
	end
end)

-- ENTRADA E SAÍDA ------------------------------------------------------------------------
local function personagem(s, char: Model)
	local hum = char:WaitForChild("Humanoid", 15)
	local raiz = char:WaitForChild("HumanoidRootPart", 15)
	if not hum or not raiz then
		return
	end
	task.wait() -- deixa o Roblox terminar de posicionar o personagem
	if s.Mesa and char.Parent then
		Bases.Levar(s, "base")
	end
	Nucleo.Velocidade(s)
	hum.Died:Connect(function()
		if s.Pesca then
			Pesca.Encerrar(s)
		end
	end)
end

local function entrar(jogador: Player)
	if Nucleo.De(jogador) then
		return
	end
	local s = {
		Jogador = jogador, Dados = Dados.Novo(), Sujo = {}, SujoBestiario = {}, Passes = {}, Roubados = {},
		MultDinheiro = 1, MultForca = 1, MultSorte = 1, Renda = 0, Base = 0, Pedidos = 0, JanelaPedidos = 0, Fichas = 0,
		Pronta = false, Entrou = false, Criador = Criador.Pode(jogador), SemSalvar = false, ProximoSalvar = os.clock() + 90 + math.random(0, 40),
	}
	Nucleo.Sessoes[jogador] = s
	local dados, motivo = Dados.Carregar(jogador.UserId, function()
		return jogador.Parent ~= nil
	end)
	if not dados then
		Nucleo.Sessoes[jogador] = nil
		if jogador.Parent then
			jogador:Kick(motivo)
		end
		return
	end
	if not jogador.Parent then
		-- saiu enquanto carregava: solta a trava
		Nucleo.Sessoes[jogador] = nil
		Dados.Salvar(jogador.UserId, dados, true)
		return
	end
	s.Dados = dados
	s.SemSalvar = motivo == "sem_salvar"
	if not Bases.Atribuir(s) then
		Nucleo.Sessoes[jogador] = nil
		Dados.Salvar(jogador.UserId, dados, true)
		jogador:Kick("Este servidor está cheio de fazendeiros. Tente outro! (O dono do jogo deve limitar o servidor a 8 jogadores.)")
		return
	end
	jogador:SetAttribute("Vara", dados.Vara)
	jogador:SetAttribute("Renasc", dados.Renasc)
	Nucleo.Recalcular(s)
	Bases.Treino(s)
	Bases.Placa(s)
	Nucleo.CriarPlacar(s)
	s.Pronta = true
	jogador.CharacterAdded:Connect(function(char)
		personagem(s, char)
	end)
	if jogador.Character then
		task.spawn(personagem, s, jogador.Character)
	end
	Passes.Conferir(s)
end

local function sair(jogador: Player)
	local s = Nucleo.De(jogador)
	if not s or not s.Pronta or s.Saindo then
		return
	end
	s.Saindo = true
	s.Pronta = false
	Roubo.Saiu(s)
	if s.Pesca then
		s.Pesca = nil
	end
	Bases.Soltar(s)
	Nucleo.Sessoes[jogador] = nil
	Dados.Salvar(jogador.UserId, s.Dados, true)
	Ranking.Salvar(s)
end

Players.PlayerAdded:Connect(entrar)
Players.PlayerRemoving:Connect(sair)
for _, jogador in Players:GetPlayers() do
	task.spawn(entrar, jogador)
end

game:BindToClose(function()
	fechando = true
	local faltam = 0
	for jogador, s in table.clone(Nucleo.Sessoes) do
		if s.Pronta and not s.Saindo then
			faltam += 1
			task.spawn(function()
				pcall(sair, jogador)
				faltam -= 1
			end)
		end
	end
	local limite = os.clock() + 25
	while faltam > 0 and os.clock() < limite do
		task.wait(0.1)
	end
end)

-- RELÓGIO DO JOGO ----------------------------------------------------------------------------
task.spawn(Mar.Encher)
Clima.Iniciar()
Ranking.Iniciar()

local contas = { Rapido = 0, Segundo = 0 }
RunService.Heartbeat:Connect(function(dt)
	contas.Rapido += dt
	contas.Segundo += dt
	if contas.Rapido >= 0.2 then
		local passo = contas.Rapido
		contas.Rapido = 0
		for jogador, s in Nucleo.Sessoes do
			if s.Pronta then
				Treino.Passo(s, passo)
				Roubo.Passo(s)
				Bases.ConferirCofre(s)
				local raiz = Nucleo.Corpo(jogador)
				if raiz and (raiz.Position.Z < Config.LinhaVermelhaZ - 5 or raiz.Position.Y < -14) and not s.Carregando then
					-- passou da linha vermelha de algum jeito: volta para a areia
					Bases.Levar(s, "praia")
				end
			end
		end
		Nucleo.Descarregar()
	end
	if contas.Segundo >= 1 then
		local passo = contas.Segundo
		contas.Segundo = 0
		Nucleo.AtualizarPlacares()
		for jogador, s in Nucleo.Sessoes do
			if s.Pronta then
				s.Dados.TempoJogo += passo
				Bases.Render(s, passo)
				local agora = os.clock()
				if not s.SemSalvar and not fechando and (agora >= s.ProximoSalvar or (s.SalvarJa and agora >= (s.UltimoSalvar or 0) + 20)) then
					s.SalvarJa = false
					s.UltimoSalvar = agora
					s.ProximoSalvar = agora + 120
					task.spawn(function()
						if not Dados.Salvar(jogador.UserId, s.Dados, false) and s.Pronta and Dados.Ativo then
							Nucleo.Avisar(jogador, "⚠️ Não consegui salvar agora. Vou tentar de novo daqui a pouco.", "erro")
							s.ProximoSalvar = os.clock() + 30
						end
					end)
				end
			end
		end
	end
end)
