--!strict
-- Mutações deixam o animal com outro visual e multiplicam a renda.
-- Com "Clima", só aparecem durante aquele evento.

export type Mutacao = { Id: string, Nome: string, Icone: string, Mult: number, Chance: number, Cor: Color3, Clima: string? }

local rgb = Color3.fromRGB

local lista: { Mutacao } = {
	{ Id = "sombria", Nome = "Sombria", Icone = "sombra", Mult = 25, Chance = 1500, Cor = rgb(92, 44, 150) },
	{ Id = "arcoiris", Nome = "Arco-Íris", Icone = "arcoiris", Mult = 10, Chance = 300, Cor = rgb(255, 110, 200) },
	{ Id = "estelar", Nome = "Estelar", Icone = "cadente", Mult = 8, Chance = 10, Cor = rgb(130, 120, 255), Clima = "estrelas" },
	{ Id = "sangrenta", Nome = "Lunar Rubra", Icone = "lua", Mult = 7, Chance = 9, Cor = rgb(225, 40, 50), Clima = "lua" },
	{ Id = "eletrica", Nome = "Elétrica", Icone = "raio", Mult = 6, Chance = 8, Cor = rgb(255, 236, 70), Clima = "tempestade" },
	{ Id = "congelada", Nome = "Congelada", Icone = "floco", Mult = 5, Chance = 7, Cor = rgb(160, 230, 255), Clima = "nevasca" },
	{ Id = "diamante", Nome = "Diamante", Icone = "diamante", Mult = 4, Chance = 60, Cor = rgb(120, 240, 255) },
	{ Id = "dourada", Nome = "Dourada", Icone = "estrela", Mult = 2, Chance = 15, Cor = rgb(255, 205, 50) },
}

local porId: { [string]: Mutacao } = {}
for _, m in lista do
	porId[m.Id] = m
end

return { Lista = lista, PorId = porId }
