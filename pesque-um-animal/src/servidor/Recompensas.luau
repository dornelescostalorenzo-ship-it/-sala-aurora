--!nonstrict
-- Prêmio diário, códigos, metas do bestiário e ganhos enquanto o jogador estava fora.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Areas = require(C.Areas)
local Config = require(C.Config)
local Formatar = require(C.Formatar)
local Formulas = require(C.Formulas)
local Rede = require(C.Rede)
local Bases = require(script.Parent.Bases)
local Nucleo = require(script.Parent.Nucleo)

local Recompensas = {}

local ESPERA_DIARIO = 20 * 3600 -- pode pegar de novo depois de 20 h
local PERDE_SEQUENCIA = 48 * 3600 -- mais de 48 h fora: volta ao dia 1

local function sorteExtra(s, minutos: number)
	local agora = os.time()
	s.Dados.SorteAte = math.max(agora, s.Dados.SorteAte) + minutos * 60
	Nucleo.Mudou(s, "SorteAte")
end

-- Entrega um pacote { Dinheiro, Minutos, Minimo, Forca, MinutosTreino, SorteMinutos } e descreve o que veio.
function Recompensas.Entregar(s, premio): string
	local partes = {}
	local dinheiro = (premio.Dinheiro or 0) + (if premio.Minutos then math.max(premio.Minimo or 0, s.Renda * 60 * premio.Minutos) else 0)
	if dinheiro > 0 then
		dinheiro = math.floor(dinheiro)
		Nucleo.Ganhar(s, dinheiro)
		table.insert(partes, Formatar.Dinheiro(dinheiro))
	end
	local forca = premio.Forca or 0
	if premio.MinutosTreino then
		forca = math.max(forca, Formulas.GanhoTreino(s.Dados.Treino) * s.MultForca * 60 * premio.MinutosTreino)
	end
	if forca > 0 then
		Nucleo.GanharForca(s, forca)
		table.insert(partes, Formatar.Numero(forca) .. " de força")
	end
	if premio.SorteMinutos then
		sorteExtra(s, premio.SorteMinutos)
		table.insert(partes, `sorte 2x por {premio.SorteMinutos} min`)
	end
	return table.concat(partes, " + ")
end

function Recompensas.Diario(s)
	local d = s.Dados.Diario
	local agora = os.time()
	local passou = agora - d.Ultimo
	if passou < ESPERA_DIARIO then
		return false, `Volte em {Formatar.Tempo(ESPERA_DIARIO - passou)}.`
	end
	if passou > PERDE_SEQUENCIA then
		d.Dia = 0
	end
	local dia = d.Dia % #Config.Diario + 1
	d.Dia += 1
	d.Ultimo = agora
	Nucleo.Mudou(s, "Diario")
	s.SalvarJa = true
	return true, { Dia = dia, Texto = Recompensas.Entregar(s, Config.Diario[dia]) }
end

function Recompensas.Codigo(s, texto)
	if type(texto) ~= "string" or #texto > 40 then
		return false, "Código inválido."
	end
	local cod = string.upper((string.gsub(texto, "%s", "")))
	local premio = Config.Codigos[cod]
	if not premio then
		return false, "Esse código não existe."
	end
	if s.Dados.Codigos[cod] then
		return false, "Você já usou esse código."
	end
	s.Dados.Codigos[cod] = true
	s.SalvarJa = true
	return true, Recompensas.Entregar(s, premio)
end

function Recompensas.Meta(s, areaId, indice)
	local area = type(areaId) == "string" and Areas.PorId[areaId]
	local meta = type(indice) == "number" and Formulas.MetasBestiario[indice]
	if not area or not meta then
		return false, "Meta inválida."
	end
	local chave = areaId .. ":" .. indice
	if s.Dados.Metas[chave] then
		return false, "Você já resgatou essa meta."
	end
	local n = 0
	for _, a in Animais.PorArea[areaId] do
		if s.Dados.Bestiario[a.Id] then
			n += 1
		end
	end
	if n < meta.Quantidade then
		return false, `Descubra {meta.Quantidade - n} animais a mais desta área.`
	end
	s.Dados.Metas[chave] = true
	Nucleo.Mudou(s, "Metas")
	Nucleo.Recalcular(s)
	Bases.Placa(s)
	return true, meta.Texto
end

function Recompensas.Offline(s)
	local antes = s.Dados.UltimaVez
	if antes <= 0 or s.Renda <= 0 then
		return
	end
	local fora = os.time() - antes
	if fora < 180 then
		return
	end
	local valor = math.floor(s.Renda * math.min(fora, Config.OfflineHoras * 3600) * Config.OfflineFator)
	if valor >= 1 then
		Nucleo.Ganhar(s, valor)
		Rede.Enviar(s.Jogador, "Offline", { Valor = valor, Tempo = fora })
	end
end

return Recompensas
