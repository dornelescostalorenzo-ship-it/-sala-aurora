--!nonstrict
--[[
	Coração do servidor: guarda a sessão de cada jogador, calcula os multiplicadores
	e manda para o cliente só o que mudou.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Climas = require(C.Climas)
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Rede = require(C.Rede)
local Varas = require(C.Varas)

local Nucleo = {}

export type Bicho = { U: number, A: string, M: string?, F: number, V: number? }

Nucleo.Sessoes = {} :: { [Player]: any }

-- O que o cliente pode ver dos próprios dados
local VISIVEIS = {
	"Dinheiro", "Forca", "Vara", "Varas", "Treino", "Cercado", "Renasc", "Animais", "Cofre", "Metas",
	"Diario", "SorteAte", "Ajustes", "Tutorial", "Pescas", "Melhor", "TempoJogo",
	"Renda", "MultDinheiro", "MultForca", "MultSorte", "Passes", "Base", "Criador", "SemSalvar",
}

function Nucleo.De(jogador: Player)
	return Nucleo.Sessoes[jogador]
end

function Nucleo.Mudou(s, ...: string)
	for i = 1, select("#", ...) do
		s.Sujo[(select(i, ...))] = true
	end
end

function Nucleo.Avisar(jogador: Player, texto: string, tipo: string?)
	Rede.Enviar(jogador, "Aviso", { Texto = texto, Tipo = tipo or "info" })
end

local function ler(s, chave)
	local v = s.Dados[chave]
	if v == nil then
		v = s[chave]
	end
	return v
end

-- Fotografia completa, enviada quando o jogador entra.
function Nucleo.Fotografia(s)
	local t = {}
	for _, k in VISIVEIS do
		t[k] = ler(s, k)
	end
	t.Bestiario = s.Dados.Bestiario
	return t
end

-- Envia as mudanças acumuladas (chamado várias vezes por segundo).
function Nucleo.Descarregar()
	for jogador, s in Nucleo.Sessoes do
		if next(s.Sujo) or next(s.SujoBestiario) then
			local t = {}
			for k in s.Sujo do
				t[k] = ler(s, k)
			end
			table.clear(s.Sujo)
			if next(s.SujoBestiario) then
				local parte = {}
				for id in s.SujoBestiario do
					parte[id] = s.Dados.Bestiario[id]
				end
				t.BestiarioParte = parte
				table.clear(s.SujoBestiario)
			end
			if s.Entrou then
				Rede.Enviar(jogador, "Mudou", t)
			end
		end
	end
end

-- MULTIPLICADORES --------------------------------------------------------------------
function Nucleo.Recalcular(s)
	local d = s.Dados
	local bonusDinheiro, bonusSorte = Formulas.BonusBestiario(d.Metas)
	s.MultDinheiro = Formulas.MultDinheiro(d.Renasc) * (1 + bonusDinheiro) * (if s.Passes.Dinheiro2x then 2 else 1)
	s.MultForca = Formulas.MultForca(d.Renasc) * (if s.Passes.Forca2x then 2 else 1)
	s.MultSorte = Formulas.MultSorte(d.Renasc) * (1 + bonusSorte) * (if s.Passes.Sorte2x then 2 else 1)
	local renda = 0
	for _, b in d.Animais do
		if b.V then
			renda += Formulas.Renda(b.A, b.M, b.F)
		end
	end
	s.Renda = renda * s.MultDinheiro
	Nucleo.Mudou(s, "Renda", "MultDinheiro", "MultForca", "MultSorte")
end

function Nucleo.ClimaAtual()
	local id = workspace:GetAttribute("Clima")
	return if id and id ~= "" then Climas.PorId[id] else nil
end

-- Sorte final de um lance.
function Nucleo.Sorte(s): number
	local d = s.Dados
	local vara = Varas.PorId[d.Vara] or Varas.Lista[1]
	local sorte = vara.Sorte * s.MultSorte
	if d.SorteAte > os.time() then
		sorte *= 2
	end
	local clima = Nucleo.ClimaAtual()
	if clima then
		sorte *= clima.Sorte
	end
	return sorte
end

-- DINHEIRO -----------------------------------------------------------------------------
function Nucleo.Ganhar(s, valor: number)
	if valor ~= valor or valor <= 0 then
		return
	end
	s.Dados.Dinheiro = math.min(s.Dados.Dinheiro + valor, 1e18)
	Nucleo.Mudou(s, "Dinheiro")
	Nucleo.Placar(s)
end

function Nucleo.Pagar(s, preco: number): boolean
	if s.Dados.Dinheiro < preco then
		return false
	end
	s.Dados.Dinheiro -= preco
	Nucleo.Mudou(s, "Dinheiro")
	Nucleo.Placar(s)
	return true
end

function Nucleo.GanharForca(s, valor: number)
	s.Dados.Forca = math.min(s.Dados.Forca + valor, 1e18)
	Nucleo.Mudou(s, "Forca")
	Nucleo.Placar(s)
end

-- Placar do canto da tela (leaderstats)
function Nucleo.CriarPlacar(s)
	local pasta = Instance.new("Folder")
	pasta.Name = "leaderstats"
	for _, nome in { "Dinheiro", "Força", "Renasc." } do
		local v = Instance.new("StringValue")
		v.Name = nome
		v.Value = "0"
		v.Parent = pasta
	end
	pasta.Parent = s.Jogador
	s.Placar = pasta
	Nucleo.Placar(s)
end

function Nucleo.Placar(s)
	s.PlacarSujo = true
end

function Nucleo.AtualizarPlacares()
	for _, s in Nucleo.Sessoes do
		if s.PlacarSujo and s.Placar then
			s.PlacarSujo = false
			s.Placar["Dinheiro"].Value = Formatar.Dinheiro(s.Dados.Dinheiro)
			s.Placar["Força"].Value = Formatar.Numero(s.Dados.Forca)
			s.Placar["Renasc."].Value = tostring(s.Dados.Renasc)
		end
	end
end

-- PERSONAGEM ------------------------------------------------------------------------------
function Nucleo.Corpo(jogador: Player): (BasePart?, Humanoid?)
	local char = jogador.Character
	local raiz = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if raiz and hum and hum.Health > 0 then
		return raiz :: BasePart, hum
	end
	return nil, nil
end

function Nucleo.Velocidade(s)
	local _, hum = Nucleo.Corpo(s.Jogador)
	if hum then
		hum.WalkSpeed = Config.VelocidadeAndar * (if s.Carregando then Config.RouboVelocidade else 1)
	end
end

return Nucleo
