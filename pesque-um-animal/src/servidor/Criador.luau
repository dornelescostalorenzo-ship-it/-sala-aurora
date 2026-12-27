--!nonstrict
--[[
	Painel do Criador: só para o dono do jogo, quem estiver em Config.Administradores
	ou qualquer um testando no Studio. Serve para ver todas as animações sem esperar anos.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(C.Config)
local Mutacoes = require(C.Mutacoes)
local Raridades = require(C.Raridades)
local Varas = require(C.Varas)
local Bases = require(script.Parent.Bases)
local Clima = require(script.Parent.Clima)
local Dados = require(script.Parent.Dados)
local Nucleo = require(script.Parent.Nucleo)
local Rebanho = require(script.Parent.Rebanho)
local Recompensas = require(script.Parent.Recompensas)

local Criador = {}

function Criador.Pode(jogador: Player): boolean
	if RunService:IsStudio() or table.find(Config.Administradores, jogador.UserId) then
		return true
	end
	if game.CreatorType == Enum.CreatorType.User then
		return jogador.UserId == game.CreatorId
	end
	local ok, posto = pcall(jogador.GetRankInGroup, jogador, game.CreatorId)
	return ok and posto == 255
end

local ACOES = {}

function ACOES.Raridade(s, id)
	if not Raridades.PorId[id] then
		return false, "Raridade desconhecida."
	end
	s.ForcarRaridade = id
	return true, `Próxima pescaria: {Raridades.PorId[id].Nome}.`
end
function ACOES.Mutacao(s, id)
	if not Mutacoes.PorId[id] then
		return false, "Mutação desconhecida."
	end
	s.ForcarMutacao = id
	return true, `Próxima pescaria com mutação {Mutacoes.PorId[id].Nome}.`
end
function ACOES.Dinheiro(s)
	Nucleo.Ganhar(s, math.max(1e5, s.Dados.Dinheiro * 9))
	return true, "Dinheiro na conta."
end
function ACOES.Forca(s)
	Nucleo.GanharForca(s, math.max(1000, s.Dados.Forca * 9))
	return true, "Força na veia."
end
function ACOES.Varas(s)
	for _, v in Varas.Lista do
		s.Dados.Varas[v.Id] = true
	end
	Nucleo.Mudou(s, "Varas")
	return true, "Todas as varas liberadas."
end
function ACOES.Clima(_, id)
	Clima.Comecar(id)
	return true, "Clima alterado para o servidor inteiro."
end
function ACOES.Sorte(s)
	return true, Recompensas.Entregar(s, { SorteMinutos = 10 })
end
function ACOES.Zerar(s)
	for k in s.Dados do
		s.Dados[k] = nil
	end
	for k, v in Dados.Novo() do
		s.Dados[k] = v
		Nucleo.Mudou(s, k)
	end
	s.ZerouTudo = true
	s.Jogador:SetAttribute("Vara", s.Dados.Vara)
	s.Jogador:SetAttribute("Renasc", 0)
	Rebanho.Atualizar(s)
	Bases.Vagas(s)
	Bases.Treino(s)
	Nucleo.Placar(s)
	return true, "Progresso zerado. Entre de novo para ver tudo limpo."
end

function Criador.Agir(s, acao, valor)
	if not s.Criador then
		return false, "Só para o criador do jogo."
	end
	local fn = type(acao) == "string" and ACOES[acao]
	if not fn then
		return false, "Ação desconhecida."
	end
	return fn(s, valor)
end

return Criador
