--!nonstrict
-- Tudo que se compra com o dinheiro do jogo: varas, local de treino, cercado e renascimento.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Rede = require(C.Rede)
local Treinos = require(C.Treinos)
local Varas = require(C.Varas)
local Bases = require(script.Parent.Bases)
local Nucleo = require(script.Parent.Nucleo)

local Loja = {}

local function falta(s, preco: number): string
	return `Faltam {Formatar.Dinheiro(preco - s.Dados.Dinheiro)}.`
end

function Loja.ComprarVara(s, id)
	local vara = type(id) == "string" and Varas.PorId[id]
	if not vara then
		return false, "Vara desconhecida."
	end
	local d = s.Dados
	if d.Varas[id] then
		return Loja.EquiparVara(s, id)
	end
	local anterior = Varas.Lista[vara.Ordem - 1]
	if anterior and not d.Varas[anterior.Id] then
		return false, "Compre antes a " .. anterior.Nome .. "."
	end
	if not Nucleo.Pagar(s, vara.Preco) then
		return false, falta(s, vara.Preco)
	end
	d.Varas[id] = true
	Nucleo.Mudou(s, "Varas")
	Loja.EquiparVara(s, id)
	return true, "Comprou: " .. vara.Nome .. "!"
end

function Loja.EquiparVara(s, id)
	if type(id) ~= "string" or not s.Dados.Varas[id] then
		return false, "Você ainda não tem essa vara."
	end
	s.Dados.Vara = id
	s.Jogador:SetAttribute("Vara", id)
	Nucleo.Mudou(s, "Vara")
	return true
end

function Loja.MelhorarTreino(s)
	local proximo = Treinos.Lista[s.Dados.Treino + 1]
	if not proximo then
		return false, "Seu local de treino já está no máximo!"
	end
	if not Nucleo.Pagar(s, proximo.Preco) then
		return false, falta(s, proximo.Preco)
	end
	s.Dados.Treino = proximo.Nivel
	Nucleo.Mudou(s, "Treino")
	Bases.Treino(s)
	return true, `Novo treino: {proximo.Nome}!`
end

function Loja.MelhorarCercado(s)
	local preco = Formulas.CustoCercado(s.Dados.Cercado)
	if not preco then
		return false, "Seu cercado já está no máximo!"
	end
	if not Nucleo.Pagar(s, preco) then
		return false, falta(s, preco)
	end
	s.Dados.Cercado += 1
	Nucleo.Mudou(s, "Cercado")
	Bases.Vagas(s)
	return true, `Cercado com {Formulas.Vagas(s.Dados.Cercado)} vagas!`
end

-- Zera dinheiro, força e varas; animais, cercado, treino e bestiário ficam.
function Loja.Renascer(s)
	local d = s.Dados
	local preco = Formulas.CustoRenascer(d.Renasc)
	if s.Pesca or s.Carregando then
		return false, "Termine o que está fazendo primeiro."
	end
	if d.Dinheiro < preco then
		return false, falta(s, preco)
	end
	d.Dinheiro = 0
	d.Forca = 0
	d.Varas = { graveto = true }
	d.Vara = "graveto"
	d.Renasc += 1
	s.Jogador:SetAttribute("Vara", d.Vara)
	s.Jogador:SetAttribute("Renasc", d.Renasc)
	Nucleo.Mudou(s, "Dinheiro", "Forca", "Varas", "Vara", "Renasc")
	Nucleo.Recalcular(s)
	Nucleo.Placar(s)
	Bases.Treino(s)
	Bases.Placa(s)
	s.SalvarJa = true
	Rede.EnviarTodos("Renasceu", { Quem = s.Jogador.UserId, Nome = s.Jogador.DisplayName, Vezes = d.Renasc })
	return true, d.Renasc
end

-- Pesca automática vem no 1º renascimento ou com o passe.
function Loja.TemAutoPesca(s): boolean
	return s.Dados.Renasc >= 1 or s.Passes.AutoPesca == true
end

function Loja.Ajustar(s, chave, valor)
	local a = s.Dados.Ajustes
	if (chave == "Musica" or chave == "Efeitos") and type(valor) == "boolean" then
		a[chave] = valor
	elseif chave == "Cinematicas" and (valor == 0 or valor == 1 or valor == 2) then
		a.Cinematicas = valor
	elseif chave == "AutoVenda" and type(valor) == "number" and valor % 1 == 0 and valor >= 0 and valor <= 4 then
		a.AutoVenda = valor
	else
		return false, "Ajuste inválido."
	end
	Nucleo.Mudou(s, "Ajustes")
	return true
end

function Loja.Tutorial(s, passo)
	if type(passo) == "number" and passo == math.floor(passo) and passo > s.Dados.Tutorial and passo <= 20 then
		s.Dados.Tutorial = passo
		Nucleo.Mudou(s, "Tutorial")
	end
	return true
end

function Loja.Trancar(s)
	if not Config.RouboAtivo or not s.Mesa then
		return false, "A tranca está desligada neste servidor."
	end
	local agora = workspace:GetServerTimeNow()
	if agora < (s.TrancaLivre or 0) then
		return false, `A tranca recarrega em {Formatar.Tempo(s.TrancaLivre - agora)}.`
	end
	local ate = agora + Config.TrancaDuracao
	s.TrancaLivre = ate + Config.TrancaRecarga
	s.Mesa.Modelo:SetAttribute("TrancaAte", ate)
	Bases.Expulsar(s.Mesa)
	return true, `Base trancada por {Config.TrancaDuracao} segundos!`
end

return Loja
