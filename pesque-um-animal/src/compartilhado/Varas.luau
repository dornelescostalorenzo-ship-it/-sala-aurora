--!strict
-- Alcance = metros sem treino. Sorte multiplica as chances raras. Velocidade divide a espera pela mordida.

export type Vara = {
	Id: string,
	Ordem: number,
	Nome: string,
	Preco: number,
	Alcance: number,
	Sorte: number,
	Velocidade: number,
	Descricao: string,
	Cabo: Color3,
	Haste: Color3,
	Detalhe: Color3,
	Estilo: string,
}

local rgb = Color3.fromRGB

local lista: { Vara } = {
	{ Id = "graveto", Ordem = 1, Nome = "Graveto com Barbante", Preco = 0, Alcance = 38, Sorte = 1, Velocidade = 1, Descricao = "Achado no quintal. Funciona. Mais ou menos.", Cabo = rgb(110, 74, 44), Haste = rgb(140, 98, 58), Detalhe = rgb(235, 225, 205), Estilo = "graveto" },
	{ Id = "bambu", Ordem = 2, Nome = "Vara de Bambu", Preco = 250, Alcance = 50, Sorte = 1.15, Velocidade = 1.05, Descricao = "Clássica de beira de rio.", Cabo = rgb(120, 150, 60), Haste = rgb(196, 206, 104), Detalhe = rgb(90, 120, 50), Estilo = "bambu" },
	{ Id = "fazendeiro", Ordem = 3, Nome = "Vara do Fazendeiro", Preco = 2500, Alcance = 64, Sorte = 1.35, Velocidade = 1.1, Descricao = "Cabo de enxada, coração de campeã.", Cabo = rgb(200, 60, 50), Haste = rgb(170, 120, 70), Detalhe = rgb(250, 210, 80), Estilo = "simples" },
	{ Id = "fibra", Ordem = 4, Nome = "Vara de Fibra", Preco = 20000, Alcance = 80, Sorte = 1.6, Velocidade = 1.15, Descricao = "Leve, flexível e cara no parcelado.", Cabo = rgb(40, 44, 54), Haste = rgb(60, 170, 240), Detalhe = rgb(235, 240, 250), Estilo = "simples" },
	{ Id = "coral", Ordem = 5, Nome = "Vara de Coral", Preco = 150000, Alcance = 99, Sorte = 1.95, Velocidade = 1.2, Descricao = "Ainda cresce um pouco toda noite.", Cabo = rgb(255, 140, 120), Haste = rgb(255, 96, 140), Detalhe = rgb(120, 240, 220), Estilo = "coral" },
	{ Id = "capitao", Ordem = 6, Nome = "Vara do Capitão", Preco = 1.2e6, Alcance = 121, Sorte = 2.4, Velocidade = 1.28, Descricao = "O capitão não vai sentir falta. Provavelmente.", Cabo = rgb(80, 46, 30), Haste = rgb(120, 76, 44), Detalhe = rgb(255, 204, 70), Estilo = "ancora" },
	{ Id = "glacial", Ordem = 7, Nome = "Vara Glacial", Preco = 1e7, Alcance = 146, Sorte = 3, Velocidade = 1.36, Descricao = "Não encoste a língua.", Cabo = rgb(70, 110, 170), Haste = rgb(170, 232, 255), Detalhe = rgb(255, 255, 255), Estilo = "cristal" },
	{ Id = "magma", Ordem = 8, Nome = "Vara de Magma", Preco = 9e7, Alcance = 175, Sorte = 3.8, Velocidade = 1.45, Descricao = "A linha não queima. O resto, sim.", Cabo = rgb(44, 32, 34), Haste = rgb(255, 104, 30), Detalhe = rgb(255, 214, 70), Estilo = "magma" },
	{ Id = "abissal", Ordem = 9, Nome = "Vara Abissal", Preco = 9e8, Alcance = 210, Sorte = 5, Velocidade = 1.55, Descricao = "Ela pisca quando você não está olhando.", Cabo = rgb(18, 14, 34), Haste = rgb(70, 44, 150), Detalhe = rgb(80, 255, 230), Estilo = "lanterna" },
	{ Id = "tridente", Ordem = 10, Nome = "Tridente de Atlântida", Preco = 9e9, Alcance = 252, Sorte = 6.5, Velocidade = 1.65, Descricao = "Emprestado de Poseidon sem data para devolver.", Cabo = rgb(30, 120, 120), Haste = rgb(255, 210, 90), Detalhe = rgb(90, 255, 210), Estilo = "tridente" },
	{ Id = "estelar", Ordem = 11, Nome = "Vara Estelar", Preco = 1e11, Alcance = 303, Sorte = 8.5, Velocidade = 1.8, Descricao = "A linha é um pedacinho da Via Láctea.", Cabo = rgb(38, 20, 86), Haste = rgb(190, 110, 255), Detalhe = rgb(255, 240, 160), Estilo = "estelar" },
	{ Id = "criador", Ordem = 12, Nome = "Vara do Criador", Preco = 1.5e12, Alcance = 365, Sorte = 12, Velocidade = 2, Descricao = "Foi com ela que pescaram o primeiro peixe.", Cabo = rgb(255, 255, 255), Haste = rgb(255, 236, 170), Detalhe = rgb(255, 120, 220), Estilo = "criador" },
}

local porId: { [string]: Vara } = {}
for _, v in lista do
	porId[v.Id] = v
end

return { Lista = lista, PorId = porId }
