--!strict
-- O local de treino fica ao lado de cada base. Ganho = força por segundo parado nele.

export type Treino = { Nivel: number, Nome: string, Preco: number, Ganho: number, Descricao: string, Cor: Color3 }

local rgb = Color3.fromRGB

local lista: { Treino } = {
	{ Nivel = 1, Nome = "Fardo de Feno", Preco = 0, Ganho = 1, Descricao = "Levanta, larga, espirra, repete.", Cor = rgb(236, 196, 92) },
	{ Nivel = 2, Nome = "Halter de Abóbora", Preco = 400, Ganho = 3, Descricao = "Duas abóboras e um cabo de vassoura.", Cor = rgb(255, 138, 40) },
	{ Nivel = 3, Nome = "Tronco de Carvalho", Preco = 5000, Ganho = 9, Descricao = "Tronco de verdade, dor de verdade.", Cor = rgb(150, 98, 54) },
	{ Nivel = 4, Nome = "Pedra de Moinho", Preco = 45000, Ganho = 30, Descricao = "Mói trigo, milho e desculpas.", Cor = rgb(208, 176, 128) },
	{ Nivel = 5, Nome = "Levantamento de Trator", Preco = 4e5, Ganho = 100, Descricao = "O dono ainda está procurando.", Cor = rgb(222, 58, 46) },
	{ Nivel = 6, Nome = "Academia de Aço", Preco = 3.5e6, Ganho = 350, Descricao = "Mensalidade paga em peixe.", Cor = rgb(120, 140, 165) },
	{ Nivel = 7, Nome = "Dojo da Maré", Preco = 3.5e7, Ganho = 1200, Descricao = "Levante uma onda sem molhar o tapete.", Cor = rgb(48, 170, 220) },
	{ Nivel = 8, Nome = "Forja do Vulcão", Preco = 4e8, Ganho = 4500, Descricao = "Aquecimento incluso.", Cor = rgb(255, 92, 30) },
	{ Nivel = 9, Nome = "Templo de Poseidon", Preco = 5e9, Ganho = 16000, Descricao = "Erga o tridente, se ele deixar.", Cor = rgb(70, 230, 190) },
	{ Nivel = 10, Nome = "Câmara Gravitacional", Preco = 7e10, Ganho = 60000, Descricao = "Dois planetas e uma barra. Cuidado com o pé.", Cor = rgb(190, 100, 255) },
}

return { Lista = lista, Maximo = #lista }
