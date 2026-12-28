--!nonstrict
-- Os animais de cada jogador: entram pela pescaria, ficam no cercado (rendendo) ou na mochila.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C = ReplicatedStorage:WaitForChild("Compartilhado")
local Animais = require(C.Animais)
local Config = require(C.Config)
local Formulas = require(C.Formulas)
local Raridades = require(C.Raridades)
local Bases = require(script.Parent.Bases)
local Nucleo = require(script.Parent.Nucleo)

local Rebanho = {}

function Rebanho.Achar(s, uid: any): (any, number?)
	if type(uid) ~= "number" then
		return nil
	end
	for i, b in s.Dados.Animais do
		if b.U == uid then
			return b, i
		end
	end
	return nil
end

function Rebanho.NaMochila(s): number
	local n = 0
	for _, b in s.Dados.Animais do
		if not b.V then
			n += 1
		end
	end
	return n
end

function Rebanho.VagaLivre(s): number?
	local ocupadas = {}
	for _, b in s.Dados.Animais do
		if b.V then
			ocupadas[b.V] = true
		end
	end
	for v = 1, Formulas.Vagas(s.Dados.Cercado) do
		if not ocupadas[v] then
			return v
		end
	end
	return nil
end

-- Recalcula tudo que depende da lista de animais.
function Rebanho.Atualizar(s)
	Nucleo.Mudou(s, "Animais")
	Nucleo.Recalcular(s)
	Bases.Sincronizar(s)
end

-- Anota no bestiário. Devolve se é inédito e se bateu recorde de peso.
function Rebanho.Registrar(s, animalId: string, mutacao: string?, fator: number): (boolean, boolean)
	local best = s.Dados.Bestiario
	local r = best[animalId]
	local novo, recorde = r == nil, false
	if not r then
		r = { N = 0, F = 0, M = {} }
		best[animalId] = r
	end
	r.N += 1
	if fator > r.F then
		recorde = not novo
		r.F = fator
	end
	if mutacao and not table.find(r.M, mutacao) then
		table.insert(r.M, mutacao)
	end
	s.SujoBestiario[animalId] = true
	local chance = Animais.PorId[animalId].Chance
	if chance > (s.Dados.Melhor.Chance or 0) then
		s.Dados.Melhor = { Animal = animalId, Chance = chance }
		Nucleo.Mudou(s, "Melhor")
	end
	return novo, recorde
end

local function valor(b): number
	return Formulas.Renda(b.A, b.M, b.F)
end

--[[
	Adiciona um animal. Se houver vaga ele já vai para o cercado; se não houver,
	vai para a mochila (ou é vendido, conforme o ajuste de venda automática).
]]
function Rebanho.Adicionar(s, animalId: string, mutacao: string?, fator: number)
	local d = s.Dados
	local b = { U = d.Proximo, A = animalId, M = mutacao, F = math.floor(fator * 1000 + 0.5) / 1000 }
	d.Proximo += 1
	b.V = Rebanho.VagaLivre(s)
	if not b.V then
		-- entra no lugar do pior do cercado, se render mais que ele
		local pior
		for _, x in d.Animais do
			if x.V and not s.Roubados[x.U] and (not pior or valor(x) < valor(pior)) then
				pior = x
			end
		end
		if pior and valor(b) > valor(pior) then
			b.V, pior.V = pior.V, nil
			table.insert(d.Animais, b)
			b = pior -- agora é o antigo que precisa de destino
			local vendido = Rebanho.VendaAutomatica(s, b)
			Rebanho.Atualizar(s)
			return d.Animais[#d.Animais], vendido, false
		end
	end
	table.insert(d.Animais, b)
	local vendido = if b.V then 0 else Rebanho.VendaAutomatica(s, b)
	Rebanho.Atualizar(s)
	return b, vendido, vendido > 0
end

-- Vende sozinho os animais sem mutação até a raridade escolhida nos ajustes.
function Rebanho.VendaAutomatica(s, b): number
	local limite = s.Dados.Ajustes.AutoVenda
	if limite <= 0 or b.M or Raridades.PorId[Animais.PorId[b.A].Raridade].Ordem > limite then
		return 0
	end
	local _, i = Rebanho.Achar(s, b.U)
	if i then
		table.remove(s.Dados.Animais, i)
	end
	local preco = Formulas.PrecoVenda(b.A, b.M, b.F)
	Nucleo.Ganhar(s, preco)
	return preco
end

function Rebanho.Tirar(s, uid: number)
	local b, i = Rebanho.Achar(s, uid)
	if b then
		table.remove(s.Dados.Animais, i)
		Rebanho.Atualizar(s)
	end
	return b
end

-- PEDIDOS DO JOGADOR -------------------------------------------------------------------------
function Rebanho.Colocar(s, uid)
	local b = Rebanho.Achar(s, uid)
	if not b then
		return false, "Animal não encontrado."
	end
	if b.V then
		return true
	end
	local v = Rebanho.VagaLivre(s)
	if not v then
		return false, "Cercado cheio! Guarde um animal ou aumente o cercado."
	end
	b.V = v
	Rebanho.Atualizar(s)
	return true
end

function Rebanho.Guardar(s, uid)
	local b = Rebanho.Achar(s, uid)
	if not b then
		return false, "Animal não encontrado."
	end
	if s.Roubados[b.U] then
		return false, "Estão roubando esse animal agora! Corra atrás!"
	end
	if not b.V then
		return true
	end
	if Rebanho.NaMochila(s) >= Config.LimiteMochila then
		return false, "Mochila cheia."
	end
	b.V = nil
	Rebanho.Atualizar(s)
	return true
end

-- Enche o cercado com quem rende mais.
function Rebanho.EquiparMelhores(s)
	local d = s.Dados
	local lista = table.clone(d.Animais)
	table.sort(lista, function(a, b)
		local va, vb = valor(a), valor(b)
		if va ~= vb then
			return va > vb
		end
		return a.U < b.U
	end)
	local vagas = Formulas.Vagas(d.Cercado)
	local escolhidos, ocupadas, total = {}, {}, 0
	-- quem está sendo roubado não pode sair do lugar
	for _, b in lista do
		if b.V and s.Roubados[b.U] then
			escolhidos[b.U] = true
			ocupadas[b.V] = true
			total += 1
		end
	end
	for _, b in lista do
		if total >= vagas then
			break
		end
		if not escolhidos[b.U] then
			escolhidos[b.U] = true
			total += 1
		end
	end
	if #lista - total > Config.LimiteMochila then
		return false, "Mochila cheia. Venda alguns animais primeiro."
	end
	local mudou = 0
	for _, b in lista do
		if b.V and not escolhidos[b.U] then
			b.V = nil
			mudou += 1
		elseif b.V then
			ocupadas[b.V] = true
		end
	end
	local v = 1
	for _, b in lista do
		if escolhidos[b.U] and not b.V then
			while ocupadas[v] do
				v += 1
			end
			b.V = v
			ocupadas[v] = true
			mudou += 1
		end
	end
	Rebanho.Atualizar(s)
	return true, mudou
end

function Rebanho.Vender(s, uids)
	if type(uids) ~= "table" then
		return false, "Pedido inválido."
	end
	local querem, n = {}, 0
	for _, u in uids do
		if type(u) == "number" then
			querem[u] = true
			n += 1
		end
		if n > 200 then
			break
		end
	end
	local total, vendidos, ficam = 0, 0, {}
	for _, b in s.Dados.Animais do
		if querem[b.U] and not s.Roubados[b.U] then
			total += Formulas.PrecoVenda(b.A, b.M, b.F)
			vendidos += 1
		else
			table.insert(ficam, b)
		end
	end
	if vendidos == 0 then
		return false, "Nada para vender."
	end
	s.Dados.Animais = ficam
	Nucleo.Ganhar(s, total)
	Rebanho.Atualizar(s)
	return true, { Total = total, Quantos = vendidos }
end

return Rebanho
