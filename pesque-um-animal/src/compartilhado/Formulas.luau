--!strict
-- Toda a matemática do jogo num lugar só, usada igual no servidor e no cliente.

local Animais = require(script.Parent.Animais)
local Areas = require(script.Parent.Areas)
local Climas = require(script.Parent.Climas)
local Config = require(script.Parent.Config)
local Mutacoes = require(script.Parent.Mutacoes)
local Raridades = require(script.Parent.Raridades)
local Treinos = require(script.Parent.Treinos)
local Varas = require(script.Parent.Varas)

local Formulas = {}

-- ALCANCE = alcance da vara x fator do treino ---------------------------------
-- Sem treino o fator é 1; 60 de força = 1,2x; 10 mil = 2,1x; 50 milhões = 3,6x.
local PESO_FORCA = 0.42

function Formulas.FatorForca(forca: number): number
	return 1 + PESO_FORCA * math.log10(1 + math.max(0, forca) / 25)
end

function Formulas.Alcance(varaId: string, forca: number): number
	local vara = Varas.PorId[varaId] or Varas.Lista[1]
	return math.min(vara.Alcance * Formulas.FatorForca(forca), Areas.DistanciaMaxima - 5)
end

-- A barra de força vai de 0 a 1; mesmo um lance fraco vai a 35% do alcance.
function Formulas.Distancia(alcance: number, barra: number): number
	local d = alcance * (0.35 + 0.65 * math.clamp(barra, 0, 1))
	return math.clamp(d, Config.DistanciaMinima, Areas.DistanciaMaxima - 5)
end

-- Tempo de voo da isca: longe demora mais, mas sem exagero.
function Formulas.TempoVoo(distancia: number): number
	return 0.55 + 2.6 * (math.max(distancia, 0) / Areas.DistanciaMaxima) ^ 0.6
end

-- Quanto de força falta para a vara atual alcançar uma distância (nil = nem com muito treino).
function Formulas.ForcaPara(varaId: string, distancia: number): number?
	local vara = Varas.PorId[varaId] or Varas.Lista[1]
	local fator = distancia / vara.Alcance
	if fator <= 1 then
		return 0
	end
	local expo = (fator - 1) / PESO_FORCA
	if expo > 14 then
		return nil
	end
	return 25 * (10 ^ expo - 1)
end

-- RENDA por segundo de um animal ----------------------------------------------
function Formulas.Renda(animalId: string, mutacao: string?, fator: number): number
	local animal = Animais.PorId[animalId]
	if not animal then
		return 0
	end
	local area = Areas.PorId[animal.Area]
	local base = (if area then area.Renda else Areas.Lista[#Areas.Lista].Renda) * Raridades.PorId[animal.Raridade].Renda
	if animal.Bonus then
		base *= animal.Bonus
	end
	local mult = 1
	if mutacao and Mutacoes.PorId[mutacao] then
		mult = Mutacoes.PorId[mutacao].Mult
	end
	return base * mult * math.clamp(fator, 0.5, 3)
end

function Formulas.PrecoVenda(animalId: string, mutacao: string?, fator: number): number
	return math.floor(Formulas.Renda(animalId, mutacao, fator) * 40 + 0.5)
end

function Formulas.Peso(animalId: string, fator: number): number
	local animal = Animais.PorId[animalId]
	return if animal then animal.Kg * fator else fator
end

-- RENASCIMENTO ------------------------------------------------------------------
function Formulas.CustoRenascer(renascimentos: number): number
	return Config.RenascerCustoBase * Config.RenascerCustoFator ^ renascimentos
end

function Formulas.MultDinheiro(renascimentos: number): number
	return 1 + Config.RenascerBonusDinheiro * renascimentos
end

function Formulas.MultForca(renascimentos: number): number
	return 1 + Config.RenascerBonusForca * renascimentos
end

function Formulas.MultSorte(renascimentos: number): number
	return 1 + Config.RenascerBonusSorte * renascimentos
end

-- Sorte final de um lance: vara × renascimentos/bestiário/passe × bônus de tempo × clima.
function Formulas.Sorte(varaId: string, mult: number, sorteAte: number, clima: string?): number
	local vara = Varas.PorId[varaId] or Varas.Lista[1]
	local sorte = vara.Sorte * mult
	if sorteAte > os.time() then
		sorte *= 2
	end
	local c = if clima then Climas.PorId[clima] else nil
	return if c then sorte * c.Sorte else sorte
end

-- CERCADO -------------------------------------------------------------------------
local CUSTO_CERCADO = { 300, 2000, 15000, 1.2e5, 1e6, 9e6, 8.5e7, 9e8, 1.1e10, 1.5e11, 2e12 }

function Formulas.Vagas(nivel: number): number
	return math.min(Config.VagasIniciais + Config.VagasPorNivel * (nivel - 1), Config.VagasMaximas)
end

function Formulas.CustoCercado(nivelAtual: number): number?
	if Formulas.Vagas(nivelAtual) >= Config.VagasMaximas then
		return nil
	end
	return CUSTO_CERCADO[nivelAtual]
end

function Formulas.GanhoTreino(nivel: number): number
	return Treinos.Lista[math.clamp(nivel, 1, Treinos.Maximo)].Ganho
end

-- BESTIÁRIO: metas por área -------------------------------------------------------
Formulas.MetasBestiario = {
	{ Quantidade = 4, Tipo = "Sorte", Valor = 0.03, Texto = "+3% sorte" },
	{ Quantidade = 6, Tipo = "Dinheiro", Valor = 0.05, Texto = "+5% dinheiro" },
	{ Quantidade = 9, Tipo = "Dinheiro", Valor = 0.25, Texto = "+25% dinheiro" },
}

function Formulas.BonusBestiario(resgatados: { [string]: any }): (number, number)
	local dinheiro, sorte = 0, 0
	for chave in resgatados do
		local meta = Formulas.MetasBestiario[tonumber(string.match(chave, ":(%d+)$")) or 0]
		if meta then
			if meta.Tipo == "Dinheiro" then
				dinheiro += meta.Valor
			else
				sorte += meta.Valor
			end
		end
	end
	return dinheiro, sorte
end

-- SORTEIO ---------------------------------------------------------------------------
-- Vai do mais raro ao mais comum: cada animal passa com chance sorte/Chance.
function Formulas.Sortear(areaId: string, sorte: number, aleatorio: () -> number): string
	local lista = Animais.Sorteio[areaId]
	for i = #lista, 2, -1 do
		if aleatorio() < sorte / lista[i].Chance then
			return lista[i].Id
		end
	end
	return lista[1].Id
end

function Formulas.SortearMutacao(clima: string?, chanceDourada: number?, aleatorio: () -> number): string?
	for _, m in Mutacoes.Lista do
		if m.Clima == nil or m.Clima == clima then
			local chance = if m.Id == "dourada" and chanceDourada then chanceDourada else m.Chance
			if aleatorio() < 1 / chance then
				return m.Id
			end
		end
	end
	return nil
end

-- Tamanho: quase sempre perto de 1x; 2% saem gigantes (2x a 3x).
function Formulas.SortearFator(aleatorio: () -> number): number
	if aleatorio() < 0.02 then
		return 2 + aleatorio()
	end
	return 0.7 + (aleatorio() + aleatorio()) * 0.4
end

return Formulas
