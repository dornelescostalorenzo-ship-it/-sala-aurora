--!native
--!nonstrict
--[[
	ANIMAL: esculpe um bicho a partir da ficha V dele e devolve as malhas separadas por junta e por material.
	Só faz conta: não cria nenhuma instância. Quem monta o modelo é o ConstrutorAnimal, com ajuda da Fabrica.
]]
local Escultor = require(script.Escultor)
local Acessorios = require(script.Acessorios)

local vec = vector.create
local X, Y, Z = vec(1, 0, 0), vec(0, 1, 0), vec(0, 0, 1)

local CORPO = {
	quadrupede = require(script.Quadrupedes),
}
for _, modulo in { script.Peixes, script.Aves, script.Moluscos, script.Cascudos, script.Serpentes } do
	for tipo, fn in require(modulo) do
		CORPO[tipo] = fn
	end
end

local Animal = {}

-- caixa em volta de tudo, com as juntas no lugar. comAstros = conta também anéis e luas; soCorpo = sem asas nem auréola
function Animal.Medir(e, comAstros: boolean?, soCorpo: boolean?): (vector, vector)
	local a, b = vec(1e9, 1e9, 1e9), vec(-1e9, -1e9, -1e9)
	local mundo = {}
	for _, j in e.Juntas do
		local q = j.Quadro
		if j.Pai then
			q = Escultor.Malha.Dentro(mundo[j.Pai], q)
		end
		mundo[j] = q
		local enfeite = soCorpo and (string.sub(j.Nome, 1, 3) == "Asa" or j.Nome == "Halo")
		if (comAstros or not j.Astro) and not enfeite then
			local o, x, y, z = q[1], q[2], q[3], q[4]
			for _, m in j.Malhas do
				for _, p in m.P do
					local w = o + x * p.x + y * p.y + z * p.z
					a, b = vector.min(a, w), vector.max(b, w)
				end
			end
		end
	end
	if a.x > b.x then
		return vec(-1, -1, -1), vec(1, 1, 1)
	end
	return a, b
end

function Animal.Semente(id: string): number
	local s = 7
	for i = 1, #id do
		s = (s * 31 + string.byte(id, i)) % 1000003
	end
	return s
end

-- d = ficha V; q = detalhe (0 a 3)
function Animal.Modelar(id: string, d, q: number)
	local e = Escultor.Novo(d, q, Animal.Semente(id))
	local corpo = CORPO[d.T]
	assert(corpo, "corpo desconhecido: " .. tostring(d.T))
	corpo(e, d)
	local a, b = Animal.Medir(e)
	e.Centro = (a + b) / 2
	e.Porte = math.max(b.x - a.x, b.z - a.z) * 0.56
	Acessorios.vestir(e, d.ExtraCabeca)
	Acessorios.vestir(e, d.Extra)
	return e
end

-- quadro da junta visto da raiz do animal
Animal.Dentro = Escultor.Malha.Dentro
function Animal.Mundo(junta)
	return if junta.Pai then Animal.Dentro(Animal.Mundo(junta.Pai), junta.Quadro) else junta.Quadro
end
function Animal.Pausa()
	Escultor.Malha.Pausa()
end

return Animal
