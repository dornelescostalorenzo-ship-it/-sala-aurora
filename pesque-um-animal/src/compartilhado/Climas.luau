--!strict
-- Eventos que mudam o céu do servidor inteiro por alguns minutos.

export type Clima = { Id: string, Nome: string, Icone: string, Texto: string, Sorte: number, Peso: number, Cor: Color3, ChanceDourada: number? }

local rgb = Color3.fromRGB

local lista: { Clima } = {
	{ Id = "tempestade", Nome = "Tempestade", Icone = "tempestade", Texto = "Sorte 1,5x · mutação Elétrica à solta!", Sorte = 1.5, Peso = 30, Cor = rgb(255, 226, 80) },
	{ Id = "nevasca", Nome = "Nevasca", Icone = "nevasca", Texto = "Sorte 1,5x · mutação Congelada à solta!", Sorte = 1.5, Peso = 26, Cor = rgb(160, 225, 255) },
	{ Id = "mare", Nome = "Maré Dourada", Icone = "sol", Texto = "Mutação Dourada em quase todo lance!", Sorte = 1.25, Peso = 20, Cor = rgb(255, 196, 40), ChanceDourada = 2 },
	{ Id = "estrelas", Nome = "Chuva de Estrelas", Icone = "cadente", Texto = "Sorte 2x · mutação Estelar à solta!", Sorte = 2, Peso = 14, Cor = rgb(150, 130, 255) },
	{ Id = "lua", Nome = "Lua Rubra", Icone = "lua", Texto = "Sorte 3x · mutação Lunar Rubra à solta!", Sorte = 3, Peso = 10, Cor = rgb(230, 50, 60) },
}

local porId: { [string]: Clima } = {}
for _, c in lista do
	porId[c.Id] = c
end

return { Lista = lista, PorId = porId }
