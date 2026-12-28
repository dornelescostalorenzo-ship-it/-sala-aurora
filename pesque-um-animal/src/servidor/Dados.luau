--!nonstrict
--[[
	Salvamento. Cada jogador tem uma chave com trava de sessão: dois servidores nunca
	gravam por cima um do outro. Se não der para carregar, o jogador é avisado e sai,
	porque jogar com dados vazios apagaria o progresso dele.
]]
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Config = require(C.Config)
local Formulas = require(C.Formulas)
local Treinos = require(C.Treinos)
local Varas = require(C.Varas)

local Dados = {}

local TRAVA_SEGUNDOS = 420 -- trava velha (servidor caiu) expira sozinha
local loja: DataStore? = nil
Dados.Ativo = false

do
	local ok, resposta = pcall(function()
		return DataStoreService:GetDataStore("PesqueUmAnimal_v" .. Config.VersaoDados)
	end)
	if ok then
		loja = resposta
		Dados.Ativo = true
	else
		warn("[Dados] DataStore indisponível, o progresso não será salvo: " .. tostring(resposta))
	end
end

local servidor = if game.JobId ~= "" then game.JobId else "studio"

function Dados.Novo()
	return {
		Dinheiro = 0,
		Forca = 0,
		Vara = "graveto",
		Varas = { graveto = true },
		Treino = 1,
		Cercado = 1,
		Renasc = 0,
		Animais = {}, -- lista de { U = id único, A = animal, M = mutação, F = tamanho, V = vaga no cercado }
		Proximo = 1,
		Bestiario = {}, -- [animal] = { N = quantos, F = maior fator, M = { mutações vistas } }
		Metas = {}, -- ["praia:1"] = true
		Cofre = 0,
		UltimaVez = 0,
		Codigos = {},
		Diario = { Dia = 0, Ultimo = 0 },
		SorteAte = 0,
		TempoJogo = 0,
		Pescas = 0,
		Melhor = { Animal = "", Chance = 0 },
		Ajustes = { Musica = true, Efeitos = true, Cinematicas = 2, AutoVenda = 0 },
		Tutorial = 1,
	}
end

local function numero(v, padrao, minimo, maximo)
	if type(v) ~= "number" or v ~= v then
		return padrao
	end
	return math.clamp(v, minimo or 0, maximo or 1e18)
end

-- Completa campos que não existiam em versões antigas e descarta o que não faz sentido.
function Dados.Conferir(d)
	local novo = Dados.Novo()
	if type(d) ~= "table" then
		return novo
	end
	for k, v in novo do
		if type(d[k]) ~= type(v) then
			d[k] = v
		elseif type(v) == "table" then
			for k2, v2 in v do
				if d[k][k2] == nil then
					d[k][k2] = v2
				end
			end
		end
	end
	d.Dinheiro = numero(d.Dinheiro, 0)
	d.Forca = numero(d.Forca, 0)
	d.Cofre = numero(d.Cofre, 0)
	d.Renasc = math.floor(numero(d.Renasc, 0, 0, 1000))
	d.Treino = math.floor(numero(d.Treino, 1, 1, Treinos.Maximo))
	d.Cercado = math.floor(numero(d.Cercado, 1, 1, 100))
	d.Proximo = math.floor(numero(d.Proximo, 1, 1, 1e15))
	d.Varas.graveto = true
	if not Varas.PorId[d.Vara] or not d.Varas[d.Vara] then
		d.Vara = "graveto"
	end
	local limpos, ocupadas, usados = {}, {}, {}
	local vagas = Formulas.Vagas(d.Cercado)
	for _, b in d.Animais do
		if type(b) == "table" and Animais.PorId[b.A] and type(b.U) == "number" and not usados[b.U] then
			usados[b.U] = true
			b.F = numero(b.F, 1, 0.5, 3)
			if b.V and (type(b.V) ~= "number" or b.V < 1 or b.V > vagas or ocupadas[b.V]) then
				b.V = nil
			end
			if b.V then
				ocupadas[b.V] = true
			end
			d.Proximo = math.max(d.Proximo, b.U + 1)
			table.insert(limpos, b)
		end
	end
	d.Animais = limpos
	return d
end

local function chave(userId: number): string
	return "j_" .. userId
end

local function tentar(vezes: number, fn): (boolean, any)
	local ok, r
	for i = 1, vezes do
		ok, r = pcall(fn)
		if ok then
			return true, r
		end
		warn(`[Dados] tentativa {i} falhou: {r}`)
		if i < vezes then
			task.wait(1.5 * i)
		end
	end
	return false, r
end

-- Devolve os dados; ou nil + motivo quando não é seguro deixar jogar.
function Dados.Carregar(userId: number, aindaAqui: () -> boolean): (any, string?)
	if not loja then
		return Dados.Novo(), "sem_salvar"
	end
	for espera = 1, 6 do
		local travado, achado = false, nil
		local ok, erro = tentar(if RunService:IsStudio() then 1 else 4, function()
			travado, achado = false, nil
			return (loja :: DataStore):UpdateAsync(chave(userId), function(antigo)
				antigo = if type(antigo) == "table" then antigo else {}
				local trava = antigo.Trava
				if trava and trava.Servidor ~= servidor and os.time() < (trava.Ate or 0) and espera < 6 then
					travado = true
					return nil -- outro servidor ainda está salvando
				end
				travado = false
				achado = antigo.Dados
				return { Dados = antigo.Dados, Trava = { Servidor = servidor, Ate = os.time() + TRAVA_SEGUNDOS } }
			end)
		end)
		if not ok then
			if RunService:IsStudio() then
				Dados.Ativo = false
				loja = nil
				warn("[Dados] Sem acesso ao DataStore no Studio (Configurações do jogo > Segurança > Acesso à API). Modo teste: nada será salvo. " .. tostring(erro))
				return Dados.Novo(), "sem_salvar"
			end
			return nil, "Não consegui carregar seu progresso agora. Entre de novo em um minuto: ele está guardado."
		end
		if not travado then
			return Dados.Conferir(achado), nil
		end
		if not aindaAqui() then
			return nil, "saiu"
		end
		task.wait(4)
	end
	return nil, "Seu progresso ainda está sendo salvo em outro servidor. Tente de novo em um minuto."
end

function Dados.Salvar(userId: number, d, soltar: boolean): boolean
	if not loja then
		return false
	end
	d.UltimaVez = os.time()
	local perdeu = false
	local ok = tentar(3, function()
		return (loja :: DataStore):UpdateAsync(chave(userId), function(antigo)
			local trava = type(antigo) == "table" and antigo.Trava
			if trava and trava.Servidor ~= servidor then
				perdeu = true
				return nil -- a sessão já é de outro servidor
			end
			perdeu = false
			return { Dados = d, Trava = if soltar then nil else { Servidor = servidor, Ate = os.time() + TRAVA_SEGUNDOS } }
		end)
	end)
	return ok and not perdeu
end

return Dados
