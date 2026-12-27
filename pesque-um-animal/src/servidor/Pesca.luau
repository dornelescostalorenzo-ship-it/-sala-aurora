--!nonstrict
--[[
	Pescaria. O cliente só diz "lancei com a barra em X" e "puxei".
	Alcance, área, tempo da mordida e sorteio são decididos aqui.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Areas = require(C.Areas)
local Config = require(C.Config)
local Formulas = require(C.Formulas)
local Raridades = require(C.Raridades)
local Rede = require(C.Rede)
local Varas = require(C.Varas)
local Nucleo = require(script.Parent.Nucleo)
local Rebanho = require(script.Parent.Rebanho)

local Pesca = {}
local sorteio = Random.new()
local function rnd(): number
	return sorteio:NextNumber()
end

-- Está na faixa de areia, de frente para o mar?
local function naPraia(p: Vector3): boolean
	return p.Z >= Config.LinhaVermelhaZ - 4 and p.Z <= Config.PraiaFimZ + 3 and math.abs(p.X) <= Config.LarguraPraia + 8 and p.Y < 40
end

function Pesca.Encerrar(s)
	s.Pesca = nil
	s.Jogador:SetAttribute("Fase", nil)
	s.Jogador:SetAttribute("Isca", nil)
end

local function morder(s, p)
	if s.Pesca ~= p then
		return
	end
	p.Mordeu = os.clock()
	s.Jogador:SetAttribute("Fase", "mordeu")
	Rede.Enviar(s.Jogador, "Mordeu", { Id = p.Id })
	task.delay(Config.JanelaPuxar + 1, function()
		if s.Pesca == p then
			Pesca.Encerrar(s)
			Rede.Enviar(s.Jogador, "Escapou", { Id = p.Id })
		end
	end)
end

function Pesca.Lancar(s, barra)
	if type(barra) ~= "number" or barra ~= barra then
		return false, "Lance inválido."
	end
	local d = s.Dados
	local raiz = Nucleo.Corpo(s.Jogador)
	if not raiz then
		return false, "Espere renascer."
	end
	if s.Carregando then
		return false, "Suas mãos estão ocupadas com um animal!"
	end
	if not naPraia(raiz.Position) then
		return false, "Vá até a praia para pescar."
	end
	local agora = os.clock()
	if agora < (s.ProximoLance or 0) then
		return false, "Calma, enrolando a linha..."
	end
	if Rebanho.NaMochila(s) >= Config.LimiteMochila and not Rebanho.VagaLivre(s) then
		return false, "Mochila cheia! Venda alguns animais."
	end
	if s.Pesca then
		Pesca.Encerrar(s)
	end
	local vara = Varas.PorId[d.Vara]
	local distancia = Formulas.Distancia(Formulas.Alcance(d.Vara, d.Forca), barra)
	local area = Areas.NaDistancia(distancia)
	local voo = Formulas.TempoVoo(distancia)
	local espera = (Config.EsperaMordida.Min + rnd() * (Config.EsperaMordida.Max - Config.EsperaMordida.Min)) / vara.Velocidade
	local x = math.clamp(raiz.Position.X, -Config.LarguraPraia, Config.LarguraPraia)
	s.Numero = (s.Numero or 0) + 1
	local p = { Id = s.Numero, Inicio = agora, Distancia = distancia, Area = area.Id }
	s.Pesca = p
	s.ProximoLance = agora + 0.5
	s.Jogador:SetAttribute("Isca", Vector3.new(x, Config.NivelAgua, Config.LinhaVermelhaZ - distancia))
	s.Jogador:SetAttribute("Voo", voo)
	s.Jogador:SetAttribute("Fase", "voo")
	task.delay(voo + espera, morder, s, p)
	return true, { Id = p.Id, Distancia = distancia, Area = area.Id, Voo = voo, X = x }
end

-- Escolhe o animal. O painel do criador pode forçar uma raridade para testar as animações.
local function sortear(s, areaId: string, sorte: number): string
	local forcada = s.ForcarRaridade or Config.PrimeirasPescas[s.Dados.Pescas + 1]
	local id = Formulas.Sortear(areaId, sorte, rnd)
	if forcada and Raridades.PorId[forcada] then
		local minimo = Raridades.PorId[forcada].Ordem
		if s.ForcarRaridade or Raridades.PorId[Animais.PorId[id].Raridade].Ordem < minimo then
			local opcoes = {}
			for _, a in Animais.Sorteio[areaId] do
				if a.Raridade == forcada then
					table.insert(opcoes, a.Id)
				end
			end
			if #opcoes > 0 then
				id = opcoes[sorteio:NextInteger(1, #opcoes)]
			end
		end
	end
	s.ForcarRaridade = nil
	return id
end

function Pesca.Puxar(s)
	local p = s.Pesca
	if not p then
		return false, "A linha não está na água."
	end
	local agora = os.clock()
	if not p.Mordeu then
		Pesca.Encerrar(s)
		s.ProximoLance = agora + 0.6
		return false, "Cedo demais! Espere o animal morder."
	end
	local reacao = agora - p.Mordeu - math.clamp(s.Jogador:GetNetworkPing() * 2, 0, 0.4)
	if reacao > Config.JanelaPuxar then
		Pesca.Encerrar(s)
		return false, "Escapou! Puxe mais rápido."
	end
	local perfeito = reacao <= Config.JanelaPerfeita
	local sorte = Nucleo.Sorte(s) * (if perfeito then Config.BonusPerfeito else 1)
	local animalId = sortear(s, p.Area, sorte)
	local clima = Nucleo.ClimaAtual()
	local mutacao = s.ForcarMutacao or Formulas.SortearMutacao(clima and clima.Id, clima and clima.ChanceDourada, rnd)
	s.ForcarMutacao = nil
	local fator = Formulas.SortearFator(rnd)
	s.Dados.Pescas += 1
	Nucleo.Mudou(s, "Pescas")

	local novo, recorde = Rebanho.Registrar(s, animalId, mutacao, fator)
	local bicho, vendido, foiVendido = Rebanho.Adicionar(s, animalId, mutacao, fator)
	s.Pesca = nil
	s.ProximoLance = agora + 0.9
	s.Jogador:SetAttribute("Fase", "puxando")
	task.delay(1, function()
		if not s.Pesca and s.Jogador.Parent then
			s.Jogador:SetAttribute("Fase", nil)
			s.Jogador:SetAttribute("Isca", nil)
		end
	end)

	local animal = Animais.PorId[animalId]
	local raridade = Raridades.PorId[animal.Raridade]
	-- quem está por perto também vê o animal saindo da água
	local vista = { Quem = s.Jogador.UserId, Animal = animalId, Mutacao = mutacao, Fator = fator }
	for _, outro in Players:GetPlayers() do
		if outro ~= s.Jogador then
			Rede.Enviar(outro, "PescaDeOutro", vista)
		end
	end
	if raridade.Anuncia or mutacao == "sombria" then
		-- espera a animação de quem pescou para não estragar a surpresa
		task.delay(5 + raridade.Ordem * 0.6, function()
			Rede.EnviarTodos("Anuncio", {
				Nome = s.Jogador.DisplayName, Quem = s.Jogador.UserId, Animal = animalId, Mutacao = mutacao, Fator = fator,
			})
		end)
	end
	if raridade.Ordem >= 6 then
		s.SalvarJa = true
	end
	return true, {
		Animal = animalId, Mutacao = mutacao, Fator = fator, Uid = bicho.U, NoCercado = bicho.V ~= nil and not foiVendido,
		Novo = novo, Recorde = recorde, Perfeito = perfeito, Vendido = if foiVendido then vendido else nil, Area = p.Area,
	}
end

function Pesca.Cancelar(s)
	if s.Pesca then
		Pesca.Encerrar(s)
	end
	return true
end

return Pesca
