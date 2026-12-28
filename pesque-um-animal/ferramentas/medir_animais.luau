--[[
	Mede todos os animais e grava src/compartilhado/Animal/Medidas.luau (caixa e raio de cada um), para o jogo
	saber o tamanho de um bicho antes de modelar. Rode depois de mexer em qualquer modelo:
	  lune run ferramentas/medir_animais.luau
]]
local fs = require("@lune/fs")
local C = require("./carregar")
local Animais = C.Exigir(C.Raiz.Animais)
local Animal = C.Exigir(C.Raiz.Animal)

local function f(n: number): string
	return (string.gsub(string.gsub(string.format("%.3f", n), "0+$", ""), "%.$", ""))
end
local linhas = {
	"-- Gerado por ferramentas/medir_animais.luau. Não edite à mão.",
	"-- animal = { caixa mínima (x, y, z), caixa máxima (x, y, z), raio }",
	"return {",
}
for _, a in Animais.Lista do
	local e = Animal.Modelar(a.Id, a.V, 2)
	local lo, hi = Animal.Medir(e)
	-- asas, anéis e luas contam só em parte: o que manda no tamanho é o corpo
	local blo, bhi = Animal.Medir(e, false, true)
	local alo, ahi = Animal.Medir(e, true)
	local corpo, tudo, astros = vector.magnitude(bhi - blo) / 2, vector.magnitude(hi - lo) / 2, vector.magnitude(ahi - alo) / 2
	local raio = math.max(corpo, tudo * 0.82, astros * 0.74)
	table.insert(linhas, `\t{a.Id} = \{ {f(lo.x)}, {f(lo.y)}, {f(lo.z)}, {f(hi.x)}, {f(hi.y)}, {f(hi.z)}, {f(raio)} },`)
end
table.insert(linhas, "}\n")
fs.writeFile("src/compartilhado/Animal/Medidas.luau", table.concat(linhas, "\n"))
print(#Animais.Lista .. " animais medidos")
