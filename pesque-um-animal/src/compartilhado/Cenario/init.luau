--!nonstrict
--[[
	CENÁRIO: catálogo dos objetos do mapa em malha. Cada tipo tem uma função que modela o objeto numa Obra.
	Cenario.Modelar(tipo, variante, detalhe, cores) devolve { [material] = Malha }.
]]
local Obra = require(script.Obra)

local Cenario = { Tipos = {} }
for _, nome in { "Plantas", "Rochas", "Fazenda", "Praia", "Mar", "Fundo", "Chao", "Treino", "Varas", "Simbolos", "Emblemas", "Cena" } do
	for tipo, fn in require(script[nome]) do
		Cenario.Tipos[tipo] = fn
	end
end

Obra.Tipos = Cenario.Tipos -- para um objeto poder usar outro

local function semente(s: string): number
	local h = 7
	for i = 1, #s do
		h = (h * 31 + string.byte(s, i)) % 1000003
	end
	return h
end

-- p = medidas e estilo, para os tipos que mudam de tamanho (paredão, cerca, placa...)
function Cenario.Modelar(tipo: string, variante: number, detalhe: number, cores: { string }?, p: { string }?)
	local o = Obra.Nova(semente(tipo) + variante * 101, detalhe, cores)
	o.V, o.P = variante, p or {}
	Cenario.Tipos[tipo](o, variante)
	return o.M
end

return Cenario
